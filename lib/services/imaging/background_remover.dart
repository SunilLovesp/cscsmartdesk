import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Separates the subject from the background, returning a copy of the image
/// with an alpha channel (background transparent).
///
/// Implementations run inside a background isolate, so they must be plain,
/// synchronous and hold no platform resources.
abstract interface class BackgroundRemover {
  String get id;
  String get label;
  String get description;

  img.Image removeBackground(img.Image image, {double tolerance = 0.18});
}

/// Where the subject is, found before the pipeline runs (by Apple's Vision on
/// macOS): one byte per pixel, 255 = subject, upright like the decoded photo.
/// It may be smaller than the photo; it is scaled to fit.
class SubjectMask {
  const SubjectMask(this.width, this.height, this.alpha);
  final int width;
  final int height;
  final Uint8List alpha;
}

/// AI removal: the subject was found by the platform (see [SubjectMask]) and
/// its mask already applied as alpha; this only cleans up the edge.
class AiBackgroundRemover implements BackgroundRemover {
  const AiBackgroundRemover();

  static const kId = 'ai';

  @override
  String get id => kId;
  @override
  String get label => 'Smart (AI)';
  @override
  String get description => 'Finds the person on any background, even a busy one. Runs on this computer.';

  @override
  img.Image removeBackground(img.Image image, {double tolerance = 0.18}) => cleanEdges(image);
}

/// Removes a plain background (a wall or sheet behind the person), which
/// covers most counter photos.
///
/// Learns the background's colours from the border (up to three, so
/// two-tone walls and uneven light work), grows the background inward from
/// the border through similar pixels (allowing for shadows), drops specks,
/// then softens and cleans the edge. It cannot separate clothing or hair
/// that matches the background.
class PlainBackgroundRemover implements BackgroundRemover {
  const PlainBackgroundRemover();

  static const kId = 'plain';

  @override
  String get id => kId;
  @override
  String get label => 'Plain background';
  @override
  String get description => 'For photos taken against a plain wall or sheet.';

  @override
  img.Image removeBackground(img.Image image, {double tolerance = 0.18}) {
    final src = _rgba8(image);
    final w = src.width, h = src.height, n = w * h;
    final px = src.toUint8List();
    final colours = _borderColours(px, w, h);
    final maxDist = tolerance * 441.7; // 441.7 = largest RGB distance

    // Distance of every pixel to the nearest background colour. Darker
    // pixels of the same hue (shadows on the wall) count as closer.
    final dist = Float32List(n);
    for (var i = 0; i < n; i++) {
      final r = px[i * 4], g = px[i * 4 + 1], b = px[i * 4 + 2];
      var best = double.infinity;
      for (final c in colours) {
        final d = _shadowAwareDistance(r, g, b, c);
        if (d < best) best = d;
      }
      dist[i] = best;
    }

    // Grow the background from the border.
    final bg = Uint8List(n); // 1 = background
    final queue = Queue<int>();
    void seed(int i) {
      if (bg[i] == 0 && dist[i] <= maxDist) {
        bg[i] = 1;
        queue.add(i);
      }
    }

    for (var x = 0; x < w; x++) {
      seed(x);
      seed((h - 1) * w + x);
    }
    for (var y = 0; y < h; y++) {
      seed(y * w);
      seed(y * w + w - 1);
    }
    while (queue.isNotEmpty) {
      final i = queue.removeFirst();
      final x = i % w;
      if (x > 0) seed(i - 1);
      if (x < w - 1) seed(i + 1);
      if (i >= w) seed(i - w);
      if (i < n - w) seed(i + w);
    }
    _dropSpecks(bg, w, h, minArea: math.max(16, n ~/ 400));

    // Alpha: hard inside, graded by colour distance across the boundary,
    // then lightly feathered.
    final alpha = Uint8List(n);
    for (var i = 0; i < n; i++) {
      alpha[i] = bg[i] == 1 ? 0 : 255;
    }
    final band = math.max(1, (math.min(w, h) / 250).round());
    final near = _nearBoundary(bg, w, h, band);
    for (var i = 0; i < n; i++) {
      if (!near[i]) continue;
      // 0 at half the tolerance (surely wall), 255 at 1.5× (surely subject).
      final t = ((dist[i] - maxDist * 0.5) / maxDist).clamp(0.0, 1.0);
      final graded = (t * 255).round();
      alpha[i] = bg[i] == 1 ? math.min(graded, 128) : math.max(graded, 128);
    }
    final soft = _blurAlpha(alpha, w, h, math.max(1, (math.min(w, h) / 400).round()));
    for (var i = 0; i < n; i++) {
      px[i * 4 + 3] = soft[i];
    }
    return cleanEdges(src);
  }

