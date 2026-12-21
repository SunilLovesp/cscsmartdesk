import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../../../core/errors/app_exception.dart';
import '../../../services/imaging/image_metadata.dart';

enum ConvertFormat {
  jpg('JPG', 'jpg'),
  png('PNG', 'png'),
  bmp('BMP', 'bmp'),
  tiff('TIFF', 'tif');

  const ConvertFormat(this.label, this.extension);
  final String label;
  final String extension;
}

/// Extensions the converter can read.
const convertibleExtensions = ['jpg', 'jpeg', 'png', 'webp', 'bmp', 'gif', 'tif', 'tiff'];

@immutable
class ConvertRequest {
  const ConvertRequest({
    required this.bytes,
    required this.format,
    this.quality = 90,
    this.maxSide,
    this.dpi,
    this.background = 0xFFFFFFFF,
  });

  final Uint8List bytes;
  final ConvertFormat format;

  /// JPG only.
  final int quality;

  /// Longest side in pixels; never enlarges.
  final int? maxSide;

  /// Written into JPG and PNG files.
  final int? dpi;

  /// Fills transparent areas for formats without transparency (JPG, BMP).
  final int background;
}

@immutable
class ConvertResult {
  const ConvertResult(this.bytes, this.width, this.height);
  final Uint8List bytes;
  final int width;
  final int height;
}

/// Converts in a background isolate.
Future<ConvertResult> convertImage(ConvertRequest r) => compute(convertImageSync, r);

@visibleForTesting
ConvertResult convertImageSync(ConvertRequest r) {
  final decoded = img.decodeImage(r.bytes);
  if (decoded == null) {
    throw const AppException('Not an image this converter can read (HEIC and RAW photos are not supported).');
  }
  // Multi-frame GIF/TIFF: the first frame. Phone photos: upright.
  var image = img.bakeOrientation(decoded.frames.first);
  final side = r.maxSide;
  if (side != null && (image.width > side || image.height > side)) {
    image = image.width >= image.height
        ? img.copyResize(image, width: side, interpolation: img.Interpolation.average)
        : img.copyResize(image, height: side, interpolation: img.Interpolation.average);
  }
  if ((r.format == ConvertFormat.jpg || r.format == ConvertFormat.bmp) && image.hasAlpha) {
    final bg = img.Image(width: image.width, height: image.height)
      ..clear(img.ColorRgb8((r.background >> 16) & 0xFF, (r.background >> 8) & 0xFF, r.background & 0xFF));
    image = img.compositeImage(bg, image);
  }
  final bytes = switch (r.format) {
    ConvertFormat.jpg =>
      r.dpi == null ? img.encodeJpg(image, quality: r.quality) : encodeJpegWithDpi(image, r.quality, r.dpi!),
    ConvertFormat.png => r.dpi == null ? img.encodePng(image, level: 6) : encodePngWithDpi(image, r.dpi!, level: 6),
    ConvertFormat.bmp => img.encodeBmp(image.convert(numChannels: 3)),
    ConvertFormat.tiff => img.encodeTiff(image),
  };
  return ConvertResult(bytes, image.width, image.height);
}
