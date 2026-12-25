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
    this.blockAds = true,
    this.adBlockPaused = const {},
  });

  final HistoryRetention historyRetention;
  final bool showBookmarksBar;

  /// Ask for a place and name for each download (otherwise: Downloads).
  final bool askWhereToSave;

  /// Bring back the tabs from last time when SmartDesk starts.
  final bool restoreTabs;

  /// New tabs (and Home) show the SmartDesk start page; otherwise Google.
  final bool startPage;

  /// Block ad networks and hide ad slots (never on government sites).
  final bool blockAds;

  /// Sites where the operator paused ad blocking (a site that misbehaves).
  final Set<String> adBlockPaused;

  BrowserSettings copyWith({
    HistoryRetention? historyRetention,
    bool? showBookmarksBar,
    bool? askWhereToSave,
    bool? restoreTabs,
    bool? startPage,
    bool? blockAds,
    Set<String>? adBlockPaused,
  }) => BrowserSettings(
    historyRetention: historyRetention ?? this.historyRetention,
    showBookmarksBar: showBookmarksBar ?? this.showBookmarksBar,
    askWhereToSave: askWhereToSave ?? this.askWhereToSave,
    restoreTabs: restoreTabs ?? this.restoreTabs,
    startPage: startPage ?? this.startPage,
    blockAds: blockAds ?? this.blockAds,
    adBlockPaused: adBlockPaused ?? this.adBlockPaused,
  );

  Map<String, Object?> toJson() => {
    'historyRetention': historyRetention.name,
    'showBookmarksBar': showBookmarksBar,
    'askWhereToSave': askWhereToSave,
    'restoreTabs': restoreTabs,
    'startPage': startPage,
    'blockAds': blockAds,
    'adBlockPaused': adBlockPaused.toList()..sort(),
  };

  static BrowserSettings fromJson(Map<String, Object?> j) => BrowserSettings(
    historyRetention: HistoryRetention.parse(j['historyRetention'] as String?),
    showBookmarksBar: j['showBookmarksBar'] as bool? ?? true,
    askWhereToSave: j['askWhereToSave'] as bool? ?? false,
    restoreTabs: j['restoreTabs'] as bool? ?? true,
    startPage: j['startPage'] as bool? ?? true,
    blockAds: j['blockAds'] as bool? ?? true,
    adBlockPaused: {...?(j['adBlockPaused'] as List?)?.cast<String>()},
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

  Future<void> setBlockAds(bool value) => _save(state.copyWith(blockAds: value));

  /// Pauses (or resumes) ad blocking on [host].
  Future<void> setAdBlockPaused(String host, {required bool paused}) => _save(
    state.copyWith(adBlockPaused: paused ? {...state.adBlockPaused, host} : ({...state.adBlockPaused}..remove(host))),
  );
}

final browserSettingsProvider = NotifierProvider<BrowserSettingsController, BrowserSettings>(
  BrowserSettingsController.new,
);