  static double _shadowAwareDistance(int r, int g, int b, (int, int, int) c) {
    final dr = r - c.$1, dg = g - c.$2, db = b - c.$3;
    final plain = math.sqrt(dr * dr + dg * dg + db * db);
    // Compare as a shadowed version of the wall: scale the wall colour to
    // this pixel's brightness, then count the brightness drop at half weight.
    final lumP = r + g + b, lumC = c.$1 + c.$2 + c.$3;
    if (lumC == 0 || lumP >= lumC || lumP < lumC * 0.45) return plain;
    final k = lumP / lumC;
    final sr = r - c.$1 * k, sg = g - c.$2 * k, sb = b - c.$3 * k;
    final hue = math.sqrt(sr * sr + sg * sg + sb * sb);
    final drop = (lumC - lumP) / 3 * 0.5;
    return math.min(plain, math.sqrt(hue * hue * 4 + drop * drop));
  }

  /// Up to three main colours of the border, by k-means. Colours that cover
  /// little of it (hair or an ear touching the edge) are left out.
  static List<(int, int, int)> _borderColours(Uint8List px, int w, int h) {
    final samples = <(int, int, int)>[];
    void add(int x, int y) {
      final i = (y * w + x) * 4;
      samples.add((px[i], px[i + 1], px[i + 2]));
    }

    // The top edge and the upper sides: the person's shoulders and clothes
    // usually fill the bottom edge, so it is not used to learn the wall.
    final stepX = math.max(1, w ~/ 128), stepY = math.max(1, h ~/ 128);
    for (var x = 0; x < w; x += stepX) {
      add(x, 0);
      add(x, math.min(1, h - 1));
    }
    for (var y = 0; y < h * 0.6; y += stepY) {
      add(0, y);
      add(math.min(1, w - 1), y);
      add(w - 1, y);
      add(math.max(0, w - 2), y);
    }

    int median(Iterable<int> v) => (v.toList()..sort())[v.length ~/ 2];
    final centres = <(double, double, double)>[
      (
        median(samples.map((s) => s.$1)).toDouble(),
        median(samples.map((s) => s.$2)).toDouble(),
        median(samples.map((s) => s.$3)).toDouble(),
      ),
    ];
    double d2((int, int, int) s, (double, double, double) c) {
      final dr = s.$1 - c.$1, dg = s.$2 - c.$2, db = s.$3 - c.$3;
      return dr * dr + dg * dg + db * db;
    }

    // Seed further centres from the samples farthest from the existing ones.
    while (centres.length < 3) {
      var far = samples.first;
      var farD = -1.0;
      for (final s in samples) {
        final d = centres.map((c) => d2(s, c)).reduce(math.min);
        if (d > farD) {
          farD = d;
          far = s;
        }
      }
      if (farD < 30 * 30) break; // the border is one colour
      centres.add((far.$1.toDouble(), far.$2.toDouble(), far.$3.toDouble()));
    }

    var counts = List.filled(centres.length, 0);
    for (var iter = 0; iter < 8; iter++) {
      final sums = List.generate(centres.length, (_) => [0.0, 0.0, 0.0]);
      counts = List.filled(centres.length, 0);
      for (final s in samples) {
        var best = 0;
        for (var c = 1; c < centres.length; c++) {
          if (d2(s, centres[c]) < d2(s, centres[best])) best = c;
        }
        counts[best]++;
        sums[best][0] += s.$1;
        sums[best][1] += s.$2;
        sums[best][2] += s.$3;
      }
      for (var c = 0; c < centres.length; c++) {
        if (counts[c] > 0) centres[c] = (sums[c][0] / counts[c], sums[c][1] / counts[c], sums[c][2] / counts[c]);
      }
    }

    final largest = counts.reduce(math.max);
    return [
      for (var c = 0; c < centres.length; c++)
        if (counts[c] == largest || counts[c] >= samples.length * 0.15)
          (centres[c].$1.round(), centres[c].$2.round(), centres[c].$3.round()),
    ];
  }

