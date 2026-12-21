import 'dart:io';
import 'dart:typed_data';

import 'package:cscsmartdesk/services/imaging/crop_math.dart';
import 'package:cscsmartdesk/services/pdf/pdf_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' as pdfw;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

/// A PDF whose pages say "A1", "A2"… for prefix "A" (real text, A4).
Future<Uint8List> textPdf(String prefix, int pages) {
  final doc = pw.Document();
  for (var i = 0; i < pages; i++) {
    doc.addPage(pw.Page(pageFormat: pdfw.PdfPageFormat.a4, build: (_) => pw.Text('$prefix${i + 1}')));
  }
  return doc.save();
}

Future<List<String>> texts(PdfDocument d) async => [
  for (final p in d.pages) ((await p.loadText())?.fullText ?? '').trim(),
];

void main() {
  final engine = PdfEngine();
  setUpAll(pdfrxInitialize);

  test('merge, reorder and rotate keep real text pages in the chosen order', () async {
    final a = await engine.open(await textPdf('A', 3), name: 'a');
    final b = await engine.open(await textPdf('B', 2), name: 'b');
    final out = await engine.assemble([
      PageRef(b.pages[1]),
      PageRef(a.pages[2], extraQuarterTurns: 1),
      PageRef(a.pages[0]),
    ]);
    final result = await engine.open(out, name: 'out');
    expect(await texts(result), ['B2', 'A3', 'A1'], reason: 'text survives (not rasterised)');
    expect(
      [for (final p in result.pages) p.rotation],
      [PdfPageRotation.none, PdfPageRotation.clockwise90, PdfPageRotation.none],
    );
    for (final d in [a, b, result]) {
      await d.dispose();
    }
  });

  test('crop shrinks the visible page, also on a rotated page', () async {
    final src = await engine.open(await textPdf('C', 1), name: 'c');
    final w = src.pages[0].width, h = src.pages[0].height;
    final out = await engine.open(
      await engine.assemble([
        PageRef(src.pages[0], crop: const NormRect(0.1, 0.2, 0.5, 0.25)),
        PageRef(src.pages[0], extraQuarterTurns: 1, crop: const NormRect(0, 0, 0.5, 1)),
      ]),
      name: 'cropped',
    );
    expect(out.pages[0].width, closeTo(w * 0.5, 1));
    expect(out.pages[0].height, closeTo(h * 0.25, 1));
    // Rotated page is shown h×w; cropping the left half of the *display*.
    expect(out.pages[1].width, closeTo(h * 0.5, 1));
    expect(out.pages[1].height, closeTo(w, 1));
    await src.dispose();
    await out.dispose();
  });

  test('unrotateCrop maps display crops back to the page', () {
    const c = NormRect(0.1, 0.2, 0.3, 0.4);
    expect(unrotateCrop(c, 0), c);
    // 180°: the top-left region becomes the bottom-right one.
    final flipped = unrotateCrop(c, 2);
    expect(flipped.left, closeTo(0.6, 1e-9));
    expect(flipped.top, closeTo(0.4, 1e-9));
    // A full-height left strip on a 90° page is the top strip of the page.
    final r = unrotateCrop(const NormRect(0, 0, 0.5, 1), 1);
    expect((r.left, r.top, r.width, r.height), (0, 0.5, 1, 0.5));
  });

  group('passwords', () {
    final protected = File('test/fixtures/protected_SMAR1985.pdf').readAsBytesSync();

    test('asks for a password, rejects a wrong one, opens with the right one', () async {
      await expectLater(
        engine.open(protected),
        throwsA(isA<PdfPasswordRequired>().having((e) => e.wrongPassword, 'wrong', false)),
      );
      await expectLater(
        engine.open(protected, password: 'nope'),
        throwsA(isA<PdfPasswordRequired>().having((e) => e.wrongPassword, 'wrong', true)),
      );
      final doc = await engine.open(protected, password: 'SMAR1985');
      expect(doc.pages, hasLength(2));
      await doc.dispose();
    });

    test('unlock produces a copy that opens without a password', () async {
      final unlocked = await engine.unlock(protected, 'SMAR1985');
      final doc = await engine.open(unlocked);
      expect(doc.pages, hasLength(2));
      await doc.dispose();
    });
  });

  test('renders pages at the requested DPI, as JPEG or PNG', () async {
    final doc = await engine.open(await textPdf('R', 1));
    final jpg = img.decodeJpg(await engine.renderPage(doc.pages[0], dpi: 100))!;
    expect(jpg.width, closeTo(210 / 25.4 * 100, 2));
    final png = img.decodePng(await engine.renderPage(doc.pages[0], dpi: 50, format: ImageFormat.png))!;
    expect(png.height, closeTo(297 / 25.4 * 50, 2));
    final px = png.getPixel(5, 5);
    expect((px.r, px.g, px.b), (255, 255, 255), reason: 'white page, channels in the right order');
    await doc.dispose();
  });

  test('images to PDF: page size follows the image at its DPI', () async {
    final scan = img.encodeJpg(img.Image(width: 2480, height: 3508));
    final doc = await engine.open(await engine.imagesToPdf([scan, scan], dpi: 300));
    expect(doc.pages, hasLength(2));
    expect(doc.pages[0].width, closeTo(595, 2), reason: '2480 px at 300 DPI = A4 width');
    await doc.dispose();
  });
}
