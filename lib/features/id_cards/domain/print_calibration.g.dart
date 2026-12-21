// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'print_calibration.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PrintCalibration _$PrintCalibrationFromJson(Map<String, dynamic> json) => _PrintCalibration(
  printerName: json['printerName'] as String?,
  media: $enumDecodeNullable(_$CalibrationMediaEnumMap, json['media']) ?? CalibrationMedia.a4,
  scaleXPercent: (json['scaleXPercent'] as num?)?.toDouble() ?? 100,
  scaleYPercent: (json['scaleYPercent'] as num?)?.toDouble() ?? 100,
  offsetXMm: (json['offsetXMm'] as num?)?.toDouble() ?? 0,
  offsetYMm: (json['offsetYMm'] as num?)?.toDouble() ?? 0,
  backOffsetXMm: (json['backOffsetXMm'] as num?)?.toDouble() ?? 0,
  backOffsetYMm: (json['backOffsetYMm'] as num?)?.toDouble() ?? 0,
  updatedAt: json['updatedAt'] == null ? null : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$PrintCalibrationToJson(_PrintCalibration instance) => <String, dynamic>{
  'printerName': instance.printerName,
  'media': _$CalibrationMediaEnumMap[instance.media]!,
  'scaleXPercent': instance.scaleXPercent,
  'scaleYPercent': instance.scaleYPercent,
  'offsetXMm': instance.offsetXMm,
  'offsetYMm': instance.offsetYMm,
  'backOffsetXMm': instance.backOffsetXMm,
  'backOffsetYMm': instance.backOffsetYMm,
  'updatedAt': instance.updatedAt?.toIso8601String(),
};

const _$CalibrationMediaEnumMap = {CalibrationMedia.a4: 'a4', CalibrationMedia.pvc: 'pvc'};
