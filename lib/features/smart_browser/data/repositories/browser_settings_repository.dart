import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../domain/models/browser_history.dart';

/// Smart Browser preferences.
@immutable
class BrowserSettings {
  const BrowserSettings({
    this.historyRetention = HistoryRetention.threeMonths,
    this.showBookmarksBar = true,
    this.askWhereToSave = false,
    this.restoreTabs = true,
    this.startPage = true,
  });

  final HistoryRetention historyRetention;
  final bool showBookmarksBar;

  /// Ask for a place and name for each download (otherwise: Downloads).
  final bool askWhereToSave;

  /// Bring back the tabs from last time when SmartDesk starts.
  final bool restoreTabs;

  /// New tabs (and Home) show the SmartDesk start page; otherwise Google.
  final bool startPage;

  BrowserSettings copyWith({
    HistoryRetention? historyRetention,
    bool? showBookmarksBar,
    bool? askWhereToSave,
    bool? restoreTabs,
    bool? startPage,
  }) => BrowserSettings(
    historyRetention: historyRetention ?? this.historyRetention,
    showBookmarksBar: showBookmarksBar ?? this.showBookmarksBar,
    askWhereToSave: askWhereToSave ?? this.askWhereToSave,
    restoreTabs: restoreTabs ?? this.restoreTabs,
    startPage: startPage ?? this.startPage,
  );

  Map<String, Object?> toJson() => {
    'historyRetention': historyRetention.name,
    'showBookmarksBar': showBookmarksBar,
    'askWhereToSave': askWhereToSave,
    'restoreTabs': restoreTabs,
    'startPage': startPage,
  };

  static BrowserSettings fromJson(Map<String, Object?> j) => BrowserSettings(
    historyRetention: HistoryRetention.parse(j['historyRetention'] as String?),
    showBookmarksBar: j['showBookmarksBar'] as bool? ?? true,
    askWhereToSave: j['askWhereToSave'] as bool? ?? false,
    restoreTabs: j['restoreTabs'] as bool? ?? true,
    startPage: j['startPage'] as bool? ?? true,
  );
}

/// Kept in the app's preferences.
class BrowserSettingsController extends Notifier<BrowserSettings> {
  static const key = 'smartBrowser.settings';

  @override
  BrowserSettings build() {
    final raw = ref.read(sharedPreferencesProvider).getString(key);
    if (raw == null) return const BrowserSettings();
    try {
      return BrowserSettings.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
    } catch (_) {
      return const BrowserSettings();
    }
  }

  Future<void> _save(BrowserSettings s) async {
    state = s;
    await ref.read(sharedPreferencesProvider).setString(key, jsonEncode(s.toJson()));
  }

  Future<void> setHistoryRetention(HistoryRetention r) => _save(state.copyWith(historyRetention: r));

  Future<void> toggleBookmarksBar() => _save(state.copyWith(showBookmarksBar: !state.showBookmarksBar));

  Future<void> setAskWhereToSave(bool value) => _save(state.copyWith(askWhereToSave: value));

  Future<void> setRestoreTabs(bool value) => _save(state.copyWith(restoreTabs: value));

  Future<void> setStartPage(bool value) => _save(state.copyWith(startPage: value));
}

final browserSettingsProvider = NotifierProvider<BrowserSettingsController, BrowserSettings>(
  BrowserSettingsController.new,
);
