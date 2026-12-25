import 'dart:typed_data';

import 'package:cscsmartdesk/services/pdf/pdf_engine.dart';
import 'package:cscsmartdesk/services/pdf/stamp_geometry.dart';
import 'package:cscsmartdesk/services/pdf/stamp_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' as pdfw;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import 'pdf_engine_test.dart' show texts;

/// A4 pages filled light grey, with text "G1", "G2"…
Future<Uint8List> greyPdf(int pages) {
  final doc = pw.Document();
  for (var i = 0; i < pages; i++) {
    doc.addPage(
      pw.Page(
        pageFormat: pdfw.PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Container(
          color: const pdfw.PdfColor.fromInt(0xFFC0C0C0),
          alignment: pw.Alignment.topLeft,
          padding: const pw.EdgeInsets.all(40),
          child: pw.Text('G${i + 1}'),
        ),
      ),
    );
  }
  return doc.save();
}

/// Ink-coloured pixels (the stamp's dark blue) in a region of a rendering.
int inkIn(img.Image page, {required double x0, required double y0, required double x1, required double y1}) {
  var n = 0;
  for (var y = (y0 * page.height).round(); y < (y1 * page.height).round(); y++) {
    for (var x = (x0 * page.width).round(); x < (x1 * page.width).round(); x++) {
      final p = page.getPixel(x, y);
      if (p.b > p.r + 30 && p.b > p.g + 15) n++;
    }
  }
  return n;
}

void main() {
  final engine = PdfEngine();
  setUpAll(pdfrxInitialize);

  group('placement', () {
    List<double> place(int turns, {StampCorner corner = StampCorner.bottomRight}) => stampMatrix(
      left: 0,
      bottom: 0,
      right: 600,
      top: 800,
      quarterTurns: turns,
      imageWidth: 300,
      imageHeight: 100,
      corner: corner,
      widthFraction: 0.5,
      marginFraction: 0,
    );

    test('upright page: bottom-right, half the width, keeps the aspect', () {
      expect(place(0), [300, 0, 0, 100, 300, 0]);
      expect(place(0, corner: StampCorner.bottomLeft), [300, 0, 0, 100, 0, 0]);
    });

    test('turned pages: the stamp is upright and bottom-right as seen', () {
      // Seen 800 wide: stamp 400 × 133.3 at seen (400, 0).
      final m = place(1);
      expect([for (final v in m) v.roundToDouble()], [0, 400, -133, 0, 600, 400]);
      expect([for (final v in place(2)) v.roundToDouble()], [-300, 0, 0, -100, 300, 800]);
      expect([for (final v in place(3)) v.roundToDouble()], [0, -400, 133, 0, 0, 400]);
    });
  });

  test('the stamp image is see-through around the ink', () {
    final png = composeStamp(lines: ['Self-attested', '25-12-2026']);
    final image = img.decodePng(png)!;
    expect(image.numChannels, 4);
    expect(image.getPixel(image.width - 1, 0).a, 0, reason: 'background is transparent');
    expect(inkIn(image, x0: 0, y0: 0, x1: 1, y1: 1), greaterThan(100), reason: 'text drawn in ink');

    final signature = img.Image(width: 400, height: 120)..clear(img.ColorRgb8(255, 255, 255));
    img.fillRect(signature, x1: 50, y1: 50, x2: 350, y2: 70, color: img.ColorRgb8(10, 10, 10));
    final withSig = img.decodePng(composeStamp(signature: img.encodePng(signature), lines: ['Self-attested']))!;
    expect(withSig.getPixel(5, 5).a, 0, reason: "the signature's white paper is see-through");
    expect(withSig.height, greaterThan(image.height ~/ 2 + 100));
  });

  test('stamped pages: text stays real, ink bottom-right, page shows through, only chosen pages', () async {
    final stamped = await engine.stamp(
      await greyPdf(2),
      stampPng: composeStamp(lines: ['Self-attested', '25-12-2026', 'For passport only']),
      pages: {0},
    );
    final doc = await engine.open(stamped, name: 'stamped');
    expect(await texts(doc), ['G1', 'G2'], reason: 'the page content is untouched');
    final first = img.decodeImage(await engine.renderPage(doc.pages[0], dpi: 100))!;
    final second = img.decodeImage(await engine.renderPage(doc.pages[1], dpi: 100))!;
    expect(inkIn(first, x0: 0.6, y0: 0.8, x1: 1, y1: 1), greaterThan(30), reason: 'stamp at bottom-right');
    expect(inkIn(first, x0: 0, y0: 0, x1: 0.5, y1: 0.5), 0, reason: 'nowhere else');
    expect(inkIn(second, x0: 0, y0: 0, x1: 1, y1: 1), 0, reason: 'only the chosen page');
    // Inside the stamp's box but away from the ink, the grey page still shows.
    final p = first.getPixel((first.width * 0.97).round(), (first.height * 0.81).round());
    expect((p.r - 192).abs() < 20 && (p.b - 192).abs() < 20, isTrue, reason: 'no white box: $p');
    await doc.dispose();
  });

  test('a turned page gets the stamp upright at its seen bottom-right', () async {
    final source = await engine.open(await greyPdf(1), name: 'g');
    final turned = await engine.assemble([PageRef(source.pages.first, extraQuarterTurns: 1)]);
    await source.dispose();
    final stamped = await engine.stamp(
      turned,
      stampPng: composeStamp(lines: ['Self-attested']),
      pages: {0},
    );
    final doc = await engine.open(stamped, name: 'turned');
    final page = img.decodeImage(await engine.renderPage(doc.pages[0], dpi: 100))!;
    expect(page.width, greaterThan(page.height), reason: 'landscape as seen');
    expect(inkIn(page, x0: 0.6, y0: 0.75, x1: 1, y1: 1), greaterThan(20));
    expect(inkIn(page, x0: 0, y0: 0, x1: 0.5, y1: 0.6), 0);
    await doc.dispose();
  });
}
