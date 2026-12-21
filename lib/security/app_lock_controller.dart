import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../features/settings/presentation/settings_controller.dart';
import 'biometric_service.dart';
import 'pin_hasher.dart';
import 'secure_storage_service.dart';

@immutable
class AppLockState {
  const AppLockState({required this.pinConfigured, required this.locked, this.lockedOutUntil});

  final bool pinConfigured;
  final bool locked;

  /// Set after repeated wrong PINs.
  final DateTime? lockedOutUntil;

  bool get isLockedOut => lockedOutUntil != null && DateTime.now().isBefore(lockedOutUntil!);

  AppLockState copyWith({bool? pinConfigured, bool? locked, DateTime? Function()? lockedOutUntil}) => AppLockState(
    pinConfigured: pinConfigured ?? this.pinConfigured,
    locked: locked ?? this.locked,
    lockedOutUntil: lockedOutUntil != null ? lockedOutUntil() : this.lockedOutUntil,
  );
}

/// Whether a PIN exists, resolved during bootstrap so the router can decide
/// synchronously whether to show the lock screen first.
final pinConfiguredAtStartupProvider = Provider<bool>((ref) => false);

/// Hashing runs in a background isolate: PBKDF2 is deliberately slow.
Future<String> _hashInIsolate(({String pin, String salt}) args) =>
    compute((a) => const PinHasher(iterations: AppConstants.pinHashIterations).hash(a.pin, a.salt), args);

/// Gatekeeper for the UI lock on shared counter PCs.
class AppLockController extends Notifier<AppLockState> {
  static const _maxAttempts = 5;
  static const _lockoutDuration = Duration(seconds: 30);
  int _failedAttempts = 0;

  SecureStorageService get _secure => ref.read(secureStorageProvider);

  @override
  AppLockState build() {
    final pinConfigured = ref.read(pinConfiguredAtStartupProvider);
    final lockOnStartup = ref.read(settingsControllerProvider).lockOnStartup;
    return AppLockState(pinConfigured: pinConfigured, locked: pinConfigured && lockOnStartup);
  }

  static bool isValidPin(String pin) =>
      pin.length >= AppConstants.pinMinLength &&
      pin.length <= AppConstants.pinMaxLength &&
      RegExp(r'^\d+$').hasMatch(pin);

  Future<void> setPin(String pin) async {
    if (!isValidPin(pin)) {
      throw ArgumentError('PIN must be ${AppConstants.pinMinLength}-${AppConstants.pinMaxLength} digits');
    }
    final salt = PinHasher.generateSalt();
    final hash = await _hashInIsolate((pin: pin, salt: salt));
    await _secure.write(SecureKeys.pinSalt, salt);
    await _secure.write(SecureKeys.pinHash, hash);
    state = state.copyWith(pinConfigured: true);
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _secure.read(SecureKeys.pinSalt);
    final hash = await _secure.read(SecureKeys.pinHash);
    if (salt == null || hash == null) return false;
    final candidate = await _hashInIsolate((pin: pin, salt: salt));
    return _constantTimeEquals(candidate, hash);
  }

  Future<void> removePin() async {
    await _secure.delete(SecureKeys.pinHash);
    await _secure.delete(SecureKeys.pinSalt);
    await ref.read(settingsControllerProvider.notifier).setLockOnStartup(false);
    state = const AppLockState(pinConfigured: false, locked: false);
  }

  /// Returns null on success, or a user-facing error message.
  Future<String?> unlockWithPin(String pin) async {
    if (state.isLockedOut) return 'Too many attempts. Try again shortly.';
    if (await verifyPin(pin)) {
      _failedAttempts = 0;
      state = state.copyWith(locked: false, lockedOutUntil: () => null);
      return null;
    }
    _failedAttempts++;
    if (_failedAttempts >= _maxAttempts) {
      _failedAttempts = 0;
      state = state.copyWith(lockedOutUntil: () => DateTime.now().add(_lockoutDuration));
      return 'Too many attempts. Locked for ${_lockoutDuration.inSeconds} seconds.';
    }
    return 'Incorrect PIN';
  }

  Future<bool> unlockWithDeviceAuth() async {
    final ok = await ref.read(biometricServiceProvider).authenticate('Unlock CSC SmartDesk');
    if (ok) {
      _failedAttempts = 0;
      state = state.copyWith(locked: false, lockedOutUntil: () => null);
    }
    return ok;
  }

  /// No-op without a PIN: locking with no way back in would strand the user.
  void lock() {
    if (state.pinConfigured) state = state.copyWith(locked: true);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}

final appLockProvider = NotifierProvider<AppLockController, AppLockState>(AppLockController.new);
