import 'package:cscsmartdesk/core/constants/app_constants.dart';
import 'package:cscsmartdesk/features/settings/data/settings_repository.dart';
import 'package:cscsmartdesk/features/settings/domain/app_settings.dart';
import 'package:cscsmartdesk/services/scanner/scanner_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults when nothing is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    expect(repo.load(), const AppSettings());
  });

  test('round-trips through JSON', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    const settings = AppSettings(
      themeMode: AppThemeMode.dark,
      lockOnStartup: true,
      preferredPrinterUrl: 'ipp://printer',
      preferredPrinterName: 'Counter Printer',
      scanColorMode: ScanColorMode.text,
    );
    await repo.save(settings);
    expect(repo.load(), settings);
  });

  test('corrupt data falls back to defaults instead of crashing', () async {
    SharedPreferences.setMockInitialValues({PrefKeys.appSettings: '{not json'});
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    expect(repo.load(), const AppSettings());
  });
}
