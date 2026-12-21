import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'crop_math.dart';
import 'photo_pipeline.dart';

/// A card-shaped region found in an image.
class DetectedCard {
  const DetectedCard({required this.rect, required this.portrait, required this.score});

  /// Normalised to the image, already adjusted to the card's exact aspect.
  final NormRect rect;

  /// The card stands upright (rotated 90°) in the image.
  final bool portrait;
  final double score;
}

/// Finds ID cards on a plain background: a scanner bed, a table, or a PDF
/// page (e-Aadhaar shows front and back side by side).
///
/// Approach: mark pixels that differ from the background colour, close small
/// gaps (text, dashed borders), take connected regions, and keep those whose
/// bounding box has the card's aspect ratio. It does not correct perspective
/// (photos taken at an angle) or fine tilt; the operator adjusts those.
List<DetectedCard> detectCards(img.Image source, {double aspect = 85.6 / 54, int maxResults = 4}) {
  const work = 700;
  final scale = math.min(1.0, work / math.max(source.width, source.height));
  final image = scale < 1
      ? img.copyResize(
          source,
          width: (source.width * scale).round(),
          height: (source.height * scale).round(),
          interpolation: img.Interpolation.average,
        )
      : source;
  final w = image.width, h = image.height, n = w * h;

  // 1. Foreground = differs from the border's dominant colour.
  final bg = _borderMedian(image);
  final fg = Uint8List(n);
  const threshold = 42.0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = image.getPixel(x, y);
      final dr = p.r - bg.$1, dg = p.g - bg.$2, db = p.b - bg.$3;
      if (math.sqrt(dr * dr + dg * dg + db * db) > threshold) fg[y * w + x] = 1;
    }
  }

  // 2. Close gaps so a card's text and border form one region.
  final r = math.max(2, (math.min(w, h) * 0.012).round());
  final closed = _dilate(fg, w, h, r);

  // 3. Connected regions.
  final label = Int32List(n);
  final stack = <int>[];
  final candidates = <DetectedCard>[];
  var next = 0;
  for (var start = 0; start < n; start++) {
    if (closed[start] == 0 || label[start] != 0) continue;
    next++;
    var minX = w, minY = h, maxX = 0, maxY = 0, count = 0;
    stack.add(start);
    label[start] = next;
    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      final x = i % w, y = i ~/ w;
      count++;
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
      void visit(int j) {
        if (closed[j] == 1 && label[j] == 0) {
          label[j] = next;
          stack.add(j);
        }
      }

      if (x > 0) visit(i - 1);
      if (x < w - 1) visit(i + 1);
      if (y > 0) visit(i - w);
      if (y < h - 1) visit(i + w);
    }
    // Undo the dilation margin.
    final bx = math.max(0, minX + r), by = math.max(0, minY + r);
    final bw = math.min(w, maxX - r + 1) - bx, bh = math.min(h, maxY - r + 1) - by;
    if (bw <= 4 || bh <= 4) continue;
    final areaFrac = bw * bh / n;
    if (areaFrac < 0.02) continue;
    final fill = count / ((maxX - minX + 1) * (maxY - minY + 1));
    if (fill < 0.25) continue;

    final a = bw / bh;
    final landscapeErr = (math.log(a / aspect)).abs();
    final portraitErr = (math.log(a * aspect)).abs();
    const tolerance = 0.2; // about ±22%
    final portrait = portraitErr < landscapeErr;
    final err = math.min(landscapeErr, portraitErr);
    if (err > tolerance) continue;
    final score = areaFrac * (1 - err / tolerance) * fill;
    final target = portrait ? 1 / aspect : aspect;
    candidates.add(DetectedCard(rect: _fitAspect(bx, by, bw, bh, w, h, target), portrait: portrait, score: score));
  }

  // An image that is itself a cropped card.
  final whole = w / h;
  if ((math.log(whole / aspect)).abs() < 0.08 && candidates.every((c) => c.rect.width * c.rect.height < 0.6)) {
    candidates.add(const DetectedCard(rect: NormRect.full, portrait: false, score: 0.05));
  }

  candidates.sort((a, b) => b.score.compareTo(a.score));
  final kept = <DetectedCard>[];
  for (final c in candidates) {
    if (kept.every((k) => _overlap(k.rect, c.rect) < 0.5)) kept.add(c);
    if (kept.length == maxResults) break;
  }
  return kept;
}

