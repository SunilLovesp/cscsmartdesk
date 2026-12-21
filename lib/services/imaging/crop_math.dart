import 'dart:math' as math;

import '../../features/photo_tools/domain/image_preset.dart';
import 'face_detector.dart';

/// A crop rectangle in normalised coordinates (0–1) of the oriented image.
class NormRect {
  const NormRect(this.left, this.top, this.width, this.height);

  static const full = NormRect(0, 0, 1, 1);

  final double left, top, width, height;
  double get right => left + width;
  double get bottom => top + height;

  NormRect clampToUnit() {
    final w = width.clamp(0.01, 1.0), h = height.clamp(0.01, 1.0);
    return NormRect(left.clamp(0.0, 1.0 - w), top.clamp(0.0, 1.0 - h), w, h);
  }

  @override
  bool operator ==(Object other) =>
      other is NormRect && other.left == left && other.top == top && other.width == width && other.height == height;
  @override
  int get hashCode => Object.hash(left, top, width, height);
  @override
  String toString() => 'NormRect($left, $top, $width, $height)';
}

/// The largest crop with [aspect] (w/h, in pixels) that fits an image of
/// [imageW]×[imageH], placed per [position]. Without an aspect, the whole image.
NormRect autoCrop({
  required int imageW,
  required int imageH,
  double? aspect,
  CropPosition position = CropPosition.center,
  FaceBox? face,
}) {
  if (aspect == null || aspect <= 0) return NormRect.full;
  final imageAspect = imageW / imageH;
  // Size in normalised units.
  final (w, h) = aspect < imageAspect ? (aspect / imageAspect, 1.0) : (1.0, imageAspect / aspect);

  double left = (1 - w) / 2;
  double top;
  switch (position) {
    case CropPosition.top:
      top = 0;
    case CropPosition.bottom:
      top = 1 - h;
    case CropPosition.center:
      top = (1 - h) / 2;
    case CropPosition.face:
      if (face != null) {
        // Passport framing: face centre about 42% down the crop.
        left = face.centerX / imageW - w / 2;
        top = face.centerY / imageH - h * 0.42;
      } else {
        // No detector: favour the upper part, where heads usually are.
        top = (1 - h) * 0.2;
      }
  }
  return NormRect(left, top, w, h).clampToUnit();
}

/// Output pixel size for a crop of [cropW]×[cropH] given optional targets.
/// With both targets, returns them; with one, keeps the crop's aspect.
(int, int) outputSize(int cropW, int cropH, int? targetW, int? targetH) {
  if (targetW != null && targetH != null) return (math.max(1, targetW), math.max(1, targetH));
  if (targetW != null) return (targetW, math.max(1, (cropH * targetW / cropW).round()));
  if (targetH != null) return (math.max(1, (cropW * targetH / cropH).round()), targetH);
  return (cropW, cropH);
}
