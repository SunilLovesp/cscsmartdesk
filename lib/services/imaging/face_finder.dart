import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../core/errors/app_exception.dart';
import '../../core/platform/app_platform.dart';
import '../../core/providers/core_providers.dart';
import 'face_detect_yunet.dart';
import 'face_geometry.dart';
import 'subject_segmenter.dart';

final _log = Logger('FaceFinder');

/// Finds faces (with eye positions) in a photo, on this computer.
/// - macOS: Apple's Vision framework.
/// - Windows: the YuNet model with ONNX Runtime, shipped with the app.
abstract interface class FaceFinder {
  bool get isAvailable;
  Future<FaceScan> find(Uint8List photoBytes);
}

class PlatformFaceFinder implements FaceFinder {
  PlatformFaceFinder(this._platform, {this.files});
  final AppPlatform _platform;
  final MattingFiles? files;

  static const _channel = MethodChannel('cscsmartdesk/vision');

  @override
  bool get isAvailable => _platform.isMacOS || (_platform.isWindows && files?.faceModel != null);

  @override
  Future<FaceScan> find(Uint8List photoBytes) async {
    if (!isAvailable) throw const AppException('Face finding is not available on this computer.');
    final files = this.files;
    if (!_platform.isMacOS && files != null) {
      final model = files.faceModel!;
      try {
        return await Isolate.run(() => YuNet.run(runtimePath: files.runtime, modelPath: model, photoBytes: photoBytes));
      } catch (e) {
        _log.warning('Face finding failed: $e');
        throw const AppException('The face could not be found in this photo.');
      }
    }
    try {
      final reply = await _channel.invokeMapMethod<String, Object?>('faces', {'bytes': photoBytes});
      return parseVisionFaces(reply ?? const {});
    } on PlatformException catch (e) {
      _log.warning('Vision failed: ${e.message}');
      throw AppException('The face could not be found in this photo: ${e.message}');
    }
  }
}

/// The macOS channel's answer as a [FaceScan].
FaceScan parseVisionFaces(Map<String, Object?> reply) {
  double d(Object? v) => (v as num).toDouble();
  final faces = <FoundFace>[
    for (final f in (reply['faces'] as List<Object?>? ?? const []).cast<Map<Object?, Object?>>())
      FoundFace(
        left: d(f['left']),
        top: d(f['top']),
        width: d(f['width']),
        height: d(f['height']),
        eyeA: (d((f['eyes']! as List)[0]), d((f['eyes']! as List)[1])),
        eyeB: (d((f['eyes']! as List)[2]), d((f['eyes']! as List)[3])),
        chinY: d(f['chin']),
        score: d(f['score'] ?? 1),
      ),
  ];
  return FaceScan(d(reply['aspect'] ?? 1), faces);
}

final faceFinderProvider = Provider<FaceFinder>((ref) {
  final platform = ref.watch(appPlatformProvider);
  return PlatformFaceFinder(platform, files: platform.isWindows ? MattingFiles.nextToApp() : null);
});
