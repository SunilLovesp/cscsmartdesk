import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:uuid/uuid.dart';

import '../../data/repositories/browser_session_repository.dart';
import '../../data/repositories/browser_settings_repository.dart';
import '../../data/repositories/history_repository.dart';
import '../../domain/address_input.dart';
import '../../domain/browser_url_policy.dart';
import '../../domain/internal_pages.dart';
import '../../domain/models/browser_history.dart';
import '../../domain/models/browser_session.dart';
import '../../domain/models/browser_tab.dart';

/// What the toolbar asks of a page. Implemented over the web view's
/// controller; a fake in tests.
abstract interface class PageCommands {
  Future<void> load(Uri url);
  Future<void> goBack();
  Future<void> goForward();
  Future<void> reload();
  Future<void> stopLoading();

  /// Gives keyboard focus back to SmartDesk (from the native web view).
  Future<void> releaseFocus();

  /// [url] fetched by the page itself: its own `blob:` files (an e-Aadhaar
  /// PDF the site generated) or files that need its sign-in. Null if the
  /// page cannot.
  Future<({Uint8List bytes, String? mimeType})?> fetchInPage(Uri url);

  /// Headers that make a download request look like the page's own:
  /// its cookies for [url], user agent and the page address (referrer).
  Future<Map<String, String>> requestHeaders(Uri url);

  /// Find in page: highlights every match of [text] and selects the first.
  Future<void> findAll(String text);
  Future<void> findNext({bool forward = true});
  Future<void> clearFind();

  /// Page zoom (1.0 = 100 %); macOS.
  Future<void> setZoom(double zoom);

  /// The page as a PDF; null if the engine cannot.
  Future<Uint8List?> createPdf();

  /// Opens the system print dialog for the page.
  Future<void> printPage();

  /// Hands [files] to the page as if the operator had chosen them: into the
  /// open WhatsApp chat ([whatsapp]: shown in its send preview) or into the
  /// page's upload field. Nothing is sent or submitted. Returns the result:
  /// `dropped`, `set:<n>`, `no-chat`, `no-input`, `many-inputs`,
  /// `single-only`, or null if the page could not be reached.
  Future<String?> attachFiles(List<AttachedFile> files, {required bool whatsapp});

  /// Runs [js] in the page and returns its value (debug checks only).
  Future<Object?> evaluate(String js);

  /// Turns ad blocking on or off for this page ([paused]: sites where it is
  /// paused), and reloads it if [reload].
  Future<void> applyAdBlocking({required bool on, required Set<String> paused, bool reload = false});
}

/// A file handed to a web page.
typedef AttachedFile = ({String name, String mimeType, Uint8List bytes});

/// Zoom steps for ⌘+ / ⌘−.
const zoomSteps = [0.5, 0.67, 0.75, 0.8, 0.9, 1.0, 1.1, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0];

final _log = Logger('BrowserTabs');
const _uuid = Uuid();

/// The browser's tabs: opening, closing, switching, events from each tab's
/// web view, the toolbar's commands (on the tab in front), and saving the
/// tabs for the next start. Kept while the app runs.
class BrowserTabsController extends Notifier<BrowserSession> {
  final _pages = <String, PageCommands>{};
  Timer? _saveTimer;
  late String _firstTabId;

  /// What a new tab (and Home) opens: the SmartDesk start page, or Google.
  Uri get _newTabUrl => ref.read(browserSettingsProvider).startPage ? InternalPage.start.url : BrowserUrls.home;

  @override
  BrowserSession build() {
    ref.onDispose(() => _saveTimer?.cancel());
    final first = _newTab(_newTabUrl);
    _firstTabId = first.id;
    Future.microtask(_restore);
    return BrowserSession(tabs: [first], activeId: first.id);
  }

  static BrowserTab _newTab(Uri url, {int? windowId, bool private = false}) =>
      BrowserTab(id: _uuid.v4(), url: url, windowId: windowId, private: private);

  // ---------------------------------------------------------------- session