Future<List<DetectedCard>> detectCardsInBytes(Uint8List bytes, {double aspect = 85.6 / 54}) =>
    Isolate.run(() => detectCards(decodeOriented(bytes), aspect: aspect));

/// Two similar cards side by side (or one above the other), as on an
/// e-Aadhaar page: returns (front, back) in reading order.
(DetectedCard, DetectedCard)? frontBackPair(List<DetectedCard> cards) {
  for (var i = 0; i < cards.length; i++) {
    for (var j = i + 1; j < cards.length; j++) {
      final a = cards[i], b = cards[j];
      if (a.portrait != b.portrait) continue;
      final areaRatio = (a.rect.width * a.rect.height) / (b.rect.width * b.rect.height);
      if (areaRatio < 0.7 || areaRatio > 1.43) continue;
      final ay = a.rect.top + a.rect.height / 2, by = b.rect.top + b.rect.height / 2;
      final ax = a.rect.left + a.rect.width / 2, bx = b.rect.left + b.rect.width / 2;
      if ((ay - by).abs() < a.rect.height * 0.25) return ax < bx ? (a, b) : (b, a);
      if ((ax - bx).abs() < a.rect.width * 0.25) return ay < by ? (a, b) : (b, a);
    }
  }
  return null;
}

/// Grows the shorter side of a pixel box (about its centre) to [aspect].
NormRect _fitAspect(int x, int y, int bw, int bh, int w, int h, double aspect) {
  var cw = bw.toDouble(), ch = bh.toDouble();
  if (cw / ch < aspect) {
    cw = ch * aspect;
  } else {
    ch = cw / aspect;
  }
  final cx = x + bw / 2, cy = y + bh / 2;
  return NormRect((cx - cw / 2) / w, (cy - ch / 2) / h, cw / w, ch / h).clampToUnit();
}

double _overlap(NormRect a, NormRect b) {
  final ix = math.max(0.0, math.min(a.right, b.right) - math.max(a.left, b.left));
  final iy = math.max(0.0, math.min(a.bottom, b.bottom) - math.max(a.top, b.top));
  final inter = ix * iy;
  return inter / math.min(a.width * a.height, b.width * b.height);
}

/// Square dilation via two sliding-window passes (O(n), any radius).
Uint8List _dilate(Uint8List src, int w, int h, int r) {
  final tmp = Uint8List(w * h), out = Uint8List(w * h);
  for (var y = 0; y < h; y++) {
    var count = 0;
    final row = y * w;
    for (var x = 0; x < math.min(r, w); x++) {
      count += src[row + x];
    }
    for (var x = 0; x < w; x++) {
      if (x + r < w) count += src[row + x + r];
      if (x - r - 1 >= 0) count -= src[row + x - r - 1];
      tmp[row + x] = count > 0 ? 1 : 0;
    }
  }
  for (var x = 0; x < w; x++) {
    var count = 0;
    for (var y = 0; y < math.min(r, h); y++) {
      count += tmp[y * w + x];
    }
    for (var y = 0; y < h; y++) {
      if (y + r < h) count += tmp[(y + r) * w + x];
      if (y - r - 1 >= 0) count -= tmp[(y - r - 1) * w + x];
      out[y * w + x] = count > 0 ? 1 : 0;
    }
  }
  return out;
}

(num, num, num) _borderMedian(img.Image image) {
  final rs = <num>[], gs = <num>[], bs = <num>[];
  void add(int x, int y) {
    final p = image.getPixel(x, y);
    rs.add(p.r);
    gs.add(p.g);
    bs.add(p.b);
  }

  final sx = math.max(1, image.width ~/ 80), sy = math.max(1, image.height ~/ 80);
  for (var x = 0; x < image.width; x += sx) {
    add(x, 0);
    add(x, image.height - 1);
  }
  for (var y = 0; y < image.height; y += sy) {
    add(0, y);
    add(image.width - 1, y);
  }
  num median(List<num> v) => (v..sort())[v.length ~/ 2];
  return (median(rs), median(gs), median(bs));
}
