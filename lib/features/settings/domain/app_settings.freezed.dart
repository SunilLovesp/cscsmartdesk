// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppSettings {

 AppThemeMode get themeMode;/// Require the PIN (or device auth) when the app starts.
 bool get lockOnStartup;/// Offer Touch ID / Windows Hello on the lock screen.
 bool get allowDeviceAuth;/// Lock the app after this many minutes without keyboard or mouse use
/// (needs a PIN); null = never.
 int? get autoLockMinutes;/// Back up to this computer once a day, with the remembered password.
 bool get autoBackupDaily;/// When set, "Quick print" skips the dialog and prints here.
 String? get preferredPrinterUrl; String? get preferredPrinterName; ScanColorMode get scanColorMode;/// null = automatic (collapse on narrow windows); otherwise the user's choice.
 bool? get sidebarCollapsed; TempRetention get tempRetention;/// Delete saved (non-temporary) profiles unused for this many days; null keeps them.
 int? get deleteUnusedAfterDays;/// Customer data locks again after this many minutes without activity.
 int get privacyLockMinutes;/// Clear copied sensitive values from the clipboard after this many seconds; null = never.
 int? get clipboardClearSeconds;/// Allow the paired browser extension to read the active fill session.
 bool get browserBridgeEnabled;/// Signs follow-up messages sent to customers, e.g. "Sharma CSC, Rohtak".
