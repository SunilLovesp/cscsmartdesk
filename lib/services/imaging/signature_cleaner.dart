import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'photo_pipeline.dart';
import 'target_size_encoder.dart';

enum InkColour {
  black('Black'),
  blue('Blue'),
  original('As written');

  const InkColour(this.label);
  final String label;
}

/// Turns a phone photo of a signature (or thumb impression) on paper into
/// clean ink on white or transparent: uneven light and shadows evened out,
/// paper texture and specks dropped, cropped close, edges kept smooth.
abstract final class SignatureCleaner {
  /// Larger photos are reduced to this (longest side) first; signatures do
  /// not need more.
  static const workingSide = 2000;

  /// [strength] 0–1: higher keeps fainter strokes (and more noise).
  static img.Image clean(
    img.Image photo, {
    double strength = 0.5,
    InkColour ink = InkColour.black,
    bool transparent = false,
  }) {
    final scale = math.min(1.0, workingSide / math.max(photo.width, photo.height));
    final src = scale < 1
        ? img.copyResize(
            photo,
            width: (photo.width * scale).round(),
            height: (photo.height * scale).round(),
            interpolation: img.Interpolation.average,
          )
        : photo;
    final w = src.width, h = src.height, n = w * h;

    final grey = Float32List(n);
    var i = 0;
    for (final p in src) {
      grey[i++] = (0.299 * p.r + 0.587 * p.g + 0.114 * p.b).toDouble();
    }
    final paper = _paperLevel(grey, w, h);

    // Darkness against the local paper: 0 = paper, 1 = black.
    final dark = Float32List(n);
    for (var j = 0; j < n; j++) {
      dark[j] = (1 - grey[j] / math.max(1.0, paper[j])).clamp(0.0, 1.0);
    }
    final t = math.max(0.06, _otsu(dark) * (1.45 - 0.9 * strength.clamp(0.0, 1.0)));
    final alpha = Float32List(n);
    for (var j = 0; j < n; j++) {
      final a = _smoothstep(t * 0.6, t * 1.4, dark[j]);
      // The faintest haze (paper texture, a shadow's edge) is dropped.
      alpha[j] = a < 0.15 ? 0 : a;
    }
    _dropSpecks(alpha, dark, w, h, minArea: math.max(6, n ~/ 40000), core: math.min(0.9, t * 1.6));

    // Crop to the ink, with a margin.
    var x0 = w, y0 = h, x1 = -1, y1 = -1;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (alpha[y * w + x] > 0.5) {
          if (x < x0) x0 = x;
          if (x > x1) x1 = x;
          if (y < y0) y0 = y;
          if (y > y1) y1 = y;
        }
      }
    }
    if (x1 < 0) throw const SignatureNotFound();
    final margin = math.max(4, (math.max(x1 - x0, y1 - y0) * 0.06).round());
    x0 = math.max(0, x0 - margin);
    y0 = math.max(0, y0 - margin);
    x1 = math.min(w - 1, x1 + margin);
    y1 = math.min(h - 1, y1 + margin);

    final cw = x1 - x0 + 1, ch = y1 - y0 + 1;
    final out = img.Image(width: cw, height: ch, numChannels: transparent ? 4 : 3);
    final (ir, ig, ib) = switch (ink) {
      InkColour.black => (24, 24, 28),
      InkColour.blue => (18, 44, 150),
      InkColour.original => (0, 0, 0),
    };
    for (var y = 0; y < ch; y++) {
      for (var x = 0; x < cw; x++) {
        final j = (y + y0) * w + x + x0;
        final a = alpha[j];
        num r = ir, g = ig, b = ib;
        if (ink == InkColour.original) {
          // The pen's own colour, with the paper's tint taken out.
          final p = src.getPixel(x + x0, y + y0);
          final k = 255 / math.max(1.0, paper[j]);
          r = (p.r * k).clamp(0, 255);
          g = (p.g * k).clamp(0, 255);
          b = (p.b * k).clamp(0, 255);
        }
        if (transparent) {
          out.setPixelRgba(x, y, r, g, b, (a * 255).round());
        } else {
          out.setPixelRgb(
            x,
            y,
            (255 + (r - 255) * a).round(),
            (255 + (g - 255) * a).round(),
            (255 + (b - 255) * a).round(),
          );
        }
      }
    }
    return out;
  }

  /// Puts [image] in the middle of a [width]×[height] canvas, as large as
  /// fits without stretching; the rest white (or transparent).
  static img.Image fit(img.Image image, int width, int height) {
    final scale = math.min(width / image.width, height / image.height);
    final w = math.max(1, (image.width * scale).round()), h = math.max(1, (image.height * scale).round());
    final resized = img.copyResize(
      image,
      width: w,
      height: h,
      interpolation: scale < 1 ? img.Interpolation.average : img.Interpolation.cubic,
    );
    final canvas = img.Image(width: width, height: height, numChannels: image.numChannels);
    canvas.clear(image.numChannels == 4 ? img.ColorRgba8(255, 255, 255, 0) : img.ColorRgb8(255, 255, 255));
    return img.compositeImage(canvas, resized, dstX: (width - w) ~/ 2, dstY: (height - h) ~/ 2);
  }

  /// The paper's brightness around each pixel, ignoring ink: bright values
  /// on a coarse grid, then smoothly back to full size.
  static Float32List _paperLevel(Float32List grey, int w, int h) {
    final cell = math.max(6, (math.max(w, h) / 80).ceil());
    final gw = (w + cell - 1) ~/ cell, gh = (h + cell - 1) ~/ cell;
    // A high percentile per cell: paper even where ink crosses it.
    final grid = Float32List(gw * gh);
    final values = <double>[];
    for (var gy = 0; gy < gh; gy++) {
      for (var gx = 0; gx < gw; gx++) {
        values.clear();
        for (var y = gy * cell; y < math.min(h, (gy + 1) * cell); y += 2) {
          for (var x = gx * cell; x < math.min(w, (gx + 1) * cell); x += 2) {
            values.add(grey[y * w + x]);
          }
        }
        values.sort();
        grid[gy * gw + gx] = values[(values.length * 0.9).floor().clamp(0, values.length - 1)];
      }
    }
    // The middle value of each 3×3 neighbourhood: a cell filled by a thick
    // stroke takes its neighbours' paper, and a shadow's edge stays sharp.
    final g = Float32List(gw * gh);
    final around = <double>[];
    for (var gy = 0; gy < gh; gy++) {
      for (var gx = 0; gx < gw; gx++) {
        around.clear();
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final x = gx + dx, y = gy + dy;
            if (x >= 0 && y >= 0 && x < gw && y < gh) around.add(grid[y * gw + x]);
          }
        }
        around.sort();
        // Upper middle: ink only ever darkens.
        g[gy * gw + gx] = math.max(grid[gy * gw + gx], around[around.length ~/ 2]);
      }
    }
    // Back to full size, bilinear.
    final out = Float32List(w * h);
    for (var y = 0; y < h; y++) {
      final fy = ((y + 0.5) / cell - 0.5).clamp(0.0, gh - 1.0);
      final y0 = fy.floor(), y1 = math.min(gh - 1, y0 + 1), ty = fy - y0;
      for (var x = 0; x < w; x++) {
        final fx = ((x + 0.5) / cell - 0.5).clamp(0.0, gw - 1.0);
        final x0 = fx.floor(), x1 = math.min(gw - 1, x0 + 1), tx = fx - x0;
        final top = g[y0 * gw + x0] * (1 - tx) + g[y0 * gw + x1] * tx;
        final bottom = g[y1 * gw + x0] * (1 - tx) + g[y1 * gw + x1] * tx;
        out[y * w + x] = top * (1 - ty) + bottom * ty;
      }
    }
    return out;
  }

  /// Otsu's threshold of values in 0–1.
  static double _otsu(Float32List v) {
    final hist = List<int>.filled(256, 0);
    for (final x in v) {
      hist[(x * 255).round().clamp(0, 255)]++;
    }
    final total = v.length;
    var sum = 0.0;
    for (var i = 0; i < 256; i++) {
      sum += i * hist[i];
    }
    var sumB = 0.0, wB = 0, best = 0.0, threshold = 0;
    for (var i = 0; i < 256; i++) {
      wB += hist[i];
      if (wB == 0) continue;
      final wF = total - wB;
      if (wF == 0) break;
      sumB += i * hist[i];
      final mB = sumB / wB, mF = (sum - sumB) / wF;
      final between = wB * wF * (mB - mF) * (mB - mF);
      if (between > best) {
        best = between;
        threshold = i;
      }
    }
    return threshold / 255;
  }

  static double _smoothstep(double a, double b, double x) {
    final t = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  /// Clears small separate dots (dust, paper grain), and faint marks with no
  /// dark core (a shadow's edge): real ink is clearly dark somewhere.
  static void _dropSpecks(
    Float32List alpha,
    Float32List dark,
    int w,
    int h, {
    required int minArea,
    required double core,
  }) {
    final n = w * h;
    final seen = Uint8List(n);
    final stack = <int>[];
    final blob = <int>[];
    for (var start = 0; start < n; start++) {
      if (seen[start] == 1 || alpha[start] <= 0) continue;
      blob.clear();
      stack.add(start);
      seen[start] = 1;
      var darkest = 0.0;
      while (stack.isNotEmpty) {
        final i = stack.removeLast();
        blob.add(i);
        if (dark[i] > darkest) darkest = dark[i];
        final x = i % w, y = i ~/ w;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final nx = x + dx, ny = y + dy;
            if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
            final j = ny * w + nx;
            if (seen[j] == 0 && alpha[j] > 0) {
              seen[j] = 1;
              stack.add(j);
            }
          }
        }
      }
      if (blob.length < minArea || darkest < core) {
        for (final i in blob) {
          alpha[i] = 0;
        }
      }
    }
  }
}