  /// Brings back the tabs open last time. A tab opened meanwhile (a portal
  /// opened from another module) stays, after them; the untouched starting
  /// tab gives way.
  Future<void> _restore() async {
    List<SavedTab> saved = const [];
    if (!ref.read(browserSettingsProvider).restoreTabs) {
      state = state.copyWith(restored: true);
      return;
    }
    try {
      saved = await ref.read(browserSessionStoreProvider).load();
    } catch (e, st) {
      _log.warning('Could not read the saved tabs', e, st);
    }
    if (!ref.mounted) return;
    final restored = [
      for (final s in saved)
        if (Uri.tryParse(s.url) case final url?
            when decideUrl(url, mainFrame: true) == UrlDecision.load && url.host.isNotEmpty)
          BrowserTab(id: s.id, url: url, title: s.title),
    ];
    if (restored.isEmpty) {
      state = state.copyWith(restored: true);
      return;
    }
    final current = state;
    final pristine =
        current.tabs.length == 1 && current.tabs.single.id == _firstTabId && current.tabs.single.loadRequest == 0;
    final kept = pristine ? const <BrowserTab>[] : current.tabs.where((t) => !restored.any((r) => r.id == t.id));
    final savedActive = saved.where((s) => s.active).map((s) => s.id).firstOrNull;
    final tabs = [...restored, ...kept];
    state = current.copyWith(
      tabs: tabs,
      activeId: pristine ? (tabs.any((t) => t.id == savedActive) ? savedActive : tabs.first.id) : current.activeId,
      restored: true,
    );
  }

