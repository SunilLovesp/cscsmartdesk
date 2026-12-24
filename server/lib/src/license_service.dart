import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:license_protocol/license_protocol.dart';
import 'package:sqlite3/sqlite3.dart';

/// A refusal the API turns into an error response.
class LicenseFailure implements Exception {
  const LicenseFailure(this.code, [this.status = 400]);
  final LicenseErrorCode code;
  final int status;
  @override
  String toString() => 'LicenseFailure(${code.name})';
}

class ServerSettings {
  const ServerSettings({
    this.trialDays = 14,
    this.offlineGrace = const Duration(days: 7),
    this.refreshEvery = const Duration(hours: 24),
  });

  final int trialDays;

  /// How long the app may work without reaching the server.
  final Duration offlineGrace;

  /// How often the app should re-validate.
  final Duration refreshEvery;
}

/// License records, device bindings and signed tokens.
///
/// License keys are stored only as hashes: a copy of the database does not
/// reveal usable keys. Every change is written to the `events` table.
class LicenseService {
  LicenseService(this.db, this._serverKey, {this.settings = const ServerSettings(), DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    _migrate();
  }

  final Database db;
  final SimpleKeyPair _serverKey;
  final ServerSettings settings;
  final DateTime Function() _clock;

  DateTime get now => _clock().toUtc();
  int get _nowMs => now.millisecondsSinceEpoch;

  void _migrate() {
    db.execute('''
CREATE TABLE IF NOT EXISTS licenses (
  id TEXT PRIMARY KEY,
  key_hash TEXT UNIQUE,
  key_hint TEXT NOT NULL DEFAULT '',
  plan TEXT NOT NULL,
  licensee TEXT NOT NULL DEFAULT '',
  email TEXT NOT NULL DEFAULT '',
  max_devices INTEGER NOT NULL,
  expires_at INTEGER,
  created_at INTEGER NOT NULL,
  revoked_at INTEGER,
  note TEXT NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS devices (
  license_id TEXT NOT NULL REFERENCES licenses(id),
  device_id TEXT NOT NULL,
  device_key TEXT NOT NULL,
  name TEXT NOT NULL DEFAULT '',
  machine_hash TEXT NOT NULL DEFAULT '',
  app_version TEXT NOT NULL DEFAULT '',
  activated_at INTEGER NOT NULL,
  last_seen_at INTEGER NOT NULL,
  removed_at INTEGER,
  PRIMARY KEY (license_id, device_id)
);
CREATE TABLE IF NOT EXISTS trials (
  machine_hash TEXT,
  device_id TEXT NOT NULL,
  license_id TEXT NOT NULL,
  created_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS trials_machine ON trials (machine_hash);
CREATE INDEX IF NOT EXISTS trials_device ON trials (device_id);
CREATE TABLE IF NOT EXISTS events (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  at INTEGER NOT NULL,
  license_id TEXT,
  device_id TEXT,
  action TEXT NOT NULL,
  detail TEXT NOT NULL DEFAULT ''
);
''');
  }

  void _event(String action, {String? license, String? device, String detail = ''}) => db.execute(
    'INSERT INTO events (at, license_id, device_id, action, detail) VALUES (?, ?, ?, ?, ?)',
    [_nowMs, license, device, action, detail],
  );

  static String _id(String prefix) {
    final r = Random.secure();
    return '$prefix-${List.generate(12, (_) => r.nextInt(36).toRadixString(36)).join()}';
  }

  Row? _license(String id) => db.select('SELECT * FROM licenses WHERE id = ?', [id]).firstOrNull;

  int _activeDevices(String licenseId) =>
      db.select('SELECT COUNT(*) AS n FROM devices WHERE license_id = ? AND removed_at IS NULL', [licenseId]).first['n']
          as int;

  Row? _device(String licenseId, String deviceId) => db.select(
    'SELECT * FROM devices WHERE license_id = ? AND device_id = ? AND removed_at IS NULL',
    [licenseId, deviceId],
  ).firstOrNull;

  void _bind(String licenseId, String deviceKey, {String name = '', String machine = '', String appVersion = ''}) {
    final id = deviceIdOf(deviceKey);
    db.execute(
      '''
INSERT INTO devices (license_id, device_id, device_key, name, machine_hash, app_version, activated_at, last_seen_at)
VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?7)
ON CONFLICT (license_id, device_id) DO UPDATE SET
  removed_at = NULL, name = excluded.name, machine_hash = excluded.machine_hash,
  app_version = excluded.app_version, last_seen_at = excluded.last_seen_at
''',
      [licenseId, id, deviceKey, name, machine, appVersion, _nowMs],
    );
  }

  /// The signed token for [deviceKey] on license row [l].
  Future<String> _token(Row l, String deviceKey) async {
    final t = now;
    final exp = l['expires_at'] as int?;
    return signToken(
      LicenseClaims(
        licenseId: l['id'] as String,
        plan: LicensePlan.parse(l['plan'] as String)!,
        devicePublicKey: deviceKey,
        issuedAt: t,
        refreshAfter: t.add(settings.refreshEvery),
        offlineUntil: t.add(settings.offlineGrace),
        expiresAt: exp == null ? null : DateTime.fromMillisecondsSinceEpoch(exp, isUtc: true),
        maxDevices: l['max_devices'] as int,
        licensee: l['licensee'] as String,
        keyHint: l['key_hint'] as String,
      ),
      _serverKey,
    );
  }

  void _checkUsable(Row l) {
    if (l['revoked_at'] != null) throw const LicenseFailure(LicenseErrorCode.revoked, 403);
    final exp = l['expires_at'] as int?;
    if (exp != null && exp <= _nowMs) throw const LicenseFailure(LicenseErrorCode.expired, 403);
  }

  // ---------------------------------------------------------------- app

  /// One free trial per device key and per machine.
  Future<String> startTrial({
    required String deviceKey,
    String deviceName = '',
    String machine = '',
    String appVersion = '',
  }) async {
    final deviceId = deviceIdOf(deviceKey);
    final previous = db.select(
      'SELECT license_id FROM trials WHERE device_id = ? OR (machine_hash = ? AND machine_hash <> \'\')',
      [deviceId, machine],
    ).firstOrNull;
    if (previous != null) {
      final l = _license(previous['license_id'] as String)!;
      // Same device asking again while the trial runs: give it its token.
      if (_device(l['id'] as String, deviceId) != null) {
        _checkUsable(l);
        return _token(l, deviceKey);
      }
      throw const LicenseFailure(LicenseErrorCode.trialUsed, 403);
    }
    final id = _id('trial');
    db.execute(
      'INSERT INTO licenses (id, plan, max_devices, expires_at, created_at, licensee) VALUES (?, ?, 1, ?, ?, ?)',
      [
        id,
        LicensePlan.trial.name,
        now.add(Duration(days: settings.trialDays)).millisecondsSinceEpoch,
        _nowMs,
        deviceName,
      ],
    );
    db.execute('INSERT INTO trials (machine_hash, device_id, license_id, created_at) VALUES (?, ?, ?, ?)', [
      machine,
      deviceId,
      id,
      _nowMs,
    ]);
    _bind(id, deviceKey, name: deviceName, machine: machine, appVersion: appVersion);
    _event('trial', license: id, device: deviceId);
    return _token(_license(id)!, deviceKey);
  }

  /// Binds this device to the license with [key] (if a seat is free).
  Future<String> activate({
    required String key,
    required String deviceKey,
    String deviceName = '',
    String machine = '',
    String appVersion = '',
  }) async {
    if (!looksLikeLicenseKey(key)) throw const LicenseFailure(LicenseErrorCode.invalidKey);
    final l = db.select('SELECT * FROM licenses WHERE key_hash = ?', [licenseKeyHash(key)]).firstOrNull;
    if (l == null) {
      _event('activate-unknown-key', detail: licenseKeyHint(key));
      throw const LicenseFailure(LicenseErrorCode.invalidKey, 404);
    }
    _checkUsable(l);
    final id = l['id'] as String;
    final deviceId = deviceIdOf(deviceKey);
    if (_device(id, deviceId) == null && _activeDevices(id) >= (l['max_devices'] as int)) {
      _event('activate-limit', license: id, device: deviceId);
      throw const LicenseFailure(LicenseErrorCode.deviceLimit, 409);
    }
    _bind(id, deviceKey, name: deviceName, machine: machine, appVersion: appVersion);
    _event('activate', license: id, device: deviceId, detail: deviceName);
    return _token(l, deviceKey);
  }

  /// A fresh token for a bound device, with the license as it is now
  /// (renewed, plan changed). Expired licenses still get a token, so the app
  /// can show the end date; revoked ones and removed devices do not.
  Future<String> validate({required String licenseId, required String deviceKey, String appVersion = ''}) async {
    final l = _license(licenseId);
    if (l == null) throw const LicenseFailure(LicenseErrorCode.invalidKey, 404);
    if (l['revoked_at'] != null) throw const LicenseFailure(LicenseErrorCode.revoked, 403);
    final deviceId = deviceIdOf(deviceKey);
    if (_device(licenseId, deviceId) == null) throw const LicenseFailure(LicenseErrorCode.deviceNotBound, 403);
    db.execute('UPDATE devices SET last_seen_at = ?, app_version = ? WHERE license_id = ? AND device_id = ?', [
      _nowMs,
      appVersion,
      licenseId,
      deviceId,
    ]);
    return _token(l, deviceKey);
  }

  /// Frees this device's seat.
  void deactivate({required String licenseId, required String deviceKey}) {
    final deviceId = deviceIdOf(deviceKey);
    if (_device(licenseId, deviceId) == null) throw const LicenseFailure(LicenseErrorCode.deviceNotBound, 403);
    db.execute('UPDATE devices SET removed_at = ? WHERE license_id = ? AND device_id = ?', [
      _nowMs,
      licenseId,
      deviceId,
    ]);
    _event('deactivate', license: licenseId, device: deviceId);
  }

  // -------------------------------------------------------------- admin

  /// Creates a license; returns the key (shown only now) and the id.
  ({String key, String id}) createLicense({
    required LicensePlan plan,
    int? days,
    int maxDevices = 1,
    String licensee = '',
    String email = '',
    String note = '',
  }) {
    if (plan == LicensePlan.trial) throw ArgumentError('Trials are started from the app');
    if (plan != LicensePlan.lifetime && (days == null || days <= 0)) throw ArgumentError('days is required');
    if (maxDevices < 1 || maxDevices > 50) throw ArgumentError('maxDevices must be 1–50');
    final key = newLicenseKey();
    final id = _id('lic');
    db.execute(
      'INSERT INTO licenses (id, key_hash, key_hint, plan, licensee, email, max_devices, expires_at, created_at, note) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        licenseKeyHash(key),
        licenseKeyHint(key),
        plan.name,
        licensee,
        email,
        maxDevices,
        plan == LicensePlan.lifetime ? null : now.add(Duration(days: days!)).millisecondsSinceEpoch,
        _nowMs,
        note,
      ],
    );
    _event('create', license: id, detail: '${plan.name} $maxDevices device(s)');
    return (key: key, id: id);
  }

