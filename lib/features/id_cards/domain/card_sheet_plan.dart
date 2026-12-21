import 'dart:math' as math;

import 'card_layout.dart';

const a4WidthMm = 210.0;
const a4HeightMm = 297.0;

/// One printed card side, in mm from the page's top-left.
class CardSlot {
  const CardSlot({
    required this.page,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.back,
    required this.cardIndex,
  });

  final int page;
  final double x, y, w, h;
  final bool back;

  /// Index into the expanded list of cards (copies included).
  final int cardIndex;
}

class CardSheetPlan {
  const CardSheetPlan({
    required this.pageWidthMm,
    required this.pageHeightMm,
    required this.pageCount,
    required this.slots,
    required this.perSheet,
    required this.capacity,
    required this.columns,
    required this.rows,
  });

  final double pageWidthMm;
  final double pageHeightMm;
  final int pageCount;
  final List<CardSlot> slots;

  /// Cards placed on each sheet (front + back count as one card).
  final int perSheet;

  /// Most cards that fit on one sheet with these settings.
  final int capacity;
  final int columns;
  final int rows;

  /// False when the requested count per sheet does not fit.
  bool fitsRequested(CardSheetSettings s) => _requested(s) <= capacity;

  List<CardSlot> slotsOn(int page) => [
    for (final s in slots)
      if (s.page == page) s,
  ];
}

int _requested(CardSheetSettings s) => s.cardsPerSheet == 0 ? s.customColumns * s.customRows : s.cardsPerSheet;

/// Lays out [hasBack.length] cards (copies already expanded) on A4.
/// [hasBack] says, per card, whether it has a back side to print.
CardSheetPlan planCardSheet({
  required double cardW,
  required double cardH,
  required CardSheetSettings settings,
  required List<bool> hasBack,
}) {
  final s = settings;
  final arrangement = s.arrangement;
  // Footprint of one card (both sides, where they share the page).
  final (unitW, unitH) = switch (arrangement) {
    CardArrangement.sideBySide => (2 * cardW + s.pairGapMm, cardH),
    CardArrangement.stacked => (cardW, 2 * cardH + s.pairGapMm),
    CardArrangement.frontsOnly || CardArrangement.duplex => (cardW, cardH),
  };
  int fit(double page, double unit) =>
      math.max(0, ((page - 2 * s.marginMm + s.gapMm) / (unit + s.gapMm) + 1e-9).floor());
  final maxCols = fit(a4WidthMm, unitW), maxRows = fit(a4HeightMm, unitH);
  final capacity = maxCols * maxRows;

  final int columns;
  final int perSheet;
  if (s.cardsPerSheet == 0) {
    columns = math.min(s.customColumns, maxCols);
    perSheet = math.min(columns * math.min(s.customRows, maxRows), capacity);
  } else {
    perSheet = math.min(s.cardsPerSheet, capacity);
    columns = math.max(1, math.min(maxCols, perSheet));
  }
  final rows = perSheet == 0 ? 0 : (perSheet / columns).ceil();

  final gridW = columns * unitW + math.max(0, columns - 1) * s.gapMm;
  final gridH = rows * unitH + math.max(0, rows - 1) * s.gapMm;
  final x0 = (a4WidthMm - gridW) / 2;
  final y0 = s.align == SheetAlign.center ? (a4HeightMm - gridH) / 2 : s.marginMm;

  final slots = <CardSlot>[];
  final total = hasBack.length;
  final sheets = perSheet == 0 ? 0 : (total / perSheet).ceil();
  final duplex = arrangement == CardArrangement.duplex;
  final anyBack = hasBack.any((b) => b);

  for (var sheet = 0; sheet < sheets; sheet++) {
    final frontPage = duplex && anyBack ? sheet * 2 : sheet;
    for (var i = 0; i < perSheet; i++) {
      final card = sheet * perSheet + i;
      if (card >= total) break;
      final x = x0 + (i % columns) * (unitW + s.gapMm);
      final y = y0 + (i ~/ columns) * (unitH + s.gapMm);
      slots.add(CardSlot(page: frontPage, x: x, y: y, w: cardW, h: cardH, back: false, cardIndex: card));
      if (!hasBack[card]) continue;
      switch (arrangement) {
        case CardArrangement.sideBySide:
          slots.add(
            CardSlot(
              page: frontPage,
              x: x + cardW + s.pairGapMm,
              y: y,
              w: cardW,
              h: cardH,
              back: true,
              cardIndex: card,
            ),
          );
        case CardArrangement.stacked:
          slots.add(
            CardSlot(
              page: frontPage,
              x: x,
              y: y + cardH + s.pairGapMm,
              w: cardW,
              h: cardH,
              back: true,
              cardIndex: card,
            ),
          );
        case CardArrangement.duplex:
          // Long-edge flip mirrors left and right.
          slots.add(
            CardSlot(
              page: frontPage + 1,
              x: a4WidthMm - x - cardW,
              y: y,
              w: cardW,
              h: cardH,
              back: true,
              cardIndex: card,
            ),
          );
        case CardArrangement.frontsOnly:
          break;
      }
    }
  }
  final pages = sheets * (duplex && anyBack ? 2 : 1);
  return CardSheetPlan(
    pageWidthMm: a4WidthMm,
    pageHeightMm: a4HeightMm,
    pageCount: pages,
    slots: slots,
    perSheet: perSheet,
    capacity: capacity,
    columns: columns,
    rows: rows,
  );
}
