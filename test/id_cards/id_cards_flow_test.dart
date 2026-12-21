import 'dart:convert';

import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/id_cards/data/card_pdf.dart';
import 'package:cscsmartdesk/features/id_cards/data/id_card_repositories.dart';
import 'package:cscsmartdesk/features/id_cards/domain/card_layout.dart';
import 'package:cscsmartdesk/features/id_cards/domain/card_type.dart';
import 'package:cscsmartdesk/features/id_cards/domain/print_calibration.dart';
import 'package:cscsmartdesk/features/id_cards/presentation/id_cards_controller.dart';
import 'package:cscsmartdesk/features/id_cards/presentation/id_cards_screen.dart';
import 'package:cscsmartdesk/widgets/shell/app_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import 'id_cards_engine_test.dart' show drawCard;

const _win = TargetPlatformVariant({TargetPlatform.windows});

int pageCount(List<int> pdf) => RegExp(r'/Type\s*/Page[^s]').allMatches(latin1.decode(pdf)).length;

Future<void> until(WidgetTester t, bool Function() done) async {
  for (var i = 0; i < 300 && !done(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 50));
  }
  await settle(t);
}

/// An e-Aadhaar-like page: letter text, then front and back side by side.
List<int> aadhaarPage() {
  final page = img.Image(width: 1240, height: 1754)..clear(img.ColorRgb8(255, 255, 255));
  for (var i = 0; i < 20; i++) {
    img.fillRect(page, x1: 100, y1: 120 + i * 30, x2: 1100, y2: 130 + i * 30, color: img.ColorRgb8(30, 30, 30));
  }
  drawCard(page, 120, 1250, 480, 303, seed: 1);
  drawCard(page, 640, 1250, 480, 303, seed: 2);
  return img.encodePng(page);
}

void main() {
  group('PDF output', () {
    final card = img.encodeJpg(img.Image(width: 1011, height: 638));
    final cards = [CardImages(card, card), CardImages(card, card)];

    test('A4 side by side: one page; duplex: front and back pages', () async {
      expect(
        pageCount(
          await buildCardSheetPdf(
            cards: cards,
            cardW: 85.6,
            cardH: 54,
            settings: const CardSheetSettings(cardsPerSheet: 2),
          ),
        ),
        1,
      );
      final duplex = await buildCardSheetPdf(
        cards: cards,
        cardW: 85.6,
        cardH: 54,
        settings: const CardSheetSettings(cardsPerSheet: 2, arrangement: CardArrangement.duplex),
      );
      expect(pageCount(duplex), 2);
    });

    test('PVC: one page per side; single-sided skips backs', () async {
      expect(pageCount(await buildPvcPdf(cards: cards, cardW: 85.6, cardH: 54, pvc: const PvcSettings())), 4);
      expect(
        pageCount(await buildPvcPdf(cards: cards, cardW: 85.6, cardH: 54, pvc: const PvcSettings(doubleSided: false))),
        2,
      );
    });

    test('calibration page has a back page when asked', () async {
      expect(pageCount(await buildCalibrationPdf(CalibrationMedia.a4)), 2);
      expect(pageCount(await buildCalibrationPdf(CalibrationMedia.pvc, withBack: false)), 1);
    });
  });

  Future<ProviderContainer> open(WidgetTester t, {Size size = const Size(1600, 1100)}) async {
    await pumpApp(t, size: size);
    await t.tap(find.descendant(of: find.byType(AppSidebar), matching: find.text(AppSections.idCardFormatter.label)));
    await settle(t);
    return ProviderScope.containerOf(t.element(find.byType(IdCardsScreen)));
  }

  testWidgets('every tab renders without layout errors', variant: _win, (t) async {
    final c = await open(t);
    for (final tab in IdCardsTab.values) {
      c.read(idCardsProvider.notifier).showTab(tab);
      await settle(t);
      expect(t.takeException(), isNull, reason: tab.label);
    }
    await disposeApp(t);
  });

  testWidgets('e-Aadhaar page: detects both sides, "Use for front & back" fills the card', variant: _win, (t) async {
    final c = await open(t);
    final ctrl = c.read(idCardsProvider.notifier)..addCard(CardType.aadhaar);
    final id = c.read(idCardsProvider).cards.single.id;
    await settle(t);

    await t.runAsync(() => ctrl.loadBytes(id, CardFace.front, aadhaarPage() as dynamic, 'aadhaar.png'));
    await until(t, () => c.read(idCardsProvider).cards.single.front.rendered != null);
    expect(find.text('Use for front & back'), findsOneWidget);

    await t.tap(find.text('Use for front & back'));
    await until(t, () => c.read(idCardsProvider).cards.single.ready);
    final card = c.read(idCardsProvider).cards.single;
    expect(card.ready, isTrue);
    expect(card.front.crop.left, lessThan(card.back.crop.left), reason: 'left card is the front');
    final out = img.decodeJpg(card.front.rendered!)!;
    expect((out.width, out.height), (1011, 638), reason: 'CR80 at 300 DPI');
    expect(find.text('Ready'), findsOneWidget);

    // The A4 tab lays it out.
    ctrl
      ..setSheet(c.read(idCardsProvider).sheet.withCardsPerSheet(5))
      ..showTab(IdCardsTab.sheet);
    await settle(t);
    expect(find.textContaining('1 card · 5 per sheet · 1 page'), findsOneWidget);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
    await settle(t);
    await disposeApp(t);
  });

  testWidgets('calibration: measurements are saved for the chosen printer', variant: _win, (t) async {
    final c = await open(t, size: const Size(1600, 1500));
    c.read(idCardsProvider.notifier).showTab(IdCardsTab.calibration);
    await settle(t);
    Future<void> type(String label, String v) async {
      await t.enterText(find.widgetWithText(TextField, label), v);
      await t.pump();
    }

    await type('A. Horizontal ruler 0–100', '101');
    await type('B. Vertical ruler 0–100', '99.5');
    await type('C. Left edge to vertical ruler', '22');
    await type('D. Top edge to horizontal ruler', '29');
    await settle(t);
    await t.ensureVisible(find.text('Save calibration'));
    await t.tap(find.text('Save calibration'));
    await settle(t);
    final saved = (await t.runAsync(() => c.read(calibrationRepositoryProvider).watchAll().first))!;
    expect(saved, hasLength(1));
    expect(saved.single.scaleXPercent, closeTo(100 / 1.01, 1e-6));
    expect(saved.single.offsetXMm, closeTo(20 - 22 / 1.01, 1e-6));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await settle(t);
    await disposeApp(t);
  });

  testWidgets('layouts are saved and re-applied', variant: _win, (t) async {
    final c = await open(t);
    final ctrl = c.read(idCardsProvider.notifier)
      ..setSheet(const CardSheetSettings().withCardsPerSheet(4).copyWith(arrangement: CardArrangement.stacked));
    final layout = ctrl.layoutFromCurrent('Stacked 4', LayoutTarget.a4);
    await t.runAsync(() => c.read(cardLayoutsRepositoryProvider).save(layout));
    ctrl.setSheet(const CardSheetSettings());
    final loaded = (await t.runAsync(() => c.read(cardLayoutsRepositoryProvider).watchAll().first))!.single;
    ctrl.applyLayout(loaded);
    expect(c.read(idCardsProvider).sheet.cardsPerSheet, 4);
    expect(c.read(idCardsProvider).sheet.arrangement, CardArrangement.stacked);
    await disposeApp(t);
  });
}
