import 'package:flutter/material.dart';

/// Brand palette: blue primary on white/neutral surfaces.
abstract final class AppPalette {
  // Blues
  static const blue50 = Color(0xFFEFF5FF);
  static const blue100 = Color(0xFFDBE7FE);
  static const blue200 = Color(0xFFBFD4FE);
  static const blue400 = Color(0xFF60A5FA);
  static const blue500 = Color(0xFF3B82F6);
  static const blue600 = Color(0xFF2563EB);
  static const blue700 = Color(0xFF1D4ED8);
  static const blue900 = Color(0xFF1E3A8A);

  // Neutrals (slate)
  static const white = Color(0xFFFFFFFF);
  static const neutral25 = Color(0xFFFAFBFD);
  static const neutral50 = Color(0xFFF5F7FA);
  static const neutral100 = Color(0xFFEDF1F6);
  static const neutral200 = Color(0xFFE2E8F0);
  static const neutral300 = Color(0xFFCBD5E1);
  static const neutral400 = Color(0xFF94A3B8);
  static const neutral500 = Color(0xFF64748B);
  static const neutral600 = Color(0xFF475569);
  static const neutral700 = Color(0xFF334155);
  static const neutral800 = Color(0xFF1E293B);
  static const neutral900 = Color(0xFF0F172A);

  // Dark surfaces (blue-tinted)
  static const dark950 = Color(0xFF0A101C);
  static const dark900 = Color(0xFF0F1726);
  static const dark850 = Color(0xFF141D2F);
  static const dark800 = Color(0xFF1A2438);
  static const dark700 = Color(0xFF243049);
  static const dark600 = Color(0xFF33405C);
}

/// Semantic status colours not covered by [ColorScheme].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.info,
    required this.infoContainer,
    required this.danger,
    required this.dangerContainer,
    required this.muted,
    required this.sidebar,
    required this.sidebarBorder,
  });

  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color info;
  final Color infoContainer;
  final Color danger;
  final Color dangerContainer;

  /// Secondary text (captions, hints, metadata).
  final Color muted;
  final Color sidebar;
  final Color sidebarBorder;

  static const light = AppColors(
    success: Color(0xFF15803D),
    successContainer: Color(0xFFDCFCE7),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF3C7),
    info: AppPalette.blue600,
    infoContainer: AppPalette.blue50,
    danger: Color(0xFFDC2626),
    dangerContainer: Color(0xFFFEE2E2),
    muted: AppPalette.neutral500,
    sidebar: AppPalette.white,
    sidebarBorder: AppPalette.neutral200,
  );

  static const dark = AppColors(
    success: Color(0xFF4ADE80),
    successContainer: Color(0xFF12301F),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF3A2A0B),
    info: AppPalette.blue400,
    infoContainer: Color(0xFF132544),
    danger: Color(0xFFF87171),
    dangerContainer: Color(0xFF3B1517),
    muted: AppPalette.neutral400,
    sidebar: AppPalette.dark900,
    sidebarBorder: AppPalette.dark700,
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      success: l(success, other.success),
      successContainer: l(successContainer, other.successContainer),
      warning: l(warning, other.warning),
      warningContainer: l(warningContainer, other.warningContainer),
      info: l(info, other.info),
      infoContainer: l(infoContainer, other.infoContainer),
      danger: l(danger, other.danger),
      dangerContainer: l(dangerContainer, other.dangerContainer),
      muted: l(muted, other.muted),
      sidebar: l(sidebar, other.sidebar),
      sidebarBorder: l(sidebarBorder, other.sidebarBorder),
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
