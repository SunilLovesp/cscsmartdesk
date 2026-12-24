import 'dart:convert';
import 'dart:io';

import 'package:cscsmartdesk/core/providers/core_providers.dart';
import 'package:cscsmartdesk/core/theme/app_theme.dart';
import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/documents/data/drift_documents_repository.dart';
import 'package:cscsmartdesk/features/documents/domain/document_item.dart';
import 'package:cscsmartdesk/features/portals/data/portal_repository.dart';
import 'package:cscsmartdesk/features/portals/data/portal_seeds.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/browser_session_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/browser_settings_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/data/repositories/history_repository.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/browser_url_policy.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/internal_pages.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/screens/start_page_screen.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/widgets/studio_attach.dart';
import 'package:cscsmartdesk/services/files/file_service.dart';
import 'package:cscsmartdesk/widgets/app_messenger.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../crm/crm_ui_test.dart' show write;
import '../helpers/fakes.dart';
import '../id_cards/id_cards_flow_test.dart' show until;
import 'browser_test_helpers.dart';

Uri u(String s) => Uri.parse(s);

void main() {
  attachFromStudioTests();
  group('tabs', () {
    test('dragging moves a tab where it was dropped', () async {
      final c = await browserContainer();
      addTearDown(c.dispose);
      final tabs = c.read(browserTabsProvider.notifier);
      tabs.newTab(url: u('https://a.org/'));
      tabs.newTab(url: u('https://b.org/'));
      List<String> hosts() => [for (final t in c.read(browserTabsProvider).tabs) t.url.host];
      expect(hosts(), ['start', 'a.org', 'b.org']);
      tabs.moveTab(2, 0);
      expect(hosts(), ['b.org', 'start', 'a.org']);
      tabs.moveTab(0, 2);
      expect(hosts(), ['start', 'a.org', 'b.org']);
      tabs.moveTab(1, 1);
      expect(hosts(), ['start', 'a.org', 'b.org']);
      expect(c.read(browserProvider).url.host, 'b.org', reason: 'the tab in front stays in front');
    });

    test('new tabs and Home open the start page, or Google when that is turned off', () async {
      final c = await browserContainer();
      addTearDown(c.dispose);
      final tabs = c.read(browserTabsProvider.notifier);
      expect(c.read(browserProvider).url, InternalPage.start.url);
      await c.read(browserSettingsProvider.notifier).setStartPage(false);
      tabs.newTab();
      expect(c.read(browserProvider).url, BrowserUrls.home);
      final page = FakePage();
      tabs.attach(c.read(browserProvider).id, page);
      await c.read(browserSettingsProvider.notifier).setStartPage(true);
      tabs.goHome();
      expect(page.calls, ['load ${InternalPage.start.url}']);
    });
  });

  group('find and zoom', () {
    late ProviderContainer c;
    late FakePage page;
    late String id;
    BrowserTabsController tabs() => c.read(browserTabsProvider.notifier);

    setUp(() async {
      c = await browserContainer();
      id = tabs().newTab(url: u('https://pmkisan.gov.in/'));
      page = FakePage();
      tabs().attach(id, page);
    });
    tearDown(() => c.dispose());

    test('find highlights matches and steps through them; closing clears them', () {
      tabs().find('status');
      tabs().findResult(id, active: 1, matches: 4);
      expect((c.read(browserProvider).findActive, c.read(browserProvider).findMatches), (1, 4));
      tabs().findNext();
      tabs().findNext(forward: false);
      tabs().find('');
      expect(page.calls, ['find status', 'find next', 'find previous', 'clear find']);
      expect(c.read(browserProvider).findMatches, isNull);
    });

    test('zoom steps up and down, stops at the ends, and is kept per tab', () {
      tabs().zoomIn();
      tabs().zoomIn();
      expect(c.read(browserProvider).zoom, 1.25);
      tabs().resetZoom();
      for (var i = 0; i < 20; i++) {
        tabs().zoomOut();
      }
      expect(c.read(browserProvider).zoom, zoomSteps.first);
      expect(page.calls.take(3), ['zoom 1.1', 'zoom 1.25', 'zoom 1.0']);
      tabs().newTab(url: u('https://other.org/'));
      expect(c.read(browserProvider).zoom, 1.0, reason: 'each tab has its own zoom');
      tabs().select(id);
      expect(c.read(browserProvider).zoom, zoomSteps.first);
    });
  });

  group('WhatsApp Web', () {
    test('unread count from the title; only web.whatsapp.com counts', () {
      expect(whatsappUnread('(3) WhatsApp'), 3);
      expect(whatsappUnread('WhatsApp'), 0);
      expect(whatsappUnread(' (12) WhatsApp Business'), 12);
      expect(isWhatsApp(Uri.parse('https://web.whatsapp.com/')), isTrue);
      expect(isWhatsApp(Uri.parse('https://whatsapp.com.example.org/')), isFalse);
    });

    test('its tab comes to front, or is opened once (never private); unread shows for the top bar', () async {
      final c = await browserContainer();
      addTearDown(c.dispose);
      final tabs = c.read(browserTabsProvider.notifier);
      tabs.startTemporarySession();
      tabs.showWhatsApp();
      final wa = c.read(browserProvider);
      expect((wa.url, wa.private), (BrowserUrls.whatsapp, false), reason: 'sign-in kept even in a temporary session');
      tabs.newTab(url: u('https://a.org/'));
      tabs.showWhatsApp();
      expect(c.read(browserProvider).id, wa.id, reason: 'the same tab, not a second one');
      expect(c.read(browserTabsProvider).tabs.where((t) => isWhatsApp(t.url)), hasLength(1));
      expect(c.read(whatsappUnreadProvider), 0);
      tabs.titleChanged(wa.id, '(5) WhatsApp');
      expect(c.read(whatsappUnreadProvider), 5);
    });
  });

  testWidgets('start page: search, and portals open in this tab', (t) async {
    final db = AppDatabase(NativeDatabase.memory(), const [], const [], const [], portalSeedRows());
    SharedPreferences.setMockInitialValues({});
    final prefs = await t.runAsync(SharedPreferences.getInstance);
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs!),
        browserSessionStoreProvider.overrideWithValue(MemorySessionStore()),
        historyStoreProvider.overrideWithValue(MemoryHistory()),
      ],
    );
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(body: StartPageScreen()),
        ),
      ),
    );
    await write(t, () => c.read(portalRepositoryProvider).setFavorite('p-saral', true));
    await until(t, () => find.text('Favourite portals').evaluate().isNotEmpty);
    expect(find.text('Saral Haryana'), findsWidgets);

    await t.tap(find.text('Saral Haryana').first);
    await until(t, () => c.read(browserProvider).url.host == 'saralharyana.gov.in');
    expect(c.read(browserProvider).url.toString(), 'https://saralharyana.gov.in/');
    await until(t, () => c.read(portalsProvider).value!.firstWhere((p) => p.id == 'p-saral').openCount == 1);

    // Typing words searches Google in this tab.
    await t.enterText(find.byType(TextField), 'pm kisan status');
    await t.testTextInput.receiveAction(TextInputAction.go);
    await t.pump();
    expect(c.read(browserProvider).url.toString(), 'https://www.google.com/search?q=pm+kisan+status');

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    c.dispose();
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(db.close);
  });
}

