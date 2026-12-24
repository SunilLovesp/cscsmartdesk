import 'dart:convert';
import 'dart:io';

import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/license/data/license_controller.dart';
import 'package:cscsmartdesk/features/license/domain/entitlements.dart';
import 'package:cscsmartdesk/security/secure_storage_service.dart';
import 'package:cscsmartdesk/services/device/device_info_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:license_protocol/license_protocol.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:smartdesk_license_server/smartdesk_license_server.dart';
import 'package:sqlite3/sqlite3.dart';

import '../helpers/fakes.dart';

/// A license server on localhost with a controllable clock.
class LocalServer {
  LocalServer._(this.service, this.http, this.publicKey);
  final LicenseService service;
  final HttpServer http;
  final List<int> publicKey;
  static DateTime now = DateTime.now().toUtc();

  static Future<LocalServer> start() async {
    final seed = randomSeed();
    final service = LicenseService(sqlite3.openInMemory(), await keyPairFromSeed(seed), clock: () => now);
    final http = await io.serve(
      licenseApi(service, adminToken: 'x' * 40, limiter: RateLimiter(perMinute: 1000)),
      InternetAddress.loopbackIPv4,
      0,
    );
    return LocalServer._(service, http, base64.decode(await serverPublicKeyOf(seed)));
  }

  LicenseConfig get config =>
      LicenseConfig(serverUrl: Uri.parse('http://127.0.0.1:${http.port}/'), publicKey: publicKey);
}

/// One installation of the app: its credential store survives restarts.
class Install {
  Install(this.config, [InMemorySecureStorage? store]) : secure = store ?? InMemorySecureStorage();
  final LicenseConfig config;
  final InMemorySecureStorage secure;
  DateTime Function() clock = DateTime.now;

  Future<ProviderContainer> launch() async {
    final c = ProviderContainer(
      overrides: [
        licenseConfigProvider.overrideWithValue(config),
        secureStorageProvider.overrideWithValue(secure),
        deviceProfileProvider.overrideWith((_) async => throw UnimplementedError()),
      ],
    );
    c.read(licenseProvider.notifier).clock = clock;
    c.listen(licenseProvider, (_, _) {});
    // Let the stored license load and its first online check finish. That
    // check runs after `busy` clears; offline it can take seconds (Windows
    // takes about 2 s to refuse a connection to a closed local port).
    await c.read(licenseProvider.notifier).started.timeout(const Duration(seconds: 30));
    return c;
  }
}

