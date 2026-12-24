/// The licensing protocol between CSC SmartDesk and its license server.
///
/// * **License tokens** are issued only by the server and signed with its
///   Ed25519 private key. The app holds the public key and accepts nothing
///   else, so a token cannot be forged or edited (plan, dates, device).
/// * **Device binding** uses a key pair made on each installation; the
///   private key never leaves the device (OS credential store). A token names
///   the device's public key, and every request to the server is signed with
///   the private key, so a copied token or credential file is useless on
///   another computer. Hardware details (machine id) are only a secondary
///   signal against repeated trials, never the basis of security.
/// * **Validation** is server-side: activation, renewal, revocation and the
///   number of devices are decided by the server. The app re-checks
///   regularly and may work offline only until the token's `offlineUntil`.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:cryptography/cryptography.dart';

const tokenPrefix = 'SDL1';

/// Commercial plans.
enum LicensePlan {
  trial('Free Trial'),
  basic('Basic'),
  pro('Pro'),
  premium('Premium'),
  lifetime('Lifetime');

  const LicensePlan(this.label);
  final String label;

  static LicensePlan? parse(String? name) => values.where((p) => p.name == name).firstOrNull;
}

/// Errors the server reports, by code.
enum LicenseErrorCode {
  invalidKey('That license key is not valid.'),
  revoked('This license has been revoked. Contact support.'),
  expired('This license has expired. Renew it to continue.'),
  deviceLimit('This license is already active on its maximum number of computers. Deactivate one first.'),
  trialUsed('The free trial has already been used on this computer.'),
  deviceNotBound('This computer is no longer activated for the license. Activate it again.'),
  badSignature('The request could not be verified.'),
  clockSkew('This computer\'s clock is wrong. Set the correct date and time.'),
  rateLimited('Too many attempts. Try again in a minute.'),
  badRequest('The request was not understood.'),
  serverError('The license server had a problem. Try again later.');

  const LicenseErrorCode(this.message);
  final String message;

  static LicenseErrorCode parse(String? name) =>
      values.where((c) => c.name == name).firstOrNull ?? LicenseErrorCode.serverError;
}

/// What a signed token says. All instants are UTC milliseconds.
class LicenseClaims {
  const LicenseClaims({
    required this.licenseId,
    required this.plan,
    required this.devicePublicKey,
    required this.issuedAt,
    required this.refreshAfter,
    required this.offlineUntil,
    required this.maxDevices,
    this.expiresAt,
    this.licensee = '',
    this.keyHint = '',
  });

  final String licenseId;
  final LicensePlan plan;

  /// Base64 Ed25519 public key of the device the token was issued to.
  final String devicePublicKey;
  final DateTime issuedAt;

  /// The app should check with the server after this.
  final DateTime refreshAfter;

  /// Offline grace: the token is not honoured after this without a new one.
  final DateTime offlineUntil;

  /// End of the paid or trial period; null for lifetime licenses.
  final DateTime? expiresAt;
  final int maxDevices;
  final String licensee;

  /// Last characters of the license key, for display.
  final String keyHint;

  Map<String, Object?> toJson() => {
    'lid': licenseId,
    'plan': plan.name,
    'dev': devicePublicKey,
    'iat': issuedAt.toUtc().millisecondsSinceEpoch,
    'ref': refreshAfter.toUtc().millisecondsSinceEpoch,
    'off': offlineUntil.toUtc().millisecondsSinceEpoch,
    'exp': expiresAt?.toUtc().millisecondsSinceEpoch,
    'max': maxDevices,
    'who': licensee,
    'key': keyHint,
  };

  static DateTime _t(Object? v) => DateTime.fromMillisecondsSinceEpoch(v as int, isUtc: true);

  static LicenseClaims fromJson(Map<String, dynamic> j) => LicenseClaims(
    licenseId: j['lid'] as String,
    plan: LicensePlan.parse(j['plan'] as String?) ?? (throw const FormatException('Unknown plan')),
    devicePublicKey: j['dev'] as String,
    issuedAt: _t(j['iat']),
    refreshAfter: _t(j['ref']),
    offlineUntil: _t(j['off']),
    expiresAt: j['exp'] == null ? null : _t(j['exp']),
    maxDevices: j['max'] as int,
    licensee: j['who'] as String? ?? '',
    keyHint: j['key'] as String? ?? '',
  );

  bool expiredAt(DateTime now) => expiresAt != null && !now.isBefore(expiresAt!);
}

String _b64(List<int> b) => base64Url.encode(b).replaceAll('=', '');
List<int> _unb64(String s) => base64Url.decode(s.padRight(s.length + (4 - s.length % 4) % 4, '='));

final _ed = Ed25519();

/// Signs [claims] with the server's private key: `SDL1.<payload>.<signature>`.
Future<String> signToken(LicenseClaims claims, SimpleKeyPair serverKey) async {
  final payload = _b64(utf8.encode(jsonEncode(claims.toJson())));
  final signed = utf8.encode('$tokenPrefix.$payload');
  final sig = await _ed.sign(signed, keyPair: serverKey);
  return '$tokenPrefix.$payload.${_b64(sig.bytes)}';
}

class TokenError implements Exception {
  const TokenError(this.message);
  final String message;
  @override
  String toString() => 'TokenError: $message';
}

