import 'package:firebase_core/firebase_core.dart';

/// Build-time configuration, supplied with `--dart-define` or
/// `--dart-define-from-file=config/<env>.json`.
///
/// Nothing in here is secret: Firebase client options are public identifiers.
/// Real secrets must live in secure storage or on a backend.
class AppConfig {
  const AppConfig._();

  static const environment = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
  static bool get isProduction => environment == 'prod';

  /// Master switch for all Firebase-backed features (backup, sync, licensing).
  static const firebaseEnabled = bool.fromEnvironment('FIREBASE_ENABLED');

  static const _firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _firebaseSenderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const _firebaseStorageBucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  /// Firebase options, or `null` when Firebase is disabled or incompletely
  /// configured. The app must keep working fully offline when this is null.
  static FirebaseOptions? get firebaseOptions {
    if (!firebaseEnabled) return null;
    if ([_firebaseApiKey, _firebaseAppId, _firebaseProjectId, _firebaseSenderId].any((v) => v.isEmpty)) {
      return null;
    }
    return const FirebaseOptions(
      apiKey: _firebaseApiKey,
      appId: _firebaseAppId,
      projectId: _firebaseProjectId,
      messagingSenderId: _firebaseSenderId,
      storageBucket: _firebaseStorageBucket == '' ? null : _firebaseStorageBucket,
    );
  }
}
