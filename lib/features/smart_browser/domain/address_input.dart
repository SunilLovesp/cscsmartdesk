/// What the operator types in the address bar: a web address or a search.
library;

import 'browser_url_policy.dart';

/// Google search for [query].
Uri googleSearch(String query) => Uri.https('www.google.com', '/search', {'q': query.trim()});

final _hostLike = RegExp(
  r'^(localhost|(\d{1,3}\.){3}\d{1,3}|([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,63})(:\d{1,5})?([/?#].*)?$',
  caseSensitive: false,
);

/// Turns address-bar text into the page to open.
///
/// - `https://…` / `http://…` open as typed (if they have a site name);
/// - `saralharyana.gov.in/path` gets `https://` (secure by default);
/// - anything else (words, spaces, other schemes like `file:` or
///   `javascript:`) becomes a Google search, so typing never runs a script
///   or opens a local file.
///
/// Returns null for blank input.
Uri? resolveAddressInput(String input) {
  final text = input.trim();
  if (text.isEmpty) return null;
  return parseWebAddress(text) ?? googleSearch(text);
}

/// [input] as a web address (`https://` added to a bare site name), or
/// null if it is not one (words, other schemes).
Uri? parseWebAddress(String input) {
  final text = input.trim();
  if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
  final lower = text.toLowerCase();
  if (lower.startsWith('http://') || lower.startsWith('https://')) {
    final uri = Uri.tryParse(text);
    if (uri != null && uri.host.isNotEmpty && decideUrl(uri, mainFrame: true) == UrlDecision.load) return uri;
  } else if (!lower.contains('://') && _hostLike.hasMatch(text)) {
    final uri = Uri.tryParse('https://$text');
    if (uri != null && uri.host.isNotEmpty) return uri;
  }
  return null;
}

/// The address as shown when the address bar is not being edited:
/// without `https://` and a lone trailing slash (`http://` stays visible,
/// next to the "Not secure" sign).
String displayAddress(Uri url) {
  var s = url.toString();
  if (url.scheme == 'https') s = s.substring('https://'.length);
  if (url.path == '/' && !url.hasQuery && !url.hasFragment && s.endsWith('/')) s = s.substring(0, s.length - 1);
  return s;
}
