import 'dart:convert';

import 'package:license_protocol/license_protocol.dart';
import 'package:shelf/shelf.dart';
import 'package:smartdesk_license_server/smartdesk_license_server.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

const adminToken = 'admin-token-0123456789-0123456789-xyz';

class Harness {
  Harness._(this.service, this.handler, this.publicKey);
  final LicenseService service;
  final Handler handler;
  final List<int> publicKey;
  DateTime now = DateTime.utc(2026, 12, 21, 10);

  static Future<Harness> create() async {
    final seed = randomSeed();
    late Harness h;
    final service = LicenseService(sqlite3.openInMemory(), await keyPairFromSeed(seed), clock: () => h.now);
    final api = licenseApi(
      service,
      adminToken: adminToken,
      limiter: RateLimiter(perMinute: 1000, clock: () => h.now),
    );
    h = Harness._(service, api, base64.decode(await serverPublicKeyOf(seed)));
    return h;
  }

  Future<(int, Map<String, dynamic>)> post(
    String path,
    Map<String, Object?> body,
    List<int> deviceSeed, {
    Map<String, String>? overrideHeaders,
  }) async {
    final bytes = utf8.encode(jsonEncode(body));
    final headers =
        overrideHeaders ?? await signRequest(seed: deviceSeed, method: 'POST', path: path, body: bytes, now: now);
    final res = await handler(Request('POST', Uri.parse('http://x$path'), body: bytes, headers: headers));
    return (res.statusCode, jsonDecode(await res.readAsString()) as Map<String, dynamic>);
  }

  Future<(int, Object?)> admin(String method, String path, [Map<String, Object?>? body, String token = adminToken]) async {
    final res = await handler(
      Request(
        method,
        Uri.parse('http://x$path'),
        body: body == null ? null : jsonEncode(body),
        headers: {'authorization': 'Bearer $token'},
      ),
    );
    return (res.statusCode, jsonDecode(await res.readAsString()));
  }

  Future<LicenseClaims> claims(Map<String, dynamic> r) => verifyToken(r['token'] as String, publicKey);
}

