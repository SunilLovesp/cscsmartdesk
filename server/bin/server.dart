// Runs the license server.
//
// Environment:
//   SIGNING_KEY        base64 32-byte Ed25519 seed (from bin/keygen.dart) — secret
//   ADMIN_TOKEN        at least 32 characters, for /admin routes — secret
//   DATABASE           path of the SQLite file (default licenses.db)
//   PORT               default 8080
//   TRIAL_DAYS         default 14
//   OFFLINE_GRACE_DAYS default 7
//   TRUST_PROXY        "1" behind your own reverse proxy (rate limits by X-Forwarded-For)
//
// Serve it behind HTTPS (a reverse proxy or the hosting platform's TLS).
import 'dart:convert';
import 'dart:io';

import 'package:license_protocol/license_protocol.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:smartdesk_license_server/smartdesk_license_server.dart';
import 'package:sqlite3/sqlite3.dart';

Future<void> main() async {
  final env = Platform.environment;
  final seed = env['SIGNING_KEY'];
  final admin = env['ADMIN_TOKEN'] ?? '';
  if (seed == null || base64.decode(seed).length != 32) {
    stderr.writeln('SIGNING_KEY is missing or not 32 bytes (run bin/keygen.dart).');
    exit(64);
  }
  if (admin.length < 32) {
    stderr.writeln('ADMIN_TOKEN must be at least 32 characters.');
    exit(64);
  }
  final db = sqlite3.open(env['DATABASE'] ?? 'licenses.db')..execute('PRAGMA journal_mode = WAL');
  final service = LicenseService(
    db,
    await keyPairFromSeed(base64.decode(seed)),
    settings: ServerSettings(
      trialDays: int.tryParse(env['TRIAL_DAYS'] ?? '') ?? 14,
      offlineGrace: Duration(days: int.tryParse(env['OFFLINE_GRACE_DAYS'] ?? '') ?? 7),
    ),
  );
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(licenseApi(service, adminToken: admin, trustProxy: env['TRUST_PROXY'] == '1'));
  final server = await io.serve(handler, InternetAddress.anyIPv4, int.tryParse(env['PORT'] ?? '') ?? 8080);
  stdout.writeln('License server on port ${server.port}');
}
