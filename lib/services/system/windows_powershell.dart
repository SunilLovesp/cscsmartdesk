import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Runs a PowerShell script on Windows.
///
/// Scripts are passed with `-EncodedCommand` (base64 UTF-16LE) so multi-line
/// scripts survive command-line quoting. Dynamic values (paths, names) must
/// be passed through [environment] and read as `$env:NAME` — never
/// interpolated into [script] — so they cannot inject commands.
Future<ProcessResult> runPowerShell(String script, {Map<String, String>? environment}) {
  return Process.run('powershell.exe', [
    '-NoProfile',
    '-NonInteractive',
    '-STA', // WIA and Shell COM objects require a single-threaded apartment.
    '-ExecutionPolicy',
    'Bypass',
    '-EncodedCommand',
    encodePowerShellCommand(script),
  ], environment: environment);
}

String encodePowerShellCommand(String script) {
  final bytes = Uint8List(script.codeUnits.length * 2);
  final view = ByteData.view(bytes.buffer);
  for (var i = 0; i < script.codeUnits.length; i++) {
    view.setUint16(i * 2, script.codeUnits[i], Endian.little);
  }
  return base64Encode(bytes);
}
