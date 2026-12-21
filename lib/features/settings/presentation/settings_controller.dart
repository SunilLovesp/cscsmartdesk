import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/scanner/scanner_service.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }

  Future<void> setThemeMode(AppThemeMode mode) => _update(state.copyWith(themeMode: mode));
  Future<void> setLockOnStartup(bool value) => _update(state.copyWith(lockOnStartup: value));
  Future<void> setAllowDeviceAuth(bool value) => _update(state.copyWith(allowDeviceAuth: value));
  Future<void> setScanColorMode(ScanColorMode mode) => _update(state.copyWith(scanColorMode: mode));

  Future<void> setSidebarCollapsed(bool? value) => _update(state.copyWith(sidebarCollapsed: value));

  /// System → light → dark → system.
  Future<void> cycleThemeMode() =>
      setThemeMode(AppThemeMode.values[(state.themeMode.index + 1) % AppThemeMode.values.length]);

  Future<void> updateSettings(AppSettings Function(AppSettings) change) => _update(change(state));

  Future<void> setPreferredPrinter({String? url, String? name}) =>
      _update(state.copyWith(preferredPrinterUrl: url, preferredPrinterName: name));
}

final settingsControllerProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

final themeModeProvider = Provider<ThemeMode>((ref) {
  return switch (ref.watch(settingsControllerProvider.select((s) => s.themeMode))) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };
});
