import 'dart:convert';

import 'package:cscsmartdesk/security/pin_hasher.dart';
import 'package:flutter_test/flutter_test.dart';

String _hex(String b64) => base64Decode(b64).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

void main() {
  final salt = base64Encode(utf8.encode('salt'));

  // Published PBKDF2-HMAC-SHA256 test vectors (P="password", S="salt", dkLen=32).
  test('matches PBKDF2-HMAC-SHA256 test vectors', () {
    expect(
      _hex(const PinHasher(iterations: 1).hash('password', salt)),
      '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
    );
    expect(
      _hex(const PinHasher(iterations: 2).hash('password', salt)),
      'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
    );
    expect(
      _hex(const PinHasher(iterations: 4096).hash('password', salt)),
      'c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a',
    );
  });

  test('verify accepts the right PIN and rejects others', () {
    const hasher = PinHasher(iterations: 10);
    final s = PinHasher.generateSalt();
    final hash = hasher.hash('2468', s);
    expect(hasher.verify('2468', s, hash), isTrue);
    expect(hasher.verify('2469', s, hash), isFalse);
  });

  test('salts are random', () {
    expect(PinHasher.generateSalt(), isNot(PinHasher.generateSalt()));
  });
}
