import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../models/device_profile.dart';
import '../../security/secure_storage_service.dart';

/// Collects device details for the About screen, support and licensing.
///
/// [DeviceProfile.installId] is a random UUID created on first run and kept
/// in secure storage. Licensing should bind to it (plus the OS machine id as a
/// secondary signal) rather than to hardware serials.
class DeviceInfoService {
  DeviceInfoService(this._secure, [DeviceInfoPlugin? plugin]) : _plugin = plugin ?? DeviceInfoPlugin();

  final SecureStorageService _secure;
  final DeviceInfoPlugin _plugin;

  Future<DeviceProfile> load() async {
    final package = await PackageInfo.fromPlatform();
    final installId = await _installId();
    final info = await _plugin.deviceInfo;

    return switch (info) {
      final WindowsDeviceInfo i => DeviceProfile(
        installId: installId,
        machineId: i.deviceId,
        computerName: i.computerName,
        osName: i.productName,
        osVersion: i.displayVersion,
        appVersion: '${package.version}+${package.buildNumber}',
      ),
      final MacOsDeviceInfo i => DeviceProfile(
        installId: installId,
        machineId: i.systemGUID ?? '',
        computerName: i.computerName,
        osName: 'macOS',
        osVersion: '${i.majorVersion}.${i.minorVersion}.${i.patchVersion}',
        model: i.model,
        appVersion: '${package.version}+${package.buildNumber}',
      ),
      _ => DeviceProfile(
        installId: installId,
        machineId: '',
        computerName: '',
        osName: 'Unknown',
        osVersion: '',
        appVersion: '${package.version}+${package.buildNumber}',
      ),
    };
  }

  Future<String> _installId() async {
    final existing = await _secure.read(SecureKeys.installId);
    if (existing != null && existing.isNotEmpty) return existing;
    final id = const Uuid().v4();
    await _secure.write(SecureKeys.installId, id);
    return id;
  }
}

final deviceInfoServiceProvider = Provider<DeviceInfoService>(
  (ref) => DeviceInfoService(ref.watch(secureStorageProvider)),
);

final deviceProfileProvider = FutureProvider<DeviceProfile>((ref) => ref.watch(deviceInfoServiceProvider).load());
