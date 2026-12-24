import 'package:cscsmartdesk/features/smart_browser/domain/address_input.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/internal_pages.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_tab.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/widgets/browser_web_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'browser_test_helpers.dart';

String? resolve(String s) => resolveAddressInput(s)?.toString();

void main() {
  group('address bar input', () {
    test('full addresses open as typed', () {
      expect(resolve('https://saralharyana.gov.in/'), 'https://saralharyana.gov.in/');
      expect(resolve('  http://example.org/a?b=1  '), 'http://example.org/a?b=1');
    });

    test('a site name gets https://', () {
      expect(resolve('saralharyana.gov.in'), 'https://saralharyana.gov.in');
      expect(resolve('pmkisan.gov.in/BeneficiaryStatus_New.aspx'), 'https://pmkisan.gov.in/BeneficiaryStatus_New.aspx');
      expect(resolve('localhost:8080'), 'https://localhost:8080');
      expect(resolve('192.168.1.1'), 'https://192.168.1.1');
    });

    test('words become a Google search', () {
      expect(resolve('pm kisan status'), 'https://www.google.com/search?q=pm+kisan+status');
      expect(resolve('aadhaar'), 'https://www.google.com/search?q=aadhaar');
      expect(resolve('10.5'), 'https://www.google.com/search?q=10.5');
    });

    test('typed scripts and local files are searched for, never run or opened', () {
      for (final s in ['javascript:alert(1)', 'file:///etc/passwd', 'data:text/html,hi', 'chrome://settings']) {
        final url = resolveAddressInput(s)!;
        expect(url.host, 'www.google.com', reason: s);
        expect(url.queryParameters['q'], s);
      }
      expect(resolve('https://'), startsWith('https://www.google.com/search'));
    });

    test('blank input does nothing', () {
      expect(resolveAddressInput('   '), isNull);
    });

    test('display hides https:// and a lone slash, keeps http://', () {
      expect(displayAddress(Uri.parse('https://www.google.com/')), 'www.google.com');
      expect(displayAddress(Uri.parse('https://pmkisan.gov.in/a/b')), 'pmkisan.gov.in/a/b');
      expect(displayAddress(Uri.parse('http://example.org/')), 'http://example.org');
      expect(displayAddress(Uri.parse('https://x.org/?q=1')), 'x.org/?q=1');
    });
  });

  group('toolbar commands', () {
    late ProviderContainer c;
    late FakePage page;
    late String id;
    BrowserTabsController ctl() => c.read(browserTabsProvider.notifier);

    setUp(() async {
      c = await browserContainer();
      page = FakePage();
      id = c.read(browserProvider).id;
      ctl().attach(id, page);
    });
    tearDown(() => c.dispose());

    test('typing an address or a search loads it in the page', () {
      expect(ctl().submitAddress('saralharyana.gov.in'), isTrue);
      expect(ctl().submitAddress('pm kisan'), isTrue);
      expect(ctl().submitAddress('  '), isFalse);
      expect(page.calls, ['load https://saralharyana.gov.in', 'load https://www.google.com/search?q=pm+kisan']);
    });

    test('back and forward only when the page has history', () {
      ctl().goBack();
      ctl().goForward();
      expect(page.calls, isEmpty);
      ctl().historyChanged(id, canGoBack: true, canGoForward: true);
      ctl().goBack();
      ctl().goForward();
      expect(page.calls, ['back', 'forward']);
    });

    test('stop only while loading; reload retries a failed page', () {
      ctl().stopLoading();
      expect(page.calls, isEmpty);
      ctl().loadStarted(id, Uri.parse('https://slow.example.org/'));
      ctl().stopLoading();
      expect(c.read(browserProvider).loading, isFalse);
      ctl().reload();
      final failed = Uri.parse('https://down.example.org/');
      ctl().failed(id, BrowserLoadError(url: failed, kind: BrowserErrorKind.unreachable));
      ctl().reload();
      expect(page.calls, ['stop', 'reload', 'load $failed']);
    });

    test('home opens the home page', () {
      ctl().goHome();
      expect(page.calls, ['load ${InternalPage.start.url}']);
    });

    test('without a page on screen, commands set where the browser opens', () {
      ctl().detach(id, page);
      ctl().submitAddress('example.org');
      expect(page.calls, isEmpty);
      expect(c.read(browserProvider).url.toString(), 'https://example.org');
      expect(c.read(browserProvider).loadRequest, 1);
    });

    test('a new site clears the old icon; the same site keeps it', () {
      final icon = Uri.parse('https://a.example.org/favicon.ico');
      ctl().loadStarted(id, Uri.parse('https://a.example.org/'));
      ctl().faviconChanged(id, icon);
      ctl().loadStarted(id, Uri.parse('https://a.example.org/next'));
      expect(c.read(browserProvider).favicon, icon);
      ctl().loadStarted(id, Uri.parse('https://b.example.org/'));
      expect(c.read(browserProvider).favicon, isNull);
    });
  });

  test('favicon: closest to 32 px, else the first', () {
    final a = Uri.parse('https://x.org/16.png');
    final b = Uri.parse('https://x.org/32.png');
    final c = Uri.parse('https://x.org/180.png');
    final d = Uri.parse('https://x.org/favicon.ico');
    expect(pickFavicon([(url: a, width: 16), (url: c, width: 180), (url: b, width: 32)]), b);
    expect(pickFavicon([(url: d, width: null), (url: c, width: 180)]), c);
    expect(pickFavicon([(url: d, width: null)]), d);
    expect(pickFavicon(const []), isNull);
  });
}
