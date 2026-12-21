import 'dart:io';

import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/applications/data/catalog_seeds.dart';
import 'package:cscsmartdesk/features/crm/data/crm_repository.dart';
import 'package:cscsmartdesk/features/crm/data/sealed_store.dart';
import 'package:cscsmartdesk/features/crm/presentation/crm_providers.dart';
import 'package:cscsmartdesk/features/guide/presentation/service_guide_screen.dart';
import 'package:cscsmartdesk/features/portals/data/portal_repository.dart';
import 'package:cscsmartdesk/features/portals/data/portal_seeds.dart';
import 'package:cscsmartdesk/features/portals/domain/portal.dart';
import 'package:cscsmartdesk/features/portals/presentation/portal_dashboard_screen.dart';
import 'package:cscsmartdesk/security/data_cipher.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../crm/crm_ui_test.dart' show containerOf;
import '../helpers/fakes.dart';
import '../id_cards/id_cards_flow_test.dart' show until;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

const _win = TargetPlatformVariant({TargetPlatform.windows});

/// Records what would have been opened in the browser.
class FakeLauncher extends PortalLauncher {
  final opened = <Uri>[];
  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('starter data', () {
    test('every starter portal is a valid https address with a unique id and a verification note', () {
      final ids = <String>{};
      for (final (id, name, url, _, _, note) in starterPortals) {
        expect(ids.add(id), isTrue, reason: 'duplicate $id');
        expect(portalUrlProblem(url), isNull, reason: url);
        expect(Uri.parse(url).scheme, 'https', reason: url);
        expect(name.trim(), isNotEmpty);
        expect(note, isNotEmpty, reason: '$id says how it was checked');
      }
      // Every category from the spec has at least one portal.
      for (final c in PortalCategory.values) {
        expect(starterPortals.any((p) => p.$4 == c), isTrue, reason: c.label);
      }
    });

    test('starter services link only to starter portals and ship no fees', () {
      final portalIds = {for (final p in starterPortals) p.$1};
      for (final (name, portalId, _, _) in starterServices) {
        if (portalId != null) expect(portalIds, contains(portalId), reason: name);
      }
      for (final row in catalogSeedRows()) {
        expect(row.governmentFeePaise.present, isFalse, reason: 'no government fees are invented');
        expect(row.serviceChargePaise.present, isFalse);
      }
    });

    test('url rules', () {
      expect(portalUrlProblem('https://saralharyana.gov.in/'), isNull);
      expect(portalUrlProblem('saralharyana.gov.in'), isNotNull);
      expect(portalUrlProblem('javascript:alert(1)'), isNotNull);
      expect(portalUrlProblem('file:///etc/passwd'), isNotNull);
      expect(portalUrlProblem('https://user:pw@example.gov.in/'), isNotNull);
      expect(isGovernmentHost('edisha.gov.in'), isTrue);
      expect(isGovernmentHost('x.nic.in'), isTrue);
      expect(isGovernmentHost('notgov.in'), isFalse);
      expect(isGovernmentHost('gov.in.example.com'), isFalse);
    });
  });

