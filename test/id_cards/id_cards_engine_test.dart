import 'dart:math';

import 'package:cscsmartdesk/features/id_cards/domain/card_layout.dart';
import 'package:cscsmartdesk/features/id_cards/domain/card_sheet_plan.dart';
import 'package:cscsmartdesk/features/id_cards/domain/print_calibration.dart';
import 'package:cscsmartdesk/services/imaging/card_detector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Draws a fake card: coloured band, white body with "text" lines, border.
void drawCard(img.Image page, int x, int y, int w, int h, {int seed = 1}) {
  final r = Random(seed);
  img.fillRect(page, x1: x, y1: y, x2: x + w, y2: y + h, color: img.ColorRgb8(250, 250, 250));
  img.drawRect(page, x1: x, y1: y, x2: x + w, y2: y + h, color: img.ColorRgb8(60, 60, 60), thickness: 2);
  img.fillRect(page, x1: x, y1: y, x2: x + w, y2: y + h ~/ 6, color: img.ColorRgb8(230, 120, 40));
  for (var line = 0; line < 6; line++) {
    final ly = y + h ~/ 4 + line * h ~/ 9;
    img.fillRect(
      page,
      x1: x + w ~/ 3,
      y1: ly,
      x2: x + w ~/ 3 + r.nextInt(w ~/ 2),
      y2: ly + 4,
      color: img.ColorRgb8(20, 20, 20),
    );
  }
  img.fillRect(page, x1: x + 10, y1: y + h ~/ 4, x2: x + w ~/ 4, y2: y + h - 20, color: img.ColorRgb8(150, 110, 90));
}

