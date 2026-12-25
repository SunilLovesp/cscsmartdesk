import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'background_remover.dart';
import 'onnx_runtime.dart';
import 'photo_pipeline.dart';

/// MODNet portrait matting (Apache-2.0, github.com/ZHKKKe/MODNet): finds the
/// person in a photo, with soft edges for hair. Runs offline with ONNX
/// Runtime; used where the system has no built-in subject finder (Windows).
abstract final class PortraitMatting {
  /// The model works on photos about this size (shortest side).
  static const inputSize = 512;

  /// The size the photo is scaled to for the model: shortest side
  /// [inputSize], both sides multiples of 32.
  static (int, int) modelSize(int width, int height) {
    final scale = inputSize / math.min(width, height);
    int fit(int v) => math.max(32, ((v * scale) / 32).round() * 32);
    return (fit(width), fit(height));
  }

  /// The photo as the model's input: RGB scaled to −1…1, channels first.
  static Float32List toInput(img.Image photo, int width, int height) {
    final small = img.copyResize(photo, width: width, height: height, interpolation: img.Interpolation.linear);
    final plane = width * height;
    final out = Float32List(3 * plane);
    var i = 0;
    for (final p in small) {
      out[i] = p.rNormalized * 2 - 1;
      out[plane + i] = p.gNormalized * 2 - 1;
      out[2 * plane + i] = p.bNormalized * 2 - 1;
      i++;
    }
    return out;
  }

  /// The model's matte (0…1 per pixel) as a mask. Faint haze on the
  /// background is cleared and the edge kept soft.
  static SubjectMask toMask(Float32List matte, int width, int height) {
    final alpha = Uint8List(width * height);
    for (var i = 0; i < alpha.length; i++) {
      final a = ((matte[i] - 0.08) / 0.84).clamp(0.0, 1.0);
      alpha[i] = (a * 255).round();
    }
    return SubjectMask(width, height, alpha);
  }

  /// Finds the person in [photoBytes]; null if there seems to be nobody.
  /// Synchronous and slow (about a second): run it in a background isolate.
  static SubjectMask? run({required String runtimePath, required String modelPath, required Uint8List photoBytes}) {
    final photo = decodeOriented(photoBytes);
    final (w, h) = modelSize(photo.width, photo.height);
    final input = toInput(photo, w, h);
    final runtime = OnnxRuntime.open(runtimePath);
    final result = runtime.runOnce(File(modelPath).readAsBytesSync(), input, [1, 3, h, w]);
    final shape = result.shape;
    if (shape.length != 4 || shape[2] != h || shape[3] != w) {
      throw OnnxException('Unexpected result size $shape for a ${w}x$h photo');
    }
    final mask = toMask(result.data, w, h);
    final subject = mask.alpha.where((a) => a > 128).length;
    return subject < mask.alpha.length * 0.005 ? null : mask;
  }
}
