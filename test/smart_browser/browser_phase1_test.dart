import 'package:cscsmartdesk/features/smart_browser/domain/browser_url_policy.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_tab.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_provider.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/widgets/browser_web_view.dart';
import 'package:cscsmartdesk/features/smart_browser/services/browser_service.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

UrlDecision top(String url) => decideUrl(Uri.parse(url), mainFrame: true);
UrlDecision frame(String url) => decideUrl(Uri.parse(url), mainFrame: false);

void main() {
  group('URL policy', () {
    test('web pages load', () {
      expect(top('https://www.google.com/'), UrlDecision.load);
      expect(top('http://example.org/form'), UrlDecision.load);
      expect(top('HTTPS://EXAMPLE.ORG'), UrlDecision.load);
    });

    test('local files and script URLs are refused', () {
      expect(top('file:///etc/passwd'), UrlDecision.block);
      expect(frame('file:///C:/Users/a/Documents/aadhaar.pdf'), UrlDecision.block);
      expect(top('javascript:alert(1)'), UrlDecision.block);
      expect(top('vbscript:msgbox'), UrlDecision.block);
      expect(top('chrome://settings'), UrlDecision.block);
      expect(top('ms-settings:privacy'), UrlDecision.block);
      expect(top('smb://server/share'), UrlDecision.block);
    });

    test('data: only inside frames; about: only blank/srcdoc; blob: allowed', () {
      expect(top('data:text/html,<h1>Login</h1>'), UrlDecision.block);
      expect(frame('data:text/html,<p>ad</p>'), UrlDecision.load);
      expect(top('about:blank'), UrlDecision.load);
      expect(frame('about:srcdoc'), UrlDecision.load);
      expect(top('about:config'), UrlDecision.block);
      expect(top('blob:https://example.org/1b2c'), UrlDecision.load);
    });

    test('mail and phone links ask first, and never from a hidden frame', () {
      expect(top('mailto:help@example.org'), UrlDecision.askExternal);
      expect(top('tel:+911234567890'), UrlDecision.askExternal);
      expect(frame('tel:+911234567890'), UrlDecision.block);
    });

    test('HTTPS indicator', () {
      expect(isSecureUrl(Uri.parse('https://example.org')), isTrue);
      expect(isSecureUrl(Uri.parse('http://example.org')), isFalse);
      expect(isSecureUrl(null), isFalse);
    });
  });

  group('page state', () {
    test('starts at the home page and follows a load', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final page = c.read(browserProvider.notifier);
      expect(c.read(browserProvider).url, BrowserUrls.home);

      page.loadStarted(Uri.parse('http://example.org/a'));
      expect(c.read(browserProvider).loading, isTrue);
      expect(c.read(browserProvider).isSecure, isFalse);
      expect(c.read(browserProvider).displayTitle, 'example.org');
      page.progressChanged(140);
      expect(c.read(browserProvider).progress, 100);
      page.titleChanged('Example');
      page.loadStopped(Uri.parse('http://example.org/a'));
      expect(c.read(browserProvider).loading, isFalse);
      expect(c.read(browserProvider).displayTitle, 'Example');

      page.urlChanged(Uri.parse('http://example.org/a#section'));
      expect(c.read(browserProvider).url.fragment, 'section');
    });

    test('an error stays until the next load starts', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final page = c.read(browserProvider.notifier);
      final url = Uri.parse('https://no-such-site.invalid/');
      page.loadStarted(url);
      page.failed(BrowserLoadError(url: url, kind: BrowserErrorKind.hostNotFound));
      expect(c.read(browserProvider).error?.kind, BrowserErrorKind.hostNotFound);
      expect(c.read(browserProvider).loading, isFalse);
      // A late "stopped" event (WebView2 sends one) must not hide the error.
      page.loadStopped(url);
      expect(c.read(browserProvider).error, isNotNull);
      page.loadStarted(url);
      expect(c.read(browserProvider).error, isNull);
    });
  });

  test('engine errors map to what the operator is told', () {
    expect(errorKindFor(WebResourceErrorType.NOT_CONNECTED_TO_INTERNET), BrowserErrorKind.offline);
    expect(errorKindFor(WebResourceErrorType.HOST_LOOKUP), BrowserErrorKind.hostNotFound);
    expect(errorKindFor(WebResourceErrorType.TIMEOUT), BrowserErrorKind.timeout);
    expect(errorKindFor(WebResourceErrorType.SERVER_CERTIFICATE_UNTRUSTED), BrowserErrorKind.certificate);
    expect(errorKindFor(WebResourceErrorType.CANNOT_CONNECT_TO_HOST), BrowserErrorKind.unreachable);
    expect(errorKindFor(WebResourceErrorType.UNKNOWN), BrowserErrorKind.other);
  });

  test('without a web view platform (tests, unsupported systems) the engine reports unsupported', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect((await c.read(browserEngineProvider.future)).status, BrowserEngineStatus.unsupported);
  });
}
