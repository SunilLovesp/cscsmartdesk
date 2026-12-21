import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:logging/logging.dart';

import '../../security/secure_storage_service.dart';

/// A browser that was paired with the app.
class PairedBrowser {
  const PairedBrowser({required this.id, required this.name, required this.tokenHash, required this.createdAt});

  factory PairedBrowser.fromJson(Map<String, dynamic> j) => PairedBrowser(
    id: j['id'] as String,
    name: j['name'] as String,
    tokenHash: j['tokenHash'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
  );

  final String id;
  final String name;

  /// SHA-256 of the access token; the token itself is never stored.
  final String tokenHash;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'tokenHash': tokenHash,
    'createdAt': createdAt.toIso8601String(),
  };
}

/// Paired browsers, kept in the OS credential store.
class PairingStore {
  PairingStore(this._secure);
  final SecureStorageService _secure;
  static const _key = 'bridge.pairings.v1';

  Future<List<PairedBrowser>> list() async {
    final raw = await _secure.read(_key);
    if (raw == null) return const [];
    return [for (final j in jsonDecode(raw) as List) PairedBrowser.fromJson(j as Map<String, dynamic>)];
  }

  Future<void> _write(List<PairedBrowser> all) => _secure.write(_key, jsonEncode([for (final p in all) p.toJson()]));

  /// Creates a pairing and returns its access token (shown to nobody; sent
  /// once to the extension).
  Future<String> add(String name) async {
    final token = _randomToken();
    final all = await list();
    await _write([
      ...all,
      PairedBrowser(id: _randomToken(8), name: name, tokenHash: hashToken(token), createdAt: DateTime.now()),
    ]);
    return token;
  }

  Future<bool> verify(String token) async {
    final h = hashToken(token);
    return (await list()).any((p) => _constantTimeEquals(p.tokenHash, h));
  }

  Future<void> revoke(String id) async => _write([
    for (final p in await list())
      if (p.id != id) p,
  ]);
  Future<void> revokeAll() => _secure.delete(_key);

  static String hashToken(String token) => sha256.convert(utf8.encode(token)).toString();

  static String _randomToken([int bytes = 32]) {
    final r = Random.secure();
    return base64Url.encode(List.generate(bytes, (_) => r.nextInt(256))).replaceAll('=', '');
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var d = 0;
    for (var i = 0; i < a.length; i++) {
      d |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return d == 0;
  }
}

/// Local HTTP bridge for the SmartDesk browser extension (Chrome / Edge).
///
/// Security model:
/// * listens on 127.0.0.1 only, so it is unreachable from the network;
/// * rejects requests whose Host is not 127.0.0.1/localhost:port, which
///   blocks DNS-rebinding attacks from web pages;
/// * refuses any request whose Origin is not a browser extension (web pages
///   are refused and never granted CORS); POSTs must carry an extension
///   Origin, and only token-protected GETs may arrive without one;
/// * pairing needs a 6-digit code shown in the app (valid 5 minutes, 5
///   attempts); afterwards the extension uses a random token, of which only
///   a hash is stored;
/// * exposes only the active fill session (never the customer database), and
///   only while the operator has chosen to share it.
///
/// It never receives data from the browser except pairing requests.
class BrowserBridgeServer {
  BrowserBridgeServer({required this.store, required this.session, this.ports = defaultPorts});

  static const defaultPorts = [47615, 47616, 47617, 47618, 47619];
  static const _codeLifetime = Duration(minutes: 5);
  static const _maxAttempts = 5;
  static final _log = Logger('BrowserBridge');

  final PairingStore store;

  /// Returns the shareable session, or null when there is none.
  final Map<String, Object?>? Function() session;
  final List<int> ports;

  HttpServer? _server;
  String? _code;
  DateTime? _codeExpires;
  int _attempts = 0;

  int? get port => _server?.port;
  bool get running => _server != null;

  Future<int> start() async {
    if (_server != null) return _server!.port;
    for (final p in ports) {
      try {
        _server = await HttpServer.bind(InternetAddress.loopbackIPv4, p);
        _server!.listen(_handle, onError: (Object e) => _log.warning('Bridge error', e));
        _log.info('Browser bridge on 127.0.0.1:$p');
        return p;
      } on SocketException {
        continue; // in use; try the next port
      }
    }
    throw const SocketException('No free port for the browser bridge');
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
    _code = null;
  }

  /// A new 6-digit pairing code, valid for 5 minutes.
  String newPairingCode() {
    _code = (Random.secure().nextInt(900000) + 100000).toString();
    _codeExpires = DateTime.now().add(_codeLifetime);
    _attempts = 0;
    return _code!;
  }

  void cancelPairing() => _code = null;

