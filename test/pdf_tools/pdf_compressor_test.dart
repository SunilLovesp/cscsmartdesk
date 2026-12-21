import 'dart:math';
import 'dart:typed_data';

import 'package:cscsmartdesk/services/pdf/pdf_compressor.dart';
import 'package:cscsmartdesk/services/pdf/pdf_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

/// A "scanned" PDF: noisy photo-like pages, which compress poorly.
Future<Uint8List> scannedPdf(PdfEngine e, int pages) {
  final r = Random(3);
  final scans = <Uint8List>[];
  for (var p = 0; p < pages; p++) {
    final im = img.Image(width: 1240, height: 1754)..clear(img.ColorRgb8(235, 232, 225));
    for (var i = 0; i < 40000; i++) {
      im.setPixelRgb(r.nextInt(1240), r.nextInt(1754), r.nextInt(255), r.nextInt(255), r.nextInt(255));
    }
    for (var line = 0; line < 40; line++) {
      img.fillRect(im, x1: 120, y1: 150 + line * 38, x2: 1100, y2: 162 + line * 38, color: img.ColorRgb8(20, 20, 20));
    }
    scans.add(img.encodeJpg(im, quality: 95));
  }
  return e.imagesToPdf(scans, dpi: 150);
}

void main() {
  final engine = PdfEngine();
  final compressor = PdfCompressor(engine);
  setUpAll(pdfrxInitialize);

  test('reaches a target below the original and never exceeds it', () async {
    final pdf = await scannedPdf(engine, 3);
    const target = 200 * 1024;
    expect(pdf.length, greaterThan(target));
    final r = await compressor.compress(pdf, const PdfCompressOptions(targetBytes: target));
    expect(r.status, PdfCompressStatus.ok);
    expect(r.bytes.length, lessThanOrEqualTo(target));
    expect(r.pageCount, 3);
    expect(r.message, contains('no longer selectable'), reason: 'the trade-off is stated');
    expect(r.message.toLowerCase(), isNot(contains('exact')));
    final out = await engine.open(r.bytes);
    expect(out.pages, hasLength(3));
    await out.dispose();
  });

  test('a PDF already under target is returned unchanged', () async {
    final pdf = await scannedPdf(engine, 1);
    final r = await compressor.compress(pdf, PdfCompressOptions(targetBytes: pdf.length + 1));
    expect(r.status, PdfCompressStatus.unchanged);
    expect(identical(r.bytes, pdf) || r.bytes.length == pdf.length, isTrue);
  });

  test('an impossible target reports the smallest result honestly', () async {
    final pdf = await scannedPdf(engine, 2);
    final r = await compressor.compress(pdf, const PdfCompressOptions(targetBytes: 8 * 1024));
    expect(r.status, PdfCompressStatus.aboveTarget);
    expect(r.message, contains('Could not reach'));
    expect(r.bytes.length, lessThan(pdf.length));
  });

  test('manual mode uses the chosen resolution and quality; grayscale is smaller', () async {
    final pdf = await scannedPdf(engine, 1);
    final colour = await compressor.compress(pdf, const PdfCompressOptions(dpi: 100, quality: 60));
    final gray = await compressor.compress(pdf, const PdfCompressOptions(dpi: 100, quality: 60, grayscale: true));
    expect(colour.dpi, 100);
    expect(gray.bytes.length, lessThan(colour.bytes.length));
  });
}