  group('repositories', () {
    late AppDatabase db;
    late PortalRepository portals;
    late CrmRepository crm;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory(), const [], const [], catalogSeedRows(), portalSeedRows());
      portals = PortalRepository(db);
      crm = CrmRepository(SealedStore(db, DataCipher(InMemorySecureStorage())), Directory.systemTemp);
    });
    tearDown(() => db.close());

    test('portals: save keeps usage, open is counted, delete and restore', () async {
      final all = await portals.watchAll().first;
      expect(all.length, starterPortals.length);
      final saral = all.firstWhere((p) => p.id == 'p-saral');
      expect(saral.governmentDomain, isTrue);
      expect(saral.lastVerifiedOn, starterCheckedOn);
      expect(all.firstWhere((p) => p.id == 'p-uidai').lastVerifiedOn, isNull, reason: 'not checked → not verified');

      final updates = portals.watchAll().skip(1).first;
      await portals.recordOpened('p-saral');
      expect((await updates).firstWhere((p) => p.id == 'p-saral').openCount, 1, reason: 'watchers are notified');
      await portals.recordOpened('p-saral');
      await portals.save(saral.copyWith(name: 'Saral', favorite: true));
      final after = (await portals.watchAll().first).firstWhere((p) => p.id == 'p-saral');
      expect((after.name, after.favorite, after.openCount), ('Saral', true, 2));
      expect(after.lastOpenedAt, isNotNull);

      await expectLater(
        portals.save(const Portal(id: 'x', name: 'Bad', url: 'javascript:alert(1)', category: PortalCategory.other)),
        throwsA(isA<PortalRejected>()),
      );

      await portals.delete('p-saral');
      await portals.delete('p-eshram');
      expect(await portals.restoreStarters(), 2);
      final restored = (await portals.watchAll().first).firstWhere((p) => p.id == 'p-saral');
      expect(restored.name, 'Saral Haryana', reason: 'restored as shipped');
    });

    test('deleting a portal unlinks services but keeps their portal name', () async {
      await portals.delete('p-passport');
      final passport = (await crm.watchCatalog().first).firstWhere((c) => c.name == 'Passport application');
      expect(passport.portalId, isNull);
      expect(passport.portal, 'Passport Seva');
    });

    test('guide fields are stored; links must be web addresses', () async {
      final pan = (await crm.watchCatalog().first).firstWhere((c) => c.name == 'PAN card – new');
      expect(pan.guideEmpty, isTrue);
      await crm.saveCatalogService(
        pan.copyWith(
          requiredDocuments: '1. Proof of identity\n- Proof of address\n\n• Photograph',
          governmentFeePaise: 10000,
          sourceUrl: 'https://www.protean-tinpan.com/',
          lastVerifiedOn: DateTime(2026, 12, 21),
        ),
      );
      final saved = (await crm.watchCatalog().first).firstWhere((c) => c.id == pan.id);
      expect(saved.documentList, ['Proof of identity', 'Proof of address', 'Photograph']);
      expect(saved.guideEmpty, isFalse);
      expect(checklistText(saved), contains('☐ Proof of address'));
      await expectLater(
        crm.saveCatalogService(saved.copyWith(officialUrl: 'not a link')),
        throwsA(isA<LedgerRejected>()),
      );
      expect(verificationStale(saved.lastVerifiedOn, DateTime(2027, 3, 1)), isFalse);
      expect(verificationStale(saved.lastVerifiedOn, DateTime(2027, 7, 1)), isTrue);
    });
  });

  group('screens', () {
    testWidgets(
      'portal launcher: search + Enter opens in the browser, favourites, recent, add and refuse bad links',
      variant: _win,
      (t) async {
        final launcher = FakeLauncher();
        await pumpApp(t, size: const Size(1700, 1150), overrides: [portalLauncherProvider.overrideWithValue(launcher)]);
        await openSection(t, AppSections.portals);
        final c = containerOf(t);
        await until(t, () => (c.read(portalsProvider).value?.length ?? 0) == starterPortals.length);
        expect(find.text('Haryana e-District'), findsWidgets, reason: 'category');
        expect(find.text('e-Disha Haryana (e-District)'), findsOneWidget);

        await t.enterText(
          find.widgetWithText(TextField, 'Search portals — press Enter to open the first match'),
          'saral',
        );
        await settle(t);
        expect(find.text('Saral Haryana'), findsOneWidget);
        expect(find.text('Haryana state portal'), findsOneWidget, reason: 'matched by category');
        await t.testTextInput.receiveAction(TextInputAction.done);
        await until(t, () => launcher.opened.isNotEmpty);
        expect(launcher.opened.single.toString(), 'https://saralharyana.gov.in/');
        await until(t, () => c.read(portalsProvider).value!.firstWhere((p) => p.id == 'p-saral').openCount == 1);

        await t.tap(
          find.descendant(
            of: find.ancestor(of: find.text('Saral Haryana'), matching: find.byType(PortalTile)),
            matching: find.byTooltip('Add to favourites'),
          ),
        );
        await until(t, () => c.read(portalsProvider).value!.firstWhere((p) => p.id == 'p-saral').favorite);

        // Clear search: home shows Favourites and Recently opened.
        await t.enterText(find.byType(TextField).first, '');
        await settle(t);
        expect(find.text('Favourites'), findsWidgets);
        expect(find.text('Recently opened'), findsWidgets);

        // Add a custom portal; a javascript: link is refused.
        await t.tap(find.widgetWithText(FilledButton, 'Add portal'));
        await settle(t);
        await t.enterText(find.widgetWithText(TextField, 'Name'), 'Test portal');
        await t.enterText(find.widgetWithText(TextField, 'Official web address'), 'javascript:alert(1)');
        await t.tap(find.text('Save'));
        await settle(t);
        expect(find.text('Only web addresses (https://) can be opened.'), findsWidgets);
        await t.enterText(find.widgetWithText(TextField, 'Official web address'), 'https://example.com/');
        await settle(t);
        expect(find.textContaining('not a gov.in domain'), findsOneWidget);
        await t.tap(find.text('Save'));
        await until(t, () => (c.read(portalsProvider).value?.length ?? 0) == starterPortals.length + 1);
        await disposeApp(t);
      },
    );

    testWidgets(
      'service guide: details need an official source for fees; checklist copy; verification',
      variant: _win,
      (t) async {
        final launcher = FakeLauncher();
        final clipboard = <String>[];
        await pumpApp(t, size: const Size(1700, 1150), overrides: [portalLauncherProvider.overrideWithValue(launcher)]);
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') clipboard.add((call.arguments as Map)['text'] as String);
          return null;
        });
        await openSection(t, AppSections.serviceGuide);
        final c = containerOf(t);
        await until(t, () => (c.read(catalogProvider).value?.length ?? 0) >= starterServices.length);
        expect(find.textContaining('SmartDesk ships none of them'), findsOneWidget);

        await t.tap(find.text('Passport application'));
        await settle(t);
        expect(find.textContaining('Not verified'), findsWidgets);
        expect(find.text('Not entered'), findsOneWidget, reason: 'no official fee shipped');
        await t.tap(find.text('Open Passport Seva'));
        await until(t, () => launcher.opened.isNotEmpty);
        expect(launcher.opened.single.host, 'www.passportindia.gov.in');

        await t.tap(find.widgetWithText(OutlinedButton, 'Edit'));
        await settle(t);
        await t.enterText(find.widgetWithText(TextField, 'Official government fee (₹)'), '1500');
        await t.enterText(
          find.widgetWithText(TextField, 'Required documents'),
          'Proof of address\nProof of date of birth',
        );
        await t.tap(find.widgetWithText(FilledButton, 'Save'));
        await settle(t);
        expect(find.textContaining('Add the official link the fee comes from'), findsOneWidget);
        await t.enterText(
          find.widgetWithText(TextField, 'Where you checked these details'),
          'https://www.passportindia.gov.in/',
        );
        await t.tap(find.text('I checked these details against the official source today'));
        await t.tap(find.widgetWithText(FilledButton, 'Save'));
        await until(
          t,
          () =>
              c.read(catalogProvider).value!.firstWhere((x) => x.name == 'Passport application').lastVerifiedOn != null,
        );
        expect(find.text('₹1,500.00'), findsWidgets);
        expect(find.textContaining('source: www.passportindia.gov.in'), findsOneWidget);

        await t.tap(find.text('Copy checklist'));
        await settle(t);
        expect(
          clipboard.last,
          'Documents for Passport application:\n☐ Proof of address\n☐ Proof of date of birth\n\nFee: ₹1,500',
        );
        await disposeApp(t);
      },
    );
  });
}