  /// Turns small islands of "subject" (noise, a spot on the wall) into
  /// background.
  static void _dropSpecks(Uint8List bg, int w, int h, {required int minArea}) {
    final n = w * h;
    final seen = Uint8List(n);
    final stack = <int>[];
    final island = <int>[];
    for (var start = 0; start < n; start++) {
      if (bg[start] == 1 || seen[start] == 1) continue;
      island.clear();
      stack.add(start);
      seen[start] = 1;
      while (stack.isNotEmpty) {
        final i = stack.removeLast();
        island.add(i);
        final x = i % w;
        for (final j in [if (x > 0) i - 1, if (x < w - 1) i + 1, if (i >= w) i - w, if (i < n - w) i + w]) {
          if (bg[j] == 0 && seen[j] == 0) {
            seen[j] = 1;
            stack.add(j);
          }
        }
      }
      if (island.length < minArea) {
        for (final i in island) {
          bg[i] = 1;
        }
      }
    }
  }

  /// Pixels within [band] of the background/subject boundary.
  static List<bool> _nearBoundary(Uint8List bg, int w, int h, int band) {
    final n = w * h;
    final edge = List<bool>.filled(n, false);
    for (var i = 0; i < n; i++) {
      final x = i % w;
      if ((x > 0 && bg[i - 1] != bg[i]) || (i >= w && bg[i - w] != bg[i])) {
        edge[i] = true;
        if (x > 0) edge[i - 1] = true;
        if (i >= w) edge[i - w] = true;
      }
    }
    var near = edge;
    for (var k = 1; k < band; k++) {
      final grown = List<bool>.of(near);
      for (var i = 0; i < n; i++) {
        if (!near[i]) continue;
        final x = i % w;
        if (x > 0) grown[i - 1] = true;
        if (x < w - 1) grown[i + 1] = true;
        if (i >= w) grown[i - w] = true;
        if (i < n - w) grown[i + w] = true;
      }
      near = grown;
    }
    return near;
  }

  static Uint8List _blurAlpha(Uint8List a, int w, int h, int radius) {
    final mask = img.Image.fromBytes(width: w, height: h, bytes: Uint8List.fromList(a).buffer, numChannels: 1);
    final blurred = img.gaussianBlur(mask, radius: radius);
    return Uint8List.fromList(blurred.getBytes(order: img.ChannelOrder.red));
  }
}

/// Removers known to the app, in display order.
const backgroundRemovers = <BackgroundRemover>[AiBackgroundRemover(), PlainBackgroundRemover()];

BackgroundRemover backgroundRemoverById(String id) =>
    backgroundRemovers.firstWhere((r) => r.id == id, orElse: () => const PlainBackgroundRemover());

/// [image] as 8-bit RGBA (a copy when it has to be converted).
img.Image _rgba8(img.Image image) {
  if (image.format == img.Format.uint8 && image.numChannels == 4 && image.palette == null) return image.clone();
  return image.convert(format: img.Format.uint8, numChannels: 4, alpha: 255);
}

