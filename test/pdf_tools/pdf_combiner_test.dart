import 'dart:io';

import 'package:cscsmartdesk/core/errors/app_exception.dart';
import 'package:cscsmartdesk/services/pdf/pdf_combiner.dart';
import 'package:cscsmartdesk/services/pdf/pdf_compressor.dart';
import 'package:cscsmartdesk/services/pdf/pdf_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

import 'pdf_engine_test.dart' show textPdf, texts;

void main() {
  final engine = PdfEngine();
  setUpAll(pdfrxInitialize);

  test('PDFs and photos become one PDF in the chosen order; PDF text stays real text', () async {
    final photo = img.encodeJpg(img.Image(width: 600, height: 400)..clear(img.ColorRgb8(200, 30, 30)));
    final out = await combineDocuments(engine, [
      (name: 'b.pdf', bytes: await textPdf('B', 1), isPdf: true),
      (name: 'photo.jpg', bytes: photo, isPdf: false),
      (name: 'a.pdf', bytes: await textPdf('A', 2), isPdf: true),
    ]);
    final doc = await engine.open(out, name: 'out');
    expect(doc.pages, hasLength(4));
    expect(await texts(doc), ['B1', '', 'A1', 'A2'], reason: 'text survives; the photo is its own page');
    // A landscape photo goes on a landscape A4 page.
    expect((doc.pages[1].width.round(), doc.pages[1].height.round()), (842, 595));
    await doc.dispose();
  });

  test('a protected PDF is opened with the password given; cancelling stops', () async {
    final protected = File('test/fixtures/protected_SMAR1985.pdf').readAsBytesSync();
    final asked = <bool>[];
    final out = await combineDocuments(
      engine,
      [
        (name: 'e-Aadhaar.pdf', bytes: protected, isPdf: true),
        (name: 'a.pdf', bytes: await textPdf('A', 1), isPdf: true),
      ],
      askPassword: (name, {required wrong}) async {
        asked.add(wrong);
        return asked.length == 1 ? 'nope' : 'SMAR1985';
      },
    );
    expect(asked, [false, true], reason: 'a wrong password asks again');
    final doc = await engine.open(out, name: 'out');
    expect((await texts(doc)).last, 'A1');
    await doc.dispose();

    await expectLater(
      combineDocuments(engine, [
        (name: 'e-Aadhaar.pdf', bytes: protected, isPdf: true),
      ], askPassword: (_, {required wrong}) async => null),
      throwsA(isA<CombineCancelled>()),
    );
  });

  test('nothing to combine says so', () async {
    await expectLater(combineDocuments(engine, const []), throwsA(isA<AppException>()));
  });

  test('upload-ready: the combined PDF is brought under a size limit', () async {
    final noise = img.Image(width: 1600, height: 1200);
    for (var y = 0; y < noise.height; y++) {
      for (var x = 0; x < noise.width; x++) {
        noise.setPixelRgb(x, y, (x * 7 + y * 13) % 256, (x * y) % 256, (x + y * 3) % 256);
      }
    }
    final big = await combineDocuments(engine, [
      for (var i = 0; i < 3; i++) (name: 'scan$i.jpg', bytes: img.encodeJpg(noise, quality: 95), isPdf: false),
    ]);
    expect(big.length, greaterThan(500 * 1024));
    final small = await PdfCompressor(engine).compress(big, const PdfCompressOptions(targetBytes: 300 * 1024));
    expect(small.bytes.length, lessThanOrEqualTo(300 * 1024));
    expect(small.pageCount, 3);
  });
}
