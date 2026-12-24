import 'dart:io';

import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/pdf_tools/presentation/pdf_tools_navigation.dart';
import 'package:cscsmartdesk/features/pdf_tools/presentation/pdf_tools_screen.dart';
import 'package:cscsmartdesk/features/pdf_tools/presentation/pdf_workspace_controller.dart';
import 'package:cscsmartdesk/features/scanner/presentation/scan_session_controller.dart';
import 'package:cscsmartdesk/features/scanner/presentation/scanner_screen.dart';
import 'package:cscsmartdesk/services/scanner/scanner_service.dart';
import 'package:cscsmartdesk/widgets/shell/app_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../id_cards/id_cards_flow_test.dart' show until;
import 'pdf_engine_test.dart' show textPdf;
import 'workspace_and_scan_test.dart' show FakeScanner;

const _win = TargetPlatformVariant({TargetPlatform.windows});

Future<void> openSection(WidgetTester t, AppSection s) async {
  final item = find.descendant(of: find.byType(AppSidebar), matching: find.text(s.label));
  await t.scrollUntilVisible(
    item,
    80,
    scrollable: find.descendant(of: find.byType(AppSidebar), matching: find.byType(Scrollable)),
  );
  // scrollUntilVisible stops once the entry is partly shown; bring it fully
  // into view so the tap does not land on the sidebar's edge.
  await t.ensureVisible(item);
  await t.pump();
  await t.tap(item);
  await settle(t);
}

void main() {
  setUpAll(pdfrxInitialize);

  testWidgets('PDF Tools: pages show in the organiser; every tab renders', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1600, 1100));
    await openSection(t, AppSections.pdfTools);
    final c = ProviderScope.containerOf(t.element(find.byType(PdfToolsScreen)));
    await t.runAsync(() async => c.read(pdfWorkspaceProvider.notifier).addPdf(await textPdf('A', 3), 'a.pdf'));
    await until(t, () => c.read(pdfWorkspaceProvider).pages.every((p) => p.thumbnail != null));
    expect(find.text('3 pages'), findsOneWidget);
    expect(find.text('Save PDF'), findsOneWidget);

    await t.tap(find.text('1'));
    await settle(t);
    expect(find.text('1 of 3 selected'), findsOneWidget);

    for (final tab in PdfToolsTab.values) {
      c.read(pdfToolsNavProvider.notifier).show(tab);
      await settle(t);
      expect(t.takeException(), isNull, reason: tab.label);
    }
    c.read(pdfWorkspaceProvider.notifier).clear();
    await disposeApp(t);
  });

  testWidgets('Scanner: lists the device and adds scanned pages', variant: _win, (t) async {
    final dir = await t.runAsync(() => Directory.systemTemp.createTemp('scan-ui'));
    await pumpApp(
      t,
      size: const Size(1600, 1100),
      overrides: [scannerServiceProvider.overrideWithValue(FakeScanner(dir!))],
    );
    await openSection(t, AppSections.scanner);
    final c = ProviderScope.containerOf(t.element(find.byType(ScannerScreen)));
    await until(t, () => !c.read(scanSessionProvider).devices.isLoading);
    expect(find.text('Fake scanner'), findsOneWidget);

    await t.tap(find.text('Scan page'));
    await until(t, () => c.read(scanSessionProvider).pages.isNotEmpty && c.read(scanSessionProvider).busy == null);
    await until(t, () => c.read(scanSessionProvider).pages.first.thumbnail != null);
    expect(find.text('1 page · drag to reorder'), findsOneWidget);
    expect(find.text('Scan next page'), findsOneWidget);
    expect(find.text('Save PDF'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await settle(t);
    await disposeApp(t);
    await t.runAsync(() => dir.delete(recursive: true));
  });
}
