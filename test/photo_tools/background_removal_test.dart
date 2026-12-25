import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:cscsmartdesk/core/errors/app_exception.dart';
import 'package:cscsmartdesk/features/photo_tools/domain/image_preset.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/editor/photo_editor_controller.dart';
import 'package:cscsmartdesk/services/imaging/background_remover.dart';
import 'package:cscsmartdesk/services/imaging/crop_math.dart';
import 'package:cscsmartdesk/services/imaging/photo_pipeline.dart';
import 'package:cscsmartdesk/services/imaging/subject_segmenter.dart';
import 'package:cscsmartdesk/services/imaging/target_size_encoder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// A person-shaped dark block (head and shoulders to the bottom edge).
void drawPerson(img.Image im) {
  final w = im.width, h = im.height;
  img.fillRect(im, x1: w * 3 ~/ 10, y1: h * 45 ~/ 100, x2: w * 7 ~/ 10, y2: h - 1, color: img.ColorRgb8(40, 50, 90));
  img.fillCircle(im, x: w ~/ 2, y: h * 3 ~/ 10, radius: w ~/ 7, color: img.ColorRgb8(150, 100, 80));
}

(int, int, int) rgb(img.Image im, int x, int y) {
  final p = im.getPixel(x, y);
  return (p.r.toInt(), p.g.toInt(), p.b.toInt());
}

PhotoResult run(img.Image im, PhotoEdits edits) => processPhotoSync(
  PhotoJob(source: img.encodePng(im), edits: edits, encode: const EncodeSpec(format: OutputFormat.png)),
);

class FakeSegmenter implements SubjectSegmenter {
  FakeSegmenter(this.result, {this.available = true});
  final FutureOr<SubjectMask?> Function() result;
  final bool available;
  int calls = 0;

  @override
  bool get isAvailable => available;
  @override
  String? get unavailableReason => available ? null : 'not here';
  @override
  Future<SubjectMask?> segment(Uint8List imageBytes) async {
    calls++;
    return result();
  }
}

