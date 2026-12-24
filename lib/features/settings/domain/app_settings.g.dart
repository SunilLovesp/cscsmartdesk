// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => _AppSettings(
  themeMode: $enumDecodeNullable(_$AppThemeModeEnumMap, json['themeMode']) ?? AppThemeMode.system,
  lockOnStartup: json['lockOnStartup'] as bool? ?? false,
  allowDeviceAuth: json['allowDeviceAuth'] as bool? ?? true,
  autoLockMinutes: (json['autoLockMinutes'] as num?)?.toInt() ?? 10,
  autoBackupDaily: json['autoBackupDaily'] as bool? ?? false,
  preferredPrinterUrl: json['preferredPrinterUrl'] as String?,
  preferredPrinterName: json['preferredPrinterName'] as String?,
  scanColorMode: $enumDecodeNullable(_$ScanColorModeEnumMap, json['scanColorMode']) ?? ScanColorMode.color,
  sidebarCollapsed: json['sidebarCollapsed'] as bool?,
  tempRetention: $enumDecodeNullable(_$TempRetentionEnumMap, json['tempRetention']) ?? TempRetention.endOfDay,
  deleteUnusedAfterDays: (json['deleteUnusedAfterDays'] as num?)?.toInt(),
  privacyLockMinutes: (json['privacyLockMinutes'] as num?)?.toInt() ?? 5,
  clipboardClearSeconds: (json['clipboardClearSeconds'] as num?)?.toInt() ?? 60,
  browserBridgeEnabled: json['browserBridgeEnabled'] as bool? ?? false,
  centreName: json['centreName'] as String? ?? '',
  centreAddress: json['centreAddress'] as String? ?? '',
  centrePhone: json['centrePhone'] as String? ?? '',
  cscId: json['cscId'] as String? ?? '',
  operatorName: json['operatorName'] as String? ?? '',
  receiptPrefix: json['receiptPrefix'] as String? ?? 'R',
  receiptFooter: json['receiptFooter'] as String? ?? 'Thank you! Please keep this receipt.',
  receiptFormat: $enumDecodeNullable(_$ReceiptFormatEnumMap, json['receiptFormat']) ?? ReceiptFormat.thermal80,
  customReceiptWidthMm: (json['customReceiptWidthMm'] as num?)?.toDouble() ?? 70.0,
  receiptQr: $enumDecodeNullable(_$ReceiptQrEnumMap, json['receiptQr']) ?? ReceiptQr.none,
  upiId: json['upiId'] as String? ?? '',
);

Map<String, dynamic> _$AppSettingsToJson(_AppSettings instance) => <String, dynamic>{
  'themeMode': _$AppThemeModeEnumMap[instance.themeMode]!,
  'lockOnStartup': instance.lockOnStartup,
  'allowDeviceAuth': instance.allowDeviceAuth,
  'autoLockMinutes': instance.autoLockMinutes,
  'autoBackupDaily': instance.autoBackupDaily,
  'preferredPrinterUrl': instance.preferredPrinterUrl,
  'preferredPrinterName': instance.preferredPrinterName,
  'scanColorMode': _$ScanColorModeEnumMap[instance.scanColorMode]!,
  'sidebarCollapsed': instance.sidebarCollapsed,
  'tempRetention': _$TempRetentionEnumMap[instance.tempRetention]!,
  'deleteUnusedAfterDays': instance.deleteUnusedAfterDays,
  'privacyLockMinutes': instance.privacyLockMinutes,
  'clipboardClearSeconds': instance.clipboardClearSeconds,
  'browserBridgeEnabled': instance.browserBridgeEnabled,
  'centreName': instance.centreName,
  'centreAddress': instance.centreAddress,
  'centrePhone': instance.centrePhone,
  'cscId': instance.cscId,
  'operatorName': instance.operatorName,
  'receiptPrefix': instance.receiptPrefix,
  'receiptFooter': instance.receiptFooter,
  'receiptFormat': _$ReceiptFormatEnumMap[instance.receiptFormat]!,
  'customReceiptWidthMm': instance.customReceiptWidthMm,
  'receiptQr': _$ReceiptQrEnumMap[instance.receiptQr]!,
  'upiId': instance.upiId,
};

const _$AppThemeModeEnumMap = {AppThemeMode.system: 'system', AppThemeMode.light: 'light', AppThemeMode.dark: 'dark'};

const _$ScanColorModeEnumMap = {
  ScanColorMode.color: 'color',
  ScanColorMode.grayscale: 'grayscale',
  ScanColorMode.text: 'text',
};

const _$TempRetentionEnumMap = {
  TempRetention.oneHour: 'oneHour',
  TempRetention.fourHours: 'fourHours',
  TempRetention.endOfDay: 'endOfDay',
  TempRetention.oneDay: 'oneDay',
};

const _$ReceiptFormatEnumMap = {
  ReceiptFormat.thermal58: 'thermal58',
  ReceiptFormat.thermal80: 'thermal80',
  ReceiptFormat.a4: 'a4',
  ReceiptFormat.custom: 'custom',
};

const _$ReceiptQrEnumMap = {ReceiptQr.none: 'none', ReceiptQr.upiBalance: 'upiBalance', ReceiptQr.summary: 'summary'};