  /// Extends from the later of today and the current end date.
  void renew(String id, {required int days, LicensePlan? plan}) {
    final l = _license(id) ?? (throw const LicenseFailure(LicenseErrorCode.invalidKey, 404));
    final current = l['expires_at'] as int?;
    final base = max(current ?? _nowMs, _nowMs);
    final newPlan = plan ?? LicensePlan.parse(l['plan'] as String)!;
    final until = newPlan == LicensePlan.lifetime ? null : base + Duration(days: days).inMilliseconds;
    db.execute('UPDATE licenses SET expires_at = ?, plan = ? WHERE id = ?', [until, newPlan.name, id]);
    _event('renew', license: id, detail: '${newPlan.name} +$days days');
  }

  void setRevoked(String id, bool revoked) {
    if (_license(id) == null) throw const LicenseFailure(LicenseErrorCode.invalidKey, 404);
    db.execute('UPDATE licenses SET revoked_at = ? WHERE id = ?', [revoked ? _nowMs : null, id]);
    _event(revoked ? 'revoke' : 'unrevoke', license: id);
  }

  void setMaxDevices(String id, int n) {
    db.execute('UPDATE licenses SET max_devices = ? WHERE id = ?', [n, id]);
    _event('max-devices', license: id, detail: '$n');
  }

  void removeDevice(String id, String deviceId) {
    db.execute('UPDATE devices SET removed_at = ? WHERE license_id = ? AND device_id = ?', [_nowMs, id, deviceId]);
    _event('remove-device', license: id, device: deviceId);
  }

  List<Map<String, Object?>> licenses() => [
    for (final l in db.select('SELECT * FROM licenses ORDER BY created_at DESC'))
      {
        ...{for (final c in l.keys) c: l[c]}..remove('key_hash'),
        'devices': [
          for (final d in db.select('SELECT * FROM devices WHERE license_id = ? ORDER BY activated_at', [l['id']]))
            {for (final c in d.keys) c: d[c]}..remove('device_key'),
        ],
      },
  ];

  String licensesJson() => const JsonEncoder.withIndent('  ').convert(licenses());
}
