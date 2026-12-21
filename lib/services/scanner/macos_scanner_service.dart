import 'dart:io';

import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

import '../../core/errors/app_exception.dart';
import 'scanner_service.dart';

/// macOS scanning through Apple's ImageCaptureCore (native code in
/// `macos/Runner/MainFlutterWindow.swift`, channel "cscsmartdesk/scanner").
/// Works with scanners macOS supports (USB, network/AirScan).
/// Image Capture remains available as a fallback.
class MacOSScannerService implements ScannerService {
  MacOSScannerService(this._stagingDir, {MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('cscsmartdesk/scanner');

  final Directory _stagingDir;
  final MethodChannel _channel;
  static final _log = Logger('MacOSScannerService');

  @override
  ScanCapability get capability => ScanCapability.directAcquire;

  @override
  String get systemAppName => 'Image Capture';

  @override
  Future<List<ScannerDevice>> devices() async {
    try {
      final list = await _channel.invokeListMethod<Map<Object?, Object?>>('listDevices') ?? const [];
      return [for (final d in list) ScannerDevice(id: '${d['id']}', name: '${d['name']}')];
    } on PlatformException catch (e) {
      _log.warning('Scanner discovery failed: ${e.message}');
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  @override
  Future<List<String>> scan(ScanRequest r) async {
    final out = await Directory(p.join(_stagingDir.path, 'job_${DateTime.now().millisecondsSinceEpoch}'))
        .create(recursive: true);
    try {
      final files = await _channel
          .invokeListMethod<String>('scan', {
            'id': r.deviceId,
            'source': r.source.name,
            'mode': r.mode.name,
            'dpi': r.dpi,
            'dir': out.path,
          })
          .timeout(const Duration(minutes: 10));
      return [
        for (final f in files ?? const <String>[])
          if (File(f).existsSync()) f,
      ]..sort();
    } on PlatformException catch (e) {
      throw AppException(e.message ?? 'Scanning failed', cause: e);
    } on MissingPluginException {
      throw const UnsupportedPlatformException('Direct scanning is not available in this build.');
    }
  }

  @override
  Future<void> openSystemScanApp() async {
    final result = await Process.run('/usr/bin/open', ['-b', 'com.apple.Image_Capture']);
    if (result.exitCode != 0) throw AppException('Could not open Image Capture', cause: result.stderr);
  }
}
