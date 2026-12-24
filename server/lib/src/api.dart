import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:license_protocol/license_protocol.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'license_service.dart';

/// Fixed-window limit per client address and minute.
class RateLimiter {
  RateLimiter({this.perMinute = 30, DateTime Function()? clock}) : _clock = clock ?? DateTime.now;
  final int perMinute;
  final DateTime Function() _clock;
  final _counts = <String, (int, int)>{};

  bool allow(String who) {
    final minute = _clock().millisecondsSinceEpoch ~/ 60000;
    final (m, n) = _counts[who] ?? (minute, 0);
    final next = m == minute ? n + 1 : 1;
    _counts[who] = (minute, next);
    if (_counts.length > 10000) _counts.removeWhere((_, v) => v.$1 != minute);
    return next <= perMinute;
  }
}

Response _json(Object body, [int status = 200]) => Response(
  status,
  body: jsonEncode(body),
  headers: {'content-type': 'application/json', 'cache-control': 'no-store'},
);

Response _fail(LicenseErrorCode code, [int status = 400]) =>
    _json({'error': code.name, 'message': code.message}, status);

bool _sameSecret(String a, String b) {
  final x = sha256.convert(utf8.encode(a)).bytes, y = sha256.convert(utf8.encode(b)).bytes;
  var diff = 0;
  for (var i = 0; i < x.length; i++) {
    diff |= x[i] ^ y[i];
  }
  return diff == 0;
}

/// The HTTP API. Public routes need a device signature; admin routes need
/// `Authorization: Bearer <ADMIN_TOKEN>`. Serve it behind HTTPS.
Handler licenseApi(
  LicenseService service, {
  required String adminToken,
  RateLimiter? limiter,

  /// Use X-Forwarded-For for rate limiting (only behind your own proxy).
  bool trustProxy = false,
}) {
  final limit = limiter ?? RateLimiter();
  final r = Router();

  /// Verifies the device signature and decodes the JSON body.
  Future<(String deviceKey, Map<String, dynamic> body)> device(Request req) async {
    final bytes = await req.read().expand((c) => c).toList();
    final String key;
    try {
      key = await verifyRequest(
        headers: req.headers,
        method: req.method,
        path: '/${req.url.path}',
        body: bytes,
        now: service.now,
      );
    } on TokenError catch (e) {
      throw LicenseFailure(LicenseErrorCode.parse(e.message), 401);
    }
    try {
      return (key, bytes.isEmpty ? <String, dynamic>{} : jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>);
    } on FormatException {
      throw const LicenseFailure(LicenseErrorCode.badRequest);
    }
  }

  String str(Map<String, dynamic> b, String k) => (b[k] as String?)?.trim() ?? '';

  r.get('/health', (Request _) => _json({'ok': true}));

  r.post('/v1/trial', (Request req) async {
    final (key, b) = await device(req);
    final token = await service.startTrial(
      deviceKey: key,
      deviceName: str(b, 'deviceName'),
      machine: str(b, 'machine'),
      appVersion: str(b, 'appVersion'),
    );
    return _json({'token': token});
  });

  r.post('/v1/activate', (Request req) async {
    final (key, b) = await device(req);
    final token = await service.activate(
      key: str(b, 'licenseKey'),
      deviceKey: key,
      deviceName: str(b, 'deviceName'),
      machine: str(b, 'machine'),
      appVersion: str(b, 'appVersion'),
    );
    return _json({'token': token});
  });

  r.post('/v1/validate', (Request req) async {
    final (key, b) = await device(req);
    return _json({
      'token': await service.validate(licenseId: str(b, 'licenseId'), deviceKey: key, appVersion: str(b, 'appVersion')),
    });
  });

  r.post('/v1/deactivate', (Request req) async {
    final (key, b) = await device(req);
    service.deactivate(licenseId: str(b, 'licenseId'), deviceKey: key);
    return _json({'ok': true});
  });

  // ---------------------------------------------------------------- admin

  Future<Map<String, dynamic>> adminBody(Request req) async {
    final auth = req.headers['authorization'] ?? '';
    if (adminToken.length < 32 || !auth.startsWith('Bearer ') || !_sameSecret(auth.substring(7), adminToken)) {
      throw const LicenseFailure(LicenseErrorCode.badSignature, 401);
    }
    final s = await req.readAsString();
    return s.isEmpty ? {} : jsonDecode(s) as Map<String, dynamic>;
  }

  r.get('/admin/licenses', (Request req) async {
    await adminBody(req);
    return _json(service.licenses());
  });

  r.post('/admin/licenses', (Request req) async {
    final b = await adminBody(req);
    final plan = LicensePlan.parse(b['plan'] as String?);
    if (plan == null || plan == LicensePlan.trial) throw const LicenseFailure(LicenseErrorCode.badRequest);
    try {
      final c = service.createLicense(
        plan: plan,
        days: b['days'] as int?,
        maxDevices: b['maxDevices'] as int? ?? 1,
        licensee: b['licensee'] as String? ?? '',
        email: b['email'] as String? ?? '',
        note: b['note'] as String? ?? '',
      );
      return _json({'id': c.id, 'licenseKey': c.key}, 201);
    } on ArgumentError catch (e) {
      return _json({'error': 'badRequest', 'message': '${e.message}'}, 400);
    }
  });

  r.post('/admin/licenses/<id>/renew', (Request req, String id) async {
    final b = await adminBody(req);
    service.renew(id, days: b['days'] as int? ?? 0, plan: LicensePlan.parse(b['plan'] as String?));
    return _json({'ok': true});
  });

  r.post('/admin/licenses/<id>/revoke', (Request req, String id) async {
    await adminBody(req);
    service.setRevoked(id, true);
    return _json({'ok': true});
  });

  r.post('/admin/licenses/<id>/unrevoke', (Request req, String id) async {
    await adminBody(req);
    service.setRevoked(id, false);
    return _json({'ok': true});
  });

  r.post('/admin/licenses/<id>/devices', (Request req, String id) async {
    final b = await adminBody(req);
    if (b['maxDevices'] is int) service.setMaxDevices(id, b['maxDevices'] as int);
    if (b['remove'] is String) service.removeDevice(id, b['remove'] as String);
    return _json({'ok': true});
  });

  return (Request req) async {
    final forwarded = trustProxy ? req.headers['x-forwarded-for']?.split(',').first.trim() : null;
    final info = req.context['shelf.io.connection_info'];
    final who = forwarded ?? (info is HttpConnectionInfo ? info.remoteAddress.address : 'local');
    if (!req.url.path.startsWith('admin') && !limit.allow(who)) return _fail(LicenseErrorCode.rateLimited, 429);
    try {
      return await r.call(req);
    } on LicenseFailure catch (f) {
      return _fail(f.code, f.status);
    } on Object catch (e, st) {
      stderr.writeln('${DateTime.now().toUtc().toIso8601String()} ${req.method} /${req.url.path} failed: $e\n$st');
      return _fail(LicenseErrorCode.serverError, 500);
    }
  };
}