void main() {
  late Harness h;
  setUp(() async => h = await Harness.create());

  test('free trial: once per device and per machine, all features, 14 days', () async {
    final d = await newDeviceKey();
    final (s, r) = await h.post('/v1/trial', {'deviceName': 'Counter PC', 'machine': machineHash('M1')}, d.seed);
    expect(s, 200);
    final c = await h.claims(r);
    expect((c.plan, c.devicePublicKey, c.maxDevices), (LicensePlan.trial, d.publicKey, 1));
    expect(c.expiresAt, h.now.add(const Duration(days: 14)));
    expect(c.offlineUntil, h.now.add(const Duration(days: 7)));

    // Asking again from the same device returns the same trial.
    final (s2, r2) = await h.post('/v1/trial', {'machine': machineHash('M1')}, d.seed);
    expect((s2, (await h.claims(r2)).licenseId), (200, c.licenseId));
    // A new device key on the same machine (reinstall) gets no second trial.
    final again = await newDeviceKey();
    final (s3, r3) = await h.post('/v1/trial', {'machine': machineHash('M1')}, again.seed);
    expect((s3, r3['error']), (403, 'trialUsed'));
  });

  test('license key activation, device limit, validation, renewal, revocation', () async {
    final (cs, created) = await h.admin('POST', '/admin/licenses', {
      'plan': 'pro',
      'days': 365,
      'maxDevices': 1,
      'licensee': 'Sharma CSC',
    });
    expect(cs, 201);
    final key = (created as Map)['licenseKey'] as String;
    final a = await newDeviceKey(), b = await newDeviceKey();

    final (s1, r1) = await h.post('/v1/activate', {'licenseKey': key.toLowerCase(), 'deviceName': 'PC 1'}, a.seed);
    expect(s1, 200);
    final c1 = await h.claims(r1);
    expect((c1.plan, c1.licensee, c1.keyHint), (LicensePlan.pro, 'Sharma CSC', key.substring(key.length - 5)));

    // Second computer: no seat left.
    final (s2, r2) = await h.post('/v1/activate', {'licenseKey': key}, b.seed);
    expect((s2, r2['error']), (409, 'deviceLimit'));

    // The first computer frees its seat; the second can activate.
    expect((await h.post('/v1/deactivate', {'licenseId': c1.licenseId}, a.seed)).$1, 200);
    expect((await h.post('/v1/activate', {'licenseKey': key}, b.seed)).$1, 200);
    expect((await h.post('/v1/validate', {'licenseId': c1.licenseId}, a.seed)).$2['error'], 'deviceNotBound');

    // Renewal shows up on the next validation.
    h.now = h.now.add(const Duration(days: 300));
    await h.admin('POST', '/admin/licenses/${c1.licenseId}/renew', {'days': 365, 'plan': 'premium'});
    final (sv, rv) = await h.post('/v1/validate', {'licenseId': c1.licenseId}, b.seed);
    expect(sv, 200);
    final cv = await h.claims(rv);
    expect(cv.plan, LicensePlan.premium);
    expect(cv.expiresAt, DateTime.utc(2026, 12, 21, 10).add(const Duration(days: 730)));

    // Revoked: no more tokens.
    await h.admin('POST', '/admin/licenses/${c1.licenseId}/revoke');
    expect((await h.post('/v1/validate', {'licenseId': c1.licenseId}, b.seed)).$2['error'], 'revoked');

    // Unknown keys and expired licenses.
    expect((await h.post('/v1/activate', {'licenseKey': newLicenseKey()}, a.seed)).$2['error'], 'invalidKey');
    final (_, short) = await h.admin('POST', '/admin/licenses', {'plan': 'basic', 'days': 1});
    h.now = h.now.add(const Duration(days: 2));
    expect((await h.post('/v1/activate', {'licenseKey': (short as Map)['licenseKey']}, a.seed)).$2['error'], 'expired');
  });

  test('lifetime licenses never expire; keys are never stored', () async {
    final (_, created) = await h.admin('POST', '/admin/licenses', {'plan': 'lifetime', 'maxDevices': 2});
    final key = (created as Map)['licenseKey'] as String;
    final d = await newDeviceKey();
    final c = await h.claims((await h.post('/v1/activate', {'licenseKey': key}, d.seed)).$2);
    expect(c.expiresAt, isNull);
    final dump = jsonEncode(h.service.licenses());
    expect(dump.contains(normaliseLicenseKey(key)), isFalse);
    expect(h.service.db.select('SELECT key_hash FROM licenses').single['key_hash'], licenseKeyHash(key));
  });

  test('requests must be signed by the device, fresh, and unaltered', () async {
    final d = await newDeviceKey(), other = await newDeviceKey();
    final (_, r) = await h.post('/v1/trial', {}, d.seed);
    final lid = (await h.claims(r)).licenseId;
    // Another key cannot validate this license.
    expect((await h.post('/v1/validate', {'licenseId': lid}, other.seed)).$2['error'], 'deviceNotBound');
    // A signature for a different body is refused.
    final forged = await signRequest(
      seed: d.seed,
      method: 'POST',
      path: '/v1/validate',
      body: utf8.encode('{}'),
      now: h.now,
    );
    expect((await h.post('/v1/validate', {'licenseId': lid}, d.seed, overrideHeaders: forged)).$1, 401);
    // A signature from an hour ago is refused.
    final old = await signRequest(
      seed: d.seed,
      method: 'POST',
      path: '/v1/validate',
      body: utf8.encode(jsonEncode({'licenseId': lid})),
      now: h.now.subtract(const Duration(hours: 1)),
    );
    expect((await h.post('/v1/validate', {'licenseId': lid}, d.seed, overrideHeaders: old)).$2['error'], 'clockSkew');
    expect((await h.post('/v1/validate', {'licenseId': lid}, d.seed, overrideHeaders: {})).$1, 401);
  });

  test('admin routes need the admin token; rate limit applies to public routes', () async {
    expect((await h.admin('GET', '/admin/licenses', null, 'wrong-token-0123456789-0123456789')).$1, 401);
    expect((await h.admin('GET', '/admin/licenses')).$1, 200);
    final limited = licenseApi(
      h.service,
      adminToken: adminToken,
      limiter: RateLimiter(perMinute: 2, clock: () => h.now),
    );
    final codes = <int>[];
    for (var i = 0; i < 3; i++) {
      codes.add((await limited(Request('GET', Uri.parse('http://x/health')))).statusCode);
    }
    expect(codes, [200, 200, 429]);
  });
}
