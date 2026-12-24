import 'package:cscsmartdesk/core/providers/core_providers.dart';
import 'package:cscsmartdesk/core/theme/app_theme.dart';
import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/bookmarks_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/browser_session_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/browser_settings_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/history_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/bookmark_file.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/internal_pages.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/bookmark.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_history.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_tab.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/screens/bookmarks_screen.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/screens/browser_history_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../crm/crm_ui_test.dart' show write;
import '../id_cards/id_cards_flow_test.dart' show until;
import 'browser_test_helpers.dart';

Uri u(String s) => Uri.parse(s);
String? safe(String s) => historySafeUrl(u(s))?.toString();

const chromeExport = '''
<!DOCTYPE NETSCAPE-Bookmark-file-1>
<META HTTP-EQUIV="Content-Type" CONTENT="text/html; charset=UTF-8">
<TITLE>Bookmarks</TITLE>
<H1>Bookmarks</H1>
<DL><p>
    <DT><H3 ADD_DATE="1" PERSONAL_TOOLBAR_FOLDER="true">Bookmarks bar</H3>
    <DL><p>
        <DT><A HREF="https://saralharyana.gov.in/" ADD_DATE="1">Saral &amp; more</A>
        <DT><H3>Kisan</H3>
        <DL><p>
            <DT><A HREF="https://pmkisan.gov.in/">PM-Kisan</A>
            <DT><A HREF="javascript:alert(1)">Bookmarklet</A>
        </DL><p>
    </DL><p>
    <DT><A HREF="file:///C:/secret.pdf">Local file</A>
    <DT><A HREF='https://eshram.gov.in/'>e-Shram</A>
</DL><p>
''';

