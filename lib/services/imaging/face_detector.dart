import 'package:image/image.dart' as img;

/// A detected face, in pixel coordinates.
class FaceBox {
  const FaceBox(this.left, this.top, this.width, this.height);
  final double left, top, width, height;
  double get centerX => left + width / 2;
  double get centerY => top + height / 2;
}

/// Finds the main face in a photo, for face-centred cropping.
///
/// Implementations run in a background isolate and must be synchronous. No
/// desktop implementation ships yet: Flutter's face-detection plugins are
/// mobile-only, so this waits for an offline model, as background removal does.
abstract interface class FaceDetector {
  bool get isAvailable;
  FaceBox? detect(img.Image image);
}

class UnavailableFaceDetector implements FaceDetector {
  const UnavailableFaceDetector();
  @override
  bool get isAvailable => false;
  @override
  FaceBox? detect(img.Image image) => null;
}
