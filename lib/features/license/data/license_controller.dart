import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:license_protocol/license_protocol.dart';
import 'package:logging/logging.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../security/secure_storage_service.dart';
import '../../../services/device/device_info_service.dart';
import '../domain/entitlements.dart';

/// Build-time licensing settings (`--dart-define`). The public key is not a
/// secret: it only verifies tokens; only the server can sign them.
class LicenseConfig {
  const LicenseConfig({this.serverUrl, this.publicKey, this.purchaseUrl});

  factory LicenseConfig.fromEnvironment() {
    const url = String.fromEnvironment('LICENSE_SERVER_URL');
    const key = String.fromEnvironment('LICENSE_PUBLIC_KEY');
    const buy = String.fromEnvironment('LICENSE_PURCHASE_URL');
    return LicenseConfig(
      serverUrl: url.isEmpty ? null : Uri.parse(url),
      publicKey: key.isEmpty ? null : base64.decode(key),
      purchaseUrl: buy.isEmpty ? null : Uri.parse(buy),
    );
  }

  final Uri? serverUrl;
  final List<int>? publicKey;

  /// Where "Buy / renew" goes; payment itself happens there.
  final Uri? purchaseUrl;

  bool get configured => serverUrl != null && publicKey != null && publicKey!.length == 32;
}

final licenseConfigProvider = Provider<LicenseConfig>((ref) => LicenseConfig.fromEnvironment());

enum LicenseStatus {
  /// Development build without a license server: nothing is locked.
  notConfigured('Licensing not set up in this build'),
  unlicensed('Not activated'),
  trial('Free trial'),
  active('Active'),
  expired('Expired'),

  /// Offline longer than the grace period allows.
  needsCheck('Needs an online check'),

  /// The computer's clock was set back.
  clockProblem('Check the date and time'),
  revoked('Revoked'),

  /// This computer was deactivated (here or by support).
  deactivated('Deactivated on this computer');

  const LicenseStatus(this.label);
  final String label;
}

class LicenseState {
  const LicenseState({required this.status, this.claims, this.lastCheckedAt, this.message, this.busy = false});

  final LicenseStatus status;
  final LicenseClaims? claims;
  final DateTime? lastCheckedAt;

  /// The last problem reaching the server, for the License page.
  final String? message;
  final bool busy;

  LicenseTier get tier => switch (status) {
    LicenseStatus.notConfigured => LicenseTier.premium,
    LicenseStatus.trial || LicenseStatus.active => tierOf(claims!.plan),
    _ => LicenseTier.none,
  };

  bool allows(LicenseTier needed) => tier.covers(needed);

  /// Whole days until the license (or trial) ends; null if it never does.
  int? daysLeft(DateTime now) {
    final e = claims?.expiresAt;
    if (e == null) return null;
    return e.difference(now.toUtc()).inHours ~/ 24;
  }

  LicenseState copyWith({LicenseStatus? status, String? Function()? message, bool? busy, DateTime? lastCheckedAt}) =>
      LicenseState(
        status: status ?? this.status,
        claims: claims,
        lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
        message: message == null ? this.message : message(),
        busy: busy ?? this.busy,
      );
}

/// How long the clock may appear to go backwards (time-zone changes, small
/// corrections) before the license asks for an online check.
const clockTolerance = Duration(hours: 2);

/// The status a verified token gives at [now]. Pure, for testing.
LicenseStatus evaluateLicense(LicenseClaims? c, {required DateTime now, DateTime? lastSeen}) {
  if (c == null) return LicenseStatus.unlicensed;
  final t = now.toUtc();
  if (lastSeen != null && t.isBefore(lastSeen.toUtc().subtract(clockTolerance))) return LicenseStatus.clockProblem;
  if (c.expiredAt(t)) return LicenseStatus.expired;
  if (!t.isBefore(c.offlineUntil)) return LicenseStatus.needsCheck;
  return c.plan == LicensePlan.trial ? LicenseStatus.trial : LicenseStatus.active;
}

class LicenseServerError implements Exception {
  const LicenseServerError(this.code);
  final LicenseErrorCode code;
  @override
  String toString() => code.message;
}

class LicenseOffline implements Exception {
  const LicenseOffline([this.detail = '']);
  final String detail;
}

/// Talks to the license server; every request is signed by the device key.
class LicenseApiClient {
  LicenseApiClient(this.base);
  final Uri base;

