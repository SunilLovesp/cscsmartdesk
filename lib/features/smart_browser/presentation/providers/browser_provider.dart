import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/browser_url_policy.dart';
import '../../domain/models/browser_tab.dart';

/// State of the open page, fed by the web view's events. Kept while the
/// app runs, so coming back to the browser reopens the last page.
class BrowserController extends Notifier<BrowserTab> {
  @override
  BrowserTab build() => BrowserTab(url: BrowserUrls.home);

  void loadStarted(Uri? url) =>
      state = state.copyWith(url: url, title: url == null ? null : '', loading: true, progress: 0, clearError: true);

  void progressChanged(int progress) => state = state.copyWith(progress: progress.clamp(0, 100));

  void loadStopped(Uri? url) => state = state.copyWith(url: url, loading: false, progress: 100);

  void titleChanged(String? title) => state = state.copyWith(title: title ?? '');

  /// In-page navigation (history.pushState, #anchors) without a new load.
  void urlChanged(Uri? url) {
    if (url != null && url != state.url) state = state.copyWith(url: url);
  }

  void failed(BrowserLoadError error) => state = state.copyWith(loading: false, error: error);
}

final browserProvider = NotifierProvider<BrowserController, BrowserTab>(BrowserController.new);
