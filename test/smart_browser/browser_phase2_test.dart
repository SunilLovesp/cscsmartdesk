import 'package:cscsmartdesk/features/smart_browser/domain/address_input.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/browser_url_policy.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_tab.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_provider.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/widgets/browser_web_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what the toolbar asked the page to do.
class FakePage implements PageCommands {
  final calls = <String>[];
  @override
  Future<void> load(Uri url) async => calls.add('load $url');
  @override
  Future<void> goBack() async => calls.add('back');
  @override
  Future<void> goForward() async => calls.add('forward');
  @override
  Future<void> reload() async => calls.add('reload');
  @override
  Future<void> stopLoading() async => calls.add('stop');
  @override
  Future<void> releaseFocus() async => calls.add('release focus');
}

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
    BrowserController ctl() => c.read(browserProvider.notifier);

    setUp(() {
      c = ProviderContainer();
      page = FakePage();
      ctl().attach(page);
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
      ctl().historyChanged(canGoBack: true, canGoForward: true);
      ctl().goBack();
      ctl().goForward();
      expect(page.calls, ['back', 'forward']);
    });

    test('stop only while loading; reload retries a failed page', () {
      ctl().stopLoading();
      expect(page.calls, isEmpty);
      ctl().loadStarted(Uri.parse('https://slow.example.org/'));
      ctl().stopLoading();
      expect(c.read(browserProvider).loading, isFalse);
      ctl().reload();
      final failed = Uri.parse('https://down.example.org/');
      ctl().failed(BrowserLoadError(url: failed, kind: BrowserErrorKind.unreachable));
      ctl().reload();
      expect(page.calls, ['stop', 'reload', 'load $failed']);
    });

    test('home opens the home page', () {
      ctl().goHome();
      expect(page.calls, ['load ${BrowserUrls.home}']);
    });

    test('without a page on screen, commands set where the browser opens', () {
      ctl().detach(page);
      ctl().submitAddress('example.org');
      expect(page.calls, isEmpty);
      expect(c.read(browserProvider).url.toString(), 'https://example.org');
      expect(c.read(browserProvider).loadRequest, 1);
    });

    test('a new site clears the old icon; the same site keeps it', () {
      final icon = Uri.parse('https://a.example.org/favicon.ico');
      ctl().loadStarted(Uri.parse('https://a.example.org/'));
      ctl().faviconChanged(icon);
      ctl().loadStarted(Uri.parse('https://a.example.org/next'));
      expect(c.read(browserProvider).favicon, icon);
      ctl().loadStarted(Uri.parse('https://b.example.org/'));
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
