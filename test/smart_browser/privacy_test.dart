import 'package:cscsmartdesk/core/providers/core_providers.dart';
import 'package:cscsmartdesk/core/theme/app_theme.dart';
import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/browser_session_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/browser_settings_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/downloads_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/history_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/site_permissions_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/internal_pages.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_download.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/screens/browser_settings_screen.dart';
import 'package:cscsmartdesk/features/smart_browser/services/browser_privacy_service.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'browser_test_helpers.dart';

Uri u(String s) => Uri.parse(s);

void main() {
  group('private tabs', () {
    test('never saved, recorded or remembered; pop-ups stay private', () async {
      final store = MemorySessionStore();
      final history = MemoryHistory();
      final c = await browserContainer(store, history);
      addTearDown(c.dispose);
      final tabs = c.read(browserTabsProvider.notifier);
      final id = tabs.newTab(url: u('https://myaadhaar.uidai.gov.in/'), private: true);
      expect(c.read(browserProvider).private, isTrue);

      tabs.loadStopped(id, u('https://myaadhaar.uidai.gov.in/download'));
      tabs.titleChanged(id, 'Download Aadhaar');
      expect(history.visits, isEmpty, reason: 'no history');

      tabs.openPopup(fromId: id, windowId: 3, url: u('https://myaadhaar.uidai.gov.in/otp'));
      expect(c.read(browserProvider).private, isTrue, reason: 'shares its page session');

      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(store.saved, isEmpty, reason: 'not saved for next start (nor the start page)');

      tabs.closePrivateTabs();
      expect(c.read(browserTabsProvider).privateCount, 0);
      expect(c.read(browserTabsProvider).closed, isEmpty, reason: 'not remembered');
      expect(tabs.reopenClosedTab(), isFalse);
    });

    test('temporary session: new tabs are private until it ends, then they all close', () async {
      final c = await browserContainer();
      addTearDown(c.dispose);
      final tabs = c.read(browserTabsProvider.notifier);
      tabs.startTemporarySession();
      expect(c.read(browserTabsProvider).temporarySession, isTrue);
      expect(c.read(browserProvider).private, isTrue);
      tabs.open(u('https://pmkisan.gov.in/'));
      tabs.newTab();
      expect(c.read(browserTabsProvider).privateCount, 3);
      tabs.endTemporarySession();
      final s = c.read(browserTabsProvider);
      expect((s.temporarySession, s.privateCount, s.tabs.length), (false, 0, 1));
      expect(s.active.private, isFalse);
    });

    test('with "bring back tabs" off nothing is saved or restored', () async {
      final store = MemorySessionStore([(id: 's', url: 'https://saved.example.org/', title: '', active: true)]);
      final c = await browserContainer(store, null, {BrowserSettingsController.key: '{"restoreTabs":false}'});
      addTearDown(c.dispose);
      expect(c.read(browserTabsProvider).tabs.single.url, InternalPage.start.url);
      c.read(browserTabsProvider.notifier).newTab(url: u('https://x.org/'));
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(store.saved, isEmpty);
    });

    test('end of day: every tab closes and the saved tabs are forgotten', () async {
      final store = MemorySessionStore();
      final c = await browserContainer(store);
      addTearDown(c.dispose);
      final tabs = c.read(browserTabsProvider.notifier);
      tabs.newTab(url: u('https://a.org/'));
      tabs.startTemporarySession();
      expect(await tabs.resetTabs(), 3);
      final s = c.read(browserTabsProvider);
      expect((s.tabs.length, s.temporarySession, s.closed.length), (1, false, 0));
      expect(store.saved, isEmpty);
    });
  });

  group('site permissions', () {
    test('remembered per site, kept in preferences, can be forgotten', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      final rules = c.read(sitePermissionsProvider.notifier);
      expect(rules.decision('pmkisan.gov.in', SitePermission.camera), isNull, reason: 'ask');
      await rules.remember('PMKISAN.gov.in', SitePermission.camera, allowed: true);
      await rules.remember('ads.example.org', SitePermission.microphone, allowed: false);
      c.dispose();

      c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(c.dispose);
      final again = c.read(sitePermissionsProvider.notifier);
      expect(again.decision('pmkisan.gov.in', SitePermission.camera), isTrue);
      expect(again.decision('pmkisan.gov.in', SitePermission.microphone), isNull);
      expect(again.decision('ads.example.org', SitePermission.microphone), isFalse);
      await again.remember('pmkisan.gov.in', SitePermission.camera, allowed: false);
      expect(again.decision('pmkisan.gov.in', SitePermission.camera), isFalse, reason: 'answer replaced');
      await again.forget('pmkisan.gov.in', SitePermission.camera);
      expect(c.read(sitePermissionsProvider), hasLength(1));
      await again.forgetAll();
      expect(c.read(sitePermissionsProvider), isEmpty);
    });
  });

  group('clearing data', () {
    test("SmartDesk's own browser data is removed on request", () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = MemorySessionStore([(id: 's', url: 'https://a.org/', title: '', active: true)]);
      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          browserSessionStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(c.dispose);
      await c.read(historyRepositoryProvider).record(u('https://a.org/'), 'A', DateTime.now());
      await c
          .read(downloadsRepositoryProvider)
          .save(
            BrowserDownload(
              id: 'd',
              fileName: 'a.pdf',
              url: u('https://a.org/a.pdf'),
              startedAt: DateTime.now(),
              status: DownloadStatus.done,
            ),
          );
      // Cookies and cache belong to the web engine, which tests do not have.
      final note = await c.read(browserPrivacyServiceProvider).clear(BrowserDataKind.values.toSet());
      expect(note, isNull);
      expect(await c.read(historyRepositoryProvider).watch().first, isEmpty);
      expect(await c.read(downloadsRepositoryProvider).watch().first, isEmpty);
      expect(store.saved, isEmpty);
    });
  });

  testWidgets('settings page: privacy switches and the temporary session', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await t.runAsync(SharedPreferences.getInstance);
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs!),
        browserSessionStoreProvider.overrideWithValue(MemorySessionStore()),
        historyStoreProvider.overrideWithValue(MemoryHistory()),
      ],
    );
    addTearDown(c.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(body: BrowserSettingsScreen()),
        ),
      ),
    );
    await t.pump();
    expect(find.text('Bring back tabs when SmartDesk starts'), findsOneWidget);
    await t.tap(find.text('Bring back tabs when SmartDesk starts'));
    await t.pump();
    expect(c.read(browserSettingsProvider).restoreTabs, isFalse);
    await t.tap(find.text('Start'));
    await t.pump();
    expect(c.read(browserTabsProvider).temporarySession, isTrue);
    expect(find.text('Temporary session is on'), findsOneWidget);
    await t.tap(find.text('End session'));
    await t.pump();
    expect(c.read(browserTabsProvider).temporarySession, isFalse);
    await t.scrollUntilVisible(find.text('No remembered answers yet.'), 200);
    expect(find.text('No remembered answers yet.'), findsOneWidget);
    // Let the tab-saving delay run out before the test ends.
    await t.pump(const Duration(seconds: 1));
  });
}
