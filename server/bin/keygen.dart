// Creates the server signing key.
//
//   dart run bin/keygen.dart > signing-key.txt
//
// Keep the printed SIGNING_KEY secret (it can issue licenses). Put
// LICENSE_PUBLIC_KEY into the app build (--dart-define).
import 'dart:convert';
import 'dart:io';

import 'package:license_protocol/license_protocol.dart';

Future<void> main() async {
  final seed = randomSeed();
  stdout
    ..writeln('SIGNING_KEY=${base64.encode(seed)}')
    ..writeln('LICENSE_PUBLIC_KEY=${await serverPublicKeyOf(seed)}');
}
