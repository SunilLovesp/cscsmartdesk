// Manages licenses through the server's admin API.
//
//   export SERVER_URL=https://license.example.com ADMIN_TOKEN=...
//   dart run bin/admin.dart create --plan pro --days 365 --devices 1 --licensee "Sharma CSC" --email a@b.in
//   dart run bin/admin.dart create --plan lifetime --devices 2 --licensee "Verma CSC"
//   dart run bin/admin.dart list
//   dart run bin/admin.dart renew <license-id> --days 365 [--plan premium]
//   dart run bin/admin.dart revoke <license-id>      (unrevoke to undo)
//   dart run bin/admin.dart devices <license-id> --max 3
//   dart run bin/admin.dart remove-device <license-id> <device-id>
//
// The license key is printed once, at creation. Only its hash is stored.
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final url = Platform.environment['SERVER_URL'];
  final token = Platform.environment['ADMIN_TOKEN'];
  if (url == null || token == null || args.isEmpty) {
    stderr.writeln(
      'Set SERVER_URL and ADMIN_TOKEN, then: create | list | renew | revoke | unrevoke | devices | remove-device',
    );
    exit(64);
  }
  String? opt(String name) {
    final i = args.indexOf('--$name');
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final positional = [
    for (var i = 1; i < args.length; i++)
      if (!args[i].startsWith('--') && !args[i - 1].startsWith('--')) args[i],
  ];
  final (method, path, body) = switch (args.first) {
    'list' => ('GET', '/admin/licenses', null),
    'create' => (
      'POST',
      '/admin/licenses',
      {
        'plan': opt('plan'),
        'days': int.tryParse(opt('days') ?? ''),
        'maxDevices': int.tryParse(opt('devices') ?? '1'),
        'licensee': opt('licensee') ?? '',
        'email': opt('email') ?? '',
        'note': opt('note') ?? '',
      },
    ),
    'renew' => (
      'POST',
      '/admin/licenses/${positional.first}/renew',
      {'days': int.tryParse(opt('days') ?? ''), 'plan': opt('plan')},
    ),
    'revoke' => ('POST', '/admin/licenses/${positional.first}/revoke', <String, Object?>{}),
    'unrevoke' => ('POST', '/admin/licenses/${positional.first}/unrevoke', <String, Object?>{}),
    'devices' => (
      'POST',
      '/admin/licenses/${positional.first}/devices',
      {'maxDevices': int.tryParse(opt('max') ?? '')},
    ),
    'remove-device' => ('POST', '/admin/licenses/${positional[0]}/devices', {'remove': positional[1]}),
    _ => throw ArgumentError('Unknown command ${args.first}'),
  };
  final client = HttpClient();
  try {
    final req = await client.openUrl(method, Uri.parse(url).resolve(path));
    req.headers
      ..set('authorization', 'Bearer $token')
      ..contentType = ContentType.json;
    if (body != null) req.write(jsonEncode(body));
    final res = await req.close();
    final text = await res.transform(utf8.decoder).join();
    final pretty = const JsonEncoder.withIndent('  ').convert(jsonDecode(text));
    (res.statusCode < 300 ? stdout : stderr).writeln(pretty);
    if (res.statusCode >= 300) exitCode = 1;
  } finally {
    client.close();
  }
}
