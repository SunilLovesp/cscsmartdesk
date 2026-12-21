import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../photo_tools/domain/photo_sheet.dart' show CutGuides;
import '../domain/card_layout.dart';
import '../domain/card_sheet_plan.dart';
import '../domain/card_type.dart';
import '../domain/print_calibration.dart';

const _mm = PdfPageFormat.mm;

/// Rendered card images (front required, back optional).
class CardImages {
  const CardImages(this.front, [this.back]);
  final Uint8List front;
  final Uint8List? back;
}

/// What the calibration page asks the operator to measure.
class CalibrationTarget {
  const CalibrationTarget({required this.rulerLength, required this.crossLeft, required this.crossTop});
  final double rulerLength;
  final double crossLeft;
  final double crossTop;

  static const a4 = CalibrationTarget(rulerLength: 100, crossLeft: 20, crossTop: 30);
  static const pvc = CalibrationTarget(rulerLength: 60, crossLeft: 10, crossTop: 10);

  static CalibrationTarget of(CalibrationMedia m) => m == CalibrationMedia.a4 ? a4 : pvc;
}

PdfPageFormat _page(double wMm, double hMm) => PdfPageFormat(wMm * _mm, hMm * _mm, marginAll: 0);

pw.Widget _cardImage(Uint8List bytes, double w, double h, {required bool round}) {
  final image = pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.fill, width: w * _mm, height: h * _mm);
  if (!round) return image;
  final r = cr80CornerRadiusMm * math.min(w / cr80WidthMm, h / cr80HeightMm) * _mm;
  return pw.ClipRRect(horizontalRadius: r, verticalRadius: r, child: image);
}

