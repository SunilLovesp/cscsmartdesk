import 'dart:convert';

import 'package:cscsmartdesk/app/app.dart';
import 'package:cscsmartdesk/core/constants/app_constants.dart';
import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/core/providers/core_providers.dart';
import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/applications/data/catalog_seeds.dart';
import 'package:cscsmartdesk/features/autofill/data/template_repository.dart';
import 'package:cscsmartdesk/features/photo_tools/data/presets_repository.dart';
import 'package:cscsmartdesk/features/portals/data/portal_seeds.dart';
import 'package:cscsmartdesk/features/snippets/data/snippet_seeds.dart';
import 'package:cscsmartdesk/features/wallet/data/wallet_seeds.dart';
import 'package:cscsmartdesk/security/app_lock_controller.dart';
import 'package:cscsmartdesk/security/biometric_service.dart';
import 'package:cscsmartdesk/security/secure_storage_service.dart';
import 'package:cscsmartdesk/services/device/device_info_service.dart';
import 'package:cscsmartdesk/services/printing/print_service.dart';
import 'package:cscsmartdesk/widgets/shell/app_sidebar.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_printing.dart';
import 'helpers/fakes.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  bool pinConfigured = false,
  bool lockOnStartup = false,
  String? themeMode,
  Size size = const Size(1400, 900),

  /// Widget tests have no native printing plugin; on-device integration
  /// tests must use the real one.
  bool fakePrinting = true,
  List<Override> overrides = const [],
}) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  if (fakePrinting) installFakePrinting();
  SharedPreferences.setMockInitialValues({
    PrefKeys.appSettings: jsonEncode({'lockOnStartup': lockOnStartup, 'themeMode': ?themeMode}),
  });
  final prefs = await SharedPreferences.getInstance();
  final dirs = await tester.runAsync(tempAppDirectories);
  final db = AppDatabase(
    NativeDatabase.memory(),
    presetSeedRows(),
    templateSeedRows(),
    catalogSeedRows(),
    portalSeedRows(),
    const [],
    walletSeedRows(),
    snippetSeedRows(),
  );

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDirectoriesProvider.overrideWithValue(dirs!),
        appDatabaseProvider.overrideWithValue(db),
        secureStorageProvider.overrideWithValue(InMemorySecureStorage()),
        pinConfiguredAtStartupProvider.overrideWithValue(pinConfigured),
        biometricAvailableProvider.overrideWith((_) async => false),
        printersProvider.overrideWith((_) async => const []),
        deviceProfileProvider.overrideWith((_) async => throw UnimplementedError()),
        ...overrides,
      ],
      child: const SmartDeskApp(),
    ),
  );
  await tester.pump();
  await tester.pump();

  _db = db;
}

AppDatabase? _db;

/// Must run inside the test body: unmounting cancels Drift stream queries,
/// whose cleanup timer has to fire before the framework's pending-timer check.
Future<void> disposeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await tester.runAsync(() async => _db?.close());
  _db = null;
}

const desktops = TargetPlatformVariant({TargetPlatform.windows, TargetPlatform.macOS});