  Future<Map<String, dynamic>> post(String path, Map<String, Object?> body, List<int> seed) async {
    final local = base.host == 'localhost' || base.host == '127.0.0.1';
    if (base.scheme != 'https' && !local) throw const LicenseOffline('The license server must use HTTPS');
    final bytes = utf8.encode(jsonEncode(body));
    final uri = base.resolve(path.substring(1));
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.postUrl(uri);
      final headers = await signRequest(seed: seed, method: 'POST', path: uri.path, body: bytes);
      headers.forEach(req.headers.set);
      req.headers.contentType = ContentType.json;
      req.add(bytes);
      final res = await req.close().timeout(const Duration(seconds: 20));
      final text = await res.transform(utf8.decoder).join();
      final Map<String, dynamic> json;
      try {
        json = jsonDecode(text) as Map<String, dynamic>;
      } on FormatException {
        throw const LicenseServerError(LicenseErrorCode.serverError);
      }
      if (res.statusCode >= 300) throw LicenseServerError(LicenseErrorCode.parse(json['error'] as String?));
      return json;
    } on SocketException catch (e) {
      throw LicenseOffline(e.message);
    } on TimeoutException {
      throw const LicenseOffline('timed out');
    } on HandshakeException catch (e) {
      throw LicenseOffline(e.message);
    } on HttpException catch (e) {
      throw LicenseOffline(e.message);
    } finally {
      client.close(force: true);
    }
  }
}

abstract final class LicenseKeys {
  static const token = 'license.token';
  static const deviceSeed = 'license.device_seed';
  static const lastSeen = 'license.last_seen';
  static const lastChecked = 'license.last_checked';
}

final _log = Logger('License');

/// The license of this installation: loads the stored token, keeps it fresh
/// with the server, and activates, starts trials and deactivates.
class LicenseController extends Notifier<LicenseState> {
  Timer? _timer;
  Completer<void> _started = Completer<void>();

  /// Completes when the start-up work is done: the stored license read and
  /// its first online check finished (or failed: offline). That check runs
  /// quietly, after `busy` has already cleared.
  Future<void> get started => _started.future;

  /// Results that arrive after the app closed this controller are dropped.
  void _set(LicenseState s) {
    if (ref.mounted) state = s;
  }

  /// Overridable for tests.
  DateTime Function() clock = DateTime.now;

  LicenseConfig get _config => ref.read(licenseConfigProvider);
  SecureStorageService get _secure => ref.read(secureStorageProvider);

  @override
  LicenseState build() {
    final config = ref.watch(licenseConfigProvider);
    _started = Completer<void>();
    if (!config.configured) {
      _started.complete();
      return const LicenseState(status: LicenseStatus.notConfigured);
    }
    ref.onDispose(() => _timer?.cancel());
    // Re-check every few hours while the app runs.
    _timer = Timer.periodic(const Duration(hours: 6), (_) => unawaited(refresh(quiet: true)));
    unawaited(Future.microtask(_load));
    return const LicenseState(status: LicenseStatus.unlicensed, busy: true);
  }

  Future<List<int>> _seed() async {
    final stored = await _secure.read(LicenseKeys.deviceSeed);
    if (stored != null) return base64.decode(stored);
    final k = await newDeviceKey();
    await _secure.write(LicenseKeys.deviceSeed, base64.encode(k.seed));
    return k.seed;
  }

  Future<String> devicePublicKeyNow() async => devicePublicKey(await _seed());

  /// Verifies a token: server signature and this device's key.
  Future<LicenseClaims?> _verified(String? token) async {
    if (token == null) return null;
    try {
      final c = await verifyToken(token, _config.publicKey!);
      if (c.devicePublicKey != await devicePublicKeyNow()) return null;
      return c;
    } on TokenError catch (e) {
      _log.warning('Stored license token rejected: $e');
      return null;
    }
  }

  Future<void> _apply(LicenseClaims? c, {String? message, DateTime? checked}) async {
    if (!ref.mounted) return;
    final now = clock().toUtc();
    final secure = _secure;
    final seenRaw = await secure.read(LicenseKeys.lastSeen);
    final seen = seenRaw == null ? null : DateTime.fromMillisecondsSinceEpoch(int.parse(seenRaw), isUtc: true);
    final status = evaluateLicense(c, now: now, lastSeen: checked != null ? null : seen);
    // Remember the latest time seen, so a clock set back is noticed.
    if (seen == null || now.isAfter(seen) || checked != null) {
      await secure.write(LicenseKeys.lastSeen, '${now.millisecondsSinceEpoch}');
    }
    if (checked != null) await secure.write(LicenseKeys.lastChecked, '${checked.millisecondsSinceEpoch}');
    final lastRaw = await secure.read(LicenseKeys.lastChecked);
    _set(
      LicenseState(
        status: status,
        claims: c,
        message: message,
        lastCheckedAt: lastRaw == null ? null : DateTime.fromMillisecondsSinceEpoch(int.parse(lastRaw)),
      ),
    );
  }

