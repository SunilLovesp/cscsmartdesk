/// SmartDesk's own pages that open as browser tabs (like chrome://history).
/// Web pages can never navigate to them: decideUrl refuses the scheme.
library;

enum InternalPage {
  /// What a new tab shows: search and the operator's portals.
  start('New tab'),
  history('History'),
  bookmarks('Bookmarks'),
  downloads('Downloads'),
  settings('Browser settings');

  const InternalPage(this.label);
  final String label;

  Uri get url => Uri(scheme: internalScheme, host: name);
}

const internalScheme = 'smartdesk';

/// The SmartDesk page at [url], or null for a web address.
InternalPage? internalPageOf(Uri url) {
  if (url.scheme != internalScheme) return null;
  for (final p in InternalPage.values) {
    if (p.name == url.host) return p;
  }
  return null;
}
