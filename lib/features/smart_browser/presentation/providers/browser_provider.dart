import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/address_input.dart';
import '../../domain/browser_url_policy.dart';
import '../../domain/models/browser_tab.dart';

/// What the toolbar asks of the page on screen. Implemented over the web
/// view's controller; a fake in tests.
abstract interface class PageCommands {
  Future<void> load(Uri url);
  Future<void> goBack();
  Future<void> goForward();
  Future<void> reload();
  Future<void> stopLoading();

  /// Gives keyboard focus back to SmartDesk (from the native web view),
  /// so the address bar can take it.
  Future<void> releaseFocus();
}

/// State of the open page, fed by the web view's events, plus the
/// toolbar's commands. Kept while the app runs, so coming back to the
/// browser reopens the last page.
class BrowserController extends Notifier<BrowserTab> {
  PageCommands? _commands;

  @override
  BrowserTab build() => BrowserTab(url: BrowserUrls.home);

  /// The web view on screen registers itself (and unregisters on dispose).
  void attach(PageCommands commands) => _commands = commands;
  void detach(PageCommands commands) {
    if (identical(_commands, commands)) _commands = null;
  }

  // Events from the web view.

  void loadStarted(Uri? url) => state = state.copyWith(
    url: url,
    title: url == null ? null : '',
    loading: true,
    progress: 0,
    clearError: true,
    clearFavicon: url != null && url.host != state.url.host,
  );

  void progressChanged(int progress) => state = state.copyWith(progress: progress.clamp(0, 100));

  void loadStopped(Uri? url) => state = state.copyWith(url: url, loading: false, progress: 100);

  void titleChanged(String? title) => state = state.copyWith(title: title ?? '');

  /// In-page navigation (history.pushState, #anchors) without a new load.
  void urlChanged(Uri? url) {
    if (url != null && url != state.url) state = state.copyWith(url: url);
  }

  void historyChanged({required bool canGoBack, required bool canGoForward}) {
    if (canGoBack != state.canGoBack || canGoForward != state.canGoForward) {
      state = state.copyWith(canGoBack: canGoBack, canGoForward: canGoForward);
    }
  }

  void faviconChanged(Uri? icon) {
    if (icon == state.favicon) return;
    state = icon == null ? state.copyWith(clearFavicon: true) : state.copyWith(favicon: icon);
  }

  void failed(BrowserLoadError error) => state = state.copyWith(loading: false, error: error);

  // Commands.

  /// Loads [url], whether or not the browser is on screen (it opens there).
  void open(Uri url) => state = BrowserTab(
    url: url,
    loading: true,
    loadRequest: state.loadRequest + 1,
    canGoBack: state.canGoBack,
    canGoForward: state.canGoForward,
  );

  /// Opens what was typed in the address bar: an address or a Google search.
  /// Returns false for blank input.
  bool submitAddress(String input) {
    final url = resolveAddressInput(input);
    if (url == null) return false;
    _navigate(url);
    return true;
  }

  void goHome() => _navigate(BrowserUrls.home);

  void goBack() {
    if (state.canGoBack) _commands?.goBack();
  }

  void goForward() {
    if (state.canGoForward) _commands?.goForward();
  }

  /// Reload, or try the failed page again.
  void reload() {
    final error = state.error;
    if (error != null) {
      _navigate(error.url);
    } else {
      _commands?.reload();
    }
  }

  void stopLoading() {
    if (!state.loading) return;
    _commands?.stopLoading();
    state = state.copyWith(loading: false);
  }

  /// Moves keyboard focus to the address bar (⌘E / Ctrl+E, F6, Alt+D).
  Future<void> focusAddressBar() async {
    await _commands?.releaseFocus();
    final node = ref.read(addressBarFocusProvider);
    node.requestFocus();
  }

  void _navigate(Uri url) {
    final commands = _commands;
    if (commands == null) {
      open(url);
    } else {
      commands.load(url);
    }
  }
}

final browserProvider = NotifierProvider<BrowserController, BrowserTab>(BrowserController.new);

/// Focus of the address bar, shared with the keyboard shortcuts.
final addressBarFocusProvider = Provider<FocusNode>((ref) {
  final node = FocusNode(debugLabel: 'Smart Browser address bar');
  ref.onDispose(node.dispose);
  return node;
});
