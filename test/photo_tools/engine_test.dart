import 'dart:math';
import 'dart:typed_data';

import 'package:cscsmartdesk/features/photo_tools/domain/image_preset.dart';
import 'package:cscsmartdesk/features/photo_tools/domain/photo_sheet.dart';
import 'package:cscsmartdesk/services/imaging/crop_math.dart';
import 'package:cscsmartdesk/services/imaging/image_metadata.dart';
import 'package:cscsmartdesk/services/imaging/photo_pipeline.dart';
import 'package:cscsmartdesk/services/imaging/target_size_encoder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Random noise compresses badly, so it is a worst case for size limits.
img.Image noise(int w, int h, {int seed = 1}) {
  final r = Random(seed);
  final im = img.Image(width: w, height: h);
  for (final p in im) {
    p
      ..r = r.nextInt(256)
      ..g = r.nextInt(256)
      ..b = r.nextInt(256);
  }
  return im;
}

/// Light-grey background with a dark "person" block in the middle.
img.Image portrait() {
  final im = img.Image(width: 300, height: 400)..clear(img.ColorRgb8(225, 225, 225));
  img.fillRect(im, x1: 90, y1: 80, x2: 210, y2: 399, color: img.ColorRgb8(60, 40, 30));
  return im;
}

void main() {
  group('DPI metadata', () {
    test('JPEG JFIF density is written', () {
      final jpg = encodeJpegWithDpi(noise(20, 20), 80, 300);
      expect(readJpegDpi(jpg), 300);
      expect(img.decodeJpg(jpg), isNotNull);
    });

    test('PNG gets a pHYs chunk and stays valid', () {
      final png = encodePngWithDpi(noise(20, 20), 200);
      expect(String.fromCharCodes(png).contains('pHYs'), isTrue);
      expect(img.decodePng(png)!.width, 20);
    });
  });

  group('target size encoder', () {
    test('meets a maximum by lowering quality', () {
      final r = encodeWithinLimits(noise(400, 400), const EncodeSpec(maxBytes: 40 * 1024));
      expect(r.bytes.length, lessThanOrEqualTo(40 * 1024));
      expect(r.status, EncodeStatus.ok);
      expect((r.width, r.height), (400, 400));
      expect(r.quality, lessThan(90));
    });

    test('target aims close without exceeding, and never claims exactness', () {
      final r = encodeWithinLimits(noise(400, 400), const EncodeSpec(targetBytes: 50 * 1024));
      expect(r.bytes.length, lessThanOrEqualTo(50 * 1024));
      expect(r.bytes.length, greaterThan(35 * 1024), reason: 'should land reasonably near the target');
      expect(r.message.toLowerCase(), isNot(contains('exact')));
      expect(r.message, contains('closest achievable'));
    });

    test('reports failure instead of silently resizing when downscale is off', () {
      final r = encodeWithinLimits(noise(600, 600), const EncodeSpec(maxBytes: 3 * 1024));
      expect(r.status, EncodeStatus.aboveMaximum);
      expect(r.withinLimits, isFalse);
      expect((r.width, r.height), (600, 600));
    });

    test('reduces dimensions when allowed', () {
      final r = encodeWithinLimits(noise(600, 600), const EncodeSpec(maxBytes: 8 * 1024, allowDownscale: true));
      expect(r.status, EncodeStatus.downscaled);
      expect(r.bytes.length, lessThanOrEqualTo(8 * 1024));
      expect(r.width, lessThan(600));
      expect(r.message, contains('Dimensions were reduced'));
    });

    test('flags a minimum that cannot be reached', () {
      final flat = img.Image(width: 50, height: 50)..clear(img.ColorRgb8(255, 255, 255));
      final r = encodeWithinLimits(flat, const EncodeSpec(minBytes: 20 * 1024, maxBytes: 50 * 1024));
      expect(r.status, EncodeStatus.belowMinimum);
    });

    test('raises quality to reach a minimum when possible', () {
      final r = encodeWithinLimits(
        noise(200, 200),
        const EncodeSpec(quality: 30, minBytes: 20 * 1024, maxBytes: 60 * 1024),
      );
      expect(r.bytes.length, inInclusiveRange(20 * 1024, 60 * 1024));
      expect(r.status, EncodeStatus.ok);
    });
  });

  group('pipeline', () {
    Uint8List png(img.Image im) => img.encodePng(im);

    test('crops and resizes to exact pixel dimensions', () {
      final result = processPhotoSync(
        PhotoJob(
          source: png(noise(1000, 800)),
          edits: const PhotoEdits(crop: NormRect(0.1, 0.1, 0.5, 0.8), targetWidth: 413, targetHeight: 531),
          encode: const EncodeSpec(),
        ),
      );
      expect((result.encoded.width, result.encoded.height), (413, 531));
      expect((result.originalWidth, result.originalHeight), (1000, 800));
    });

    test('a quarter turn swaps width and height', () {
      final result = processPhotoSync(
        PhotoJob(
          source: png(noise(300, 100)),
          edits: const PhotoEdits(orientation: PhotoOrientation(quarterTurns: 1)),
          encode: const EncodeSpec(format: OutputFormat.png),
        ),
      );
      expect((result.encoded.width, result.encoded.height), (100, 300));
    });

    test('plain background is replaced with the chosen colour', () {
      final result = processPhotoSync(
        PhotoJob(
          source: png(portrait()),
          edits: const PhotoEdits(replaceBackground: true, backgroundColor: 0xFF1E5AFF),
          encode: const EncodeSpec(format: OutputFormat.png),
        ),
      );
      final out = img.decodePng(result.encoded.bytes)!;
      final corner = out.getPixel(5, 5), body = out.getPixel(150, 300);
      expect((corner.r, corner.g, corner.b), (0x1E, 0x5A, 0xFF));
      expect(body.r, lessThan(100), reason: 'subject must be kept');
    });

    test('unsupported data gives a clear error', () {
      expect(
        () => processPhotoSync(
          PhotoJob(source: Uint8List.fromList([1, 2, 3]), edits: const PhotoEdits(), encode: const EncodeSpec()),
        ),
        throwsA(predicate((e) => '$e'.contains('not a supported image'))),
      );
    });
  });

  group('crop math', () {
    test('largest crop with aspect, centred / top / face fallback', () {
      final c = autoCrop(imageW: 4000, imageH: 3000, aspect: 35 / 45);
      expect(c.height, 1.0);
      expect(c.width * 4000 / (c.height * 3000), closeTo(35 / 45, 1e-9));
      expect(c.left, closeTo((1 - c.width) / 2, 1e-9));

      final tall = autoCrop(imageW: 1000, imageH: 3000, aspect: 1, position: CropPosition.top);
      expect(tall.top, 0);
      final face = autoCrop(imageW: 1000, imageH: 3000, aspect: 1, position: CropPosition.face);
      expect(face.top, greaterThan(0));
      expect(face.top, lessThan((1 - face.height) / 2), reason: 'upper part when no detector');
    });

    test('output size keeps aspect when one side is given', () {
      expect(outputSize(1000, 500, 200, null), (200, 100));
      expect(outputSize(1000, 500, null, null), (1000, 500));
      expect(outputSize(1000, 500, 10, 20), (10, 20));
    });
  });

  group('photo sheet layout', () {
    test('30 passport photos fit on A4', () {
      final l = layoutSheet(paper: SheetPaper.a4, photoW: 35, photoH: 45, count: 30);
      expect(l.fits, isTrue);
      expect(l.slots, hasLength(30));
      for (final s in l.slots) {
        expect(s.x + 35, lessThanOrEqualTo(l.pageWidthMm - 5 + 1e-6));
        expect(s.y + 45, lessThanOrEqualTo(l.pageHeightMm - 5 + 1e-6));
      }
    });

    test('8 fit on 4×6 in by turning the sheet (3 mm margins); 12 do not', () {
      final eight = layoutSheet(paper: SheetPaper.photo4x6, photoW: 35, photoH: 45, count: 8, marginMm: 3);
      expect(eight.fits, isTrue);
      expect(eight.landscape, isTrue);
      final twelve = layoutSheet(paper: SheetPaper.photo4x6, photoW: 35, photoH: 45, count: 12, marginMm: 3);
      expect(twelve.fits, isFalse);
      expect(twelve.capacity, 8);
      expect(twelve.slots, hasLength(8));
    });

    test('wider margins reduce capacity: 5 mm on 4×6 holds 6', () {
      final l = layoutSheet(paper: SheetPaper.photo4x6, photoW: 35, photoH: 45, count: 8);
      expect(l.capacity, 6);
      expect(l.fits, isFalse);
    });
  });

  group('preset units', () {
    test('cm at DPI converts to pixels', () {
      const p = ImagePreset(id: 'x', portal: 'p', name: 'n', width: 3.5, height: 4.5, unit: SizeUnit.cm, dpi: 300);
      expect((p.widthPx, p.heightPx), (413, 531));
      expect(p.aspectRatio, closeTo(3.5 / 4.5, 1e-9));
      expect(p.sizeMm!.$1, closeTo(35, 0.1));
    });
  });
}