void main() {
  late LocalServer server;
  setUp(() async {
    LocalServer.now = DateTime.now().toUtc();
    server = await LocalServer.start();
  });
  tearDown(() => server.http.close(force: true));

  group('status from a token', () {
    final now = DateTime.utc(2026, 12, 21);
    LicenseClaims claims({LicensePlan plan = LicensePlan.pro, DateTime? exp, DateTime? off}) => LicenseClaims(
      licenseId: 'L',
      plan: plan,
      devicePublicKey: 'k',
      issuedAt: now,
      refreshAfter: now,
      offlineUntil: off ?? now.add(const Duration(days: 7)),
      expiresAt: exp,
      maxDevices: 1,
    );
    test('active, trial, expired, offline too long, clock set back', () {
      expect(evaluateLicense(null, now: now), LicenseStatus.unlicensed);
      expect(evaluateLicense(claims(), now: now), LicenseStatus.active);
      expect(evaluateLicense(claims(plan: LicensePlan.trial), now: now), LicenseStatus.trial);
      expect(evaluateLicense(claims(exp: now), now: now), LicenseStatus.expired);
      expect(evaluateLicense(claims(), now: now.add(const Duration(days: 8))), LicenseStatus.needsCheck);
      expect(
        evaluateLicense(claims(), now: now, lastSeen: now.add(const Duration(days: 1))),
        LicenseStatus.clockProblem,
      );
      expect(evaluateLicense(claims(), now: now, lastSeen: now.add(const Duration(hours: 1))), LicenseStatus.active);
    });

    test('plans and what they open', () {
      expect(tierFor(AppSections.customers), LicenseTier.none);
      expect(tierFor(AppSections.backup), LicenseTier.none);
      expect(tierFor(AppSections.billing), LicenseTier.basic);
      expect(tierFor(AppSections.reports), LicenseTier.pro);
      expect(tierOf(LicensePlan.trial), LicenseTier.premium);
      expect(tierOf(LicensePlan.lifetime), LicenseTier.premium);
      expect(const LicenseState(status: LicenseStatus.notConfigured).allows(LicenseTier.premium), isTrue);
      expect(AppSections.all.every((s) => sectionTiers.containsKey(s.id)), isTrue, reason: 'every section is mapped');
    });
  });

  test('free trial, then restart: the stored token is trusted only with its signature and device', () async {
    final pc = Install(server.config);
    var c = await pc.launch();
    expect(c.read(licenseProvider).status, LicenseStatus.unlicensed);
    expect(await c.read(licenseProvider.notifier).startTrial(), isNull);
    expect(c.read(licenseProvider).status, LicenseStatus.trial);
    expect(c.read(licenseProvider).allows(LicenseTier.premium), isTrue);
    expect(c.read(licenseProvider).daysLeft(DateTime.now()), 13);
    c.dispose();

    c = await pc.launch();
    expect(c.read(licenseProvider).status, LicenseStatus.trial);
    expect(c.read(licenseProvider).lastCheckedAt, isNotNull);
    c.dispose();

    // The token copied to another computer (without its device key) is useless.
    final copy = Install(server.config)..secure.values[LicenseKeys.token] = pc.secure.values[LicenseKeys.token]!;
    c = await copy.launch();
    expect(c.read(licenseProvider).status, LicenseStatus.unlicensed);
    c.dispose();

    // An edited token is refused.
    final edited = pc.secure.values[LicenseKeys.token]!.replaceRange(10, 12, 'xx');
    final forged = Install(server.config, pc.secure)..secure.values[LicenseKeys.token] = edited;
    c = await forged.launch();
    expect(c.read(licenseProvider).status, LicenseStatus.unlicensed);
    c.dispose();
  });

  test('license key: activation, plan limits, renewal, deactivation, revocation', () async {
    final lic = server.service.createLicense(plan: LicensePlan.pro, days: 30, maxDevices: 1, licensee: 'Sharma CSC');
    final pc1 = Install(server.config), pc2 = Install(server.config);
    final c1 = await pc1.launch();
    expect(await c1.read(licenseProvider.notifier).activate('not a key'), contains('does not look like'));
    expect(await c1.read(licenseProvider.notifier).activate(lic.key), isNull);
    var s = c1.read(licenseProvider);
    expect((s.status, s.claims!.licensee, s.tier), (LicenseStatus.active, 'Sharma CSC', LicenseTier.pro));
    expect(s.allows(browserExtensionTier), isFalse);

    final c2 = await pc2.launch();
    expect(await c2.read(licenseProvider.notifier).activate(lic.key), LicenseErrorCode.deviceLimit.message);

    // Renewed and upgraded on the server: picked up by "Check now".
    server.service.renew(lic.id, days: 365, plan: LicensePlan.premium);
    expect(await c1.read(licenseProvider.notifier).refresh(), isNull);
    s = c1.read(licenseProvider);
    expect(s.claims!.plan, LicensePlan.premium);
    expect(s.daysLeft(DateTime.now()), greaterThan(390));

    // Deactivating frees the seat for the second computer.
    expect(await c1.read(licenseProvider.notifier).deactivate(), isNull);
    expect(c1.read(licenseProvider).status, LicenseStatus.deactivated);
    expect(pc1.secure.values.containsKey(LicenseKeys.token), isFalse);
    expect(await c2.read(licenseProvider.notifier).activate(lic.key), isNull);

    // Revoked on the server: the next check locks it.
    server.service.setRevoked(lic.id, true);
    await c2.read(licenseProvider.notifier).refresh();
    expect(c2.read(licenseProvider).status, LicenseStatus.revoked);
    expect(c2.read(licenseProvider).tier, LicenseTier.none);
    c1.dispose();
    c2.dispose();
  });

  test('offline grace: works offline for a week, then asks for an online check; clock set back is caught', () async {
    final lic = server.service.createLicense(plan: LicensePlan.basic, days: 365);
    final pc = Install(server.config);
    var c = await pc.launch();
    await c.read(licenseProvider.notifier).activate(lic.key);
    c.dispose();
    final port = server.http.port;
    await server.http.close(force: true); // offline from now on

    // As on Windows, where a closed local port takes about 2 s to refuse a
    // connection: something on the port drops each connection after 2.5 s.
    // The first check after start-up must still be waited for.
    final slow = await ServerSocket.bind(InternetAddress.loopbackIPv4, port);
    slow.listen((s) => Future<void>.delayed(const Duration(milliseconds: 2500), s.destroy));
    pc.clock = () => DateTime.now().add(const Duration(days: 6));
    c = await pc.launch();
    expect(c.read(licenseProvider).status, LicenseStatus.active, reason: 'within the grace period');
    expect(c.read(licenseProvider).message, contains('Offline'));
    c.dispose();
    await slow.close();

    pc.clock = () => DateTime.now().add(const Duration(days: 8));
    c = await pc.launch();
    expect(c.read(licenseProvider).status, LicenseStatus.needsCheck);
    expect(c.read(licenseProvider).tier, LicenseTier.none);
    c.dispose();

    // Setting the clock back to stay inside the grace period is noticed.
    pc.clock = DateTime.now;
    c = await pc.launch();
    expect(c.read(licenseProvider).status, LicenseStatus.clockProblem);
    c.dispose();
  });
}