/// Also the heading of receipts.
 String get centreName; String get centreAddress; String get centrePhone;/// CSC ID / VLE ID printed on receipts.
 String get cscId; String get operatorName; String get receiptPrefix; String get receiptFooter; ReceiptFormat get receiptFormat;/// Paper width for [ReceiptFormat.custom], in millimetres.
 double get customReceiptWidthMm; ReceiptQr get receiptQr;/// UPI ID for the "pay the balance" QR code, e.g. name@bank.
 String get upiId;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);

  /// Serializes this AppSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.lockOnStartup, _this.lockOnStartup) || other.lockOnStartup == _this.lockOnStartup)&&(identical(other.allowDeviceAuth, _this.allowDeviceAuth) || other.allowDeviceAuth == _this.allowDeviceAuth)&&(identical(other.autoLockMinutes, _this.autoLockMinutes) || other.autoLockMinutes == _this.autoLockMinutes)&&(identical(other.autoBackupDaily, _this.autoBackupDaily) || other.autoBackupDaily == _this.autoBackupDaily)&&(identical(other.preferredPrinterUrl, _this.preferredPrinterUrl) || other.preferredPrinterUrl == _this.preferredPrinterUrl)&&(identical(other.preferredPrinterName, _this.preferredPrinterName) || other.preferredPrinterName == _this.preferredPrinterName)&&(identical(other.scanColorMode, _this.scanColorMode) || other.scanColorMode == _this.scanColorMode)&&(identical(other.sidebarCollapsed, _this.sidebarCollapsed) || other.sidebarCollapsed == _this.sidebarCollapsed)&&(identical(other.tempRetention, _this.tempRetention) || other.tempRetention == _this.tempRetention)&&(identical(other.deleteUnusedAfterDays, _this.deleteUnusedAfterDays) || other.deleteUnusedAfterDays == _this.deleteUnusedAfterDays)&&(identical(other.privacyLockMinutes, _this.privacyLockMinutes) || other.privacyLockMinutes == _this.privacyLockMinutes)&&(identical(other.clipboardClearSeconds, _this.clipboardClearSeconds) || other.clipboardClearSeconds == _this.clipboardClearSeconds)&&(identical(other.browserBridgeEnabled, _this.browserBridgeEnabled) || other.browserBridgeEnabled == _this.browserBridgeEnabled)&&(identical(other.centreName, _this.centreName) || other.centreName == _this.centreName)&&(identical(other.centreAddress, _this.centreAddress) || other.centreAddress == _this.centreAddress)&&(identical(other.centrePhone, _this.centrePhone) || other.centrePhone == _this.centrePhone)&&(identical(other.cscId, _this.cscId) || other.cscId == _this.cscId)&&(identical(other.operatorName, _this.operatorName) || other.operatorName == _this.operatorName)&&(identical(other.receiptPrefix, _this.receiptPrefix) || other.receiptPrefix == _this.receiptPrefix)&&(identical(other.receiptFooter, _this.receiptFooter) || other.receiptFooter == _this.receiptFooter)&&(identical(other.receiptFormat, _this.receiptFormat) || other.receiptFormat == _this.receiptFormat)&&(identical(other.customReceiptWidthMm, _this.customReceiptWidthMm) || other.customReceiptWidthMm == _this.customReceiptWidthMm)&&(identical(other.receiptQr, _this.receiptQr) || other.receiptQr == _this.receiptQr)&&(identical(other.upiId, _this.upiId) || other.upiId == _this.upiId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hashAll([runtimeType,_this.themeMode,_this.lockOnStartup,_this.allowDeviceAuth,_this.autoLockMinutes,_this.autoBackupDaily,_this.preferredPrinterUrl,_this.preferredPrinterName,_this.scanColorMode,_this.sidebarCollapsed,_this.tempRetention,_this.deleteUnusedAfterDays,_this.privacyLockMinutes,_this.clipboardClearSeconds,_this.browserBridgeEnabled,_this.centreName,_this.centreAddress,_this.centrePhone,_this.cscId,_this.operatorName,_this.receiptPrefix,_this.receiptFooter,_this.receiptFormat,_this.customReceiptWidthMm,_this.receiptQr,_this.upiId]);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(themeMode: ${_this.themeMode}, lockOnStartup: ${_this.lockOnStartup}, allowDeviceAuth: ${_this.allowDeviceAuth}, autoLockMinutes: ${_this.autoLockMinutes}, autoBackupDaily: ${_this.autoBackupDaily}, preferredPrinterUrl: ${_this.preferredPrinterUrl}, preferredPrinterName: ${_this.preferredPrinterName}, scanColorMode: ${_this.scanColorMode}, sidebarCollapsed: ${_this.sidebarCollapsed}, tempRetention: ${_this.tempRetention}, deleteUnusedAfterDays: ${_this.deleteUnusedAfterDays}, privacyLockMinutes: ${_this.privacyLockMinutes}, clipboardClearSeconds: ${_this.clipboardClearSeconds}, browserBridgeEnabled: ${_this.browserBridgeEnabled}, centreName: ${_this.centreName}, centreAddress: ${_this.centreAddress}, centrePhone: ${_this.centrePhone}, cscId: ${_this.cscId}, operatorName: ${_this.operatorName}, receiptPrefix: ${_this.receiptPrefix}, receiptFooter: ${_this.receiptFooter}, receiptFormat: ${_this.receiptFormat}, customReceiptWidthMm: ${_this.customReceiptWidthMm}, receiptQr: ${_this.receiptQr}, upiId: ${_this.upiId})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 AppThemeMode themeMode, bool lockOnStartup, bool allowDeviceAuth, int? autoLockMinutes, bool autoBackupDaily, String? preferredPrinterUrl, String? preferredPrinterName, ScanColorMode scanColorMode, bool? sidebarCollapsed, TempRetention tempRetention, int? deleteUnusedAfterDays, int privacyLockMinutes, int? clipboardClearSeconds, bool browserBridgeEnabled, String centreName, String centreAddress, String centrePhone, String cscId, String operatorName, String receiptPrefix, String receiptFooter, ReceiptFormat receiptFormat, double customReceiptWidthMm, ReceiptQr receiptQr, String upiId
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeMode = null,Object? lockOnStartup = null,Object? allowDeviceAuth = null,Object? autoLockMinutes = freezed,Object? autoBackupDaily = null,Object? preferredPrinterUrl = freezed,Object? preferredPrinterName = freezed,Object? scanColorMode = null,Object? sidebarCollapsed = freezed,Object? tempRetention = null,Object? deleteUnusedAfterDays = freezed,Object? privacyLockMinutes = null,Object? clipboardClearSeconds = freezed,Object? browserBridgeEnabled = null,Object? centreName = null,Object? centreAddress = null,Object? centrePhone = null,Object? cscId = null,Object? operatorName = null,Object? receiptPrefix = null,Object? receiptFooter = null,Object? receiptFormat = null,Object? customReceiptWidthMm = null,Object? receiptQr = null,Object? upiId = null,}) {
  return _then(AppSettings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as AppThemeMode,lockOnStartup: null == lockOnStartup ? _self.lockOnStartup : lockOnStartup // ignore: cast_nullable_to_non_nullable
as bool,allowDeviceAuth: null == allowDeviceAuth ? _self.allowDeviceAuth : allowDeviceAuth // ignore: cast_nullable_to_non_nullable
as bool,autoLockMinutes: freezed == autoLockMinutes ? _self.autoLockMinutes : autoLockMinutes // ignore: cast_nullable_to_non_nullable
as int?,autoBackupDaily: null == autoBackupDaily ? _self.autoBackupDaily : autoBackupDaily // ignore: cast_nullable_to_non_nullable
as bool,preferredPrinterUrl: freezed == preferredPrinterUrl ? _self.preferredPrinterUrl : preferredPrinterUrl // ignore: cast_nullable_to_non_nullable
as String?,preferredPrinterName: freezed == preferredPrinterName ? _self.preferredPrinterName : preferredPrinterName // ignore: cast_nullable_to_non_nullable
as String?,scanColorMode: null == scanColorMode ? _self.scanColorMode : scanColorMode // ignore: cast_nullable_to_non_nullable
as ScanColorMode,sidebarCollapsed: freezed == sidebarCollapsed ? _self.sidebarCollapsed : sidebarCollapsed // ignore: cast_nullable_to_non_nullable
as bool?,tempRetention: null == tempRetention ? _self.tempRetention : tempRetention // ignore: cast_nullable_to_non_nullable
as TempRetention,deleteUnusedAfterDays: freezed == deleteUnusedAfterDays ? _self.deleteUnusedAfterDays : deleteUnusedAfterDays // ignore: cast_nullable_to_non_nullable
as int?,privacyLockMinutes: null == privacyLockMinutes ? _self.privacyLockMinutes : privacyLockMinutes // ignore: cast_nullable_to_non_nullable
as int,clipboardClearSeconds: freezed == clipboardClearSeconds ? _self.clipboardClearSeconds : clipboardClearSeconds // ignore: cast_nullable_to_non_nullable
as int?,browserBridgeEnabled: null == browserBridgeEnabled ? _self.browserBridgeEnabled : browserBridgeEnabled // ignore: cast_nullable_to_non_nullable
as bool,centreName: null == centreName ? _self.centreName : centreName // ignore: cast_nullable_to_non_nullable
as String,centreAddress: null == centreAddress ? _self.centreAddress : centreAddress // ignore: cast_nullable_to_non_nullable
as String,centrePhone: null == centrePhone ? _self.centrePhone : centrePhone // ignore: cast_nullable_to_non_nullable
as String,cscId: null == cscId ? _self.cscId : cscId // ignore: cast_nullable_to_non_nullable
as String,operatorName: null == operatorName ? _self.operatorName : operatorName // ignore: cast_nullable_to_non_nullable
as String,receiptPrefix: null == receiptPrefix ? _self.receiptPrefix : receiptPrefix // ignore: cast_nullable_to_non_nullable
as String,receiptFooter: null == receiptFooter ? _self.receiptFooter : receiptFooter // ignore: cast_nullable_to_non_nullable
as String,receiptFormat: null == receiptFormat ? _self.receiptFormat : receiptFormat // ignore: cast_nullable_to_non_nullable
as ReceiptFormat,customReceiptWidthMm: null == customReceiptWidthMm ? _self.customReceiptWidthMm : customReceiptWidthMm // ignore: cast_nullable_to_non_nullable
as double,receiptQr: null == receiptQr ? _self.receiptQr : receiptQr // ignore: cast_nullable_to_non_nullable
as ReceiptQr,upiId: null == upiId ? _self.upiId : upiId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppThemeMode themeMode,  bool lockOnStartup,  bool allowDeviceAuth,  int? autoLockMinutes,  bool autoBackupDaily,  String? preferredPrinterUrl,  String? preferredPrinterName,  ScanColorMode scanColorMode,  bool? sidebarCollapsed,  TempRetention tempRetention,  int? deleteUnusedAfterDays,  int privacyLockMinutes,  int? clipboardClearSeconds,  bool browserBridgeEnabled,  String centreName,  String centreAddress,  String centrePhone,  String cscId,  String operatorName,  String receiptPrefix,  String receiptFooter,  ReceiptFormat receiptFormat,  double customReceiptWidthMm,  ReceiptQr receiptQr,  String upiId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.themeMode,_that.lockOnStartup,_that.allowDeviceAuth,_that.autoLockMinutes,_that.autoBackupDaily,_that.preferredPrinterUrl,_that.preferredPrinterName,_that.scanColorMode,_that.sidebarCollapsed,_that.tempRetention,_that.deleteUnusedAfterDays,_that.privacyLockMinutes,_that.clipboardClearSeconds,_that.browserBridgeEnabled,_that.centreName,_that.centreAddress,_that.centrePhone,_that.cscId,_that.operatorName,_that.receiptPrefix,_that.receiptFooter,_that.receiptFormat,_that.customReceiptWidthMm,_that.receiptQr,_that.upiId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppThemeMode themeMode,  bool lockOnStartup,  bool allowDeviceAuth,  int? autoLockMinutes,  bool autoBackupDaily,  String? preferredPrinterUrl,  String? preferredPrinterName,  ScanColorMode scanColorMode,  bool? sidebarCollapsed,  TempRetention tempRetention,  int? deleteUnusedAfterDays,  int privacyLockMinutes,  int? clipboardClearSeconds,  bool browserBridgeEnabled,  String centreName,  String centreAddress,  String centrePhone,  String cscId,  String operatorName,  String receiptPrefix,  String receiptFooter,  ReceiptFormat receiptFormat,  double customReceiptWidthMm,  ReceiptQr receiptQr,  String upiId)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.themeMode,_that.lockOnStartup,_that.allowDeviceAuth,_that.autoLockMinutes,_that.autoBackupDaily,_that.preferredPrinterUrl,_that.preferredPrinterName,_that.scanColorMode,_that.sidebarCollapsed,_that.tempRetention,_that.deleteUnusedAfterDays,_that.privacyLockMinutes,_that.clipboardClearSeconds,_that.browserBridgeEnabled,_that.centreName,_that.centreAddress,_that.centrePhone,_that.cscId,_that.operatorName,_that.receiptPrefix,_that.receiptFooter,_that.receiptFormat,_that.customReceiptWidthMm,_that.receiptQr,_that.upiId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppThemeMode themeMode,  bool lockOnStartup,  bool allowDeviceAuth,  int? autoLockMinutes,  bool autoBackupDaily,  String? preferredPrinterUrl,  String? preferredPrinterName,  ScanColorMode scanColorMode,  bool? sidebarCollapsed,  TempRetention tempRetention,  int? deleteUnusedAfterDays,  int privacyLockMinutes,  int? clipboardClearSeconds,  bool browserBridgeEnabled,  String centreName,  String centreAddress,  String centrePhone,  String cscId,  String operatorName,  String receiptPrefix,  String receiptFooter,  ReceiptFormat receiptFormat,  double customReceiptWidthMm,  ReceiptQr receiptQr,  String upiId)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.themeMode,_that.lockOnStartup,_that.allowDeviceAuth,_that.autoLockMinutes,_that.autoBackupDaily,_that.preferredPrinterUrl,_that.preferredPrinterName,_that.scanColorMode,_that.sidebarCollapsed,_that.tempRetention,_that.deleteUnusedAfterDays,_that.privacyLockMinutes,_that.clipboardClearSeconds,_that.browserBridgeEnabled,_that.centreName,_that.centreAddress,_that.centrePhone,_that.cscId,_that.operatorName,_that.receiptPrefix,_that.receiptFooter,_that.receiptFormat,_that.customReceiptWidthMm,_that.receiptQr,_that.upiId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppSettings implements AppSettings {
  const _AppSettings({this.themeMode = AppThemeMode.system, this.lockOnStartup = false, this.allowDeviceAuth = true, this.autoLockMinutes = 10, this.autoBackupDaily = false, this.preferredPrinterUrl, this.preferredPrinterName, this.scanColorMode = ScanColorMode.color, this.sidebarCollapsed, this.tempRetention = TempRetention.endOfDay, this.deleteUnusedAfterDays, this.privacyLockMinutes = 5, this.clipboardClearSeconds = 60, this.browserBridgeEnabled = false, this.centreName = '', this.centreAddress = '', this.centrePhone = '', this.cscId = '', this.operatorName = '', this.receiptPrefix = 'R', this.receiptFooter = 'Thank you! Please keep this receipt.', this.receiptFormat = ReceiptFormat.thermal80, this.customReceiptWidthMm = 70.0, this.receiptQr = ReceiptQr.none, this.upiId = ''});
  factory _AppSettings.fromJson(Map<String, dynamic> json) => _$AppSettingsFromJson(json);

@override@JsonKey() final  AppThemeMode themeMode;
/// Require the PIN (or device auth) when the app starts.
@override@JsonKey() final  bool lockOnStartup;
/// Offer Touch ID / Windows Hello on the lock screen.
@override@JsonKey() final  bool allowDeviceAuth;
/// Lock the app after this many minutes without keyboard or mouse use
/// (needs a PIN); null = never.
@override@JsonKey() final  int? autoLockMinutes;
/// Back up to this computer once a day, with the remembered password.
@override@JsonKey() final  bool autoBackupDaily;
/// When set, "Quick print" skips the dialog and prints here.
@override final  String? preferredPrinterUrl;
@override final  String? preferredPrinterName;
@override@JsonKey() final  ScanColorMode scanColorMode;
/// null = automatic (collapse on narrow windows); otherwise the user's choice.
@override final  bool? sidebarCollapsed;
@override@JsonKey() final  TempRetention tempRetention;
/// Delete saved (non-temporary) profiles unused for this many days; null keeps them.
@override final  int? deleteUnusedAfterDays;
/// Customer data locks again after this many minutes without activity.
@override@JsonKey() final  int privacyLockMinutes;
/// Clear copied sensitive values from the clipboard after this many seconds; null = never.
@override@JsonKey() final  int? clipboardClearSeconds;
/// Allow the paired browser extension to read the active fill session.
@override@JsonKey() final  bool browserBridgeEnabled;
/// Signs follow-up messages sent to customers, e.g. "Sharma CSC, Rohtak".
/// Also the heading of receipts.
@override@JsonKey() final  String centreName;
@override@JsonKey() final  String centreAddress;
@override@JsonKey() final  String centrePhone;
/// CSC ID / VLE ID printed on receipts.
@override@JsonKey() final  String cscId;
@override@JsonKey() final  String operatorName;
@override@JsonKey() final  String receiptPrefix;
@override@JsonKey() final  String receiptFooter;
@override@JsonKey() final  ReceiptFormat receiptFormat;
/// Paper width for [ReceiptFormat.custom], in millimetres.
@override@JsonKey() final  double customReceiptWidthMm;
@override@JsonKey() final  ReceiptQr receiptQr;
/// UPI ID for the "pay the balance" QR code, e.g. name@bank.
@override@JsonKey() final  String upiId;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.lockOnStartup, lockOnStartup) || other.lockOnStartup == lockOnStartup)&&(identical(other.allowDeviceAuth, allowDeviceAuth) || other.allowDeviceAuth == allowDeviceAuth)&&(identical(other.autoLockMinutes, autoLockMinutes) || other.autoLockMinutes == autoLockMinutes)&&(identical(other.autoBackupDaily, autoBackupDaily) || other.autoBackupDaily == autoBackupDaily)&&(identical(other.preferredPrinterUrl, preferredPrinterUrl) || other.preferredPrinterUrl == preferredPrinterUrl)&&(identical(other.preferredPrinterName, preferredPrinterName) || other.preferredPrinterName == preferredPrinterName)&&(identical(other.scanColorMode, scanColorMode) || other.scanColorMode == scanColorMode)&&(identical(other.sidebarCollapsed, sidebarCollapsed) || other.sidebarCollapsed == sidebarCollapsed)&&(identical(other.tempRetention, tempRetention) || other.tempRetention == tempRetention)&&(identical(other.deleteUnusedAfterDays, deleteUnusedAfterDays) || other.deleteUnusedAfterDays == deleteUnusedAfterDays)&&(identical(other.privacyLockMinutes, privacyLockMinutes) || other.privacyLockMinutes == privacyLockMinutes)&&(identical(other.clipboardClearSeconds, clipboardClearSeconds) || other.clipboardClearSeconds == clipboardClearSeconds)&&(identical(other.browserBridgeEnabled, browserBridgeEnabled) || other.browserBridgeEnabled == browserBridgeEnabled)&&(identical(other.centreName, centreName) || other.centreName == centreName)&&(identical(other.centreAddress, centreAddress) || other.centreAddress == centreAddress)&&(identical(other.centrePhone, centrePhone) || other.centrePhone == centrePhone)&&(identical(other.cscId, cscId) || other.cscId == cscId)&&(identical(other.operatorName, operatorName) || other.operatorName == operatorName)&&(identical(other.receiptPrefix, receiptPrefix) || other.receiptPrefix == receiptPrefix)&&(identical(other.receiptFooter, receiptFooter) || other.receiptFooter == receiptFooter)&&(identical(other.receiptFormat, receiptFormat) || other.receiptFormat == receiptFormat)&&(identical(other.customReceiptWidthMm, customReceiptWidthMm) || other.customReceiptWidthMm == customReceiptWidthMm)&&(identical(other.receiptQr, receiptQr) || other.receiptQr == receiptQr)&&(identical(other.upiId, upiId) || other.upiId == upiId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,themeMode,lockOnStartup,allowDeviceAuth,autoLockMinutes,autoBackupDaily,preferredPrinterUrl,preferredPrinterName,scanColorMode,sidebarCollapsed,tempRetention,deleteUnusedAfterDays,privacyLockMinutes,clipboardClearSeconds,browserBridgeEnabled,centreName,centreAddress,centrePhone,cscId,operatorName,receiptPrefix,receiptFooter,receiptFormat,customReceiptWidthMm,receiptQr,upiId]);
}

