import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cscsmartdesk/core/errors/app_exception.dart';
import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/autofill/domain/fill_fields.dart';
import 'package:cscsmartdesk/features/customers/data/customer_repository.dart';
import 'package:cscsmartdesk/features/customers/domain/customer_profile.dart';
import 'package:cscsmartdesk/features/customers/domain/data_guards.dart';
import 'package:cscsmartdesk/security/data_cipher.dart';
import 'package:cscsmartdesk/services/browser_bridge/bridge_server.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

/// Appends the Verhoeff check digit, giving a valid Aadhaar-format number.
String withVerhoeff(String eleven) {
  for (var d = 0; d <= 9; d++) {
    if (looksLikeAadhaar('$eleven$d')) return '$eleven$d';
  }
  throw StateError('unreachable');
}

CustomerProfile profile({String id = 'c1', String name = 'Ramesh Kumar Sharma'}) => CustomerProfile(
  id: id,
  fullName: name,
  fatherOrSpouseName: 'Suresh Sharma',
  gender: Gender.male,
  dateOfBirth: DateTime(1990, 3, 7),
  mobile: '9876543210',
  email: 'ramesh@example.com',
  address: const PostalAddress(
    line1: '12 MG Road',
    cityOrVillage: 'Rohtak',
    district: 'Rohtak',
    state: 'Haryana',
    pincode: '124001',
  ),
  documents: const [DocumentRef(type: DocumentType.pan, number: 'ABCDE1234F')],
  createdAt: DateTime(2026, 12, 1),
  updatedAt: DateTime(2026, 12, 1),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('data guards', () {
    final aadhaar = withVerhoeff('23456789012');

    test('Aadhaar numbers are recognised (Verhoeff), random 12 digits are not', () {
      expect(looksLikeAadhaar(aadhaar), isTrue);
      expect(looksLikeAadhaar('${aadhaar.substring(0, 4)} ${aadhaar.substring(4, 8)} ${aadhaar.substring(8)}'), isTrue);
      final wrongCheck = aadhaar.substring(0, 11) + ((int.parse(aadhaar[11]) + 1) % 10).toString();
      expect(looksLikeAadhaar(wrongCheck), isFalse);
      expect(looksLikeAadhaar('9876543210'), isFalse, reason: 'mobile numbers are fine');
    });

    test('Aadhaar document entries keep only the last 4 digits', () {
      final g = guardProfile(
        profile().copyWith(
          documents: [DocumentRef(type: DocumentType.aadhaar, number: aadhaar)],
        ),
      );
      expect(g.ok, isTrue);
      expect(g.profile.documentNumber(DocumentType.aadhaar), aadhaar.substring(8));
      expect(g.changes, isNotEmpty);
    });

    test('Aadhaar numbers elsewhere, and secrets, are refused', () {
      expect(guardProfile(profile().copyWith(notes: 'UID $aadhaar')).ok, isFalse);
      expect(
        guardProfile(
          profile().copyWith(
            documents: [DocumentRef(type: DocumentType.other, number: aadhaar)],
          ),
        ).ok,
        isFalse,
      );
      for (final label in ['Portal password', 'OTP', 'Login PIN', 'mPIN', 'CAPTCHA']) {
        expect(
          guardProfile(
            profile().copyWith(
              customFields: [CustomField(label: label, value: 'x')],
            ),
          ).ok,
          isFalse,
          reason: label,
        );
      }
      expect(
        guardProfile(
          profile().copyWith(
            customFields: const [CustomField(label: 'Occupation', value: 'Farmer')],
          ),
        ).ok,
        isTrue,
      );
    });
  });

  group('fill values', () {
    test('formats and name parts', () {
      final p = profile();
      expect(resolveFill(p, FillSource.firstName), 'Ramesh');
      expect(resolveFill(p, FillSource.middleName), 'Kumar');
      expect(resolveFill(p, FillSource.lastName), 'Sharma');
      expect(resolveFill(p, FillSource.dobDdMmYyyy), '07/03/1990');
      expect(resolveFill(p, FillSource.dobIso), '1990-03-07');
      expect(resolveFill(p, FillSource.age, today: DateTime(2026, 3, 6)), '35');
      expect(resolveFill(p, FillSource.fullAddress), '12 MG Road, Rohtak, Rohtak, Haryana, 124001');
      expect(FillTransform.upper.apply(resolveFill(p, FillSource.fullName)), 'RAMESH KUMAR SHARMA');
      expect(FillTransform.digitsOnly.apply('+91 98765-43210'), '919876543210');
      expect(maskValue('9876543210'), '••••••3210');
    });
  });

  group('encryption at rest', () {
    test('round trip; tampering and record swapping are detected; missing key is reported', () async {
      final store = InMemorySecureStorage();
      final cipher = DataCipher(store);
      final box = await cipher.seal('secret details', associated: 'id-1');
      expect(await cipher.open(box, associated: 'id-1'), 'secret details');

      final bytes = Uint8List.fromList(box.cipherText)..[0] ^= 1;
      final tampered = SealedBox(box.nonce, bytes);
      await expectLater(cipher.open(tampered, associated: 'id-1'), throwsA(isA<AppException>()));
      await expectLater(cipher.open(box, associated: 'id-2'), throwsA(isA<AppException>()));

      await DataCipher(store).destroyKey();
      await expectLater(DataCipher(store).open(box, associated: 'id-1'), throwsA(isA<DataKeyUnavailable>()));
    });

    test('the database file contains no readable customer data', () async {
      final dir = await Directory.systemTemp.createTemp('cust');
      final file = File('${dir.path}/db.sqlite');
      final db = AppDatabase(NativeDatabase(file));
      final repo = CustomerRepository(
        db,
        DataCipher(InMemorySecureStorage()),
        filesDir: Directory.systemTemp.createTempSync('cf'),
      );
      await repo.save(profile());
      final list = await repo.watchAll().first;
      expect(list.profiles.single.fullName, 'Ramesh Kumar Sharma');
      await db.close();
      final raw = latin1.decode(await file.readAsBytes());
      for (final secret in ['Ramesh', '9876543210', 'ABCDE1234F', 'Rohtak', 'example.com']) {
        expect(raw.contains(secret), isFalse, reason: '"$secret" must not appear in the file');
      }
      await dir.delete(recursive: true);
    });

    test('the repository refuses guarded data whatever screen saves it', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repo = CustomerRepository(
        db,
        DataCipher(InMemorySecureStorage()),
        filesDir: Directory.systemTemp.createTempSync('cf'),
      );
      await expectLater(
        repo.save(
          profile().copyWith(
            customFields: const [CustomField(label: 'Password', value: 'abc')],
          ),
        ),
        throwsA(isA<ProfileRejected>()),
      );
      await db.close();
    });
  });

  group('retention', () {
    test('expired temporary and long-unused profiles are deleted; erase removes everything and the key', () async {
      final store = InMemorySecureStorage();
      final db = AppDatabase(NativeDatabase.memory());
      final repo = CustomerRepository(db, DataCipher(store), filesDir: Directory.systemTemp.createTempSync('cf'));
      final now = DateTime(2026, 12, 20, 18);
      await repo.save(
        profile(id: 'temp-old').copyWith(temporary: true, expiresAt: now.subtract(const Duration(minutes: 1))),
      );
      await repo.save(profile(id: 'temp-new').copyWith(temporary: true, expiresAt: now.add(const Duration(hours: 1))));
      await repo.save(profile(id: 'kept').copyWith(lastUsedAt: now.subtract(const Duration(days: 3))));
      await repo.save(profile(id: 'stale').copyWith(lastUsedAt: now.subtract(const Duration(days: 120))));

      expect((await repo.cleanup(now: now)).removed, 1, reason: 'without the unused rule only the expired one goes');
      expect((await repo.cleanup(now: now, unusedDays: 90)).removed, 1);
      expect((await repo.watchAll().first).profiles.map((p) => p.id).toSet(), {'temp-new', 'kept'});

      expect((await repo.deleteTemporary()).removed, 1);
      await repo.eraseAll();
      expect((await repo.watchAll().first).profiles, isEmpty);
      expect(await store.read(DataCipher.keyName), isNull, reason: 'key destroyed');
      await db.close();
    });
  });

  group('browser bridge', () {
    late BrowserBridgeServer server;
    late PairingStore store;
    late HttpClient http;
    Map<String, Object?>? session;
    const ext = 'chrome-extension://abcdefghijklmnop';

    setUp(() async {
      store = PairingStore(InMemorySecureStorage());
      session = null;
      server = BrowserBridgeServer(store: store, session: () => session, ports: const [47690, 47691, 47692]);
      await server.start();
      http = HttpClient();
    });
    tearDown(() async {
      http.close(force: true);
      await server.stop();
    });

    Future<(int, Map<String, dynamic>?)> call(
      String method,
      String path, {
      String? origin = ext,
      String? token,
      Object? body,
      String? host,
    }) async {
      final req = await http.openUrl(method, Uri.parse('http://127.0.0.1:${server.port}$path'));
      if (origin != null) req.headers.set('origin', origin);
      if (host != null) req.headers.host = host;
      if (token != null) req.headers.set('authorization', 'Bearer $token');
      if (body != null) {
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode(body));
      }
      final res = await req.close();
      final text = await utf8.decoder.bind(res).join();
      return (res.statusCode, text.isEmpty ? null : jsonDecode(text) as Map<String, dynamic>);
    }

    test('web pages, foreign hosts and origin-less POSTs are refused', () async {
      expect((await call('GET', '/v1/hello', origin: 'https://evil.example')).$1, 403);
      expect((await call('GET', '/v1/hello', host: 'evil.example')).$1, 403, reason: 'DNS rebinding');
      expect((await call('GET', '/v1/hello')).$1, 200);
      // Chrome sends no Origin on an extension's GETs, so those are allowed…
      expect((await call('GET', '/v1/hello', origin: null)).$1, 200);
      // …but they still need the token for the session.
      expect((await call('GET', '/v1/session', origin: null)).$1, 401);
      server.newPairingCode();
      expect(
        (await call('POST', '/v1/pair', origin: null, body: {'code': '1'})).$1,
        403,
        reason: 'POST needs an extension Origin',
      );
      expect((await call('POST', '/v1/pair', origin: 'https://evil.example', body: {'code': '1'})).$1, 403);
    });

    test('pairing only accepts JSON (HTML forms cannot send it)', () async {
      final code = server.newPairingCode();
      final req = await http.openUrl('POST', Uri.parse('http://127.0.0.1:${server.port}/v1/pair'));
      req.headers.set('origin', ext);
      req.headers.contentType = ContentType('text', 'plain');
      req.write(jsonEncode({'code': code}));
      expect((await req.close()).statusCode, 415);
    });

    test('pairing: needs the current code, single use, attempts limited', () async {
      expect((await call('POST', '/v1/pair', body: {'code': '123456'})).$1, 403, reason: 'no pairing started');
      final code = server.newPairingCode();
      expect((await call('POST', '/v1/pair', body: {'code': '000000'})).$1, 403);
      final ok = await call('POST', '/v1/pair', body: {'code': code, 'name': 'Chrome'});
      expect(ok.$1, 200);
      final token = ok.$2!['token'] as String;
      expect((await call('POST', '/v1/pair', body: {'code': code})).$1, 403, reason: 'code is single-use');
      expect((await store.list()).single.name, 'Chrome');
      expect((await store.list()).single.tokenHash, isNot(token), reason: 'only a hash is stored');

      server.newPairingCode();
      for (var i = 0; i < 5; i++) {
        await call('POST', '/v1/pair', body: {'code': 'nope'});
      }
      expect((await call('POST', '/v1/pair', body: {'code': 'nope'})).$1, 429);
    });

    test('the session is only given to a paired extension, and only when shared', () async {
      expect((await call('GET', '/v1/session')).$1, 401);
      final code = server.newPairingCode();
      final token = (await call('POST', '/v1/pair', body: {'code': code})).$2!['token'] as String;
      expect((await call('GET', '/v1/hello', token: token)).$2!['paired'], isTrue);
      expect((await call('GET', '/v1/session', token: token)).$2!['session'], isNull);
      session = {
        'template': 'Personal details',
        'fields': [
          {'id': 'p1', 'label': 'Name', 'value': 'Ramesh'},
        ],
      };
      final got = await call('GET', '/v1/session', token: token);
      expect((got.$2!['session'] as Map)['template'], 'Personal details');
      expect((await call('GET', '/v1/session', token: 'forged')).$1, 401);

      final pairing = (await store.list()).single;
      await store.revoke(pairing.id);
      expect((await call('GET', '/v1/session', token: token)).$1, 401, reason: 'revoked');
    });

    test('CORS preflight is answered only for extensions', () async {
      final (status, _) = await call('OPTIONS', '/v1/session');
      expect(status, 204);
      expect((await call('OPTIONS', '/v1/session', origin: 'https://site.example')).$1, 403);
    });
  });
}
