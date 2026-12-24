// Real-platform checks for the Smart Browser: the system web view (WKWebView
// on macOS, WebView2 on Windows) loads pages and reports their state.
// Needs an internet connection.
import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_tab.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_provider.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/screens/smart_browser_screen.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/widgets/address_bar.dart';
import 'package:cscsmartdesk/widgets/shell/app_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/app_smoke_test.dart' show pumpApp, disposeApp;

/// Opens the browser at [url] instead of the home page.
class _StartAt extends BrowserController {
  _StartAt(this.url);
  final Uri url;

  @override
  BrowserTab build() => BrowserTab(url: url);
}

/// Waits in real time for [done]. Web view events arrive over platform
/// channels without frames; pumping here would stall whenever macOS stops
/// drawing the test window (it opens behind other windows).
Future<void> _waitFor(WidgetTester t, bool Function() done, {int seconds = 30}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (!done() && DateTime.now().isBefore(end)) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
  }
  await t.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final sidebar = find.byType(AppSidebar);

  Future<void> go(WidgetTester t, AppSection s) async {
    await t.tap(find.descendant(of: sidebar, matching: find.text(s.label)));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<ProviderContainer> openBrowserAt(WidgetTester t, String url) async {
    await pumpApp(t, overrides: [browserProvider.overrideWith(() => _StartAt(Uri.parse(url)))]);
    await go(t, AppSections.smartBrowser);
    await _waitFor(t, () => find.byType(InAppWebView).evaluate().isNotEmpty, seconds: 10);
    expect(find.byType(InAppWebView), findsOneWidget, reason: 'the web engine should be available');
    return ProviderScope.containerOf(t.element(find.byType(SmartBrowserScreen)));
  }

  bool loaded(ProviderContainer c, String title) {
    final tab = c.read(browserProvider);
    return tab.error != null || (!tab.loading && tab.title.contains(title));
  }

  testWidgets('loads an HTTPS page and reopens it after visiting another module', (t) async {
    final c = await openBrowserAt(t, 'https://example.com/');
    await _waitFor(t, () => loaded(c, 'Example Domain'));
    var tab = c.read(browserProvider);
    expect(tab.error, isNull, reason: '${tab.error?.kind} ${tab.error?.detail}');
    expect(tab.title, contains('Example Domain'));
    expect(tab.isSecure, isTrue);
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    expect(find.text(tab.displayTitle), findsOneWidget);

    await go(t, AppSections.dashboard);
    expect(find.byType(InAppWebView), findsNothing);
    await go(t, AppSections.smartBrowser);
    await _waitFor(t, () => loaded(c, 'Example Domain'));
    tab = c.read(browserProvider);
    expect(tab.url.host, 'example.com');
    expect(tab.error, isNull);
    await disposeApp(t);
  });

  testWidgets('loads a plain-HTTP page and marks it not secure', (t) async {
    final c = await openBrowserAt(t, 'http://example.com/');
    await _waitFor(t, () => loaded(c, 'Example Domain'));
    final tab = c.read(browserProvider);
    // Fails with an App Transport Security error without
    // NSAllowsArbitraryLoadsInWebContent in Info.plist.
    expect(tab.error, isNull, reason: '${tab.error?.kind} ${tab.error?.detail}');
    expect(tab.title, contains('Example Domain'));
    if (tab.url.scheme == 'http') {
      expect(tab.isSecure, isFalse);
      expect(find.byIcon(Icons.lock_open_rounded), findsOneWidget);
    }
    await disposeApp(t);
  });

  Future<void> typeAddress(WidgetTester t, String text) async {
    final field = find.descendant(of: find.byType(AddressBar), matching: find.byType(TextField));
    await t.tap(field);
    await t.pump();
    await t.enterText(field, text);
    await t.testTextInput.receiveAction(TextInputAction.go);
    await t.pump();
  }

  testWidgets('address bar, back and forward, and Google search', (t) async {
    final c = await openBrowserAt(t, 'https://example.com/');
    await _waitFor(t, () => loaded(c, 'Example Domain'));
    expect(c.read(browserProvider).canGoBack, isFalse);
    expect(find.byTooltip('Back (⌘[)'), findsOneWidget);

    // A site name without https:// opens securely.
    await typeAddress(t, 'example.org');
    await _waitFor(t, () => c.read(browserProvider).url.host == 'example.org' && loaded(c, 'Example Domain'));
    await _waitFor(t, () => c.read(browserProvider).canGoBack, seconds: 5);
    var tab = c.read(browserProvider);
    expect(tab.url.toString(), startsWith('https://example.org'));
    expect(tab.canGoBack, isTrue);
    expect(find.text('example.org'), findsOneWidget, reason: 'address shown without https://');

    c.read(browserProvider.notifier).goBack();
    await _waitFor(t, () => c.read(browserProvider).url.host == 'example.com' && !c.read(browserProvider).loading);
    await _waitFor(t, () => c.read(browserProvider).canGoForward, seconds: 5);
    expect(c.read(browserProvider).url.host, 'example.com');
    expect(c.read(browserProvider).canGoForward, isTrue);

    c.read(browserProvider.notifier).goForward();
    await _waitFor(t, () => c.read(browserProvider).url.host == 'example.org' && !c.read(browserProvider).loading);
    expect(c.read(browserProvider).url.host, 'example.org');

    // Words become a Google search.
    await typeAddress(t, 'csc digital seva');
    await _waitFor(
      t,
      () => c.read(browserProvider).url.host.endsWith('google.com') && !c.read(browserProvider).loading,
    );
    tab = c.read(browserProvider);
    expect(tab.error, isNull, reason: '${tab.error?.kind} ${tab.error?.detail}');
    expect(tab.url.host, endsWith('google.com'));
    await disposeApp(t);
  });

  testWidgets('a site that does not exist shows the error page with Try again', (t) async {
    final c = await openBrowserAt(t, 'https://no-such-site.invalid/');
    await _waitFor(t, () => c.read(browserProvider).error != null);
    final error = c.read(browserProvider).error;
    expect(error, isNotNull);
    expect(error!.kind, BrowserErrorKind.hostNotFound, reason: error.detail);
    expect(find.text(BrowserErrorKind.hostNotFound.title), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    // Try again loads the same address again (and fails again).
    await t.tap(find.text('Try again'));
    await _waitFor(t, () => c.read(browserProvider).loading || c.read(browserProvider).error == null, seconds: 5);
    await _waitFor(t, () => c.read(browserProvider).error != null);
    expect(c.read(browserProvider).error?.kind, BrowserErrorKind.hostNotFound);
    await disposeApp(t);
  });
}
