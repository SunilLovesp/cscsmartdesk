/// Which URLs the Smart Browser opens itself, hands to another app, or
/// refuses. Pure Dart so it can be tested without a web view.
library;

/// What the browser does with a navigation.
enum UrlDecision {
  /// Load it in the browser.
  load,

  /// Ask the operator, then open it in the system app (mail, phone).
  askExternal,

  /// Refuse it (local files, script URLs, other apps' private schemes).
  block,
}

abstract final class BrowserUrls {
  /// First page of a new browser.
  static final home = Uri.parse('https://www.google.com/');
}

const _webSchemes = {'http', 'https'};

/// Opened in the system app after the operator confirms.
const _externalSchemes = {'mailto', 'tel', 'sms'};

/// Decides what to do when a page navigates to [uri].
///
/// [mainFrame] is false for navigations inside an iframe. `file:` is always
/// refused so a web page can never read the computer's files, and
/// `javascript:` / unknown schemes never leave the browser.
UrlDecision decideUrl(Uri uri, {required bool mainFrame}) {
  final scheme = uri.scheme.toLowerCase();
  if (_webSchemes.contains(scheme)) return UrlDecision.load;
  switch (scheme) {
    case 'about':
      // Empty frames that pages create; nothing else under about:.
      return const {'blank', 'srcdoc'}.contains(uri.path) ? UrlDecision.load : UrlDecision.block;
    case 'blob':
      // Content the page made itself (PDF previews, generated files).
      return UrlDecision.load;
    case 'data':
      // Inline frames only; a whole page from a data: URL is a common phishing trick.
      return mainFrame ? UrlDecision.block : UrlDecision.load;
  }
  if (_externalSchemes.contains(scheme)) return mainFrame ? UrlDecision.askExternal : UrlDecision.block;
  return UrlDecision.block;
}

/// True when the page came over HTTPS (the browser itself checks the
/// certificate; a page with a bad certificate never loads). A `blob:` page
/// (a PDF or file the site generated, e.g. an e-Aadhaar download) is as
/// secure as the site that made it: `blob:https://…`.
bool isSecureUrl(Uri? uri) {
  if (uri == null) return false;
  final scheme = uri.scheme.toLowerCase();
  if (scheme == 'blob') return Uri.tryParse(uri.path)?.scheme.toLowerCase() == 'https';
  return scheme == 'https';
}
