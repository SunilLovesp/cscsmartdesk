import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../features/photo_tools/domain/image_preset.dart';
import 'image_metadata.dart';

/// Output encoding limits. Sizes are in bytes (1 KB = 1024 bytes).
class EncodeSpec {
  const EncodeSpec({
    this.format = OutputFormat.jpeg,
    this.dpi = 300,
    this.quality = 90,
    this.minQuality = 15,
    this.targetBytes,
    this.maxBytes,
    this.minBytes,
    this.allowDownscale = false,
    this.pngLevel = 9,
  });

  final OutputFormat format;
  final int dpi;

  /// Highest JPEG quality to use (1–100).
  final int quality;
  final int minQuality;

  /// Aim as close to this as possible without going over.
  final int? targetBytes;
  final int? maxBytes;
  final int? minBytes;

  /// Reduce pixel dimensions when the limit cannot be met by quality alone.
  /// Off by default because portals often require exact dimensions.
  final bool allowDownscale;

  /// zlib level for PNG (1 = fast and larger, 9 = slow and smallest).
  final int pngLevel;

  int? get upperLimit => switch ((targetBytes, maxBytes)) {
    (final t?, final m?) => math.min(t, m),
    (final t?, null) => t,
    (null, final m?) => m,
    _ => null,
  };
}

enum EncodeStatus {
  /// Within every limit.
  ok,

  /// Within limits, but dimensions had to be reduced.
  downscaled,

  /// Could not get under the maximum.
  aboveMaximum,

  /// Could not reach the minimum.
  belowMinimum,
}

class EncodeResult {
  const EncodeResult({
    required this.bytes,
    required this.width,
    required this.height,
    required this.status,
    required this.message,
    required this.attempts,
    this.quality,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final int? quality;
  final EncodeStatus status;

  /// Plain-language explanation. Never claims an exact size.
  final String message;
  final int attempts;

  bool get withinLimits => status == EncodeStatus.ok || status == EncodeStatus.downscaled;
}

String formatKb(int bytes) => '${(bytes / 1024).toStringAsFixed(bytes < 10 * 1024 ? 1 : 0)} KB';

/// Encodes [image] as close as possible to the limits in [spec].
///
/// JPEG: binary-searches quality for the largest file within the limit, then
/// (if allowed) shrinks dimensions when even the lowest quality is too big.
/// PNG is lossless, so only dimensions can change its size.
///
/// File size moves in steps as quality changes, so an exact byte count is
/// generally impossible. The result reports what was achieved.
EncodeResult encodeWithinLimits(img.Image image, EncodeSpec spec) {
  var attempts = 0;
  Uint8List enc(img.Image im, int q) {
    attempts++;
    return spec.format == OutputFormat.jpeg
        ? encodeJpegWithDpi(im, q, spec.dpi)
        : encodePngWithDpi(im, spec.dpi, level: spec.pngLevel);
  }

  EncodeResult result(Uint8List bytes, img.Image im, int? q, EncodeStatus status, String message) => EncodeResult(
    bytes: bytes,
    width: im.width,
    height: im.height,
    quality: spec.format == OutputFormat.jpeg ? q : null,
    status: status,
    message: message,
    attempts: attempts,
  );

  final limit = spec.upperLimit;
  final maxQ = spec.quality.clamp(1, 100);
  final minQ = math.min(spec.minQuality.clamp(1, 100), maxQ);
  var current = image;
  var downscaled = false;

  // 1. Meet the upper limit.
  Uint8List bytes;
  int quality = maxQ;
  if (limit == null) {
    bytes = enc(current, maxQ);
  } else {
    while (true) {
      final found = spec.format == OutputFormat.jpeg
          ? _largestQualityWithin(current, minQ, maxQ, limit, enc)
          : (() {
              final b = enc(current, 0);
              return b.length <= limit ? (b, 0) : null;
            })();
      if (found != null) {
        (bytes, quality) = found;
        break;
      }
      final smallest = enc(current, minQ);
      if (!spec.allowDownscale || current.width <= 32 || current.height <= 32) {
        return result(
          smallest,
          current,
          minQ,
          EncodeStatus.aboveMaximum,
          'Could not get under ${formatKb(limit)}: the smallest result is ${formatKb(smallest.length)}'
          '${spec.allowDownscale ? '' : '. Allow reducing dimensions, or lower the size in pixels'}.',
        );
      }
      final factor = (math.sqrt(limit / smallest.length) * 0.95).clamp(0.5, 0.95);
      current = img.copyResize(
        current,
        width: math.max(1, (current.width * factor).round()),
        height: math.max(1, (current.height * factor).round()),
        interpolation: img.Interpolation.average,
      );
      downscaled = true;
    }
  }

  // 2. Meet the lower limit, if any.
  final min = spec.minBytes;
  if (min != null && bytes.length < min) {
    if (spec.format == OutputFormat.jpeg && quality < 100) {
      final hi = limit ?? 1 << 40;
      final raised = _smallestQualityAtLeast(current, quality, 100, min, hi, enc);
      if (raised != null) {
        (bytes, quality) = raised;
      }
    }
    if (bytes.length < min) {
      return result(
        bytes,
        current,
        quality,
        EncodeStatus.belowMinimum,
        'The result (${formatKb(bytes.length)}) is below the ${formatKb(min)} minimum even at the highest quality. '
        'Use larger pixel dimensions or a more detailed scan.',
      );
    }
  }

  final where = [if (limit != null) 'limit ${formatKb(limit)}', if (min != null) 'minimum ${formatKb(min)}'].join(', ');
  final sizeText = 'Final size ${formatKb(bytes.length)}${where.isEmpty ? '' : ' ($where)'}';
  if (downscaled) {
    return result(
      bytes,
      current,
      quality,
      EncodeStatus.downscaled,
      '$sizeText. Dimensions were reduced to ${current.width}×${current.height} px to fit.',
    );
  }
  final target = spec.targetBytes;
  final closeness = target != null ? ' — the closest achievable without going over the target' : '';
  return result(bytes, current, quality, EncodeStatus.ok, '$sizeText$closeness.');
}

/// Highest quality in [lo, hi] whose output is ≤ [limit], or null.
(Uint8List, int)? _largestQualityWithin(
  img.Image im,
  int lo,
  int hi,
  int limit,
  Uint8List Function(img.Image, int) enc,
) {
  final top = enc(im, hi);
  if (top.length <= limit) return (top, hi);
  (Uint8List, int)? best;
  var a = lo, b = hi - 1;
  while (a <= b) {
    final mid = (a + b) ~/ 2;
    final out = enc(im, mid);
    if (out.length <= limit) {
      best = (out, mid);
      a = mid + 1;
    } else {
      b = mid - 1;
    }
  }
  return best;
}

/// Lowest quality in [lo, hi] whose output is ≥ [min] and ≤ [max], or null.
(Uint8List, int)? _smallestQualityAtLeast(
  img.Image im,
  int lo,
  int hi,
  int min,
  int max,
  Uint8List Function(img.Image, int) enc,
) {
  (Uint8List, int)? best;
  var a = lo, b = hi;
  while (a <= b) {
    final mid = (a + b) ~/ 2;
    final out = enc(im, mid);
    if (out.length >= min) {
      if (out.length <= max) best = (out, mid);
      b = mid - 1;
    } else {
      a = mid + 1;
    }
  }
  return best;
}