void main() {
  group('card detection', () {
    test('finds an e-Aadhaar style pair (front and back side by side) on a white page', () {
      final page = img.Image(width: 1240, height: 1754)..clear(img.ColorRgb8(255, 255, 255));
      // Letter text at the top: should not be mistaken for a card.
      for (var i = 0; i < 25; i++) {
        img.fillRect(page, x1: 100, y1: 120 + i * 30, x2: 1100, y2: 130 + i * 30, color: img.ColorRgb8(30, 30, 30));
      }
      drawCard(page, 120, 1250, 480, 303, seed: 1);
      drawCard(page, 640, 1250, 480, 303, seed: 2);

      final cards = detectCards(page);
      final pair = frontBackPair(cards);
      expect(pair, isNotNull);
      final (front, back) = pair!;
      expect(front.rect.left, lessThan(back.rect.left));
      expect(front.rect.left * 1240, closeTo(120, 15));
      expect(front.rect.top * 1754, closeTo(1250, 15));
      expect(front.rect.width * 1240, closeTo(480, 20));
    });

    test('finds a card photographed on a darker table, and flags an upright card', () {
      final photo = img.Image(width: 1600, height: 1200)..clear(img.ColorRgb8(90, 70, 50));
      drawCard(photo, 400, 300, 856, 540);
      final cards = detectCards(photo);
      expect(cards, isNotEmpty);
      expect(cards.first.portrait, isFalse);
      expect(cards.first.rect.width * 1600, closeTo(856, 30));

      final upright = img.copyRotate(photo, angle: 90);
      final rotated = detectCards(upright);
      expect(rotated.first.portrait, isTrue);
    });

    test('finds nothing on a blank page', () {
      expect(detectCards(img.Image(width: 800, height: 1100)..clear(img.ColorRgb8(255, 255, 255))), isEmpty);
    });
  });

  group('A4 sheet plan', () {
    List<bool> cards(int n, {bool back = true}) => List.filled(n, back);

    test('5 cards per sheet need tighter spacing; default spacing holds 4', () {
      const roomy = CardSheetSettings(cardsPerSheet: 5);
      expect(planCardSheet(cardW: 85.6, cardH: 54, settings: roomy, hasBack: cards(5)).capacity, 4);
      expect(spacingFor(5).marginMm, lessThan(roomy.marginMm));
    });

    test('5 cards per sheet, front | back, fit on A4 within margins', () {
      final settings = const CardSheetSettings().withCardsPerSheet(5);
      final plan = planCardSheet(cardW: 85.6, cardH: 54, settings: settings, hasBack: cards(5));
      expect(plan.fitsRequested(settings), isTrue);
      expect(plan.pageCount, 1);
      expect(plan.slots, hasLength(10));
      for (final s in plan.slots) {
        expect(s.x, greaterThanOrEqualTo(0));
        expect(s.x + s.w, lessThanOrEqualTo(a4WidthMm));
        expect(s.y + s.h, lessThanOrEqualTo(a4HeightMm - settings.marginMm + 1e-6));
      }
      final front = plan.slots.firstWhere((s) => !s.back && s.cardIndex == 0);
      final back = plan.slots.firstWhere((s) => s.back && s.cardIndex == 0);
      expect(back.y, front.y, reason: 'back aligned with its front');
      expect(back.x, closeTo(front.x + 85.6 + settings.pairGapMm, 1e-9));
    });

    test('more cards than fit spill onto more sheets', () {
      const s = CardSheetSettings(cardsPerSheet: 4);
      final plan = planCardSheet(cardW: 85.6, cardH: 54, settings: s, hasBack: cards(6));
      expect(plan.pageCount, 2);
      expect(plan.slotsOn(1).where((x) => !x.back), hasLength(2));
    });

    test('duplex puts backs on the next page, mirrored for a long-edge flip', () {
      const s = CardSheetSettings(cardsPerSheet: 2, arrangement: CardArrangement.duplex);
      final plan = planCardSheet(cardW: 85.6, cardH: 54, settings: s, hasBack: cards(2));
      expect(plan.pageCount, 2);
      for (final back in plan.slotsOn(1)) {
        final front = plan.slots.firstWhere((f) => !f.back && f.cardIndex == back.cardIndex);
        expect(back.x, closeTo(a4WidthMm - front.x - 85.6, 1e-9));
        expect(back.y, front.y);
      }
    });

    test('a request that does not fit is reported', () {
      const s = CardSheetSettings(cardsPerSheet: 0, customColumns: 3, customRows: 2);
      final plan = planCardSheet(cardW: 85.6, cardH: 54, settings: s, hasBack: cards(6));
      expect(plan.fitsRequested(s), isFalse, reason: 'three front|back pairs are wider than A4');
    });

    test('cards without a back only print the front', () {
      final plan = planCardSheet(cardW: 85.6, cardH: 54, settings: const CardSheetSettings(), hasBack: [false]);
      expect(plan.slots, hasLength(1));
    });
  });

  group('calibration', () {
    test('measurements are turned into corrections that cancel the printer error', () {
      // Simulated printer: 2% too large horizontally, 1% too small vertically,
      // shifted 3 mm right and 1.5 mm up (front); back shifted 2 mm left.
      const sx = 1.02, sy = 0.99;
      double printX(double x, {double shift = 3}) => x * sx + shift;
      double printY(double y) => y * sy - 1.5;
      final m = CalibrationMeasurement(
        expectedLength: 100,
        measuredHorizontal: 100 * sx,
        measuredVertical: 100 * sy,
        expectedLeft: 20,
        expectedTop: 30,
        measuredLeft: printX(20),
        measuredTop: printY(30),
        measuredBackLeft: printX(20, shift: -2),
        measuredBackTop: printY(30),
      );
      final cal = calibrationFrom(m, printerName: 'HP', media: CalibrationMedia.a4);

      for (final (x, y) in [(10.0, 10.0), (100.0, 200.0), (190.0, 280.0)]) {
        final c = cal.apply(x, y, 85.6, 54);
        expect(printX(c.x), closeTo(x, 1e-9));
        expect(printY(c.y), closeTo(y, 1e-9));
        expect(c.w * sx, closeTo(85.6, 1e-9), reason: 'size comes out true');
        final b = cal.apply(x, y, 85.6, 54, back: true);
        expect(printX(b.x, shift: -2), closeTo(x, 1e-9));
      }
    });

    test('identity calibration changes nothing', () {
      const cal = PrintCalibration();
      expect(cal.isIdentity, isTrue);
      final r = cal.apply(12, 34, 85.6, 54);
      expect((r.x, r.y, r.w, r.h), (12, 34, 85.6, 54));
    });
  });
}
