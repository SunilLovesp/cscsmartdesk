import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_profile.freezed.dart';
part 'device_profile.g.dart';

/// Snapshot of the machine the app runs on. Shared by settings (About),
/// support diagnostics and, later, licensing.
@freezed
abstract class DeviceProfile with _$DeviceProfile {
  const factory DeviceProfile({
    required String installId,
    required String machineId,
    required String computerName,
    required String osName,
    required String osVersion,
    required String appVersion,
    String? model,
  }) = _DeviceProfile;

  factory DeviceProfile.fromJson(Map<String, dynamic> json) => _$DeviceProfileFromJson(json);
}
