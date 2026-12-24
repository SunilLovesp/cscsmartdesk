import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../services/scanner/scanner_service.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

enum AppThemeMode { system, light, dark }

/// How long temporary customer profiles are kept.
enum ReceiptFormat {
  thermal58('58 mm thermal'),
  thermal80('80 mm thermal'),
  a4('A4'),
  custom('Custom width');

  const ReceiptFormat(this.label);
  final String label;
}

enum ReceiptQr {
  none('No QR code'),
  upiBalance('UPI QR for the balance due'),
  summary('QR with receipt details');

  const ReceiptQr(this.label);
  final String label;
}

enum TempRetention {
  oneHour('1 hour', Duration(hours: 1)),
  fourHours('4 hours', Duration(hours: 4)),
  endOfDay('Until end of day', null),
  oneDay('24 hours', Duration(hours: 24));

  const TempRetention(this.label, this.duration);
  final String label;
  final Duration? duration;

  /// When a temporary profile created at [from] expires.
  DateTime expiryFrom(DateTime from) =>
      duration == null ? DateTime(from.year, from.month, from.day, 23, 59, 59) : from.add(duration!);
}

/// Non-sensitive user preferences. Secrets (PIN hash etc.) never go here —
/// they live in secure storage.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(AppThemeMode.system) AppThemeMode themeMode,

    /// Require the PIN (or device auth) when the app starts.
    @Default(false) bool lockOnStartup,

    /// Offer Touch ID / Windows Hello on the lock screen.
    @Default(true) bool allowDeviceAuth,

    /// Lock the app after this many minutes without keyboard or mouse use
    /// (needs a PIN); null = never.
    @Default(10) int? autoLockMinutes,

    /// Back up to this computer once a day, with the remembered password.
    @Default(false) bool autoBackupDaily,

    /// When set, "Quick print" skips the dialog and prints here.
    String? preferredPrinterUrl,
    String? preferredPrinterName,
    @Default(ScanColorMode.color) ScanColorMode scanColorMode,

    /// null = automatic (collapse on narrow windows); otherwise the user's choice.
    bool? sidebarCollapsed,

    // ---- Customer data privacy ----
    @Default(TempRetention.endOfDay) TempRetention tempRetention,

    /// Delete saved (non-temporary) profiles unused for this many days; null keeps them.
    int? deleteUnusedAfterDays,

    /// Customer data locks again after this many minutes without activity.
    @Default(5) int privacyLockMinutes,

    /// Clear copied sensitive values from the clipboard after this many seconds; null = never.
    @Default(60) int? clipboardClearSeconds,

    /// Allow the paired browser extension to read the active fill session.
    @Default(false) bool browserBridgeEnabled,

    /// Signs follow-up messages sent to customers, e.g. "Sharma CSC, Rohtak".
    /// Also the heading of receipts.
    @Default('') String centreName,

    // Receipts (v8).
    @Default('') String centreAddress,
    @Default('') String centrePhone,

    /// CSC ID / VLE ID printed on receipts.
    @Default('') String cscId,
    @Default('') String operatorName,
    @Default('R') String receiptPrefix,
    @Default('Thank you! Please keep this receipt.') String receiptFooter,
    @Default(ReceiptFormat.thermal80) ReceiptFormat receiptFormat,

    /// Paper width for [ReceiptFormat.custom], in millimetres.
    @Default(70.0) double customReceiptWidthMm,
    @Default(ReceiptQr.none) ReceiptQr receiptQr,

    /// UPI ID for the "pay the balance" QR code, e.g. name@bank.
    @Default('') String upiId,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, dynamic> json) => _$AppSettingsFromJson(json);
}
