// Real-platform checks: PDF rasterising (printing plugin), detection on the
// rendered page, and the print previews.
import 'dart:io';
import 'dart:typed_data';

import 'package:cscsmartdesk/core/errors/app_exception.dart';
import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/id_cards/domain/card_type.dart';
import 'package:cscsmartdesk/features/id_cards/presentation/id_cards_controller.dart';
import 'package:cscsmartdesk/features/id_cards/presentation/id_cards_screen.dart';
import 'package:cscsmartdesk/services/pdf/pdf_rasterizer.dart';
import 'package:cscsmartdesk/widgets/shell/app_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../test/app_smoke_test.dart' show pumpApp, disposeApp;
import '../test/id_cards/id_cards_engine_test.dart' show drawCard;

Future<Uint8List> aadhaarLikePdf() async {
  final page = img.Image(width: 1240, height: 1754)..clear(img.ColorRgb8(255, 255, 255));
  for (var i = 0; i < 20; i++) {
    img.fillRect(page, x1: 100, y1: 120 + i * 30, x2: 1100, y2: 130 + i * 30, color: img.ColorRgb8(30, 30, 30));
  }
  drawCard(page, 120, 1250, 480, 303, seed: 1);
  drawCard(page, 640, 1250, 480, 303, seed: 2);
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.copyWith(marginLeft: 0, marginRight: 0, marginTop: 0, marginBottom: 0),
        build: (_) => pw.Image(pw.MemoryImage(img.encodePng(page)), fit: pw.BoxFit.fill),
      ),
    );
  return doc.save();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester t, bool Function() done, {int seconds = 30}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (!done() && DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  bool previewRendered() => find
      .descendant(of: find.byType(PdfPreview), matching: find.byType(RawImage))
      .evaluate()
      .any((e) => (e.widget as RawImage).image != null);

  testWidgets('unreadable PDFs give guidance instead of crashing', (t) async {
    await expectLater(
      PdfRasterizer().rasterize(Uint8List.fromList('%PDF-1.7 not really'.codeUnits)),
      throwsA(isA<AppException>().having((e) => e.message, 'message', contains('could not be opened'))),
    );
  });

  testWidgets('PDF page → detect pair → front & back → A4 and PVC previews', (t) async {
    await pumpApp(t, fakePrinting: false);
    await t.tap(find.descendant(of: find.byType(AppSidebar), matching: find.text(AppSections.idCardFormatter.label)));
    await t.pumpAndSettle();
    final c = ProviderScope.containerOf(t.element(find.byType(IdCardsScreen)));
    final ctrl = c.read(idCardsProvider.notifier)..addCard(CardType.aadhaar);
    final id = c.read(idCardsProvider).cards.single.id;

    // Load through the real PDF path (file on disk → rasterize).
    final dir = await Directory.systemTemp.createTemp('idcards');
    final file = File('${dir.path}/e-aadhaar.pdf');
    await file.writeAsBytes(await aadhaarLikePdf());
    await ctrl.loadPath(id, CardFace.front, file.path);
    await waitFor(t, () => c.read(idCardsProvider).cards.single.front.rendered != null);

    final front = c.read(idCardsProvider).cards.single.front;
    expect(front.error, isNull);
    expect(front.pages, hasLength(1));
    expect(front.detected.length, greaterThanOrEqualTo(2), reason: 'both card sides found on the rendered page');

    ctrl.useDetectedPair(id);
    await waitFor(t, () => c.read(idCardsProvider).cards.single.ready);
    expect(c.read(idCardsProvider).cards.single.ready, isTrue);

    ctrl.showTab(IdCardsTab.sheet);
    await waitFor(t, previewRendered);
    expect(previewRendered(), isTrue, reason: 'A4 preview rasterised');

    ctrl.showTab(IdCardsTab.pvc);
    await t.pump(const Duration(milliseconds: 500));
    await waitFor(t, previewRendered);
    expect(previewRendered(), isTrue, reason: 'PVC preview rasterised');
    await disposeApp(t);
    await dir.delete(recursive: true);
  });
}
