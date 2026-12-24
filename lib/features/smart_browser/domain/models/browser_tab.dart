import 'package:flutter/foundation.dart';

import '../browser_url_policy.dart';

/// Why a page failed to load, in terms the operator can act on.
enum BrowserErrorKind {
  offline('No internet connection', 'Check the network cable or Wi-Fi, then try again.'),
  hostNotFound("This site can't be found", 'Check the address for typing mistakes. The site may also be down.'),
  timeout('The site took too long to respond', 'The site may be busy. Wait a moment and try again.'),
  certificate(
    "This site's security certificate is not valid",
    'SmartDesk did not open the page, to protect any data you would enter. '
        'Check the address, or try again later.',
  ),
  unreachable("Couldn't connect to the site", 'The site may be down or blocked on this network.'),
  other("The page couldn't be loaded", 'Try again. If it keeps failing, the site may be having problems.');

  const BrowserErrorKind(this.title, this.advice);
  final String title;
  final String advice;
}

@immutable
class BrowserLoadError {
  const BrowserLoadError({required this.url, required this.kind, this.detail = ''});

  /// The page that failed.
  final Uri url;
  final BrowserErrorKind kind;

  /// The engine's own message, shown in small print.
  final String detail;
}

/// The state of one open page.
@immutable
class BrowserTab {
  const BrowserTab({
    required this.id,
    required this.url,
    this.title = '',
    this.progress = 0,
    this.loading = false,
    this.error,
    this.loadRequest = 0,
    this.canGoBack = false,
    this.canGoForward = false,
    this.favicon,
    this.windowId,
    this.private = false,
    this.zoom = 1.0,
    this.findMatches,
    this.findActive,
  });

  final String id;
  final Uri url;
  final String title;

  /// 0–100 while loading.
  final int progress;
  final bool loading;

  /// Set when the last navigation failed; cleared by the next one.
  final BrowserLoadError? error;

  /// Goes up each time SmartDesk asks for [url] to be loaded (a portal
  /// opened from another module); the web view loads it when it changes.
  final int loadRequest;

  /// The page's own back/forward history.
  final bool canGoBack;
  final bool canGoForward;

  /// The site's icon, once the page has loaded.
  final Uri? favicon;

  /// Set for a pop-up a page opened (target="_blank", window.open): the
  /// engine's new window, which this tab's web view takes over so the page
  /// and its pop-up stay connected (sign-in and payment windows need that).
  /// Cleared once the web view has it.
  final int? windowId;

  /// A private tab: its cookies and site data are kept apart and dropped
  /// when it closes; it is never saved, remembered or put in history.
  final bool private;

  /// Page zoom (1.0 = 100 %).
  final double zoom;

  /// Find in page: how many matches, and which one is selected (1-based).
  /// Null while not searching.
  final int? findMatches;
  final int? findActive;

  bool get isSecure => isSecureUrl(url);

  /// Page title, or the site's name before the title arrives.
  String get displayTitle {
    final t = title.trim();
    if (t.isNotEmpty) return t;
    if (url.host.isNotEmpty) return url.host;
    return url.toString();
  }

  BrowserTab copyWith({
    Uri? url,
    String? title,
    int? progress,
    bool? loading,
    BrowserLoadError? error,
    bool clearError = false,
    bool? canGoBack,
    bool? canGoForward,
    Uri? favicon,
    bool clearFavicon = false,
    bool clearWindowId = false,
    double? zoom,
    int? findMatches,
    int? findActive,
    bool clearFind = false,
  }) => BrowserTab(
    id: id,
    url: url ?? this.url,
    title: title ?? this.title,
    progress: progress ?? this.progress,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    loadRequest: loadRequest,
    canGoBack: canGoBack ?? this.canGoBack,
    canGoForward: canGoForward ?? this.canGoForward,
    favicon: clearFavicon ? null : (favicon ?? this.favicon),
    windowId: clearWindowId ? null : windowId,
    private: private,
    zoom: zoom ?? this.zoom,
    findMatches: clearFind ? null : (findMatches ?? this.findMatches),
    findActive: clearFind ? null : (findActive ?? this.findActive),
  );
}
