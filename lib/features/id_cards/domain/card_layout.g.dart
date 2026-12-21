// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_layout.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CardSheetSettings _$CardSheetSettingsFromJson(Map<String, dynamic> json) => _CardSheetSettings(
  cardsPerSheet: (json['cardsPerSheet'] as num?)?.toInt() ?? 1,
  customColumns: (json['customColumns'] as num?)?.toInt() ?? 2,
  customRows: (json['customRows'] as num?)?.toInt() ?? 3,
  arrangement: $enumDecodeNullable(_$CardArrangementEnumMap, json['arrangement']) ?? CardArrangement.sideBySide,
  marginMm: (json['marginMm'] as num?)?.toDouble() ?? 12,
  gapMm: (json['gapMm'] as num?)?.toDouble() ?? 6,
  pairGapMm: (json['pairGapMm'] as num?)?.toDouble() ?? 4,
  align: $enumDecodeNullable(_$SheetAlignEnumMap, json['align']) ?? SheetAlign.top,
  guides: $enumDecodeNullable(_$CutGuidesEnumMap, json['guides']) ?? CutGuides.lines,
  roundCorners: json['roundCorners'] as bool? ?? true,
);

Map<String, dynamic> _$CardSheetSettingsToJson(_CardSheetSettings instance) => <String, dynamic>{
  'cardsPerSheet': instance.cardsPerSheet,
  'customColumns': instance.customColumns,
  'customRows': instance.customRows,
  'arrangement': _$CardArrangementEnumMap[instance.arrangement]!,
  'marginMm': instance.marginMm,
  'gapMm': instance.gapMm,
  'pairGapMm': instance.pairGapMm,
  'align': _$SheetAlignEnumMap[instance.align]!,
  'guides': _$CutGuidesEnumMap[instance.guides]!,
  'roundCorners': instance.roundCorners,
};

const _$CardArrangementEnumMap = {
  CardArrangement.sideBySide: 'sideBySide',
  CardArrangement.stacked: 'stacked',
  CardArrangement.frontsOnly: 'frontsOnly',
  CardArrangement.duplex: 'duplex',
};

const _$SheetAlignEnumMap = {SheetAlign.top: 'top', SheetAlign.center: 'center'};

const _$CutGuidesEnumMap = {CutGuides.none: 'none', CutGuides.lines: 'lines', CutGuides.cropMarks: 'cropMarks'};

_PvcSettings _$PvcSettingsFromJson(Map<String, dynamic> json) => _PvcSettings(
  doubleSided: json['doubleSided'] as bool? ?? true,
  media: $enumDecodeNullable(_$PvcMediaEnumMap, json['media']) ?? PvcMedia.cardPage,
  trayXMm: (json['trayXMm'] as num?)?.toDouble() ?? 20,
  trayYMm: (json['trayYMm'] as num?)?.toDouble() ?? 20,
  rotateBack180: json['rotateBack180'] as bool? ?? false,
  bleedMm: (json['bleedMm'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$PvcSettingsToJson(_PvcSettings instance) => <String, dynamic>{
  'doubleSided': instance.doubleSided,
  'media': _$PvcMediaEnumMap[instance.media]!,
  'trayXMm': instance.trayXMm,
  'trayYMm': instance.trayYMm,
  'rotateBack180': instance.rotateBack180,
  'bleedMm': instance.bleedMm,
};

const _$PvcMediaEnumMap = {PvcMedia.cardPage: 'cardPage', PvcMedia.trayA4: 'trayA4'};

_CardLayout _$CardLayoutFromJson(Map<String, dynamic> json) => _CardLayout(
  id: json['id'] as String,
  name: json['name'] as String,
  target: $enumDecodeNullable(_$LayoutTargetEnumMap, json['target']) ?? LayoutTarget.a4,
  cardWidthMm: (json['cardWidthMm'] as num?)?.toDouble() ?? cr80WidthMm,
  cardHeightMm: (json['cardHeightMm'] as num?)?.toDouble() ?? cr80HeightMm,
  sheet: json['sheet'] == null
      ? const CardSheetSettings()
      : CardSheetSettings.fromJson(json['sheet'] as Map<String, dynamic>),
  pvc: json['pvc'] == null ? const PvcSettings() : PvcSettings.fromJson(json['pvc'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CardLayoutToJson(_CardLayout instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'target': _$LayoutTargetEnumMap[instance.target]!,
  'cardWidthMm': instance.cardWidthMm,
  'cardHeightMm': instance.cardHeightMm,
  'sheet': instance.sheet.toJson(),
  'pvc': instance.pvc.toJson(),
};

const _$LayoutTargetEnumMap = {LayoutTarget.a4: 'a4', LayoutTarget.pvc: 'pvc'};
