// Drives real Chrome with the companion extension against the real bridge.
// Skipped automatically when Node.js or Chrome is not installed.
@Tags(['e2e'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:cscsmartdesk/services/browser_bridge/bridge_server.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

const _chrome = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

bool _available() => File(_chrome).existsSync() && (Process.runSync('which', ['node']).exitCode == 0);

/// The extension talks to the first SmartDesk it finds on the bridge ports.
/// If a running copy of the app has its browser link on, the test cannot
/// own the first port, so it is skipped rather than pairing with the app.
Future<String?> _firstPortBusy() async {
  try {
    final probe = await ServerSocket.bind(InternetAddress.loopbackIPv4, BrowserBridgeServer.defaultPorts.first);
    await probe.close();
    return null;
  } on SocketException {
    return 'Port ${BrowserBridgeServer.defaultPorts.first} is in use (is SmartDesk running with the browser link on?)';
  }
}

void main() {
  test(
    'extension pairs, reads the session and fills a real page (Chrome)',
    () async {
      final busy = await _firstPortBusy();
      if (busy != null) {
        markTestSkipped(busy);
        return;
      }
      final server = BrowserBridgeServer(
        store: PairingStore(InMemorySecureStorage()),
        session: () => {
          'template': 'Personal details',
          'customer': 'RKS · …3210',
          'fields': [
            {
              'id': 'p1',
              'label': 'Applicant name',
              'value': 'Ramesh Kumar',
              'group': '',
              'selector': '#name',
              'sensitive': false,
            },
            {'id': 'p2', 'label': 'Gender', 'value': 'Male', 'group': '', 'selector': '#gender', 'sensitive': false},
            {'id': 'p3', 'label': 'Mobile', 'value': '9876543210', 'group': '', 'selector': '', 'sensitive': true},
          ],
        },
      );
      final port = await server.start();
      final code = server.newPairingCode();
      try {
        final node = await Process.start('node', ['tool/extension_tests/e2e.mjs', '$port', code]);
        final out = StringBuffer();
        node.stdout.transform(utf8.decoder).listen(out.write);
        node.stderr.transform(utf8.decoder).listen(out.write);
        final exit = await node.exitCode.timeout(const Duration(seconds: 90));
        // ignore: avoid_print
        print(out);
        expect(exit, 0, reason: '$out');
        expect('$out', contains('E2E PASSED'));
      } finally {
        await server.stop();
      }
    },
    skip: _available() ? false : 'Needs Node.js and Google Chrome',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
