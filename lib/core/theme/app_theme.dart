import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

/// Desktop-oriented Material 3 theme with an explicit blue / white / neutral
/// palette. Uses each OS's system font (Segoe UI on Windows, SF Pro on
/// macOS), so text renders natively without bundling fonts.
///
/// Read [defaultTargetPlatform] at build time, so call these from `build`.
abstract final class AppTheme {
  static ThemeData light() => _build(_lightScheme, AppColors.light, AppPalette.neutral50);
  static ThemeData dark() => _build(_darkScheme, AppColors.dark, AppPalette.dark950);

  static final _lightScheme = ColorScheme.fromSeed(seedColor: AppPalette.blue600).copyWith(
    primary: AppPalette.blue600,
    onPrimary: AppPalette.white,
    primaryContainer: AppPalette.blue100,
    onPrimaryContainer: AppPalette.blue900,
    secondary: AppPalette.neutral600,
    secondaryContainer: AppPalette.neutral100,
    onSecondaryContainer: AppPalette.neutral800,
    surface: AppPalette.white,
    onSurface: AppPalette.neutral900,
    onSurfaceVariant: AppPalette.neutral500,
    surfaceContainerLowest: AppPalette.white,
    surfaceContainerLow: AppPalette.neutral25,
    surfaceContainer: AppPalette.neutral50,
    surfaceContainerHigh: AppPalette.neutral100,
    surfaceContainerHighest: AppPalette.neutral200,
    outline: AppPalette.neutral300,
    outlineVariant: AppPalette.neutral200,
    error: const Color(0xFFDC2626),
  );

  static final _darkScheme = ColorScheme.fromSeed(seedColor: AppPalette.blue600, brightness: Brightness.dark).copyWith(
    primary: AppPalette.blue500,
    onPrimary: AppPalette.white,
    primaryContainer: const Color(0xFF17305E),
    onPrimaryContainer: AppPalette.blue100,
    secondary: AppPalette.neutral300,
    secondaryContainer: AppPalette.dark700,
    onSecondaryContainer: AppPalette.neutral100,
    surface: AppPalette.dark850,
    onSurface: const Color(0xFFE6EDF7),
    onSurfaceVariant: AppPalette.neutral400,
    surfaceContainerLowest: AppPalette.dark950,
    surfaceContainerLow: AppPalette.dark900,
    surfaceContainer: AppPalette.dark850,
    surfaceContainerHigh: AppPalette.dark800,
    surfaceContainerHighest: AppPalette.dark700,
    outline: AppPalette.dark600,
    outlineVariant: AppPalette.dark700,
    error: const Color(0xFFF87171),
  );

  static TextTheme _textTheme(ColorScheme scheme, AppColors colors) {
    TextStyle s(double size, FontWeight weight, {double spacing = 0, double height = 1.35, Color? color}) => TextStyle(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      height: height,
      color: color ?? scheme.onSurface,
    );
    return TextTheme(
      displaySmall: s(30, FontWeight.w700, spacing: -0.6, height: 1.2),
      headlineMedium: s(26, FontWeight.w700, spacing: -0.5, height: 1.2),
      headlineSmall: s(22, FontWeight.w700, spacing: -0.3, height: 1.25),
      titleLarge: s(18, FontWeight.w600, spacing: -0.2),
      titleMedium: s(15, FontWeight.w600, spacing: -0.1),
      titleSmall: s(13.5, FontWeight.w600),
      bodyLarge: s(15, FontWeight.w400, height: 1.5),
      bodyMedium: s(14, FontWeight.w400, height: 1.45),
      bodySmall: s(12.5, FontWeight.w400, height: 1.4, color: colors.muted),
      labelLarge: s(14, FontWeight.w600),
      labelMedium: s(12.5, FontWeight.w600),
      labelSmall: s(11, FontWeight.w600, spacing: 0.4, color: colors.muted),
    );
  }

  static ThemeData _build(ColorScheme scheme, AppColors colors, Color background) {
    // Merge our scale over the platform typography so every style (including
    // those handed to component themes) carries the native font family:
    // Segoe UI on Windows, SF Pro on macOS.
    final typography = Typography.material2021(platform: defaultTargetPlatform);
    final platformText = scheme.brightness == Brightness.dark ? typography.white : typography.black;
    final text = platformText.merge(_textTheme(scheme, colors));
    final roundedMd = const RoundedRectangleBorder(borderRadius: AppRadius.mdAll);
    const buttonPadding = EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 14);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: scheme.brightness,
      textTheme: text,
      extensions: [colors],
      visualDensity: VisualDensity.standard,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      splashFactory: InkSparkle.constantTurbulenceSeedSplashFactory,
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant, size: 20),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: roundedMd, padding: buttonPadding, textStyle: text.labelLarge),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: roundedMd,
          padding: buttonPadding,
          textStyle: text.labelLarge,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: roundedMd, padding: buttonPadding, textStyle: text.labelLarge),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(shape: roundedMd, foregroundColor: scheme.onSurfaceVariant),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: roundedMd,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        hintStyle: text.bodyMedium?.copyWith(color: colors.muted),
      ),
      listTileTheme: ListTileThemeData(
        shape: roundedMd,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        iconColor: scheme.onSurfaceVariant,
        subtitleTextStyle: text.bodySmall,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        elevation: 8,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        elevation: 6,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        backgroundColor: scheme.brightness == Brightness.dark ? AppPalette.dark700 : AppPalette.neutral900,
        contentTextStyle: text.bodyMedium?.copyWith(color: AppPalette.white),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 400),
        decoration: BoxDecoration(
          color: scheme.brightness == Brightness.dark ? AppPalette.dark600 : AppPalette.neutral800,
          borderRadius: AppRadius.smAll,
        ),
        textStyle: text.bodySmall?.copyWith(color: AppPalette.white),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: const WidgetStatePropertyAll(false),
        radius: const Radius.circular(8),
        thickness: const WidgetStatePropertyAll(6),
        thumbColor: WidgetStatePropertyAll(scheme.outline.withValues(alpha: 0.6)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