/// Fixed pumps instead of pumpAndSettle, which never returns while a
/// progress indicator is animating.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  final sidebar = find.byType(AppSidebar);
  final expandedBrand = find.text('Service Centre Suite');

  Future<void> pressShortcut(WidgetTester tester, LogicalKeyboardKey key, {bool shift = false}) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(key);
    if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
  }

  testWidgets('starts on the dashboard with the sidebar', variant: desktops, (tester) async {
    await pumpApp(tester);
    expect(find.text('Quick tools'), findsOneWidget);
    expect(sidebar, findsOneWidget);
    expect(expandedBrand, findsOneWidget);
    // The sidebar list is lazy: scroll each entry into view before checking.
    final sidebarScroll = find.descendant(of: sidebar, matching: find.byType(Scrollable));
    for (final s in AppSections.all) {
      final item = find.descendant(of: sidebar, matching: find.text(s.label));
      await tester.scrollUntilVisible(item, 80, scrollable: sidebarScroll);
      expect(item, findsOneWidget, reason: s.label);
    }
    await disposeApp(tester);
  });

  testWidgets('every section opens from the sidebar', variant: desktops, (tester) async {
    await pumpApp(tester);
    final sidebarScroll = find.descendant(of: sidebar, matching: find.byType(Scrollable));
    for (final s in AppSections.all) {
      final item = find.descendant(of: sidebar, matching: find.text(s.label));
      await tester.scrollUntilVisible(item, 80, scrollable: sidebarScroll);
      await tester.tap(item);
      await settle(tester);
      // Page headers show the section description (the dashboard shows a greeting).
      expect(find.text(s == AppSections.dashboard ? 'Quick tools' : s.description), findsWidgets, reason: s.label);
      // Built sections must show their real screen, planned ones the placeholder.
      expect(find.text('This section is on the way'), s.available ? findsNothing : findsOneWidget, reason: s.label);
    }
    await disposeApp(tester);
  });

  testWidgets(
    'keyboard shortcuts navigate (Ctrl on Windows)',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      await pumpApp(tester);
      await pressShortcut(tester, LogicalKeyboardKey.digit2);
      expect(find.text('No documents yet'), findsOneWidget);
      await pressShortcut(tester, LogicalKeyboardKey.digit6);
      expect(find.text(AppSections.scanner.description), findsWidgets);
      await pressShortcut(tester, LogicalKeyboardKey.comma);
      expect(find.text('Appearance'), findsOneWidget);
      await disposeApp(tester);
    },
  );

  testWidgets(
    'Ctrl+K search finds a section and Enter opens it',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      await pumpApp(tester);
      await pressShortcut(tester, LogicalKeyboardKey.keyK);
      expect(find.text('Search sections, actions and documents…'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'udhaar'); // keyword for Daily Khata
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      expect(find.text(AppSections.khata.description), findsWidgets);
      await disposeApp(tester);
    },
  );

  testWidgets(
    'Ctrl+/ opens the keyboard shortcuts sheet',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      await pumpApp(tester);
      await pressShortcut(tester, LogicalKeyboardKey.slash);
      expect(find.text('Keyboard shortcuts'), findsWidgets);
      expect(find.text('Ctrl'), findsWidgets);
      await disposeApp(tester);
    },
  );

  testWidgets('notifications show system notices and navigate', variant: desktops, (tester) async {
    await pumpApp(tester);
    await settle(tester);
    expect(find.text('2'), findsOneWidget, reason: 'badge: PIN warning + backup notice');

    await tester.tap(find.byIcon(Icons.notifications_rounded));
    await settle(tester);
    expect(find.text('Protect this computer'), findsOneWidget);

    await tester.tap(find.text('Protect this computer'));
    await settle(tester);
    expect(find.text('App lock'), findsOneWidget);
    expect(find.text('1'), findsOneWidget, reason: 'one notification read');
    await disposeApp(tester);
  });

  testWidgets(
    'sidebar collapses with Ctrl+B and auto-collapses on narrow windows',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      await pumpApp(tester);
      expect(expandedBrand, findsOneWidget);
      await pressShortcut(tester, LogicalKeyboardKey.keyB);
      expect(expandedBrand, findsNothing);
      await disposeApp(tester);

      await pumpApp(tester, size: const Size(1050, 760));
      expect(expandedBrand, findsNothing);
      expect(tester.takeException(), isNull);
      await disposeApp(tester);
    },
  );

  testWidgets('dark theme renders every available page without layout errors', variant: desktops, (tester) async {
    await pumpApp(tester, themeMode: 'dark');
    expect(Theme.of(tester.element(sidebar)).brightness, Brightness.dark);
    final sidebarScroll = find.descendant(of: sidebar, matching: find.byType(Scrollable));
    for (final s in AppSections.all.where((s) => s.available)) {
      final item = find.descendant(of: sidebar, matching: find.text(s.label));
      await tester.scrollUntilVisible(item, 80, scrollable: sidebarScroll);
      await tester.tap(item);
      await settle(tester);
    }
    await disposeApp(tester);
  });

  testWidgets('starts on the lock screen when a PIN is set and lock-on-startup is on', variant: desktops, (
    tester,
  ) async {
    await pumpApp(tester, pinConfigured: true, lockOnStartup: true);
    expect(find.text('Enter your PIN to continue'), findsOneWidget);
    expect(sidebar, findsNothing);
    await disposeApp(tester);
  });

  testWidgets('lock-on-startup without a PIN does not lock', variant: desktops, (tester) async {
    await pumpApp(tester, lockOnStartup: true);
    expect(sidebar, findsOneWidget);
    await disposeApp(tester);
  });
}
