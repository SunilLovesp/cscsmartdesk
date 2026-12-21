import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:logging/logging.dart';

/// OS-level user verification:
/// - macOS: Touch ID (or the account password as fallback)
/// - Windows: Windows Hello (face, fingerprint or Hello PIN)
///
/// Always optional: many counter PCs have no biometric hardware, so every
/// caller must keep the app PIN as a fallback.
class BiometricService {
  BiometricService([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;
  static final _log = Logger('BiometricService');

  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException catch (e) {
      _log.info('Device auth unavailable: ${e.code}');
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Returns true only if the OS confirmed the user. Errors (no enrolment,
  /// lockout, user cancel) all count as "not verified".
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason);
    } on LocalAuthException catch (e) {
      _log.info('Device auth failed: ${e.code.name}');
      return false;
    } on PlatformException catch (e) {
      _log.info('Device auth failed: ${e.code}');
      return false;
    }
  }
}

final biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());

final biometricAvailableProvider = FutureProvider<bool>((ref) => ref.watch(biometricServiceProvider).isAvailable());
