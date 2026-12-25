import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/photo_tools/data/presets_repository.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/editor/photo_editor_controller.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/photo_tools_screen.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/sheet/photo_sheet_controller.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/signature/signature_controller.dart';
import 'package:cscsmartdesk/widgets/shell/app_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../app_smoke_test.dart' show pumpApp, disposeApp, settle;

const _win = TargetPlatformVariant({TargetPlatform.windows});

Future<void> openResizer(WidgetTester tester) async {
  await tester.tap(find.descendant(of: find.byType(AppSidebar), matching: find.text(AppSections.photoResizer.label)));
  await settle(tester);
}

Future<void> openTab(WidgetTester tester, PhotoToolsTab tab) async {
  // The tab bar scrolls when the window is narrow.
  final label = find.descendant(of: find.byType(TabBar), matching: find.text(tab.label));
  await tester.ensureVisible(label);
  await settle(tester);
  await tester.tap(label);
  await settle(tester);
}

ProviderContainer container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PhotoToolsScreen)));

void main() {
  testWidgets('every tab renders without layout errors', variant: _win, (tester) async {
    await pumpApp(tester);
    await openResizer(tester);
    for (final tab in PhotoToolsTab.values) {
      await openTab(tester, tab);
      expect(tester.takeException(), isNull, reason: tab.label);
    }
    await disposeApp(tester);
  });

  testWidgets('presets tab lists portals and marks built-ins unverified', variant: _win, (tester) async {
    await pumpApp(tester);
    await openResizer(tester);
    await openTab(tester, PhotoToolsTab.presets);
    await tester.runAsync(() => container(tester).read(presetsProvider.future));
    await settle(tester);
    expect(find.text('NSDL PAN (PROTEAN)'), findsOneWidget);
    expect(find.text('Unverified'), findsWidgets);
    expect(find.textContaining('Portal requirements change often'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('editor processes a photo to a preset and shows before/after', variant: _win, (tester) async {
    await pumpApp(tester);
    await openResizer(tester);
    final c = container(tester);
    final presets = (await tester.runAsync(() => c.read(presetsProvider.future)))!;
    final ssc = presets.firstWhere((p) => p.id == 'ssc-photo');

    final photo = img.Image(width: 900, height: 1200)..clear(img.ColorRgb8(200, 180, 160));
    await tester.runAsync(() => c.read(photoEditorProvider.notifier).loadBytes(img.encodePng(photo), 'customer.png'));
    c.read(photoEditorProvider.notifier).applyPreset(ssc);
    await tester.pump(PhotoEditorController.debounce + const Duration(milliseconds: 50));
    // The isolate runs on the real clock, but its result is delivered in the
    // test's fake zone, so alternate real waiting with pumping.
    for (var i = 0; i < 100 && (c.read(photoEditorProvider).result?.isLoading ?? true); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await settle(tester);

    final result = c.read(photoEditorProvider).result!.value!;
    expect((result.encoded.width, result.encoded.height), (ssc.widthPx, ssc.heightPx));
    expect(find.text('File size'), findsOneWidget);
    expect(find.text('Save as…'), findsOneWidget);
    expect(find.text('Unverified'), findsWidgets, reason: 'provenance shown with the preset');
    expect(tester.takeException(), isNull);
    await disposeApp(tester);
  });

  testWidgets('editor offers "Make exam-ready"; without the face model on Windows it is off', variant: _win, (
    tester,
  ) async {
    await pumpApp(tester);
    await openResizer(tester);
    final c = container(tester);
    final photo = img.Image(width: 600, height: 800)..clear(img.ColorRgb8(200, 180, 160));
    await tester.runAsync(() => c.read(photoEditorProvider.notifier).loadBytes(img.encodePng(photo), 'customer.png'));
    await settle(tester);
    final button = find.widgetWithText(FilledButton, 'Make exam-ready');
    expect(button, findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNull, reason: 'no face model next to the test runner');
    expect(find.textContaining("Choose the portal's photo preset first"), findsOneWidget);
    expect(tester.takeException(), isNull);
    await disposeApp(tester);
  });

  testWidgets('signature tab cleans a signature photo and offers to save it', variant: _win, (tester) async {
    await pumpApp(tester);
    await openResizer(tester);
    await openTab(tester, PhotoToolsTab.signature);
    final c = container(tester);
    final photo = img.Image(width: 800, height: 400)..clear(img.ColorRgb8(225, 220, 200));
    img.drawLine(photo, x1: 150, y1: 250, x2: 650, y2: 150, color: img.ColorRgb8(20, 20, 60), thickness: 5);
    // Started on the real clock, like the work it schedules.
    await tester.runAsync(() async {
      c.read(signatureProvider.notifier).loadBytes(img.encodeJpg(photo), 'sign.jpg');
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    for (var i = 0; i < 100 && (c.read(signatureProvider).result?.isLoading ?? true); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await settle(tester);
    final r = c.read(signatureProvider).result!;
    expect(r.hasValue, isTrue, reason: 'loading=${r.isLoading} error=${r.error}');
    expect(find.text('BEFORE'), findsOneWidget);
    expect(find.text('Save as…'), findsOneWidget);
    expect(find.text('Add to Document Studio'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await disposeApp(tester);
  });

  testWidgets('photo sheet reports capacity', variant: _win, (tester) async {
    await pumpApp(tester, size: const Size(1600, 1600)); // whole settings list visible
    await openResizer(tester);
    final c = container(tester);
    final png = img.encodePng(img.Image(width: 70, height: 90));
    c.read(photoSheetProvider.notifier)
      ..addPhoto(png, 'a.png')
      ..setQuantity(30);
    await openTab(tester, PhotoToolsTab.sheet);
    expect(find.textContaining('30 of 30 spaces used'), findsOneWidget);

    await tester.tap(find.text('4×6 in'));
    await settle(tester);
    expect(find.textContaining('Only 8 photos fit'), findsOneWidget);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await settle(tester);
    await disposeApp(tester);
  });
}