  /// Saves the tabs a moment after the last change (web pages only).
  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), () {
      if (!ref.mounted || !state.restored) return;
      final s = state;
      // Private tabs are never saved; with "restore tabs" off nothing is.
      final keep = ref.read(browserSettingsProvider).restoreTabs;
      final tabs = <SavedTab>[
        for (final t in s.tabs)
          if (keep && !t.private && decideUrl(t.url, mainFrame: true) == UrlDecision.load && t.url.host.isNotEmpty)
            (id: t.id, url: t.url.toString(), title: t.title, active: t.id == s.activeId),
      ];
      ref.read(browserSessionStoreProvider).save(tabs).catchError((Object e, StackTrace st) {
        _log.warning('Could not save the tabs', e, st);
      });
    });
  }

  void _setTabs(List<BrowserTab> tabs, {String? activeId, List<ClosedTab>? closed}) {
    final previous = state.activeId;
    state = state.copyWith(tabs: tabs, activeId: activeId, closed: closed);
    if (state.activeId != previous) _pages[previous]?.releaseFocus();
    _scheduleSave();
  }

  void _update(String id, BrowserTab Function(BrowserTab t) change, {bool save = false}) {
    final tabs = state.tabs;
    final i = tabs.indexWhere((t) => t.id == id);
    if (i < 0) return;
    final next = change(tabs[i]);
    if (identical(next, tabs[i])) return;
    state = state.copyWith(tabs: [...tabs]..[i] = next);
    if (save) _scheduleSave();
  }

  // ------------------------------------------------------------------ pages

  /// A tab's web view registers itself (and unregisters on dispose).
  void attach(String id, PageCommands page) {
    _pages[id] = page;
    _update(id, (t) => t.windowId == null ? t : t.copyWith(clearWindowId: true));
  }

  /// The page of tab [id], if its web view is up.
  PageCommands? pageFor(String id) => _pages[id];

  void detach(String id, PageCommands page) {
    if (identical(_pages[id], page)) _pages.remove(id);
  }

  // Events from a tab's web view.

  void loadStarted(String id, Uri? url) => _update(
    id,
    (t) => t.copyWith(
      url: url,
      title: url == null ? null : '',
      loading: true,
      progress: 0,
      clearError: true,
      clearFavicon: url != null && url.host != t.url.host,
    ),
    save: true,
  );

  void progressChanged(String id, int progress) =>
      _update(id, (t) => t.progress == progress ? t : t.copyWith(progress: progress.clamp(0, 100)));

  void loadStopped(String id, Uri? url) {
    _update(id, (t) => t.copyWith(url: url, loading: false, progress: 100), save: true);
    _recordVisit(id);
  }

  void titleChanged(String id, String? title) {
    _update(id, (t) => t.copyWith(title: title ?? ''), save: true);
    final tab = state.byId(id);
    final safe = tab == null || tab.private ? null : historySafeUrl(tab.url);
    if (safe != null && _historyOn) {
      _history((h) => h.updateTitle(safe, tab!.title));
    }
  }

  bool get _historyOn => ref.read(browserSettingsProvider).historyRetention != HistoryRetention.off;

  /// Records the page in history (web pages only, made safe first: no
  /// passwords, OTPs, tokens or ID numbers from the address).
  void _recordVisit(String id) {
    final tab = state.byId(id);
    if (tab == null || tab.private || tab.error != null || !_historyOn) return;
    final safe = historySafeUrl(tab.url);
    if (safe == null) return;
    _history((h) => h.record(safe, tab.title, DateTime.now()));
  }

  void _history(Future<void> Function(HistoryStore h) write) {
    try {
      write(ref.read(historyStoreProvider)).catchError((Object e, StackTrace st) {
        _log.warning('Could not record history', e, st);
      });
    } catch (e, st) {
      _log.warning('History unavailable', e, st);
    }
  }

  /// In-page navigation (history.pushState, #anchors) without a new load.
  void urlChanged(String id, Uri? url) =>
      _update(id, (t) => url == null || url == t.url ? t : t.copyWith(url: url), save: true);

  void historyChanged(String id, {required bool canGoBack, required bool canGoForward}) => _update(
    id,
    (t) => t.canGoBack == canGoBack && t.canGoForward == canGoForward
        ? t
        : t.copyWith(canGoBack: canGoBack, canGoForward: canGoForward),
  );

  void faviconChanged(String id, Uri? icon) => _update(
    id,
    (t) => icon == t.favicon ? t : (icon == null ? t.copyWith(clearFavicon: true) : t.copyWith(favicon: icon)),
  );

  void failed(String id, BrowserLoadError error) => _update(id, (t) => t.copyWith(loading: false, error: error));

  // ------------------------------------------------------------------- tabs

  /// Opens a new tab in front (⌘T / Ctrl+T), at the home page unless [url].
  /// It is private if asked, or during a temporary session.
  String newTab({Uri? url, bool focusAddressBar = false, bool? private}) {
    final tab = _newTab(url ?? _newTabUrl, private: private ?? state.temporarySession);
    _setTabs([...state.tabs, tab], activeId: tab.id);
    if (focusAddressBar) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // The browser may have gone in the meantime (locked, closed).
        if (ref.mounted) this.focusAddressBar();
      });
    }
    return tab.id;
  }

  /// Opens [url] in a new tab in front (portals and links from elsewhere in
  /// SmartDesk), whether or not the browser is on screen.
  void open(Uri url) => newTab(url: url);

  /// Opens a SmartDesk page (History, Bookmarks) as a tab, or brings its
  /// tab to front if it is open.
  void openInternal(InternalPage page) {
    final open = state.tabs.where((t) => internalPageOf(t.url) == page).firstOrNull;
    if (open != null) {
      select(open.id);
      return;
    }
    final tab = BrowserTab(id: _uuid.v4(), url: page.url, title: page.label);
    _setTabs([...state.tabs, tab], activeId: tab.id);
  }

  /// A pop-up from tab [fromId]: a new tab right after it, in front.
  void openPopup({required String fromId, required int windowId, Uri? url}) {
    // A pop-up shares its page's session, so it is private if the page is.
    final opener = state.byId(fromId);
    final tab = _newTab(url ?? Uri.parse('about:blank'), windowId: windowId, private: opener?.private ?? false);
    final i = state.tabs.indexWhere((t) => t.id == fromId);
    final tabs = [...state.tabs]..insert(i < 0 ? state.tabs.length : i + 1, tab);
    _setTabs(tabs, activeId: tab.id);
  }

  /// Drag in the tab strip: moves the tab at [from] so it ends up at
  /// position [to].
  void moveTab(int from, int to) {
    final tabs = [...state.tabs];
    if (from < 0 || from >= tabs.length || from == to) return;
    final tab = tabs.removeAt(from);
    tabs.insert(to.clamp(0, tabs.length), tab);
    _setTabs(tabs);
  }

  // ------------------------------------------------- find in page, zoom

  void find(String text) {
    final page = _pages[state.activeId];
    if (text.isEmpty) {
      endFind();
      return;
    }
    page?.findAll(text);
  }

  void findNext({bool forward = true}) => _pages[state.activeId]?.findNext(forward: forward);

  void endFind() {
    _pages[state.activeId]?.clearFind();
    _update(state.activeId, (t) => t.findMatches == null ? t : t.copyWith(clearFind: true));
  }

  /// The engine's count for the current search in tab [id].
  void findResult(String id, {required int active, required int matches}) =>
      _update(id, (t) => t.copyWith(findActive: active, findMatches: matches));

  void zoomIn() => _zoomTo(zoomSteps.firstWhere((z) => z > state.active.zoom + 0.001, orElse: () => zoomSteps.last));

  void zoomOut() => _zoomTo(zoomSteps.lastWhere((z) => z < state.active.zoom - 0.001, orElse: () => zoomSteps.first));

  void resetZoom() => _zoomTo(1.0);

  void _zoomTo(double zoom) {
    final id = state.activeId;
    _pages[id]?.setZoom(zoom);
    _update(id, (t) => t.copyWith(zoom: zoom));
  }

  void select(String id) {
    if (id != state.activeId && state.byId(id) != null) _setTabs(state.tabs, activeId: id);
  }

  /// Next (or previous) tab, wrapping around.
  void selectNext({bool backwards = false}) {
    final n = state.tabs.length;
    if (n < 2) return;
    final i = (state.activeIndex + (backwards ? -1 : 1) + n) % n;
    _setTabs(state.tabs, activeId: state.tabs[i].id);
  }

  /// Closes a tab (⌘W / Ctrl+W). The last tab is replaced by a new one.
  void closeTab(String id) {
    final tabs = state.tabs;
    final i = tabs.indexWhere((t) => t.id == id);
    if (i < 0) return;
    final tab = tabs[i];
    final closed = [
      ...state.closed,
      if (!tab.private && decideUrl(tab.url, mainFrame: true) == UrlDecision.load && tab.url.host.isNotEmpty)
        ClosedTab(url: tab.url, title: tab.title, index: i),
    ];
    final trimmed = closed.length > BrowserSession.closedLimit
        ? closed.sublist(closed.length - BrowserSession.closedLimit)
        : closed;
    final rest = [...tabs]..removeAt(i);
    if (rest.isEmpty) {
      final fresh = _newTab(_newTabUrl, private: state.temporarySession);
      _setTabs([fresh], activeId: fresh.id, closed: trimmed);
      return;
    }
    final activeId = id == state.activeId ? rest[i < rest.length ? i : rest.length - 1].id : state.activeId;
    _setTabs(rest, activeId: activeId, closed: trimmed);
  }

  void closeActiveTab() => closeTab(state.activeId);

  void closeOtherTabs(String keepId) {
    for (final t in [...state.tabs]) {
      if (t.id != keepId) closeTab(t.id);
    }
  }

  void duplicateTab(String id) {
    final tab = state.byId(id);
    if (tab == null) return;
    final copy = _newTab(tab.url, private: tab.private);
    final i = state.tabs.indexWhere((t) => t.id == id);
    _setTabs([...state.tabs]..insert(i + 1, copy), activeId: copy.id);
  }

  /// WhatsApp Web: brings its tab to front, or opens one (a normal tab, so
  /// the sign-in is kept between runs).
  void showWhatsApp() {
    final open = state.tabs.where((t) => !t.private && isWhatsApp(t.url)).firstOrNull;
    if (open != null) {
      select(open.id);
    } else {
      newTab(url: BrowserUrls.whatsapp, private: false);
    }
  }

  /// Temporary session (serving a customer): every new tab is private until
  /// it ends. Opens a private tab to start with.
  void startTemporarySession() {
    state = state.copyWith(temporarySession: true);
    newTab(private: true, focusAddressBar: true);
  }

  /// Ends the temporary session: every private tab closes, and with it
  /// their cookies and site data.
  void endTemporarySession() {
    state = state.copyWith(temporarySession: false);
    closePrivateTabs();
  }

  /// Closes every private tab (nothing of them is kept).
  void closePrivateTabs() {
    for (final t in [...state.tabs]) {
      if (t.private) closeTab(t.id);
    }
  }

  /// Closes every tab (end of the day): one home tab is left, closed tabs
  /// are forgotten, the saved tabs too, and a temporary session ends.
  /// Returns how many tabs were open.
  Future<int> resetTabs() async {
    final n = state.tabs.length;
    final fresh = _newTab(_newTabUrl);
    final previous = state.activeId;
    state = BrowserSession(tabs: [fresh], activeId: fresh.id, restored: true);
    unawaited(_pages[previous]?.releaseFocus());
    await forgetSavedTabs();
    return n;
  }

  /// Ad blocking changed (turned on/off, paused for a site): every open page
  /// takes the new setting; the page in front reloads to show it.
  void applyAdBlocking() {
    final s = ref.read(browserSettingsProvider);
    for (final MapEntry(key: id, value: page) in _pages.entries) {
      page.applyAdBlocking(on: s.blockAds, paused: s.adBlockPaused, reload: id == state.activeId);
    }
  }

  /// Forgets the tabs saved for the next start.
  Future<void> forgetSavedTabs() => ref.read(browserSessionStoreProvider).save(const []);

  /// Opens the most recently closed tab again, where it was.
  bool reopenClosedTab() {
    if (state.closed.isEmpty) return false;
    final last = state.closed.last;
    final tab = BrowserTab(id: _uuid.v4(), url: last.url, title: last.title);
    final tabs = [...state.tabs]..insert(last.index.clamp(0, state.tabs.length), tab);
    _setTabs(tabs, activeId: tab.id, closed: state.closed.sublist(0, state.closed.length - 1));
    return true;
  }

  // -------------------------------------------- toolbar (the tab in front)

  /// Opens what was typed in the address bar: an address or a Google search.
  /// Returns false for blank input.
  bool submitAddress(String input) {
    final url = resolveAddressInput(input);
    if (url == null) return false;
    _navigate(state.activeId, url);
    return true;
  }

  void goHome() => _navigate(state.activeId, _newTabUrl);

  /// Opens [url] in the tab in front (a bookmark, a history entry).
  void openHere(Uri url) => _navigate(state.activeId, url);

  void goBack() {
    if (state.active.canGoBack) _pages[state.activeId]?.goBack();
  }

  void goForward() {
    if (state.active.canGoForward) _pages[state.activeId]?.goForward();
  }

  /// Reload, or try the failed page again.
  void reload() => reloadTab(state.activeId);

  void reloadTab(String id) {
    final tab = state.byId(id);
    if (tab == null) return;
    final error = tab.error;
    if (error != null) {
      _navigate(id, error.url);
    } else {
      _pages[id]?.reload();
    }
  }

  void stopLoading() {
    final tab = state.active;
    if (!tab.loading) return;
    _pages[tab.id]?.stopLoading();
    _update(tab.id, (t) => t.copyWith(loading: false));
  }

  /// Moves keyboard focus to the address bar (⌘E / Ctrl+E, F6, Alt+D).
  Future<void> focusAddressBar() async {
    await _pages[state.activeId]?.releaseFocus();
    ref.read(addressBarFocusProvider).requestFocus();
  }

  /// Takes keyboard focus away from the page (the browser is being hidden).
  void releaseFocus() => _pages[state.activeId]?.releaseFocus();

  void _navigate(String id, Uri url) {
    final page = _pages[id];
    if (page != null) {
      page.load(url);
    } else {
      // No web view yet: it starts at this address.
      _update(id, (t) => BrowserTab(id: t.id, url: url, loading: true, loadRequest: t.loadRequest + 1), save: true);
    }
  }
}

final browserTabsProvider = NotifierProvider<BrowserTabsController, BrowserSession>(BrowserTabsController.new);

/// The tab in front (the toolbar and address bar show it).
final browserProvider = Provider<BrowserTab>((ref) => ref.watch(browserTabsProvider.select((s) => s.active)));

/// One tab, for its web view and its place in the tab strip.
final browserTabProvider = Provider.family<BrowserTab?, String>(
  (ref, id) => ref.watch(browserTabsProvider.select((s) => s.byId(id))),
);

/// Unread WhatsApp chats (from WhatsApp Web's title), for the top bar.
final whatsappUnreadProvider = Provider<int>((ref) {
  final title = ref.watch(
    browserTabsProvider.select((s) => s.tabs.where((t) => !t.private && isWhatsApp(t.url)).firstOrNull?.title ?? ''),
  );
  return whatsappUnread(title);
});

/// Focus of the address bar, shared with the keyboard shortcuts.
final addressBarFocusProvider = Provider<FocusNode>((ref) {
  final node = FocusNode(debugLabel: 'Smart Browser address bar');
  ref.onDispose(node.dispose);
  return node;
});
