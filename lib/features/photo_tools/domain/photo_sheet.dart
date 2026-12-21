import 'dart:math' as math;

enum SheetPaper {
  a4('A4', 210, 297, defaultMarginMm: 5),

  /// Photo printers usually manage 3 mm margins, which fits 8 passport
  /// photos (4 × 2, landscape). With 5 mm only 6 fit.
  photo4x6('4×6 in', 101.6, 152.4, defaultMarginMm: 3);

  const SheetPaper(this.label, this.widthMm, this.heightMm, {required this.defaultMarginMm});
  final String label;
  final double widthMm;
  final double heightMm;
  final double defaultMarginMm;
}

enum CutGuides { none, lines, cropMarks }

/// Where one photo goes on the sheet, in mm from the top-left of the page.
class SheetSlot {
  const SheetSlot(this.x, this.y);
  final double x, y;
}

class SheetLayout {
  const SheetLayout({
    required this.landscape,
    required this.columns,
    required this.rows,
    required this.pageWidthMm,
    required this.pageHeightMm,
    required this.slots,
    required this.requested,
  });

  final bool landscape;
  final int columns;
  final int rows;
  final double pageWidthMm;
  final double pageHeightMm;

  /// Positions for the photos that fit (at most [capacity]).
  final List<SheetSlot> slots;
  final int requested;

  int get capacity => columns * rows;
  bool get fits => requested <= capacity;
}

/// Lays out [count] photos of [photoW]×[photoH] mm on [paper], choosing
/// whichever orientation holds more, and centring the grid on the page.
SheetLayout layoutSheet({
  required SheetPaper paper,
  required double photoW,
  required double photoH,
  required int count,
  double marginMm = 5,
  double gapMm = 2,
}) {
  SheetLayout build(bool landscape) {
    final pw = landscape ? paper.heightMm : paper.widthMm;
    final ph = landscape ? paper.widthMm : paper.heightMm;
    int fit(double available, double item) =>
        math.max(0, ((available - 2 * marginMm + gapMm) / (item + gapMm) + 1e-9).floor());
    final cols = fit(pw, photoW), rows = fit(ph, photoH);
    // Photos fill from the top-left; small orders leave the rest blank.
    final placed = math.min(count, cols * rows);
    final gridW = cols * photoW + math.max(0, cols - 1) * gapMm;
    final x0 = (pw - gridW) / 2, y0 = marginMm;
    final slots = [
      for (var i = 0; i < placed; i++)
        SheetSlot(x0 + (i % cols) * (photoW + gapMm), y0 + (i ~/ cols) * (photoH + gapMm)),
    ];
    return SheetLayout(
      landscape: landscape,
      columns: cols,
      rows: rows,
      pageWidthMm: pw,
      pageHeightMm: ph,
      slots: slots,
      requested: count,
    );
  }

  final portrait = build(false), landscape = build(true);
  // Prefer portrait unless landscape fits more of what was asked for.
  final pFit = math.min(count, portrait.capacity), lFit = math.min(count, landscape.capacity);
  return lFit > pFit ? landscape : portrait;
}
