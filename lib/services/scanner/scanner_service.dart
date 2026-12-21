import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/app_platform.dart';
import '../../core/providers/core_providers.dart';
import 'macos_scanner_service.dart';
import 'unsupported_scanner_service.dart';
import 'windows_scanner_service.dart';

enum ScanColorMode { color, grayscale, text }

enum ScanSource {
  flatbed('Flatbed'),
  feeder('Document feeder (ADF)');

  const ScanSource(this.label);
  final String label;
}

/// How a platform's scanner integration behaves, so the UI can explain it.
enum ScanCapability {
  /// The app talks to the scanner and receives the pages.
  directAcquire,

  /// The app opens the OS scanning app; the operator imports the result.
  externalApp,

  /// No scanner support on this platform.
  none,
}

class ScannerDevice {
  const ScannerDevice({required this.id, required this.name, this.hasFeeder});
  final String id;
  final String name;

  /// Null when not known before a session is opened (macOS).
  final bool? hasFeeder;
}

class ScanRequest {
  const ScanRequest({this.deviceId, this.source = ScanSource.flatbed, this.mode = ScanColorMode.color, this.dpi = 300});

  /// Null = let the operating system ask (Windows scan dialog).
  final String? deviceId;
  final ScanSource source;
  final ScanColorMode mode;
  final int dpi;
}

/// Platform-neutral scanner contract. Implementations live in their own
/// files so shared code never imports Windows- or macOS-only logic.
abstract interface class ScannerService {
  ScanCapability get capability;

  /// Name of the operating system's own scanning app (fallback).
  String get systemAppName;

  Future<List<ScannerDevice>> devices();

  /// Scans one page (flatbed) or every page in the feeder. Returns image
  /// file paths in page order; empty if the operator cancelled.
  Future<List<String>> scan(ScanRequest request);

  /// Opens the operating system's own scanning app.
  Future<void> openSystemScanApp();
}

final scannerServiceProvider = Provider<ScannerService>((ref) {
  final platform = ref.watch(appPlatformProvider);
  final dirs = ref.watch(appDirectoriesProvider);
  return switch (platform.current) {
    DesktopPlatform.windows => WindowsScannerService(dirs.scanStaging),
    DesktopPlatform.macos => MacOSScannerService(dirs.scanStaging),
    _ => UnsupportedScannerService(),
  };
});
