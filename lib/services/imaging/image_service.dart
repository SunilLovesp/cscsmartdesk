import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../core/errors/app_exception.dart';

enum OutputImageFormat { jpeg, png }

/// Parameters for a resize job; plain data so it can cross isolates.
@immutable
class ResizeRequest {
  const ResizeRequest({
    required this.bytes,
    this.maxWidth,
    this.maxHeight,
    this.format = OutputImageFormat.jpeg,
    this.jpegQuality = 85,
  });

  final Uint8List bytes;
  final int? maxWidth;
  final int? maxHeight;
  final OutputImageFormat format;
  final int jpegQuality;
}

/// CPU-bound image work runs in a background isolate so the UI stays smooth.
class ImageService {
  Future<Uint8List> resize(ResizeRequest request) => compute(resizeSync, request);

  /// Fits the image inside maxWidth × maxHeight, keeping aspect ratio and
  /// never upscaling. Also applies EXIF orientation (phone photos).
  @visibleForTesting
  static Uint8List resizeSync(ResizeRequest r) {
    final decoded = img.decodeImage(r.bytes);
    if (decoded == null) throw const AppException('Unsupported or corrupt image');
    var image = img.bakeOrientation(decoded);

    final scale = [
      if (r.maxWidth != null) r.maxWidth! / image.width,
      if (r.maxHeight != null) r.maxHeight! / image.height,
      1.0,
    ].reduce((a, b) => a < b ? a : b);

    if (scale < 1.0) {
      image = img.copyResize(
        image,
        width: (image.width * scale).round(),
        height: (image.height * scale).round(),
        interpolation: img.Interpolation.average,
      );
    }
    return switch (r.format) {
      OutputImageFormat.jpeg => img.encodeJpg(image, quality: r.jpegQuality),
      OutputImageFormat.png => img.encodePng(image),
    };
  }
}

final imageServiceProvider = Provider<ImageService>((ref) => ImageService());