class SignatureNotFound implements Exception {
  const SignatureNotFound();
  @override
  String toString() => 'No signature found in this photo. Use a photo of dark ink on light paper.';
}

class SignatureJob {
  const SignatureJob({
    required this.source,
    required this.encode,
    this.strength = 0.5,
    this.ink = InkColour.black,
    this.transparent = false,
    this.width,
    this.height,
  });
  final Uint8List source;
  final EncodeSpec encode;
  final double strength;
  final InkColour ink;
  final bool transparent;

  /// Output size; null keeps the cleaned size.
  final int? width, height;
}

PhotoResult processSignatureSync(SignatureJob job) {
  final photo = decodeOriented(job.source);
  var out = SignatureCleaner.clean(photo, strength: job.strength, ink: job.ink, transparent: job.transparent);
  final w = job.width, h = job.height;
  if (w != null && h != null) {
    out = SignatureCleaner.fit(out, w, h);
  } else if (w != null || h != null) {
    final scale = w != null ? w / out.width : h! / out.height;
    out = img.copyResize(
      out,
      width: math.max(1, (out.width * scale).round()),
      height: math.max(1, (out.height * scale).round()),
      interpolation: scale < 1 ? img.Interpolation.average : img.Interpolation.cubic,
    );
  }
  return PhotoResult(
    originalBytes: job.source.length,
    originalWidth: photo.width,
    originalHeight: photo.height,
    encoded: encodeWithinLimits(out, job.encode),
  );
}

Future<PhotoResult> processSignature(SignatureJob job) => Isolate.run(() => processSignatureSync(job));