/// Checks the server's signature and returns the claims. Throws
/// [TokenError] for anything not signed by [serverPublicKey].
Future<LicenseClaims> verifyToken(String token, List<int> serverPublicKey) async {
  final parts = token.split('.');
  if (parts.length != 3 || parts[0] != tokenPrefix) throw const TokenError('Not a SmartDesk license token');
  final ok = await _ed.verify(
    utf8.encode('$tokenPrefix.${parts[1]}'),
    signature: Signature(_unb64(parts[2]), publicKey: SimplePublicKey(serverPublicKey, type: KeyPairType.ed25519)),
  );
  if (!ok) throw const TokenError('The license token signature is not valid');
  try {
    return LicenseClaims.fromJson(jsonDecode(utf8.decode(_unb64(parts[1]))) as Map<String, dynamic>);
  } on Object {
    throw const TokenError('The license token is damaged');
  }
}

// ------------------------------------------------------------ device keys

/// A new Ed25519 key pair for this installation; store [seed] securely.
Future<({List<int> seed, String publicKey})> newDeviceKey() async {
  final seed = List<int>.generate(32, (_) => Random.secure().nextInt(256));
  return (seed: seed, publicKey: await devicePublicKey(seed));
}

Future<String> devicePublicKey(List<int> seed) async {
  final pair = await _ed.newKeyPairFromSeed(seed);
  return base64.encode((await pair.extractPublicKey()).bytes);
}

/// Short, stable id of a device: SHA-256 of its public key.
String deviceIdOf(String devicePublicKey) => hash.sha256.convert(base64.decode(devicePublicKey)).toString();

/// What a device signs for a request: method, path, time and body digest.
List<int> requestSigningInput(String method, String path, int timestampMs, List<int> body) =>
    utf8.encode('$method\n$path\n$timestampMs\n${hash.sha256.convert(body)}');

/// Headers that prove a request comes from the holder of [seed].
Future<Map<String, String>> signRequest({
  required List<int> seed,
  required String method,
  required String path,
  required List<int> body,
  DateTime? now,
}) async {
  final pair = await _ed.newKeyPairFromSeed(seed);
  final pub = base64.encode((await pair.extractPublicKey()).bytes);
  final ts = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch;
  final sig = await _ed.sign(requestSigningInput(method, path, ts, body), keyPair: pair);
  return {'x-device-key': pub, 'x-device-time': '$ts', 'x-device-signature': base64.encode(sig.bytes)};
}

/// Server side: checks a device signature. Returns the device public key.
Future<String> verifyRequest({
  required Map<String, String> headers,
  required String method,
  required String path,
  required List<int> body,
  required DateTime now,
  Duration maxSkew = const Duration(minutes: 10),
}) async {
  final pub = headers['x-device-key'];
  final ts = int.tryParse(headers['x-device-time'] ?? '');
  final sig = headers['x-device-signature'];
  if (pub == null || ts == null || sig == null) throw const TokenError('badSignature');
  final when = DateTime.fromMillisecondsSinceEpoch(ts, isUtc: true);
  if (now.difference(when).abs() > maxSkew) throw const TokenError('clockSkew');
  final List<int> pubBytes, sigBytes;
  try {
    pubBytes = base64.decode(pub);
    sigBytes = base64.decode(sig);
  } on FormatException {
    throw const TokenError('badSignature');
  }
  if (pubBytes.length != 32) throw const TokenError('badSignature');
  final ok = await _ed.verify(
    requestSigningInput(method, path, ts, body),
    signature: Signature(sigBytes, publicKey: SimplePublicKey(pubBytes, type: KeyPairType.ed25519)),
  );
  if (!ok) throw const TokenError('badSignature');
  return pub;
}

// ------------------------------------------------------------ license keys

const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O, 1/I

/// A new license key: `CSCD-XXXXX-XXXXX-XXXXX-XXXXX` (100 random bits).
String newLicenseKey() {
  final r = Random.secure();
  final groups = [for (var g = 0; g < 4; g++) List.generate(5, (_) => _alphabet[r.nextInt(_alphabet.length)]).join()];
  return 'CSCD-${groups.join('-')}';
}

/// Upper-case, no spaces or dashes; O→0-free alphabet handles look-alikes.
String normaliseLicenseKey(String input) {
  final s = input.toUpperCase().replaceAll(RegExp(r'[\s-]'), '').replaceAll('O', '0').replaceAll('I', '1');
  final body = s.startsWith('CSCD') ? s.substring(4) : s;
  return body;
}

bool looksLikeLicenseKey(String input) {
  final b = normaliseLicenseKey(input);
  return b.length == 20 && b.split('').every((c) => _alphabet.contains(c) || c == '0' || c == '1');
}

/// What the server stores instead of the key (keys are shown only once).
String licenseKeyHash(String input) => hash.sha256.convert(utf8.encode('cscd-key:${normaliseLicenseKey(input)}')).toString();

String licenseKeyHint(String input) {
  final b = normaliseLicenseKey(input);
  return b.length < 5 ? b : b.substring(b.length - 5);
}

/// Hash of the OS machine id, a secondary signal against repeated trials.
String machineHash(String machineId) => hash.sha256.convert(utf8.encode('cscd-machine:$machineId')).toString();

/// Base64 of a server public key from its private seed (for keygen).
Future<String> serverPublicKeyOf(List<int> seed) async => devicePublicKey(seed);

Future<SimpleKeyPair> keyPairFromSeed(List<int> seed) => _ed.newKeyPairFromSeed(seed);

Uint8List randomSeed() => Uint8List.fromList(List<int>.generate(32, (_) => Random.secure().nextInt(256)));