/// Multi-card A4 sheet(s), with calibration applied to every position.
Future<Uint8List> buildCardSheetPdf({
  required List<CardImages> cards,
  required double cardW,
  required double cardH,
  required CardSheetSettings settings,
  PrintCalibration calibration = const PrintCalibration(),
}) async {
  final plan = planCardSheet(
    cardW: cardW,
    cardH: cardH,
    settings: settings,
    hasBack: [for (final c in cards) c.back != null],
  );
  final doc = pw.Document(title: 'ID cards', creator: 'CSC SmartDesk');
  for (var page = 0; page < plan.pageCount; page++) {
    final slots = plan.slotsOn(page);
    doc.addPage(
      pw.Page(
        pageFormat: _page(a4WidthMm, a4HeightMm),
        build: (_) => pw.Stack(
          children: [
            for (final slot in slots)
              ...() {
                final card = cards[slot.cardIndex];
                final bytes = slot.back ? card.back! : card.front;
                final c = calibration.apply(
                  slot.x,
                  slot.y,
                  slot.w,
                  slot.h,
                  back: slot.back && settings.arrangement == CardArrangement.duplex,
                );
                // Backs on the other side of the paper get the back offsets.
                return [
                  pw.Positioned(
                    left: c.x * _mm,
                    top: c.y * _mm,
                    child: _cardImage(bytes, c.w, c.h, round: settings.roundCorners),
                  ),
                  ..._guides(settings.guides, c.x, c.y, c.w, c.h, round: settings.roundCorners),
                ];
              }(),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

List<pw.Widget> _guides(CutGuides guides, double x, double y, double w, double h, {required bool round}) {
  switch (guides) {
    case CutGuides.none:
      return const [];
    case CutGuides.lines:
      final r = round ? cr80CornerRadiusMm * _mm : 0.0;
      return [
        pw.Positioned(
          left: x * _mm,
          top: y * _mm,
          child: pw.Container(
            width: w * _mm,
            height: h * _mm,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey500, width: 0.3),
              borderRadius: pw.BorderRadius.circular(r),
            ),
          ),
        ),
      ];
    case CutGuides.cropMarks:
      const len = 3.0, off = 1.0, t = 0.15;
      pw.Widget line(double lx, double ly, double lw, double lh) => pw.Positioned(
        left: lx * _mm,
        top: ly * _mm,
        child: pw.Container(width: lw * _mm, height: lh * _mm, color: PdfColors.grey700),
      );
      return [
        for (final (cx, cy, dx, dy) in [
          (x, y, -1, -1),
          (x + w, y, 1, -1),
          (x, y + h, -1, 1),
          (x + w, y + h, 1, 1),
        ]) ...[
          line(dx < 0 ? cx - off - len : cx + off, cy - t / 2, len, t),
          line(cx - t / 2, dy < 0 ? cy - off - len : cy + off, t, len),
        ],
      ];
  }
}

/// PVC printing: one page per card side.
///
/// [PvcMedia.cardPage] makes CR80-sized pages for card printers.
/// [PvcMedia.trayA4] places the card on an A4 page at the tray position.
Future<Uint8List> buildPvcPdf({
  required List<CardImages> cards,
  required double cardW,
  required double cardH,
  required PvcSettings pvc,
  PrintCalibration calibration = const PrintCalibration(),
}) async {
  final doc = pw.Document(title: 'PVC cards', creator: 'CSC SmartDesk');
  final tray = pvc.media == PvcMedia.trayA4;
  final format = tray ? _page(a4WidthMm, a4HeightMm) : _page(cardW, cardH);

  void addSide(Uint8List bytes, {required bool back}) {
    final b = pvc.bleedMm;
    final baseX = tray ? pvc.trayXMm : 0.0, baseY = tray ? pvc.trayYMm : 0.0;
    final c = calibration.apply(baseX - b, baseY - b, cardW + 2 * b, cardH + 2 * b, back: back);
    pw.Widget image = pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.fill, width: c.w * _mm, height: c.h * _mm);
    if (back && pvc.rotateBack180) image = pw.Transform.rotate(angle: math.pi, child: image);
    doc.addPage(
      pw.Page(
        pageFormat: format,
        build: (_) => pw.Stack(
          overflow: pw.Overflow.clip,
          children: [
            pw.Positioned(left: c.x * _mm, top: c.y * _mm, child: image),
            if (tray) ..._guides(CutGuides.lines, c.x + b, c.y + b, cardW, cardH, round: true),
          ],
        ),
      ),
    );
  }

  for (final card in cards) {
    addSide(card.front, back: false);
    if (pvc.doubleSided && card.back != null) addSide(card.back!, back: true);
  }
  return doc.save();
}

/// A page with rulers and a reference cross to measure. With [withBack], a
/// second page (print double-sided) checks where the back lands.
Future<Uint8List> buildCalibrationPdf(
  CalibrationMedia media, {
  bool withBack = true,
  double? cardW,
  double? cardH,
}) async {
  final t = CalibrationTarget.of(media);
  final pvc = media == CalibrationMedia.pvc;
  final (pageW, pageH) = pvc ? (cardW ?? cr80WidthMm, cardH ?? cr80HeightMm) : (a4WidthMm, a4HeightMm);
  final doc = pw.Document(title: 'Printer calibration', creator: 'CSC SmartDesk');
  const thin = 0.2;

  pw.Widget box(double x, double y, double w, double h, {PdfColor color = PdfColors.black}) => pw.Positioned(
    left: x * _mm,
    top: y * _mm,
    child: pw.Container(width: w * _mm, height: h * _mm, color: color),
  );
  pw.Widget text(double x, double y, String s, {double size = 7}) => pw.Positioned(
    left: x * _mm,
    top: y * _mm,
    child: pw.Text(s, style: pw.TextStyle(fontSize: size)),
  );

  List<pw.Widget> rulers(String label) {
    final x0 = t.crossLeft, y0 = t.crossTop, len = t.rulerLength;
    return [
      // Horizontal ruler with mm ticks.
      box(x0, y0 - thin / 2, len, thin),
      for (var i = 0; i <= len; i++) box(x0 + i - thin / 2, y0, thin, i % 10 == 0 ? 4 : (i % 5 == 0 ? 2.5 : 1.2)),
      // Vertical ruler.
      box(x0 - thin / 2, y0, thin, len),
      for (var i = 0; i <= len; i++) box(x0, y0 + i - thin / 2, i % 10 == 0 ? 4 : (i % 5 == 0 ? 2.5 : 1.2), thin),
      if (!pvc) ...[
        for (var i = 10; i <= len; i += 10) text(x0 + i - 1.5, y0 + 4.5, '$i'),
        for (var i = 10; i <= len; i += 10) text(x0 + 5, y0 + i - 1.2, '$i'),
      ],
      // Reference cross at the ruler origin.
      box(x0 - 5, y0 - thin / 2, 5, thin, color: PdfColors.red),
      box(x0 - thin / 2, y0 - 5, thin, 5, color: PdfColors.red),
      text(pvc ? x0 + 3 : x0 + 2, pvc ? y0 + 3 : y0 - 6, label, size: pvc ? 5 : 8),
    ];
  }

  List<pw.Widget> instructions(bool back) {
    if (pvc) return const [];
    final y = t.crossTop + t.rulerLength + 15;
    final lines = back
        ? [
            'BACK OF THE SHEET — print this calibration double-sided.',
            'E. Distance from the LEFT paper edge to the vertical ruler (should be ${t.crossLeft} mm).',
            'F. Distance from the TOP paper edge to the horizontal ruler (should be ${t.crossTop} mm).',
          ]
        : [
            'Print at 100% / "Actual size". Measure with a ruler, in millimetres:',
            'A. Horizontal ruler, 0 to ${t.rulerLength.toInt()} (should be ${t.rulerLength.toInt()} mm).',
            'B. Vertical ruler, 0 to ${t.rulerLength.toInt()} (should be ${t.rulerLength.toInt()} mm).',
            'C. Distance from the LEFT paper edge to the vertical ruler (should be ${t.crossLeft} mm).',
            'D. Distance from the TOP paper edge to the horizontal ruler (should be ${t.crossTop} mm).',
            'Enter the values in SmartDesk > ID Card Print Formatter > Calibration.',
          ];
    return [
      for (final (i, l) in lines.indexed) text(t.crossLeft, y + i * 6, l, size: 10),
      // A CR80 outline for a quick visual check.
      pw.Positioned(
        left: t.crossLeft * _mm,
        top: (y + lines.length * 6 + 8) * _mm,
        child: pw.Container(
          width: cr80WidthMm * _mm,
          height: cr80HeightMm * _mm,
          decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.4)),
          alignment: pw.Alignment.center,
          child: pw.Text('This box should be 85.6 × 54.0 mm', style: const pw.TextStyle(fontSize: 8)),
        ),
      ),
    ];
  }

  for (final back in [false, if (withBack) true]) {
    doc.addPage(
      pw.Page(
        pageFormat: _page(pageW, pageH),
        build: (_) => pw.Stack(children: [...rulers(back ? 'BACK' : 'FRONT'), ...instructions(back)]),
      ),
    );
  }
  return doc.save();
}
