import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../core/errors/app_exception.dart';
import '../../core/platform/app_platform.dart';
import '../../core/providers/core_providers.dart';
import 'background_remover.dart';
import 'portrait_matting.dart';

final _log = Logger('SubjectSegmenter');

/// Finds the person (or main subject) in a photo, for AI background removal.
abstract interface class SubjectSegmenter {
  bool get isAvailable;

  /// Why [isAvailable] is false, for the operator.
  String? get unavailableReason;

  /// The subject's mask, upright like the photo once its orientation tag is
  /// applied; null when no subject was found.
  Future<SubjectMask?> segment(Uint8List imageBytes);
}

/// The AI files the Windows app ships with (see windows/ai/fetch.ps1).
class MattingFiles {
  const MattingFiles(this.runtime, this.model, {this.faceModel});
  final String runtime;

  /// MODNet, for finding the person.
  final String model;

  /// YuNet, for finding faces; null if missing.
  final String? faceModel;

  /// onnxruntime.dll and models\portrait_matting.onnx next to the app;
  /// null if either is missing (a build without them).
  static MattingFiles? nextToApp() {
    final dir = File(Platform.resolvedExecutable).parent.path;
    final sep = Platform.pathSeparator;
    final runtime = '$dir${sep}onnxruntime.dll';
    final model = '$dir${sep}models${sep}portrait_matting.onnx';
    final face = '$dir${sep}models${sep}face_detection_yunet.onnx';
    if (!File(runtime).existsSync() || !File(model).existsSync()) return null;
    return MattingFiles(runtime, model, faceModel: File(face).existsSync() ? face : null);
  }
}

/// Everything runs on this computer; no photo leaves it.
/// - macOS: Apple's Vision framework, built in (macOS 14+ finds any
///   subject; macOS 12–13 finds people).
/// - Windows: the MODNet portrait model with ONNX Runtime, shipped with the
///   app ([MattingFiles]).
class PlatformSubjectSegmenter implements SubjectSegmenter {
  PlatformSubjectSegmenter(this._platform, {this.matting});
  final AppPlatform _platform;

  /// The Windows AI files; null elsewhere or when missing.
  final MattingFiles? matting;

  static const _channel = MethodChannel('cscsmartdesk/vision');

  @override
  bool get isAvailable => _platform.isMacOS || (_platform.isWindows && matting != null);

  @override
  String? get unavailableReason => isAvailable
      ? null
      : _platform.isWindows
      ? 'The AI files for smart removal are missing. Reinstall SmartDesk with the latest installer, or use '
            '"Plain background".'
      : 'Smart removal is not available on this computer. Use "Plain background" with a plain wall or sheet '
            'behind the person.';

  @override
  Future<SubjectMask?> segment(Uint8List imageBytes) async {
    if (!isAvailable) throw AppException(unavailableReason!);
    final matting = this.matting;
    if (!_platform.isMacOS && matting != null) {
      try {
        return await Isolate.run(
          () => PortraitMatting.run(runtimePath: matting.runtime, modelPath: matting.model, photoBytes: imageBytes),
        );
      } on AppException {
        rethrow;
      } catch (e) {
        _log.warning('Portrait matting failed: $e');
        throw const AppException('The person could not be found in this photo. Try "Plain background".');
      }
    }
    try {
      final reply = await _channel.invokeMapMethod<String, Object?>('subjectMask', {'bytes': imageBytes});
      if (reply == null) return null;
      final width = reply['width']! as int, height = reply['height']! as int;
      final mask = reply['mask']! as Uint8List;
      if (mask.length != width * height) throw const AppException('The person could not be found in this photo.');
      return SubjectMask(width, height, mask);
    } on PlatformException catch (e) {
      _log.warning('Vision failed: ${e.message}');
      throw AppException('The person could not be found in this photo: ${e.message}');
    }
  }
}

final subjectSegmenterProvider = Provider<SubjectSegmenter>((ref) {
  final platform = ref.watch(appPlatformProvider);
  return PlatformSubjectSegmenter(platform, matting: platform.isWindows ? MattingFiles.nextToApp() : null);
});

/// Remembers the last photo's mask, so editing the photo does not search
/// again. A failed search is not remembered.
class SubjectMaskCache {
  SubjectMaskCache(this._segmenter);
  final SubjectSegmenter _segmenter;

  Uint8List? _for;
  Future<SubjectMask?>? _mask;

  Future<SubjectMask?> maskFor(Uint8List source) {
    if (identical(source, _for) && _mask != null) return _mask!;
    _for = source;
    final future = _segmenter.segment(source);
    _mask = future;
    future.catchError((Object _) {
      if (identical(_mask, future)) {
        _mask = null;
        _for = null;
      }
      return null;
    });
    return future;
  }
}

/// Shown when Vision finds nobody in the photo.
const noSubjectFound =
    'No person was found in this photo. Try "Plain background", or a photo where the person is clearly visible.';