@override
String toString() {
    return 'AppSettings(themeMode: $themeMode, lockOnStartup: $lockOnStartup, allowDeviceAuth: $allowDeviceAuth, autoLockMinutes: $autoLockMinutes, autoBackupDaily: $autoBackupDaily, preferredPrinterUrl: $preferredPrinterUrl, preferredPrinterName: $preferredPrinterName, scanColorMode: $scanColorMode, sidebarCollapsed: $sidebarCollapsed, tempRetention: $tempRetention, deleteUnusedAfterDays: $deleteUnusedAfterDays, privacyLockMinutes: $privacyLockMinutes, clipboardClearSeconds: $clipboardClearSeconds, browserBridgeEnabled: $browserBridgeEnabled, centreName: $centreName, centreAddress: $centreAddress, centrePhone: $centrePhone, cscId: $cscId, operatorName: $operatorName, receiptPrefix: $receiptPrefix, receiptFooter: $receiptFooter, receiptFormat: $receiptFormat, customReceiptWidthMm: $customReceiptWidthMm, receiptQr: $receiptQr, upiId: $upiId)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 AppThemeMode themeMode, bool lockOnStartup, bool allowDeviceAuth, int? autoLockMinutes, bool autoBackupDaily, String? preferredPrinterUrl, String? preferredPrinterName, ScanColorMode scanColorMode, bool? sidebarCollapsed, TempRetention tempRetention, int? deleteUnusedAfterDays, int privacyLockMinutes, int? clipboardClearSeconds, bool browserBridgeEnabled, String centreName, String centreAddress, String centrePhone, String cscId, String operatorName, String receiptPrefix, String receiptFooter, ReceiptFormat receiptFormat, double customReceiptWidthMm, ReceiptQr receiptQr, String upiId
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeMode = null,Object? lockOnStartup = null,Object? allowDeviceAuth = null,Object? autoLockMinutes = freezed,Object? autoBackupDaily = null,Object? preferredPrinterUrl = freezed,Object? preferredPrinterName = freezed,Object? scanColorMode = null,Object? sidebarCollapsed = freezed,Object? tempRetention = null,Object? deleteUnusedAfterDays = freezed,Object? privacyLockMinutes = null,Object? clipboardClearSeconds = freezed,Object? browserBridgeEnabled = null,Object? centreName = null,Object? centreAddress = null,Object? centrePhone = null,Object? cscId = null,Object? operatorName = null,Object? receiptPrefix = null,Object? receiptFooter = null,Object? receiptFormat = null,Object? customReceiptWidthMm = null,Object? receiptQr = null,Object? upiId = null,}) {
  return _then(_AppSettings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as AppThemeMode,lockOnStartup: null == lockOnStartup ? _self.lockOnStartup : lockOnStartup // ignore: cast_nullable_to_non_nullable
as bool,allowDeviceAuth: null == allowDeviceAuth ? _self.allowDeviceAuth : allowDeviceAuth // ignore: cast_nullable_to_non_nullable
as bool,autoLockMinutes: freezed == autoLockMinutes ? _self.autoLockMinutes : autoLockMinutes // ignore: cast_nullable_to_non_nullable
as int?,autoBackupDaily: null == autoBackupDaily ? _self.autoBackupDaily : autoBackupDaily // ignore: cast_nullable_to_non_nullable
as bool,preferredPrinterUrl: freezed == preferredPrinterUrl ? _self.preferredPrinterUrl : preferredPrinterUrl // ignore: cast_nullable_to_non_nullable
as String?,preferredPrinterName: freezed == preferredPrinterName ? _self.preferredPrinterName : preferredPrinterName // ignore: cast_nullable_to_non_nullable
as String?,scanColorMode: null == scanColorMode ? _self.scanColorMode : scanColorMode // ignore: cast_nullable_to_non_nullable
as ScanColorMode,sidebarCollapsed: freezed == sidebarCollapsed ? _self.sidebarCollapsed : sidebarCollapsed // ignore: cast_nullable_to_non_nullable
as bool?,tempRetention: null == tempRetention ? _self.tempRetention : tempRetention // ignore: cast_nullable_to_non_nullable
as TempRetention,deleteUnusedAfterDays: freezed == deleteUnusedAfterDays ? _self.deleteUnusedAfterDays : deleteUnusedAfterDays // ignore: cast_nullable_to_non_nullable
as int?,privacyLockMinutes: null == privacyLockMinutes ? _self.privacyLockMinutes : privacyLockMinutes // ignore: cast_nullable_to_non_nullable
as int,clipboardClearSeconds: freezed == clipboardClearSeconds ? _self.clipboardClearSeconds : clipboardClearSeconds // ignore: cast_nullable_to_non_nullable
as int?,browserBridgeEnabled: null == browserBridgeEnabled ? _self.browserBridgeEnabled : browserBridgeEnabled // ignore: cast_nullable_to_non_nullable
as bool,centreName: null == centreName ? _self.centreName : centreName // ignore: cast_nullable_to_non_nullable
as String,centreAddress: null == centreAddress ? _self.centreAddress : centreAddress // ignore: cast_nullable_to_non_nullable
as String,centrePhone: null == centrePhone ? _self.centrePhone : centrePhone // ignore: cast_nullable_to_non_nullable
as String,cscId: null == cscId ? _self.cscId : cscId // ignore: cast_nullable_to_non_nullable
as String,operatorName: null == operatorName ? _self.operatorName : operatorName // ignore: cast_nullable_to_non_nullable
as String,receiptPrefix: null == receiptPrefix ? _self.receiptPrefix : receiptPrefix // ignore: cast_nullable_to_non_nullable
as String,receiptFooter: null == receiptFooter ? _self.receiptFooter : receiptFooter // ignore: cast_nullable_to_non_nullable
as String,receiptFormat: null == receiptFormat ? _self.receiptFormat : receiptFormat // ignore: cast_nullable_to_non_nullable
as ReceiptFormat,customReceiptWidthMm: null == customReceiptWidthMm ? _self.customReceiptWidthMm : customReceiptWidthMm // ignore: cast_nullable_to_non_nullable
as double,receiptQr: null == receiptQr ? _self.receiptQr : receiptQr // ignore: cast_nullable_to_non_nullable
as ReceiptQr,upiId: null == upiId ? _self.upiId : upiId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
