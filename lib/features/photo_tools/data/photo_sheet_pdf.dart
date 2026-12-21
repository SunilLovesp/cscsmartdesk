import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/photo_sheet.dart';

class SheetPhoto {
  const SheetPhoto(this.bytes, this.copies);
  final Uint8List bytes;
  final int copies;
}

/// Builds a print-ready PDF with photos at their true physical size.
///
/// Print at 100% / "Actual size": printer dialogs that scale to fit change
/// the photo dimensions.
Future<Uint8List> buildPhotoSheetPdf({
  required List<SheetPhoto> photos,
  required SheetPaper paper,
  required double photoWidthMm,
  required double photoHeightMm,
  double marginMm = 5,
  double gapMm = 2,
  CutGuides guides = CutGuides.lines,
}) async {
  final total = photos.fold<int>(0, (s, p) => s + p.copies);
  final layout = layoutSheet(
    paper: paper,
    photoW: photoWidthMm,
    photoH: photoHeightMm,
    count: total,
    marginMm: marginMm,
    gapMm: gapMm,
  );
  final images = [
    for (final p in photos)
      for (var i = 0; i < p.copies; i++) pw.MemoryImage(p.bytes),
  ];
  const mm = PdfPageFormat.mm;
  final format = PdfPageFormat(layout.pageWidthMm * mm, layout.pageHeightMm * mm, marginAll: 0);

  final doc = pw.Document(title: 'Photo sheet', creator: 'CSC SmartDesk');
  doc.addPage(
    pw.Page(
      pageFormat: format,
      build: (_) => pw.Stack(
        children: [
          for (final (i, slot) in layout.slots.indexed)
            pw.Positioned(
              left: slot.x * mm,
              top: slot.y * mm,
              child: pw.Container(
                width: photoWidthMm * mm,
                height: photoHeightMm * mm,
                decoration: guides == CutGuides.lines
                    ? pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey500, width: 0.3))
                    : null,
                child: pw.Image(images[i], fit: pw.BoxFit.cover),
              ),
            ),
          if (guides == CutGuides.cropMarks)
            for (final slot in layout.slots) ..._cropMarks(slot, photoWidthMm, photoHeightMm),
        ],
      ),
    ),
  );
  return doc.save();
}

/// Short corner ticks just outside each photo.
List<pw.Widget> _cropMarks(SheetSlot s, double w, double h) {
  const mm = PdfPageFormat.mm, len = 2.0, off = 0.6;
  pw.Widget line(double x, double y, double lw, double lh) => pw.Positioned(
    left: x * mm,
    top: y * mm,
    child: pw.Container(width: lw * mm, height: lh * mm, color: PdfColors.grey700),
  );
  const t = 0.12;
  return [
    for (final (cx, cy, dx, dy) in [
      (s.x, s.y, -1, -1),
      (s.x + w, s.y, 1, -1),
      (s.x, s.y + h, -1, 1),
      (s.x + w, s.y + h, 1, 1),
    ]) ...[
      line(dx < 0 ? cx - off - len : cx + off, cy - t / 2, len, t),
      line(cx - t / 2, dy < 0 ? cy - off - len : cy + off, t, len),
    ],
  ];
}