void main() {
  group('history addresses', () {
    test('secrets and ID numbers are removed before anything is stored', () {
      expect(safe('https://x.gov.in/a?otp=123456&lang=hi'), 'https://x.gov.in/a?lang=hi');
      expect(safe('https://x.gov.in/login?username=ram&password=p'), 'https://x.gov.in/login');
      expect(safe('https://x.gov.in/s?aadhaarNo=1234&step=2'), 'https://x.gov.in/s?step=2');
      expect(safe('https://x.gov.in/s?ref=987654321012'), 'https://x.gov.in/s', reason: 'long number');
      expect(safe('https://x.gov.in/cb?code=abc&state=xyz&sessionId=1'), 'https://x.gov.in/cb');
      expect(safe('https://user:pass@x.gov.in/#token=abc'), 'https://x.gov.in/');
    });

    test('ordinary pages and searches are kept as they are', () {
      expect(
        safe('https://www.google.com/search?q=pm+kisan+status'),
        'https://www.google.com/search?q=pm+kisan+status',
      );
      expect(
        safe('https://pmkisan.gov.in/BeneficiaryStatus_New.aspx'),
        'https://pmkisan.gov.in/BeneficiaryStatus_New.aspx',
      );
    });

    test('only web pages go into history', () {
      expect(safe('blob:https://x.org/1'), isNull);
      expect(safe('smartdesk://history'), isNull);
      expect(safe('about:blank'), isNull);
    });

    test('grouped by day, newest first', () {
      HistoryEntry e(int id, DateTime at) =>
          HistoryEntry(id: id, url: u('https://x.org/$id'), title: '', visitedAt: at);
      final groups = historyByDay([
        e(1, DateTime(2026, 12, 23, 9)),
        e(2, DateTime(2026, 12, 24, 8)),
        e(3, DateTime(2026, 12, 24, 18)),
      ]);
      expect(
        [
          for (final (d, list) in groups) '${d.day}: ${[for (final x in list) x.id].join(',')}',
        ],
        ['24: 3,2', '23: 1'],
      );
    });
  });

  group('history store', () {
    late AppDatabase db;
    late HistoryRepository repo;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = HistoryRepository(db);
    });
    tearDown(() => db.close());

    test('a reload of the same page updates the visit; titles arrive later', () async {
      await repo.record(u('https://a.org/'), '', DateTime(2026, 12, 24, 10));
      await repo.updateTitle(u('https://a.org/'), 'A site');
      await repo.record(u('https://a.org/'), '', DateTime(2026, 12, 24, 11));
      await repo.record(u('https://b.org/'), 'B', DateTime(2026, 12, 24, 12));
      final all = await repo.watch().first;
      expect(
        [for (final e in all) (e.url.host, e.title, e.visitedAt.hour)],
        [('b.org', 'B', 12), ('a.org', 'A site', 11)],
      );
    });

    test('search, delete, trim to the chosen period, clear', () async {
      final now = DateTime(2026, 12, 24);
      await repo.record(u('https://saralharyana.gov.in/'), 'Saral', now.subtract(const Duration(days: 40)));
      await repo.record(u('https://pmkisan.gov.in/'), 'PM Kisan', now.subtract(const Duration(days: 2)));
      await repo.record(u('https://eshram.gov.in/'), 'e-Shram', now);
      expect((await repo.watch(query: 'kisan').first).single.title, 'PM Kisan');
      expect((await repo.watch(query: 'eshram').first).single.title, 'e-Shram', reason: 'matches the address');
      expect(await repo.prune(HistoryRetention.month, now: now), 1);
      final left = await repo.watch().first;
      expect(left, hasLength(2));
      await repo.delete(left.first.id);
      expect(await repo.watch().first, hasLength(1));
      expect(await repo.prune(HistoryRetention.off), 1, reason: 'history off removes everything');
    });
  });

  group('tabs record visits', () {
    test('finished pages are recorded safely; failed pages and SmartDesk pages are not', () async {
      final history = MemoryHistory();
      final c = await browserContainer(null, history);
      addTearDown(c.dispose);
      final tabs = c.read(browserTabsProvider.notifier);
      final id = c.read(browserProvider).id;
      tabs.loadStarted(id, u('https://x.gov.in/verify?otp=482913&lang=en'));
      tabs.loadStopped(id, u('https://x.gov.in/verify?otp=482913&lang=en'));
      tabs.titleChanged(id, 'Verify');
      expect(history.visits, [('https://x.gov.in/verify?lang=en', 'Verify')]);

      tabs.loadStarted(id, u('https://down.example.org/'));
      tabs.failed(id, BrowserLoadError(url: u('https://down.example.org/'), kind: BrowserErrorKind.unreachable));
      tabs.loadStopped(id, u('https://down.example.org/'));
      expect(history.visits, hasLength(1));

      tabs.openInternal(InternalPage.history);
      tabs.loadStopped(c.read(browserProvider).id, InternalPage.history.url);
      expect(history.visits, hasLength(1));
    });

    test('nothing is recorded when history is off', () async {
      final history = MemoryHistory();
      final c = await browserContainer(null, history, {
        BrowserSettingsController.key: '{"historyRetention":"off","showBookmarksBar":true}',
      });
      addTearDown(c.dispose);
      final id = c.read(browserProvider).id;
      c.read(browserTabsProvider.notifier).loadStopped(id, u('https://a.org/'));
      expect(history.visits, isEmpty);
      expect(c.read(browserSettingsProvider).historyRetention, HistoryRetention.off);
    });
  });

  group('SmartDesk pages as tabs', () {
    test('open once; a second request brings the tab to front; never saved or remembered', () async {
      final store = MemorySessionStore();
      final c = await browserContainer(store);
      addTearDown(c.dispose);
      final tabs = c.read(browserTabsProvider.notifier);
      tabs.openInternal(InternalPage.history);
      final historyTab = c.read(browserProvider).id;
      tabs.openInternal(InternalPage.bookmarks);
      tabs.openInternal(InternalPage.history);
      expect(c.read(browserProvider).id, historyTab);
      expect(c.read(browserTabsProvider).tabs, hasLength(3));
      expect(c.read(browserProvider).displayTitle, 'History');
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(store.saved.map((t) => t.url), ['https://www.google.com/'], reason: 'SmartDesk pages are not saved');
      tabs.closeTab(historyTab);
      expect(c.read(browserTabsProvider).closed, isEmpty);
    });
  });

  group('bookmarks', () {
    late AppDatabase db;
    late BookmarksRepository repo;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = BookmarksRepository(db);
    });
    tearDown(() => db.close());

    test('folders, order, moving, and a folder never goes inside itself', () async {
      final saral = await repo.add(title: 'Saral', url: u('https://saralharyana.gov.in/'));
      final folder = await repo.addFolder(title: 'Haryana');
      final sub = await repo.addFolder(title: 'Ration', parentId: folder);
      await repo.add(title: 'ePDS', url: u('https://epds.haryanafood.gov.in/'), parentId: sub);
      await repo.update(saral, move: true, parentId: folder, root: BookmarkRoot.bar);
      await repo.add(title: 'Other', url: u('https://x.org/'), root: BookmarkRoot.other);

      final tree = bookmarkTree(await repo.all());
      expect([for (final n in tree[BookmarkRoot.bar]!) n.bookmark.title], ['Haryana']);
      expect([for (final n in tree[BookmarkRoot.bar]!.single.children) n.bookmark.title], ['Ration', 'Saral']);
      expect(tree[BookmarkRoot.other]!.single.bookmark.title, 'Other');
      expect(() => repo.update(folder, move: true, parentId: sub), throwsArgumentError);

      await repo.update(saral, title: 'Saral Haryana', url: u('https://saralharyana.gov.in/home'));
      expect((await repo.all()).firstWhere((b) => b.id == saral).url.toString(), 'https://saralharyana.gov.in/home');
      await repo.delete(folder);
      expect((await repo.all()).map((b) => b.title), ['Other'], reason: 'folder contents go with it');
      await repo.deleteUrl(u('https://x.org/'));
      expect(await repo.all(), isEmpty);
    });

    test('a Chrome/Edge bookmarks file: web links only, folders kept', () {
      final items = parseBookmarkFile(chromeExport);
      expect(items.map((i) => i.title), ['Bookmarks bar', 'e-Shram']);
      final bar = items.first;
      expect(bar.children.map((c) => c.title), ['Saral & more', 'Kisan']);
      expect(bar.children[1].children.single.url.toString(), 'https://pmkisan.gov.in/');
      expect(items.fold(0, (n, i) => n + i.linkCount), 3, reason: 'bookmarklet and file: skipped');
    });

    test('import goes into one new folder; export reads back the same', () async {
      final count = await repo.import(parseBookmarkFile(chromeExport), folderTitle: 'Imported 24 Dec 2026');
      expect(count, 3);
      final tree = bookmarkTree(await repo.all());
      expect(tree[BookmarkRoot.bar], isEmpty, reason: 'nothing existing is changed');
      expect(tree[BookmarkRoot.other]!.single.bookmark.title, 'Imported 24 Dec 2026');

      final html = writeBookmarkFile(tree, now: DateTime(2026, 12, 24));
      final again = parseBookmarkFile(html);
      expect(again.map((i) => i.title), ['Bookmarks bar', 'Other bookmarks']);
      expect(again.fold(0, (n, i) => n + i.linkCount), 3);
      expect(html, contains('Saral &amp; more'));
    });
  });

  group('pages', () {
    late AppDatabase db;
    late ProviderContainer c;

    Future<void> pump(WidgetTester t, Widget page) async {
      db = AppDatabase(NativeDatabase.memory());
      SharedPreferences.setMockInitialValues({});
      final prefs = await t.runAsync(SharedPreferences.getInstance);
      c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs!),
          browserSessionStoreProvider.overrideWithValue(MemorySessionStore()),
        ],
      );
      await t.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(body: page),
          ),
        ),
      );
    }

    /// Like disposeApp: let pending database work finish on the test clock
    /// before closing, or the close waits forever for it.
    Future<void> finish(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
      c.dispose();
      await t.pump(const Duration(seconds: 1));
      await t.runAsync(db.close);
    }

    bool shows(String text) => find.text(text).evaluate().isNotEmpty;

    testWidgets('history: grouped, searchable, entries can be removed', (t) async {
      await pump(t, const BrowserHistoryScreen());
      final repo = c.read(historyRepositoryProvider);
      await write(t, () => repo.record(u('https://pmkisan.gov.in/'), 'PM Kisan', DateTime.now()));
      await write(t, () => repo.record(u('https://eshram.gov.in/'), 'e-Shram', DateTime.now()));
      await until(t, () => shows('PM Kisan') && shows('e-Shram'));
      expect(find.text('Today'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'shram');
      await until(t, () => !shows('PM Kisan'));
      expect(find.text('e-Shram'), findsOneWidget);
      await t.tap(find.byTooltip('Remove from history'));
      await until(t, () => !shows('e-Shram'));
      expect(find.text('e-Shram'), findsNothing);
      await finish(t);
    });

    testWidgets('bookmarks: both places and folders are listed', (t) async {
      await pump(t, const BookmarksScreen());
      final repo = c.read(bookmarksRepositoryProvider);
      await write(t, () async {
        final f = await repo.addFolder(title: 'Haryana');
        await repo.add(title: 'Saral', url: u('https://saralharyana.gov.in/'), parentId: f);
        await repo.add(title: 'DigiLocker', url: u('https://www.digilocker.gov.in/'), root: BookmarkRoot.other);
        return null;
      });
      await until(t, () => shows('Haryana') && shows('DigiLocker'));
      expect(find.text('Bookmarks bar'), findsOneWidget);
      expect(find.text('Other bookmarks'), findsOneWidget);
      await t.tap(find.text('Haryana'));
      await until(t, () => shows('Saral'));
      expect(find.text('Saral'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'digi');
      await t.pump();
      expect(find.text('Haryana'), findsNothing);
      expect(find.text('DigiLocker'), findsOneWidget);
      await finish(t);
    });
  });
}
