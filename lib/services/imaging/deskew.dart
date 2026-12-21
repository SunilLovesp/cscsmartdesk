import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'photo_pipeline.dart';

/// Estimates how far a scanned text page is tilted, in degrees (positive =
/// the content is rotated clockwise). Rotate by the negative to straighten.
///
/// Projection-profile method: text lines produce sharp peaks in the row
/// sums of dark pixels only when the page is level, so the angle that
/// maximises the sum of squared row counts is the skew. Works for pages with
/// lines of text; returns 0 when there is too little dark content to judge.
double estimateSkewDegrees(img.Image source, {double maxAngle = 8, double step = 0.25}) {
  const work = 900;
  final scale = math.min(1.0, work / math.max(source.width, source.height));
  final image = scale < 1
      ? img.copyResize(source, width: (source.width * scale).round(), height: (source.height * scale).round())
      : source;
  final w = image.width, h = image.height;

  // Dark pixels: well below the page's mean luminance.
  var sum = 0.0;
  final lum = Float32List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = image.getPixel(x, y);
      final l = (0.299 * p.r + 0.587 * p.g + 0.114 * p.b).toDouble();
      lum[y * w + x] = l;
      sum += l;
    }
  }
  final threshold = sum / (w * h) * 0.6;
  final xs = <int>[], ys = <int>[];
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (lum[y * w + x] < threshold) {
        xs.add(x);
        ys.add(y);
      }
    }
  }
  if (xs.length < 200 || xs.length > w * h * 0.5) return 0;

  // Subsample very dense pages for speed.
  final stride = math.max(1, xs.length ~/ 60000);
  final diag = (math.sqrt(w * w + h * h)).ceil();
  double score(double degrees) {
    final a = degrees * math.pi / 180, s = math.sin(a), c = math.cos(a);
    final bins = Int32List(2 * diag + 1);
    for (var i = 0; i < xs.length; i += stride) {
      final r = (ys[i] * c - xs[i] * s).round() + diag;
      bins[r]++;
    }
    var total = 0.0;
    for (final b in bins) {
      total += b * b;
    }
    return total;
  }

  var best = 0.0, bestScore = score(0);
  for (var a = -maxAngle; a <= maxAngle + 1e-9; a += step) {
    final sc = score(a);
    if (sc > bestScore * 1.0001) {
      best = a;
      bestScore = sc;
    }
  }
  // Refine around the best coarse angle.
  for (var a = best - step; a <= best + step + 1e-9; a += step / 5) {
    final sc = score(a);
    if (sc > bestScore) {
      best = a;
      bestScore = sc;
    }
  }
  return double.parse(best.toStringAsFixed(2));
}

Future<double> estimateSkewInBytes(Uint8List bytes) => Isolate.run(() => estimateSkewDegrees(decodeOriented(bytes)));
