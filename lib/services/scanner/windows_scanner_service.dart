import 'dart:io';

import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

import '../../core/errors/app_exception.dart';
import '../system/windows_powershell.dart';
import 'scanner_service.dart';

/// Windows scanning through WIA (Windows Image Acquisition).
///
/// WIA ships with every Windows 10/11 install and covers practically every
/// scanner with a vendor driver, including document feeders. TWAIN was
/// considered, but it needs a 32/64-bit native data-source manager and FFI
/// bridge; WIA reaches the same devices without that.
///
/// The WIA scripting objects are driven through PowerShell. Values are
/// passed as environment variables, never interpolated into the script.
class WindowsScannerService implements ScannerService {
  WindowsScannerService(this._stagingDir);

  final Directory _stagingDir;
  static final _log = Logger('WindowsScannerService');

  static const _jpeg = '{B96B3CAE-0728-11D3-9D7B-0000F81EF32E}';

  // DeviceID <TAB> Name <TAB> document-handling capabilities (1 = feeder).
  static const _listScript = r'''
$ErrorActionPreference = 'Stop'
$dm = New-Object -ComObject WIA.DeviceManager
foreach ($info in $dm.DeviceInfos) {
  if ($info.Type -ne 1) { continue }
  $name = $info.Properties.Item('Name').Value
  $caps = 0
  try { $caps = $info.Connect().Properties.Item('3086').Value } catch {}
  [Console]::Out.WriteLine("$($info.DeviceID)`t$name`t$caps")
}
''';

  // Scans one flatbed page, or loops the feeder until it is empty.
  // WIA property ids: 3088 document handling select (1 feeder, 2 flatbed),
  // 3096 pages per transfer, 6146 intent, 6147/6148 resolution.
  // 0x80210003 = WIA_ERROR_PAPER_EMPTY.
  static const _scanScript = r'''
$ErrorActionPreference = 'Stop'
function SetProp($props, $id, $value) { try { $props.Item("$id").Value = $value } catch {} }
try {
  $dm = New-Object -ComObject WIA.DeviceManager
  $info = $null
  foreach ($i in $dm.DeviceInfos) { if ($i.DeviceID -eq $env:CSC_DEVICE) { $info = $i } }
  if ($null -eq $info) { [Console]::Error.WriteLine('Scanner not found. Is it switched on?'); exit 3 }
  $dev = $info.Connect()
  $feeder = $env:CSC_SOURCE -eq 'feeder'
  if ($feeder) { SetProp $dev.Properties 3088 1; SetProp $dev.Properties 3096 1 } else { SetProp $dev.Properties 3088 2 }
  $item = $dev.Items.Item(1)
  SetProp $item.Properties 6146 ([int]$env:CSC_INTENT)
  SetProp $item.Properties 6147 ([int]$env:CSC_DPI)
  SetProp $item.Properties 6148 ([int]$env:CSC_DPI)
  $n = 0
  while ($true) {
    try { $image = $item.Transfer($env:CSC_FORMAT) }
    catch {
      if ($feeder -and ($_.Exception.HResult -eq -2145320957 -or $n -gt 0)) { break }
      throw
    }
    $n++
    $path = Join-Path $env:CSC_OUT ('page_{0:D3}.jpg' -f $n)
    if (Test-Path $path) { Remove-Item $path }
    $image.SaveFile($path)
    [Console]::Out.WriteLine($path)
    if (-not $feeder -or $n -ge 500) { break }
  }
  if ($n -eq 0) { [Console]::Error.WriteLine('The feeder is empty.'); exit 4 }
  exit 0
} catch {
  [Console]::Error.WriteLine($_.Exception.Message)
  exit 1
}
''';

  // Fallback: the standard Windows scan dialog (choose device and settings).
  static const _dialogScript = r'''
$ErrorActionPreference = 'Stop'
try {
  $dialog = New-Object -ComObject WIA.CommonDialog
  $image = $dialog.ShowAcquireImage(1, [int]$env:CSC_INTENT, 131072, $env:CSC_FORMAT, $true, $true, $false)
  if ($null -eq $image) { exit 2 }
  $path = Join-Path $env:CSC_OUT 'page_001.jpg'
  if (Test-Path $path) { Remove-Item $path }
  $image.SaveFile($path)
  [Console]::Out.WriteLine($path)
  exit 0
} catch {
  [Console]::Error.WriteLine($_.Exception.Message)
  exit 1
}
''';

  @override
  ScanCapability get capability => ScanCapability.directAcquire;

  @override
  String get systemAppName => 'Windows Fax and Scan';

  @override
  Future<List<ScannerDevice>> devices() async {
    final r = await runPowerShell(_listScript);
    if (r.exitCode != 0) {
      _log.warning('WIA device list failed: ${r.stderr}');
      return const [];
    }
    return [
      for (final line in '${r.stdout}'.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty))
        if (line.split('\t') case [final id, final name, final caps])
          ScannerDevice(id: id, name: name, hasFeeder: ((int.tryParse(caps) ?? 0) & 1) != 0),
    ];
  }

  @override
  Future<List<String>> scan(ScanRequest r) async {
    // A fresh folder per job so pages never mix between scans.
    final out = await Directory(p.join(_stagingDir.path, 'job_${DateTime.now().millisecondsSinceEpoch}'))
        .create(recursive: true);
    final intent = switch (r.mode) {
      ScanColorMode.color => 1,
      ScanColorMode.grayscale => 2,
      ScanColorMode.text => 4,
    };
    final ProcessResult result;
    try {
      result = await runPowerShell(
        r.deviceId == null ? _dialogScript : _scanScript,
        environment: {
          'CSC_OUT': out.path,
          'CSC_FORMAT': _jpeg,
          'CSC_DEVICE': r.deviceId ?? '',
          'CSC_SOURCE': r.source.name,
          'CSC_INTENT': '$intent',
          'CSC_DPI': '${r.dpi}',
        },
      );
    } on ProcessException catch (e) {
      throw AppException('Could not start Windows scanning', cause: e);
    }
    final pages = [
      for (final l in '${result.stdout}'.split('\n').map((l) => l.trim()))
        if (l.isNotEmpty && File(l).existsSync()) l,
    ];
    switch (result.exitCode) {
      case 0:
        return pages;
      case 2:
        return const [];
      default:
        final message = '${result.stderr}'.trim();
        _log.warning('WIA scan failed (${result.exitCode}): $message');
        if (pages.isNotEmpty) return pages; // keep what was scanned before the error
        throw AppException(
          message.contains('0x80210015') || result.exitCode == 3
              ? 'No scanner found. Check that it is switched on and its driver is installed.'
              : message.isEmpty
              ? 'Scanning failed.'
              : message,
        );
    }
  }

  @override
  Future<void> openSystemScanApp() async {
    try {
      await Process.start('WFS.exe', const [], mode: ProcessStartMode.detached);
    } on ProcessException catch (e) {
      throw AppException('Windows Fax and Scan is not installed on this PC', cause: e);
    }
  }
}
