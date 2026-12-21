import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../core/config/app_config.dart';

enum CloudStatus { disabled, notConfigured, ready, failed }

/// Optional cloud backend (backup, sync, licensing).
///
/// The app is offline-first: every feature must work when [status] is not
/// [CloudStatus.ready]. Backup/sync/licensing services added in later phases
/// should depend on this and no-op when the cloud is unavailable.
class CloudService {
  CloudService._(this.status, [this.app]);

  final CloudStatus status;
  final FirebaseApp? app;

  bool get isReady => status == CloudStatus.ready;

  static final _log = Logger('CloudService');

  /// Initialises Firebase only if enabled and configured at build time.
  /// Never throws: a cloud failure must not stop the app from starting.
  static Future<CloudService> initialize() async {
    if (!AppConfig.firebaseEnabled) return CloudService._(CloudStatus.disabled);
    final options = AppConfig.firebaseOptions;
    if (options == null) {
      _log.warning('FIREBASE_ENABLED is set but Firebase options are incomplete');
      return CloudService._(CloudStatus.notConfigured);
    }
    try {
      final app = await Firebase.initializeApp(options: options);
      return CloudService._(CloudStatus.ready, app);
    } catch (e, st) {
      _log.severe('Firebase initialisation failed', e, st);
      return CloudService._(CloudStatus.failed);
    }
  }

  static CloudService disabled() => CloudService._(CloudStatus.disabled);
}

final cloudServiceProvider = Provider<CloudService>((ref) => CloudService.disabled());
