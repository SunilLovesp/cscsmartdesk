import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/app_settings.dart';

/// Persists [AppSettings] as one JSON blob in shared preferences.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;
  static final _log = Logger('SettingsRepository');

  AppSettings load() {
    final raw = _prefs.getString(PrefKeys.appSettings);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      // A corrupt or incompatible blob must not brick startup.
      _log.warning('Discarding unreadable settings', e);
      return const AppSettings();
    }
  }

  Future<void> save(AppSettings settings) => _prefs.setString(PrefKeys.appSettings, jsonEncode(settings.toJson()));
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);
