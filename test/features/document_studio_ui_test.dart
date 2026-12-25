import 'dart:io';

import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/customers/data/customer_repository.dart';
import 'package:cscsmartdesk/features/documents/data/drift_documents_repository.dart';
import 'package:cscsmartdesk/features/documents/domain/document_item.dart';
import 'package:cscsmartdesk/features/documents/presentation/documents_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../crm/crm_ui_test.dart' show containerOf, sunita, write;
import '../id_cards/id_cards_flow_test.dart' show until;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

const _win = TargetPlatformVariant({TargetPlatform.windows});

void main() {
  testWidgets('file a document to a customer, find it in their folder and by their name', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1700, 1100));
    final c = containerOf(t);
    await write(t, () => c.read(customerRepositoryProvider).save(sunita()));
    final dir = await t.runAsync(() => Directory.systemTemp.createTemp('docs'));
    final png = img.encodePng(img.Image(width: 20, height: 20));
    final a = File(p.join(dir!.path, 'aadhaar front.png'));
    final b = File(p.join(dir.path, 'photo.png'));
    await t.runAsync(() async {
      await a.writeAsBytes(png);
      await b.writeAsBytes(img.encodePng(img.Image(width: 30, height: 30)));
    });
    final repo = c.read(documentsRepositoryProvider);
    await write(t, () => repo.importFile(a.path, DocumentSource.picker));
    await write(t, () => repo.importFile(b.path, DocumentSource.picker));
    await openSection(t, AppSections.documentStudio);
    await until(t, () => find.text('aadhaar front.png').evaluate().isNotEmpty);
    expect(find.text('Not filed'), findsOneWidget);
    expect(find.text('Aadhaar'), findsWidgets, reason: 'type guessed from the name');

    // Select it: the details panel opens.
    await t.tap(find.text('aadhaar front.png').first);
    await settle(t);
    expect(find.widgetWithText(TextField, 'Name'), findsOneWidget);
    await t.tap(find.text('File…'));
    await until(t, () => find.text('Sunita Devi').evaluate().isNotEmpty);
    await t.tap(find.text('Sunita Devi'));
    await settle(t);
    await t.tap(find.widgetWithText(FilledButton, 'File'));
    await until(
      t,
      () => (c.read(documentsListProvider).value ?? const <DocumentItem>[]).any((d) => d.customerId == 'c1'),
    );
    final filed = c.read(documentsListProvider).value!.firstWhere((d) => d.customerId == 'c1');
    expect(filed.displayName, startsWith('Sunita Devi - Aadhaar - '));

    // The customer's folder appears and holds it; search by customer name finds it.
    await settle(t);
    await t.tap(find.descendant(of: find.byType(ListTile), matching: find.text('Sunita Devi')).first);
    await settle(t);
    expect(find.textContaining('Sunita Devi · 1'), findsOneWidget);
    await t.tap(find.text('All documents'));
    await t.enterText(find.widgetWithText(TextField, 'Search by file or customer name'), 'sunita');
    await settle(t);
    expect(find.textContaining('All documents · 1 matching "sunita"'), findsOneWidget);
    await t.runAsync(() => dir.delete(recursive: true));
    await disposeApp(t);
  });

  testWidgets('combine selected documents into one PDF, filed to their customer', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1700, 1100));
    final c = containerOf(t);
    final dir = await t.runAsync(() => Directory.systemTemp.createTemp('combine'));
    final a = File(p.join(dir!.path, 'aadhaar.png'));
    final b = File(p.join(dir.path, 'pan.png'));
    await t.runAsync(() async {
      await a.writeAsBytes(img.encodePng(img.Image(width: 40, height: 30)));
      await b.writeAsBytes(img.encodePng(img.Image(width: 30, height: 40)));
    });
    final repo = c.read(documentsRepositoryProvider);
    await write(t, () => repo.importFile(a.path, DocumentSource.picker, customerId: 'c9'));
    await write(t, () => repo.importFile(b.path, DocumentSource.picker, customerId: 'c9'));
    await openSection(t, AppSections.documentStudio);
    await until(t, () => find.text('pan.png').evaluate().isNotEmpty);

    // Select both: ⌘/Ctrl-click adds to the selection.
    await t.tap(find.text('aadhaar.png').first);
    await settle(t);
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.tap(find.text('pan.png').first);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(t);
    await t.tap(find.text('Combine into one PDF'));
    await until(t, () => find.text('Make one PDF').evaluate().isNotEmpty);
    await t.enterText(find.widgetWithText(TextField, 'Name of the new PDF'), 'Ramesh KYC');
    await t.tap(find.text('Make PDF'));
    await until(
      t,
      () =>
          (c.read(documentsListProvider).value ?? const <DocumentItem>[]).any((d) => d.displayName == 'Ramesh KYC.pdf'),
    );
    final made = c.read(documentsListProvider).value!.firstWhere((d) => d.displayName == 'Ramesh KYC.pdf');
    expect(made.isPdf, isTrue);
    expect(made.customerId, 'c9', reason: 'filed with the customer the documents belong to');
    await t.runAsync(() => dir.delete(recursive: true));
    await disposeApp(t);
  });
}
