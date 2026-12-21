import '../../core/errors/app_exception.dart';
import 'scanner_service.dart';

class UnsupportedScannerService implements ScannerService {
  @override
  ScanCapability get capability => ScanCapability.none;

  @override
  String get systemAppName => 'your scanning app';

  @override
  Future<List<ScannerDevice>> devices() async => const [];

  @override
  Future<List<String>> scan(ScanRequest request) => throw const UnsupportedPlatformException(
    'Scanning is not supported on this platform. Import scanned files instead.',
  );

  @override
  Future<void> openSystemScanApp() =>
      throw const UnsupportedPlatformException('Scanning is not supported on this platform.');
}
