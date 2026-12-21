// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DeviceProfile _$DeviceProfileFromJson(Map<String, dynamic> json) => _DeviceProfile(
  installId: json['installId'] as String,
  machineId: json['machineId'] as String,
  computerName: json['computerName'] as String,
  osName: json['osName'] as String,
  osVersion: json['osVersion'] as String,
  appVersion: json['appVersion'] as String,
  model: json['model'] as String?,
);

Map<String, dynamic> _$DeviceProfileToJson(_DeviceProfile instance) => <String, dynamic>{
  'installId': instance.installId,
  'machineId': instance.machineId,
  'computerName': instance.computerName,
  'osName': instance.osName,
  'osVersion': instance.osVersion,
  'appVersion': instance.appVersion,
  'model': instance.model,
};
