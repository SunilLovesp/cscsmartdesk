import 'package:flutter/foundation.dart';

import 'browser_tab.dart';

/// A closed tab that can be opened again (⌘⇧T / Ctrl+Shift+T).
@immutable
class ClosedTab {
  const ClosedTab({required this.url, required this.title, required this.index});
  final Uri url;
  final String title;

  /// Where it was in the tab strip.
  final int index;
}

/// All open tabs, the one in front, and recently closed ones.
@immutable
class BrowserSession {
  const BrowserSession({
    required this.tabs,
    required this.activeId,
    this.closed = const [],
    this.restored = false,
    this.temporarySession = false,
  }) : assert(tabs.length > 0);

  /// In tab-strip order; never empty.
  final List<BrowserTab> tabs;
  final String activeId;

  /// Most recent last; kept for this run only.
  final List<ClosedTab> closed;

  /// True once the tabs saved last time have been brought back (or there
  /// were none). Web views are created only after that.
  final bool restored;

  /// While on, every new tab is private (serving a customer); ending it
  /// closes them all.
  final bool temporarySession;

  int get privateCount => tabs.where((t) => t.private).length;

  /// How many closed tabs are remembered.
  static const closedLimit = 10;

  int get activeIndex {
    final i = tabs.indexWhere((t) => t.id == activeId);
    return i < 0 ? 0 : i;
  }

  BrowserTab get active => tabs[activeIndex];

  BrowserTab? byId(String id) {
    for (final t in tabs) {
      if (t.id == id) return t;
    }
    return null;
  }

  BrowserSession copyWith({
    List<BrowserTab>? tabs,
    String? activeId,
    List<ClosedTab>? closed,
    bool? restored,
    bool? temporarySession,
  }) => BrowserSession(
    tabs: tabs ?? this.tabs,
    activeId: activeId ?? this.activeId,
    closed: closed ?? this.closed,
    restored: restored ?? this.restored,
    temporarySession: temporarySession ?? this.temporarySession,
  );
}
