import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'face_geometry.dart';
import 'onnx_runtime.dart';
import 'photo_pipeline.dart';

/// YuNet face detection (MIT, github.com/opencv/opencv_zoo): faces with eye
/// positions, run with ONNX Runtime where the system has no face finder
/// (Windows). Decoding follows OpenCV's FaceDetectorYN.
abstract final class YuNet {
  /// The model takes a square of this size; the photo is scaled to fit,
  /// the rest left black.
  static const inputSize = 640;
  static const strides = [8, 16, 32];
  static const scoreThreshold = 0.6;
  static const nmsThreshold = 0.3;

  /// Finds the faces in [photoBytes]. Synchronous: run it in a background
  /// isolate.
  static FaceScan run({required String runtimePath, required String modelPath, required Uint8List photoBytes}) {
    final photo = decodeOriented(photoBytes);
    final scale = inputSize / math.max(photo.width, photo.height);
    final w = math.max(1, (photo.width * scale).round()), h = math.max(1, (photo.height * scale).round());
    const padW = inputSize, padH = inputSize;
    final input = toInput(photo, w, h, padW, padH);
    final outputs = OnnxRuntime.open(runtimePath).runAll(File(modelPath).readAsBytesSync(), input, [1, 3, padH, padW]);
    final faces = decode(outputs, padW, padH).map((f) => f.normalise(w, h)).toList();
    return FaceScan(photo.width / photo.height, faces);
  }

  /// BGR 0–255, channels first, padded with black to [padW]×[padH].
  static Float32List toInput(img.Image photo, int w, int h, int padW, int padH) {
    final small = w == photo.width && h == photo.height
        ? photo
        : img.copyResize(photo, width: w, height: h, interpolation: img.Interpolation.linear);
    final plane = padW * padH;
    final out = Float32List(3 * plane);
    for (final p in small) {
      final i = p.y * padW + p.x;
      out[i] = p.b.toDouble();
      out[plane + i] = p.g.toDouble();
      out[2 * plane + i] = p.r.toDouble();
    }
    return out;
  }

  /// Faces in model pixels, best first, overlaps removed.
  static List<YuNetFace> decode(Map<String, OnnxTensor> out, int padW, int padH) {
    final found = <YuNetFace>[];
    for (final stride in strides) {
      final cls = out['cls_$stride']!.data, obj = out['obj_$stride']!.data;
      final bbox = out['bbox_$stride']!.data, kps = out['kps_$stride']!.data;
      final cols = padW ~/ stride, rows = padH ~/ stride;
      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < cols; c++) {
          final i = r * cols + c;
          final score = math.sqrt(cls[i].clamp(0.0, 1.0) * obj[i].clamp(0.0, 1.0));
          if (score < scoreThreshold) continue;
          final cx = (c + bbox[i * 4]) * stride, cy = (r + bbox[i * 4 + 1]) * stride;
          final bw = math.exp(bbox[i * 4 + 2]) * stride, bh = math.exp(bbox[i * 4 + 3]) * stride;
          (double, double) point(int n) => ((kps[i * 10 + 2 * n] + c) * stride, (kps[i * 10 + 2 * n + 1] + r) * stride);
          found.add(
            YuNetFace(x: cx - bw / 2, y: cy - bh / 2, w: bw, h: bh, score: score, eye1: point(0), eye2: point(1)),
          );
        }
      }
    }
    found.sort((a, b) => b.score.compareTo(a.score));
    final kept = <YuNetFace>[];
    for (final f in found) {
      if (kept.every((k) => k.iou(f) <= nmsThreshold)) kept.add(f);
    }
    return kept;
  }
}

/// One YuNet detection in model pixels.
class YuNetFace {
  const YuNetFace({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.score,
    required this.eye1,
    required this.eye2,
  });
  final double x, y, w, h, score;
  final (double, double) eye1, eye2;

  double iou(YuNetFace o) {
    final ix = math.max(0.0, math.min(x + w, o.x + o.w) - math.max(x, o.x));
    final iy = math.max(0.0, math.min(y + h, o.y + o.h) - math.max(y, o.y));
    final inter = ix * iy;
    return inter / (w * h + o.w * o.h - inter);
  }

  /// In 0–1 of the [width]×[height] photo the model saw (padding excluded).
  FoundFace normalise(int width, int height) => FoundFace(
    left: x / width,
    top: y / height,
    width: w / width,
    height: h / height,
    eyeA: (eye1.$1 / width, eye1.$2 / height),
    eyeB: (eye2.$1 / width, eye2.$2 / height),
    // YuNet's box ends at the chin.
    chinY: (y + h) / height,
    score: score,
  );
}