  static bool isExtensionOrigin(String? origin) =>
      origin != null && (origin.startsWith('chrome-extension://') || origin.startsWith('extension://'));

  Future<void> _handle(HttpRequest req) async {
    final res = req.response;
    res.headers
      ..set('Cache-Control', 'no-store')
      ..set('X-Content-Type-Options', 'nosniff');
    try {
      // 1. Host must be the loopback address we listen on (anti DNS-rebinding).
      final host = req.headers.value(HttpHeaders.hostHeader) ?? '';
      if (host != '127.0.0.1:${port!}' && host != 'localhost:$port') {
        return await _send(res, HttpStatus.forbidden, {'error': 'bad_host'});
      }
      // 2. Web pages always send an Origin on cross-site fetches and POSTs,
      //    so any request carrying a non-extension Origin is refused.
      //    Chrome sends *no* Origin on an extension's GET requests (verified
      //    in the end-to-end test), so GETs without one are allowed; a page
      //    can only make those via navigations/<img>, which can neither read
      //    the response nor send the access token. State-changing requests
      //    (POST) must carry an extension Origin.
      final origin = req.headers.value('origin');
      if (origin != null && !isExtensionOrigin(origin)) {
        return await _send(res, HttpStatus.forbidden, {'error': 'origin_not_allowed'});
      }
      if (origin == null && req.method != 'GET') {
        return await _send(res, HttpStatus.forbidden, {'error': 'origin_required'});
      }
      if (origin != null) {
        res.headers
          ..set('Access-Control-Allow-Origin', origin)
          ..set('Vary', 'Origin');
      }
      if (req.method == 'OPTIONS') {
        res.headers
          ..set('Access-Control-Allow-Methods', 'GET, POST')
          ..set('Access-Control-Allow-Headers', 'authorization, content-type')
          ..set('Access-Control-Allow-Private-Network', 'true');
        return await _send(res, HttpStatus.noContent, null);
      }

      final token = _bearer(req);
      final authorised = token != null && await store.verify(token);

      switch ((req.method, req.uri.path)) {
        case ('GET', '/v1/hello'):
          return await _send(res, HttpStatus.ok, {'app': 'CSC SmartDesk', 'protocol': 1, 'paired': authorised});
        case ('POST', '/v1/pair'):
          return await _pair(req, res);
        case ('GET', '/v1/session'):
          if (!authorised) return await _send(res, HttpStatus.unauthorized, {'error': 'not_paired'});
          final s = session();
          if (s == null) return await _send(res, HttpStatus.ok, {'session': null});
          return await _send(res, HttpStatus.ok, {'session': s});
        default:
          return await _send(res, HttpStatus.notFound, {'error': 'not_found'});
      }
    } catch (e, st) {
      _log.warning('Bridge request failed', e, st);
      return await _send(res, HttpStatus.internalServerError, {'error': 'internal'});
    }
  }

  Future<void> _pair(HttpRequest req, HttpResponse res) async {
    final code = _code;
    if (code == null || _codeExpires == null || DateTime.now().isAfter(_codeExpires!)) {
      return _send(res, HttpStatus.forbidden, {'error': 'no_pairing_in_progress'});
    }
    if (_attempts >= _maxAttempts) {
      _code = null;
      return _send(res, HttpStatus.tooManyRequests, {'error': 'too_many_attempts'});
    }
    // JSON only: plain HTML forms cannot send it, and scripted cross-site
    // requests with it need a CORS preflight, which pages do not get.
    if (req.headers.contentType?.mimeType != 'application/json') {
      return _send(res, HttpStatus.unsupportedMediaType, {'error': 'json_required'});
    }
    _attempts++;
    final body = await utf8.decoder.bind(req).join();
    if (body.length > 1024) return _send(res, HttpStatus.requestEntityTooLarge, {'error': 'too_large'});
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      return _send(res, HttpStatus.badRequest, {'error': 'bad_json'});
    }
    if (json['code'] != code) return _send(res, HttpStatus.forbidden, {'error': 'wrong_code'});
    _code = null; // single use
    final name = '${json['name'] ?? 'Browser'}'.trim();
    final token = await store.add(name.isEmpty ? 'Browser' : name.substring(0, min(name.length, 60)));
    return _send(res, HttpStatus.ok, {'token': token});
  }

  static String? _bearer(HttpRequest req) {
    final h = req.headers.value(HttpHeaders.authorizationHeader);
    if (h == null || !h.startsWith('Bearer ')) return null;
    return h.substring(7).trim();
  }

  static Future<void> _send(HttpResponse res, int status, Object? body) async {
    res.statusCode = status;
    if (body != null) {
      res.headers.contentType = ContentType.json;
      res.write(jsonEncode(body));
    }
    await res.close();
  }
}
