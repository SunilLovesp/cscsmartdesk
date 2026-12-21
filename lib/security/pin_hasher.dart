import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// PBKDF2-HMAC-SHA256 for the local unlock PIN.
///
/// The PIN only gates the UI on a shared counter PC; it is not used to
/// encrypt data. It is still stored as a salted, stretched hash so that the
/// raw PIN never sits in the credential store.
class PinHasher {
  const PinHasher({this.iterations = 120000, this.keyLength = 32});

  final int iterations;
  final int keyLength;

  static String generateSalt([int length = 16]) {
    final random = Random.secure();
    return base64Encode(List<int>.generate(length, (_) => random.nextInt(256)));
  }

  String hash(String pin, String salt) =>
      base64Encode(_pbkdf2(utf8.encode(pin), base64Decode(salt), iterations, keyLength));

  /// Constant-time comparison against a stored hash.
  bool verify(String pin, String salt, String expectedHash) {
    final actual = base64Decode(hash(pin, salt));
    final expected = base64Decode(expectedHash);
    if (actual.length != expected.length) return false;
    var diff = 0;
    for (var i = 0; i < actual.length; i++) {
      diff |= actual[i] ^ expected[i];
    }
    return diff == 0;
  }

  static Uint8List _pbkdf2(List<int> password, List<int> salt, int iterations, int length) {
    final hmac = Hmac(sha256, password);
    const blockSize = 32;
    final blocks = (length / blockSize).ceil();
    final output = BytesBuilder();
    for (var block = 1; block <= blocks; block++) {
      final blockIndex = Uint8List(4)..buffer.asByteData().setUint32(0, block);
      var u = hmac.convert([...salt, ...blockIndex]).bytes;
      final t = Uint8List.fromList(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      output.add(t);
    }
    return Uint8List.fromList(output.takeBytes().sublist(0, length));
  }
}