void attachFromStudioTests() {
  testWidgets('attach from Document Studio: chosen PDFs reach the page as files', (t) async {
    final db = AppDatabase(NativeDatabase.memory());
    final dirs = (await t.runAsync(tempAppDirectories))!;
    final repo = DriftDocumentsRepository(db.documentsDao, FileService(dirs));
    SharedPreferences.setMockInitialValues({});
    final prefs = await t.runAsync(SharedPreferences.getInstance);
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appDirectoriesProvider.overrideWithValue(dirs),
        documentsRepositoryProvider.overrideWithValue(repo),
        sharedPreferencesProvider.overrideWithValue(prefs!),
        browserSessionStoreProvider.overrideWithValue(MemorySessionStore()),
        historyStoreProvider.overrideWithValue(MemoryHistory()),
      ],
    );
    final pdf = File(p.join(dirs.support.path, 'Ramesh Aadhaar.pdf'));
    await t.runAsync(() => pdf.writeAsBytes(utf8.encode('%PDF-1.4 ramesh')));
    await write(t, () => repo.importFile(pdf.path, DocumentSource.picker));
    final page = FakePage();
    final tabs = c.read(browserTabsProvider.notifier);
    final id = tabs.newTab(url: u('https://portal.example.gov.in/upload'));
    tabs.attach(id, page);

    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: AppTheme.light(),
          scaffoldMessengerKey: scaffoldMessengerKey,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) =>
                  TextButton(onPressed: () => attachFromStudio(context, ref), child: const Text('attach')),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('attach'));
    await until(t, () => find.text('Ramesh Aadhaar.pdf').evaluate().isNotEmpty);
    expect(find.text('Upload from Document Studio'), findsOneWidget);
    await t.tap(find.text('Ramesh Aadhaar.pdf'));
    await t.pump();
    await t.tap(find.text('Attach 1'));
    await until(t, () => page.attached.isNotEmpty);
    expect(page.calls.last, 'attach');
    expect(page.attached.single.name, 'Ramesh Aadhaar.pdf');
    expect(utf8.decode(page.attached.single.bytes), '%PDF-1.4 ramesh');
    expect(page.attached.single.mimeType, 'application/pdf');
    await until(t, () => find.textContaining('put in the upload field').evaluate().isNotEmpty);

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    c.dispose();
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(db.close);
  });
}
