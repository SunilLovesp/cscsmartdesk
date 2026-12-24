import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../domain/models/browser_history.dart';

/// Smart Browser preferences.
@immutable
class BrowserSettings {
  const BrowserSettings({this.historyRetention = HistoryRetention.threeMonths, this.showBookmarksBar = true});

  final HistoryRetention historyRetention;
  final bool showBookmarksBar;

  BrowserSettings copyWith({HistoryRetention? historyRetention, bool? showBookmarksBar}) => BrowserSettings(
    historyRetention: historyRetention ?? this.historyRetention,
    showBookmarksBar: showBookmarksBar ?? this.showBookmarksBar,
  );

  Map<String, Object?> toJson() => {'historyRetention': historyRetention.name, 'showBookmarksBar': showBookmarksBar};

  static BrowserSettings fromJson(Map<String, Object?> j) => BrowserSettings(
    historyRetention: HistoryRetention.parse(j['historyRetention'] as String?),
    showBookmarksBar: j['showBookmarksBar'] as bool? ?? true,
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
}

final browserSettingsProvider = NotifierProvider<BrowserSettingsController, BrowserSettings>(
  BrowserSettingsController.new,
);
