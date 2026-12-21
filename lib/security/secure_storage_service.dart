import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Thin wrapper over the OS credential store:
/// - Windows: Credential Manager (DPAPI)
/// - macOS: Keychain
///
/// Only small secrets belong here (PIN hash, tokens, licence keys).
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage]) : _storage = storage ?? _defaultStorage;

  /// macOS: the data-protection keychain requires the `keychain-access-groups`
  /// entitlement, which in turn requires a provisioning profile. The legacy
  /// login keychain works for both signed and unsigned builds.
  static const _defaultStorage = FlutterSecureStorage(mOptions: MacOsOptions(usesDataProtectionKeychain: false));

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) => _storage.read(key: key);
  Future<void> write(String key, String value) => _storage.write(key: key, value: value);
  Future<void> delete(String key) => _storage.delete(key: key);
}

final secureStorageProvider = Provider<SecureStorageService>((ref) => SecureStorageService());