void main() {
  group('plain background', () {
    test('a wall lit unevenly, with a shadow, is still removed', () {
      // Bright on the left, darker on the right, a soft shadow beside the person.
      final im = img.Image(width: 300, height: 400);
      for (final p in im) {
        final v = 235 - (p.x * 45 ~/ 300);
        final shadow = p.x > 210 && p.x < 260 && p.y > 150 ? 35 : 0;
        p
          ..r = v - shadow
          ..g = v - shadow
          ..b = v - 5 - shadow;
      }
      drawPerson(im);
      final out = img.decodePng(run(im, const PhotoEdits(replaceBackground: true, backgroundColor: 0xFF1E5AFF)).encoded.bytes)!;
      for (final (x, y) in [(5, 5), (295, 5), (150, 20), (240, 300), (20, 390)]) {
        expect(rgb(out, x, y), (0x1E, 0x5A, 0xFF), reason: 'wall at ($x, $y) replaced');
      }
      expect(rgb(out, 150, 300).$1, lessThan(80), reason: 'body kept');
      expect(rgb(out, 150, 120).$1, greaterThan(120), reason: 'face kept');
    });

    test('a two-tone wall is removed on both sides', () {
      final im = img.Image(width: 300, height: 400);
      for (final p in im) {
        final left = p.x < 150;
        p
          ..r = left ? 230 : 190
          ..g = left ? 230 : 215
          ..b = left ? 230 : 240;
      }
      drawPerson(im);
      final out = img.decodePng(run(im, const PhotoEdits(replaceBackground: true)).encoded.bytes)!;
      expect(rgb(out, 10, 10), (255, 255, 255));
      expect(rgb(out, 290, 10), (255, 255, 255));
      expect(rgb(out, 150, 300).$1, lessThan(80));
    });

    test('clothes filling the bottom edge are kept', () {
      final im = img.Image(width: 300, height: 400)..clear(img.ColorRgb8(225, 225, 225));
      // Shoulders across the whole bottom and up both sides.
      img.fillRect(im, x1: 0, y1: 260, x2: 299, y2: 399, color: img.ColorRgb8(150, 30, 40));
      drawPerson(im);
      final out = img.decodePng(run(im, const PhotoEdits(replaceBackground: true)).encoded.bytes)!;
      expect(rgb(out, 10, 10), (255, 255, 255));
      expect(rgb(out, 10, 390), (150, 30, 40), reason: 'shirt at the corner kept');
      expect(rgb(out, 290, 300), (150, 30, 40), reason: 'shirt at the side kept');
    });

    test('specks on the wall do not stay behind', () {
      final im = img.Image(width: 300, height: 400)..clear(img.ColorRgb8(225, 225, 225));
      img.fillRect(im, x1: 30, y1: 40, x2: 32, y2: 42, color: img.ColorRgb8(20, 20, 20));
      drawPerson(im);
      final out = img.decodePng(run(im, const PhotoEdits(replaceBackground: true)).encoded.bytes)!;
      expect(rgb(out, 31, 41), (255, 255, 255));
    });
  });

  group('edge clean-up', () {
    test('the old wall colour is taken out of a soft edge', () {
      // Green wall; an edge pixel half person (dark blue), half wall.
      final im = img.Image(width: 40, height: 40, numChannels: 4)..clear(img.ColorRgba8(40, 200, 60, 0));
      img.fillRect(im, x1: 20, y1: 0, x2: 39, y2: 39, color: img.ColorRgba8(30, 40, 120, 255));
      for (var y = 0; y < 40; y++) {
        im.setPixelRgba(19, y, (40 + 30) ~/ 2, (200 + 40) ~/ 2, (60 + 120) ~/ 2, 128);
      }
      final out = cleanEdges(im);
      final p = out.getPixel(19, 20);
      expect(p.g, lessThan(70), reason: 'no green left in the edge colour');
      expect(p.a, 128, reason: 'transparency kept');
      expect(rgb(out, 30, 20), (30, 40, 120), reason: 'solid subject untouched');
    });
  });

  group('AI (subject mask)', () {
    /// Busy background with a person; the mask marks the person.
    (img.Image, SubjectMask) busyPhoto({int maskScale = 1}) {
      final r = Random(3);
      final im = img.Image(width: 240, height: 320);
      for (final p in im) {
        p
          ..r = r.nextInt(256)
          ..g = r.nextInt(256)
          ..b = r.nextInt(256);
      }
      final person = img.Image(width: 240, height: 320, numChannels: 1);
      img.fillRect(im, x1: 70, y1: 100, x2: 170, y2: 319, color: img.ColorRgb8(40, 50, 90));
      img.fillRect(person, x1: 70, y1: 100, x2: 170, y2: 319, color: img.ColorRgb8(255, 255, 255));
      final small = img.copyResize(person, width: 240 ~/ maskScale, height: 320 ~/ maskScale);
      return (im, SubjectMask(small.width, small.height, small.getBytes(order: img.ChannelOrder.red)));
    }

    test('any background is replaced where the mask says, even with a smaller mask', () {
      final (im, mask) = busyPhoto(maskScale: 2);
      final out = img.decodePng(
        run(
          im,
          PhotoEdits(replaceBackground: true, backgroundRemoverId: 'ai', subjectMask: mask, backgroundColor: 0xFFFFFFFF),
        ).encoded.bytes,
      )!;
      expect(rgb(out, 10, 10), (255, 255, 255));
      expect(rgb(out, 230, 200), (255, 255, 255));
      expect(rgb(out, 120, 250), (40, 50, 90));
    });

    test('the mask follows turning and cropping', () {
      final (im, mask) = busyPhoto();
      final out = img.decodePng(
        run(
          im,
          PhotoEdits(
            orientation: const PhotoOrientation(quarterTurns: 1),
            crop: const NormRect(0.25, 0, 0.75, 1),
            replaceBackground: true,
            backgroundRemoverId: 'ai',
            subjectMask: mask,
          ),
        ).encoded.bytes,
      )!;
      // Turned clockwise, the person (bottom middle) is now on the left.
      expect((out.width, out.height), (240, 240));
      expect(rgb(out, 30, 120), (40, 50, 90));
      expect(rgb(out, 220, 120), (255, 255, 255));
    });

    test('without a mask it says the person has not been found', () {
      final (im, _) = busyPhoto();
      expect(
        () => run(im, const PhotoEdits(replaceBackground: true, backgroundRemoverId: 'ai')),
        throwsA(isA<AppException>()),
      );
    });
  });

  group('subject mask cache', () {
    test('one search per photo; a failed search is tried again', () async {
      var fail = true;
      final fake = FakeSegmenter(() => fail ? throw const AppException('busy') : SubjectMask(1, 1, Uint8List.fromList([255])));
      final cache = SubjectMaskCache(fake);
      final photo = Uint8List(4);
      await expectLater(cache.maskFor(photo), throwsA(isA<AppException>()));
      fail = false;
      expect((await cache.maskFor(photo))!.width, 1);
      await cache.maskFor(photo);
      expect(fake.calls, 2);
      await cache.maskFor(Uint8List(4)); // another photo
      expect(fake.calls, 3);
    });
  });

  group('editor', () {
    ProviderContainer container(SubjectSegmenter s) {
      final c = ProviderContainer(overrides: [subjectSegmenterProvider.overrideWithValue(s)]);
      addTearDown(c.dispose);
      return c;
    }

    test('Smart (AI) is the default where it runs, plain elsewhere', () {
      expect(container(FakeSegmenter(() => null)).read(photoEditorProvider).removerId, 'ai');
      expect(container(FakeSegmenter(() => null, available: false)).read(photoEditorProvider).removerId, 'plain');
    });

    test('a photo with nobody in it explains what to do', () async {
      final fake = FakeSegmenter(() => null);
      final c = container(fake);
      final ctl = c.read(photoEditorProvider.notifier);
      final im = img.Image(width: 60, height: 80)..clear(img.ColorRgb8(200, 200, 200));
      await ctl.loadBytes(img.encodePng(im), 'wall.png');
      ctl.setBackground(replace: true);
      await Future<void>.delayed(PhotoEditorController.debounce + const Duration(milliseconds: 100));
      for (var i = 0; i < 50 && c.read(photoEditorProvider).result?.isLoading != false; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      final result = c.read(photoEditorProvider).result!;
      expect(result.hasError, isTrue);
      expect('${result.error}', contains('No person was found'));
      expect(fake.calls, 1);
    });
  });
}