/// [image] (upright, decoded) with [mask] as its alpha channel, the mask
/// scaled to fit.
img.Image applySubjectMask(img.Image image, SubjectMask mask) {
  final out = _rgba8(image);
  final w = out.width, h = out.height;
  var m = img.Image.fromBytes(
    width: mask.width,
    height: mask.height,
    bytes: Uint8List.fromList(mask.alpha).buffer,
    numChannels: 1,
  );
  if (m.width != w || m.height != h) {
    m = img.copyResize(m, width: w, height: h, interpolation: img.Interpolation.linear);
  }
  final a = m.getBytes(order: img.ChannelOrder.red);
  final px = out.toUint8List();
  for (var i = 0; i < w * h; i++) {
    px[i * 4 + 3] = a[i];
  }
  return out;
}

/// Removes the old background's colour from the partly transparent edge
/// (hair, shoulders), so no halo of the old wall shows on the new colour.
///
/// The local background colour is estimated from the nearby transparent
/// pixels; each edge pixel's colour is then un-mixed from it.
img.Image cleanEdges(img.Image image) {
  if (!image.hasAlpha) return image;
  final out = _rgba8(image);
  final w = out.width, h = out.height;
  final px = out.toUint8List();

  // Background colour on a coarse grid, from pixels weighted by how
  // transparent they are; empty cells filled from their neighbours.
  final cell = math.max(4, (math.max(w, h) / 96).ceil());
  final gw = (w + cell - 1) ~/ cell, gh = (h + cell - 1) ~/ cell;
  final sr = Float64List(gw * gh), sg = Float64List(gw * gh), sb = Float64List(gw * gh), sw = Float64List(gw * gh);
  var anyEdge = false;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      final a = px[i + 3];
      if (a > 0 && a < 255) anyEdge = true;
      final weight = (255 - a) / 255;
      if (weight <= 0) continue;
      final g = (y ~/ cell) * gw + x ~/ cell;
      sr[g] += px[i] * weight;
      sg[g] += px[i + 1] * weight;
      sb[g] += px[i + 2] * weight;
      sw[g] += weight;
    }
  }
  if (!anyEdge) return out;

  // Smooth a little, and fill cells without background by growing.
  final has = List<bool>.generate(gw * gh, (g) => sw[g] > 0.5);
  if (!has.contains(true)) return out;
  final br = Float64List(gw * gh), bgc = Float64List(gw * gh), bb = Float64List(gw * gh);
  for (var g = 0; g < gw * gh; g++) {
    if (has[g]) {
      br[g] = sr[g] / sw[g];
      bgc[g] = sg[g] / sw[g];
      bb[g] = sb[g] / sw[g];
    }
  }
  var missing = has.where((v) => !v).length;
  while (missing > 0) {
    final next = List<bool>.of(has);
    for (var gy = 0; gy < gh; gy++) {
      for (var gx = 0; gx < gw; gx++) {
        final g = gy * gw + gx;
        if (has[g]) continue;
        var r = 0.0, gg = 0.0, b = 0.0, k = 0;
        for (final (dx, dy) in const [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, 1), (-1, 1), (1, -1)]) {
          final nx = gx + dx, ny = gy + dy;
          if (nx < 0 || ny < 0 || nx >= gw || ny >= gh) continue;
          final j = ny * gw + nx;
          if (!has[j]) continue;
          r += br[j];
          gg += bgc[j];
          b += bb[j];
          k++;
        }
        if (k > 0) {
          br[g] = r / k;
          bgc[g] = gg / k;
          bb[g] = b / k;
          next[g] = true;
          missing--;
        }
      }
    }
    for (var g = 0; g < gw * gh; g++) {
      has[g] = next[g];
    }
  }

  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = (y * w + x) * 4;
      final a = px[i + 3];
      if (a == 0 || a == 255) continue;
      final g = (y ~/ cell) * gw + x ~/ cell;
      final af = a / 255, keep = 1 - af;
      // C = a·F + (1−a)·B  ⇒  F = (C − (1−a)·B) / a
      px[i] = ((px[i] - keep * br[g]) / af).round().clamp(0, 255);
      px[i + 1] = ((px[i + 1] - keep * bgc[g]) / af).round().clamp(0, 255);
      px[i + 2] = ((px[i + 2] - keep * bb[g]) / af).round().clamp(0, 255);
    }
  }
  return out;
}
