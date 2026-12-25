import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../core/errors/app_exception.dart';
import '../../core/platform/app_platform.dart';
import '../../core/providers/core_providers.dart';
import 'background_remover.dart';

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

/// macOS: Apple's Vision framework, built in and on-device (macOS 14+ finds
/// any subject; macOS 12–13 finds people).
class PlatformSubjectSegmenter implements SubjectSegmenter {
  PlatformSubjectSegmenter(this._platform);
  final AppPlatform _platform;

  static const _channel = MethodChannel('cscsmartdesk/vision');

  @override
  bool get isAvailable => _platform.isMacOS;

  @override
  String? get unavailableReason => isAvailable
      ? null
      : 'Smart removal is not available on this computer yet. Use "Plain background" with a plain wall or sheet '
            'behind the person.';

  @override
  Future<SubjectMask?> segment(Uint8List imageBytes) async {
    if (!isAvailable) throw AppException(unavailableReason!);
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

final subjectSegmenterProvider = Provider<SubjectSegmenter>(
  (ref) => PlatformSubjectSegmenter(ref.watch(appPlatformProvider)),
);

/// Remembers the last photo's mask, so editing the photo does not ask
/// Vision again. A failed search is not remembered.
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