  Future<void> _load() async {
    final started = _started;
    try {
      final c = await _verified(await _secure.read(LicenseKeys.token));
      await _apply(c);
      if (c != null) await refresh(quiet: true);
    } catch (e, st) {
      _log.severe('Loading the license failed', e, st);
      _set(LicenseState(status: LicenseStatus.unlicensed, message: '$e'));
    } finally {
      if (!started.isCompleted) started.complete();
    }
  }

  Future<Map<String, Object?>> _deviceInfo() async {
    var name = '', machine = '';
    try {
      final p = await ref.read(deviceProfileProvider.future);
      name = p.computerName;
      machine = p.machineId.isEmpty ? '' : machineHash(p.machineId);
    } catch (_) {
      // Device details are optional.
    }
    var version = '';
    try {
      version = (await PackageInfo.fromPlatform()).version;
    } catch (_) {}
    return {'deviceName': name, 'machine': machine, 'appVersion': version};
  }

  /// Sends [path] and stores the token it returns.
  Future<void> _call(String path, Map<String, Object?> body) async {
    final seed = await _seed();
    final res = await LicenseApiClient(_config.serverUrl!).post(path, body, seed);
    final token = res['token'] as String;
    final c = await _verified(token);
    if (c == null) throw const LicenseServerError(LicenseErrorCode.badSignature);
    await _secure.write(LicenseKeys.token, token);
    await _apply(c, checked: clock());
  }

  Future<String?> _guard(Future<void> Function() action) async {
    _set(state.copyWith(busy: true));
    try {
      await action();
      return null;
    } on LicenseServerError catch (e) {
      if (ref.mounted) _set(state.copyWith(busy: false, message: () => e.code.message));
      return e.code.message;
    } on LicenseOffline {
      const m = 'Could not reach the license server. Check the internet connection.';
      if (ref.mounted) _set(state.copyWith(busy: false, message: () => m));
      return m;
    }
  }

  Future<String?> startTrial() => _guard(() async => _call('/v1/trial', await _deviceInfo()));

  Future<String?> activate(String key) async {
    if (!looksLikeLicenseKey(key)) return 'That does not look like a license key (CSCD-XXXXX-XXXXX-XXXXX-XXXXX).';
    return _guard(() async => _call('/v1/activate', {...await _deviceInfo(), 'licenseKey': key.trim()}));
  }

  /// Fetches the license as the server has it now (renewals, plan changes,
  /// revocation). Offline, the stored token keeps working until its grace
  /// period ends.
  Future<String?> refresh({bool quiet = false}) async {
    if (!ref.mounted) return null;
    final c = state.claims;
    final config = _config;
    final secure = _secure;
    if (!config.configured || c == null) return null;
    final seed = await _seed();
    final info = await _deviceInfo();
    if (!ref.mounted) return null;
    if (!quiet) state = state.copyWith(busy: true);
    try {
      final res = await LicenseApiClient(config.serverUrl!)
          .post('/v1/validate', {'licenseId': c.licenseId, 'appVersion': info['appVersion']}, seed);
      if (!ref.mounted) return null;
      final fresh = await _verified(res['token'] as String);
      if (fresh == null) throw const LicenseServerError(LicenseErrorCode.badSignature);
      await secure.write(LicenseKeys.token, res['token'] as String);
      await _apply(fresh, checked: clock());
      return null;
    } on LicenseServerError catch (e) {
      if (!ref.mounted) return e.code.message;
      if (e.code == LicenseErrorCode.revoked || e.code == LicenseErrorCode.deviceNotBound) {
        await secure.delete(LicenseKeys.token);
        _set(
          LicenseState(
            status: e.code == LicenseErrorCode.revoked ? LicenseStatus.revoked : LicenseStatus.deactivated,
            message: e.code.message,
          ),
        );
      } else {
        _set(state.copyWith(busy: false, message: () => e.code.message));
      }
      return e.code.message;
    } on LicenseOffline {
      // Keep working on the stored token within its offline grace period.
      if (ref.mounted) await _apply(state.claims, message: 'Offline: could not reach the license server');
      return 'Could not reach the license server.';
    }
  }

  /// Frees this computer's seat so the license can be used elsewhere.
  Future<String?> deactivate() async {
    final c = state.claims;
    if (c == null) return null;
    return _guard(() async {
      await LicenseApiClient(_config.serverUrl!).post('/v1/deactivate', {'licenseId': c.licenseId}, await _seed());
      await _secure.delete(LicenseKeys.token);
      _set(const LicenseState(status: LicenseStatus.deactivated));
    });
  }
}

final licenseProvider = NotifierProvider<LicenseController, LicenseState>(LicenseController.new);
