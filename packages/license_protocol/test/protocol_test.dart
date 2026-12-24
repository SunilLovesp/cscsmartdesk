import 'dart:convert';

import 'package:license_protocol/license_protocol.dart';
import 'package:test/test.dart';

void main() {
  test('tokens: signed by the server, refused when edited or signed by someone else', () async {
    final seed = randomSeed();
    final server = await keyPairFromSeed(seed);
    final pub = base64.decode(await serverPublicKeyOf(seed));
    final now = DateTime.utc(2026, 12, 21);
    final claims = LicenseClaims(
      licenseId: 'L1',
      plan: LicensePlan.pro,
      devicePublicKey: 'AAAA',
      issuedAt: now,
      refreshAfter: now.add(const Duration(days: 1)),
      offlineUntil: now.add(const Duration(days: 7)),
      expiresAt: now.add(const Duration(days: 365)),
      maxDevices: 2,
      licensee: 'Sharma CSC',
    );
    final token = await signToken(claims, server);
    final back = await verifyToken(token, pub);
    expect(back.plan, LicensePlan.pro);
    expect(back.expiresAt, claims.expiresAt);

    // Changing the plan in the payload breaks the signature.
    final parts = token.split('.');
    final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))).replaceFirst('"pro"', '"lifetime"');
    final forged = '${parts[0]}.${base64Url.encode(utf8.encode(payload)).replaceAll('=', '')}.${parts[2]}';
    await expectLater(verifyToken(forged, pub), throwsA(isA<TokenError>()));
    // Signed by another key.
    final other = await signToken(claims, await keyPairFromSeed(randomSeed()));
    await expectLater(verifyToken(other, pub), throwsA(isA<TokenError>()));
    await expectLater(verifyToken('garbage', pub), throwsA(isA<TokenError>()));
  });

  test('device-signed requests: right key, body and time only', () async {
    final device = await newDeviceKey();
    final now = DateTime.utc(2026, 12, 21, 10);
    final body = utf8.encode('{"a":1}');
    final h = await signRequest(seed: device.seed, method: 'POST', path: '/v1/validate', body: body, now: now);
    expect(await verifyRequest(headers: h, method: 'POST', path: '/v1/validate', body: body, now: now), device.publicKey);
    await expectLater(
      verifyRequest(headers: h, method: 'POST', path: '/v1/validate', body: utf8.encode('{"a":2}'), now: now),
      throwsA(isA<TokenError>()),
    );
    await expectLater(
      verifyRequest(headers: h, method: 'POST', path: '/v1/deactivate', body: body, now: now),
      throwsA(isA<TokenError>()),
    );
    await expectLater(
      verifyRequest(headers: h, method: 'POST', path: '/v1/validate', body: body, now: now.add(const Duration(hours: 1))),
      throwsA(isA<TokenError>().having((e) => e.message, 'message', 'clockSkew')),
    );
    expect(deviceIdOf(device.publicKey), hasLength(64));
  });

  test('license keys: format, normalising and hashing', () {
    final k = newLicenseKey();
    expect(k, matches(RegExp(r'^CSCD(-[A-Z2-9]{5}){4}$')));
    expect(looksLikeLicenseKey(k.toLowerCase().replaceAll('-', ' ')), isTrue);
    expect(licenseKeyHash(k), licenseKeyHash(' ${k.toLowerCase()} '));
    expect(licenseKeyHint(k), k.substring(k.length - 5));
    expect(looksLikeLicenseKey('hello'), isFalse);
  });
}
