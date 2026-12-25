// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_preset.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ImagePreset _$ImagePresetFromJson(Map<String, dynamic> json) => _ImagePreset(
  id: json['id'] as String,
  portal: json['portal'] as String,
  name: json['name'] as String,
  kind: $enumDecodeNullable(_$PresetKindEnumMap, json['kind']) ?? PresetKind.photo,
  width: (json['width'] as num?)?.toDouble(),
  height: (json['height'] as num?)?.toDouble(),
  unit: $enumDecodeNullable(_$SizeUnitEnumMap, json['unit']) ?? SizeUnit.px,
  dpi: (json['dpi'] as num?)?.toInt() ?? 300,
  aspectWidth: (json['aspectWidth'] as num?)?.toDouble(),
  aspectHeight: (json['aspectHeight'] as num?)?.toDouble(),
  format: $enumDecodeNullable(_$OutputFormatEnumMap, json['format']) ?? OutputFormat.jpeg,
  maxKb: (json['maxKb'] as num?)?.toDouble(),
  minKb: (json['minKb'] as num?)?.toDouble(),
  jpegQuality: (json['jpegQuality'] as num?)?.toInt() ?? 90,
  backgroundColor: (json['backgroundColor'] as num?)?.toInt(),
  cropPosition: $enumDecodeNullable(_$CropPositionEnumMap, json['cropPosition']) ?? CropPosition.center,
  headMinPercent: (json['headMinPercent'] as num?)?.toDouble(),
  headMaxPercent: (json['headMaxPercent'] as num?)?.toDouble(),
  source: json['source'] as String?,
  lastVerified: json['lastVerified'] == null ? null : DateTime.parse(json['lastVerified'] as String),
  verifiedBy: json['verifiedBy'] as String?,
  notes: json['notes'] as String?,
  builtIn: json['builtIn'] as bool? ?? false,
  placeholder: json['placeholder'] as bool? ?? false,
);

Map<String, dynamic> _$ImagePresetToJson(_ImagePreset instance) => <String, dynamic>{
  'id': instance.id,
  'portal': instance.portal,
  'name': instance.name,
  'kind': _$PresetKindEnumMap[instance.kind]!,
  'width': instance.width,
  'height': instance.height,
  'unit': _$SizeUnitEnumMap[instance.unit]!,
  'dpi': instance.dpi,
  'aspectWidth': instance.aspectWidth,
  'aspectHeight': instance.aspectHeight,
  'format': _$OutputFormatEnumMap[instance.format]!,
  'maxKb': instance.maxKb,
  'minKb': instance.minKb,
  'jpegQuality': instance.jpegQuality,
  'backgroundColor': instance.backgroundColor,
  'cropPosition': _$CropPositionEnumMap[instance.cropPosition]!,
  'headMinPercent': instance.headMinPercent,
  'headMaxPercent': instance.headMaxPercent,
  'source': instance.source,
  'lastVerified': instance.lastVerified?.toIso8601String(),
  'verifiedBy': instance.verifiedBy,
  'notes': instance.notes,
  'builtIn': instance.builtIn,
  'placeholder': instance.placeholder,
};

const _$PresetKindEnumMap = {
  PresetKind.photo: 'photo',
  PresetKind.signature: 'signature',
  PresetKind.document: 'document',
  PresetKind.thumbImpression: 'thumbImpression',
};

const _$SizeUnitEnumMap = {SizeUnit.px: 'px', SizeUnit.mm: 'mm', SizeUnit.cm: 'cm', SizeUnit.inch: 'inch'};

const _$OutputFormatEnumMap = {OutputFormat.jpeg: 'jpeg', OutputFormat.png: 'png'};

const _$CropPositionEnumMap = {
  CropPosition.center: 'center',
  CropPosition.top: 'top',
  CropPosition.bottom: 'bottom',
  CropPosition.face: 'face',
};
