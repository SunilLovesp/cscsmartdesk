import 'package:cscsmartdesk/core/providers/core_providers.dart';
import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/browser_session_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/history_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/browser_url_policy.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_session.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'browser_test_helpers.dart';

Uri u(String s) => Uri.parse(s);

void main() {
  late ProviderContainer c;
  BrowserTabsController tabs() => c.read(browserTabsProvider.notifier);
  BrowserSession session() => c.read(browserTabsProvider);
  List<String> hosts() => [for (final t in session().tabs) t.url.host];

  group('tabs', () {
    setUp(() async => c = await browserContainer());
    tearDown(() => c.dispose());

    test('starts with one home tab', () {
      expect(session().tabs, hasLength(1));
      expect(session().active.url, BrowserUrls.home);
      expect(session().restored, isTrue);
    });

    test('new tab opens in front; select and next/previous wrap around', () {
      final first = session().activeId;
      final second = tabs().newTab(url: u('https://a.example.org/'));
      expect(session().activeId, second);
      expect(hosts(), ['www.google.com', 'a.example.org']);
      tabs().select(first);
      expect(session().activeId, first);
      tabs().selectNext();
      expect(session().activeId, second);
      tabs().selectNext();
      expect(session().activeId, first, reason: 'wraps');
      tabs().selectNext(backwards: true);
      expect(session().activeId, second);
    });

    test('each tab keeps its own page state and commands', () {
      final a = session().activeId;
      final b = tabs().newTab(url: u('https://b.example.org/'));
      final pageA = FakePage();
      final pageB = FakePage();
      tabs().attach(a, pageA);
      tabs().attach(b, pageB);
      tabs().loadStarted(a, u('https://a.example.org/'));
      tabs().historyChanged(b, canGoBack: true, canGoForward: false);
      expect(session().byId(a)!.loading, isTrue);
      expect(session().byId(b)!.loading, isFalse);

      // Toolbar commands go to the tab in front (b).
      tabs().goBack();
      tabs().submitAddress('pm kisan');
      expect(pageB.calls, ['back', 'load https://www.google.com/search?q=pm+kisan']);
      expect(pageA.calls, isEmpty);

      // Switching tabs takes focus from the page that was in front.
      tabs().select(a);
      expect(pageB.calls.last, 'release focus');
      expect(c.read(browserProvider).id, a);
    });

    test('closing: the neighbour comes to front; the last tab is replaced; closed tabs reopen in place', () {
      final a = session().activeId;
      final b = tabs().newTab(url: u('https://b.example.org/'));
      final cTab = tabs().newTab(url: u('https://c.example.org/'));
      tabs().select(b);
      tabs().closeTab(b);
      expect(hosts(), ['www.google.com', 'c.example.org']);
      expect(session().activeId, cTab, reason: 'the tab to the right');
      tabs().closeActiveTab();
      expect(session().activeId, a, reason: 'no tab to the right: the one to the left');

      expect(tabs().reopenClosedTab(), isTrue);
      expect(hosts(), ['www.google.com', 'c.example.org']);
      expect(tabs().reopenClosedTab(), isTrue);
      expect(hosts(), ['www.google.com', 'b.example.org', 'c.example.org'], reason: 'back where it was');
      expect(session().active.url.host, 'b.example.org');
      expect(tabs().reopenClosedTab(), isFalse);

      tabs().closeOtherTabs(session().activeId);
      expect(hosts(), ['b.example.org']);
      tabs().closeActiveTab();
      expect(session().tabs, hasLength(1));
      expect(session().active.url, BrowserUrls.home, reason: 'never left without a tab');
    });

    test('only the last ten closed tabs are remembered', () {
      for (var i = 0; i < 12; i++) {
        tabs().closeTab(tabs().newTab(url: u('https://t$i.example.org/')));
      }
      expect(session().closed, hasLength(BrowserSession.closedLimit));
      expect(session().closed.first.url.host, 't2.example.org');
    });

    test('a pop-up opens next to its page, in front, and takes over the engine window once', () {
      final a = session().activeId;
      tabs().newTab(url: u('https://other.example.org/'));
      tabs().select(a);
      tabs().openPopup(fromId: a, windowId: 7, url: u('https://login.example.org/'));
      expect(hosts(), ['www.google.com', 'login.example.org', 'other.example.org']);
      final popup = session().active;
      expect(popup.windowId, 7);
      tabs().attach(popup.id, FakePage());
      expect(session().byId(popup.id)!.windowId, isNull, reason: 'not reused if the page is rebuilt');
    });

    test('duplicate opens the same address next to it', () {
      final a = session().activeId;
      tabs().duplicateTab(a);
      expect(session().tabs, hasLength(2));
      expect(session().tabs[1].url, session().tabs[0].url);
      expect(session().activeId, isNot(a));
    });

    test('open() puts a portal in a new tab', () {
      tabs().open(u('https://saralharyana.gov.in/'));
      expect(hosts(), ['www.google.com', 'saralharyana.gov.in']);
      expect(session().active.url.host, 'saralharyana.gov.in');
    });
  });

  group('saved between runs', () {
    test('tabs (web pages only) are saved shortly after a change and come back in order', () async {
      final store = MemorySessionStore();
      c = await browserContainer(store);
      final b = tabs().newTab(url: u('https://b.example.org/x'));
      tabs().titleChanged(b, 'Bee');
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(store.saves, 1, reason: 'several changes, one save');
      expect(
        [for (final t in store.saved) (t.url, t.title, t.active)],
        [('https://www.google.com/', '', false), ('https://b.example.org/x', 'Bee', true)],
      );
      c.dispose();

      // Next start.
      c = await browserContainer(store);
      expect(hosts(), ['www.google.com', 'b.example.org']);
      expect(session().active.title, 'Bee');
      expect(session().activeId, b);
      c.dispose();
    });

    test('unsafe or broken saved addresses are skipped; nothing saved means one home tab', () async {
      c = await browserContainer(
        MemorySessionStore([
          (id: '1', url: 'file:///etc/passwd', title: '', active: true),
          (id: '2', url: 'not a url', title: '', active: false),
          (id: '3', url: 'https://ok.example.org/', title: 'OK', active: false),
        ]),
      );
      expect(hosts(), ['ok.example.org']);
      c.dispose();
      c = await browserContainer(MemorySessionStore([(id: '1', url: 'javascript:alert(1)', title: '', active: true)]));
      expect(hosts(), ['www.google.com']);
      c.dispose();
    });

    test('a portal opened before the saved tabs are back stays in front, after them', () async {
      final store = MemorySessionStore([(id: 's1', url: 'https://saved.example.org/', title: 'Saved', active: true)]);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      c = ProviderContainer(
        overrides: [
          browserSessionStoreProvider.overrideWithValue(store),
          historyStoreProvider.overrideWithValue(MemoryHistory()),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      c.read(browserTabsProvider.notifier).open(u('https://pmkisan.gov.in/'));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(hosts(), ['saved.example.org', 'www.google.com', 'pmkisan.gov.in']);
      expect(session().active.url.host, 'pmkisan.gov.in');
      c.dispose();
    });

    test('the database store keeps order, titles and the tab in front', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = DriftBrowserSessionStore(db);
      await store.save([
        (id: 'b', url: 'https://b.org/', title: 'B', active: false),
        (id: 'a', url: 'https://a.org/', title: 'A', active: true),
      ]);
      await store.save([
        (id: 'a', url: 'https://a.org/', title: 'A', active: true),
        (id: 'c', url: 'https://c.org/', title: 'C', active: false),
      ]);
      expect(await store.load(), [
        (id: 'a', url: 'https://a.org/', title: 'A', active: true),
        (id: 'c', url: 'https://c.org/', title: 'C', active: false),
      ]);
    });
  });
}
