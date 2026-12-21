import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exception.dart';
import 'secure_storage_service.dart';

/// An encrypted record: AES-256-GCM ciphertext with its nonce and tag.
class SealedBox {
  const SealedBox(this.nonce, this.cipherText);
  final Uint8List nonce;

  /// Ciphertext followed by the 16-byte authentication tag.
  final Uint8List cipherText;
}

/// The data key could not be found (e.g. the keychain was reset), so
/// existing encrypted records can no longer be read.
class DataKeyUnavailable extends AppException {
  const DataKeyUnavailable()
    : super('The key for encrypted customer data is missing from this computer\'s secure store.');
}

/// Encrypts customer data at rest with AES-256-GCM.
///
/// The 256-bit data key is generated on first use and kept only in the OS
/// credential store (Keychain on macOS, Credential Manager/DPAPI on
/// Windows), never in the database. A copied database file is therefore
/// unreadable without this computer's user account.
class DataCipher {
  DataCipher(this._secure, {Cipher? algorithm}) : _algorithm = algorithm ?? AesGcm.with256bits();

  static const keyName = 'customers.data_key.v1';
  final SecureStorageService _secure;
  final Cipher _algorithm;
  SecretKey? _key;

  Future<SecretKey> _loadKey({required bool create}) async {
    if (_key != null) return _key!;
    final stored = await _secure.read(keyName);
    if (stored != null) return _key = SecretKey(base64Decode(stored));
    if (!create) throw const DataKeyUnavailable();
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    await _secure.write(keyName, base64Encode(bytes));
    return _key = SecretKey(bytes);
  }

  /// Whether a data key exists yet.
  Future<bool> hasKey() async => _key != null || await _secure.read(keyName) != null;

  /// [associated] (e.g. the record id) is authenticated but not encrypted:
  /// a ciphertext copied onto another record fails to decrypt.
  Future<SealedBox> seal(String plainText, {required String associated}) async {
    final key = await _loadKey(create: true);
    final box = await _algorithm.encrypt(utf8.encode(plainText), secretKey: key, aad: utf8.encode(associated));
    return SealedBox(Uint8List.fromList(box.nonce), Uint8List.fromList([...box.cipherText, ...box.mac.bytes]));
  }

  Future<String> open(SealedBox sealed, {required String associated}) async =>
      utf8.decode(await openBytes(sealed, associated: associated));

  /// Encrypts raw bytes (customer documents).
  Future<SealedBox> sealBytes(List<int> bytes, {required String associated}) async {
    final key = await _loadKey(create: true);
    final box = await _algorithm.encrypt(bytes, secretKey: key, aad: utf8.encode(associated));
    return SealedBox(Uint8List.fromList(box.nonce), Uint8List.fromList([...box.cipherText, ...box.mac.bytes]));
  }

  Future<Uint8List> openBytes(SealedBox sealed, {required String associated}) async {
    final key = await _loadKey(create: false);
    final data = sealed.cipherText;
    if (data.length < 16) throw const AppException('Corrupt record');
    final box = SecretBox(
      data.sublist(0, data.length - 16),
      nonce: sealed.nonce,
      mac: Mac(data.sublist(data.length - 16)),
    );
    try {
      return Uint8List.fromList(await _algorithm.decrypt(box, secretKey: key, aad: utf8.encode(associated)));
    } on SecretBoxAuthenticationError catch (e) {
      throw AppException('A customer record failed its integrity check.', cause: e);
    }
  }

  /// Forgets the key. All encrypted records become unreadable; callers must
  /// delete them too.
  Future<void> destroyKey() async {
    _key = null;
    await _secure.delete(keyName);
  }
}

final dataCipherProvider = Provider<DataCipher>((ref) => DataCipher(ref.watch(secureStorageProvider)));
