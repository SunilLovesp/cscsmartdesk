import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cscsmartdesk/core/platform/app_platform.dart';
import 'package:cscsmartdesk/features/photo_tools/data/default_presets.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/editor/photo_editor_controller.dart';
import 'package:cscsmartdesk/services/imaging/background_remover.dart';
import 'package:cscsmartdesk/services/imaging/crop_math.dart';
import 'package:cscsmartdesk/services/imaging/face_detect_yunet.dart';
import 'package:cscsmartdesk/services/imaging/face_finder.dart';
import 'package:cscsmartdesk/services/imaging/face_geometry.dart';
import 'package:cscsmartdesk/services/imaging/onnx_runtime.dart';
import 'package:cscsmartdesk/services/imaging/photo_pipeline.dart';
import 'package:cscsmartdesk/services/imaging/subject_segmenter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Set with the real runtime and models to run them (CI on Windows does):
///   CSC_ONNX_RUNTIME, CSC_MATTING_MODEL, CSC_FACE_MODEL
///   CSC_MATTING_PHOTO (optional photo of a person), CSC_MATTING_OUT (folder)
final _env = Platform.environment;

/// A face looking straight at the camera, in a 1000×800 photo.
const _face = FoundFace(
  left: 0.40,
  top: 0.30,
  width: 0.20,
  height: 0.30,
  eyeA: (0.45, 0.40),
  eyeB: (0.55, 0.40),
  chinY: 0.60,
);

void main() {
  group('geometry', () {
    test('points follow turns, flips and straightening exactly as the pixels do', () {
      for (final o in const [
        PhotoOrientation(quarterTurns: 1),
        PhotoOrientation(quarterTurns: 2),
        PhotoOrientation(quarterTurns: 3, flipHorizontal: true),
        PhotoOrientation(fineRotation: 7),
        PhotoOrientation(quarterTurns: 1, fineRotation: -11),
      ]) {
        final im = img.Image(width: 120, height: 80)..clear(img.ColorRgb8(0, 0, 0));
        img.fillRect(im, x1: 30, y1: 20, x2: 33, y2: 23, color: img.ColorRgb8(255, 0, 0));
        final out = applyOrientation(im, o);
        var sx = 0.0, sy = 0.0, n = 0;
        for (final p in out) {
          if (p.r > 128 && p.g < 80) {
            sx += p.x + 0.5;
            sy += p.y + 0.5;
            n++;
          }
        }
        final ((x, y), (w, h)) = orientPoint((32, 22), 120, 80, o);
        expect((w, h), (out.width, out.height), reason: '$o size');
        expect(x, closeTo(sx / n, 1.5), reason: '$o x');
        expect(y, closeTo(sy / n, 1.5), reason: '$o y');
      }
    });

    test('the top of the head comes from the person outline, else from proportions', () {
      final estimated = HeadPoints.measure(_face, 1000, 800);
      // Eyes at 320 px, chin at 480: top estimated about as far above the eyes.
      expect(estimated.crown.$2, closeTo(320 - 160 * 1.05, 1));
      final mask = Uint8List(100 * 80);
      for (var y = 15; y < 80; y++) {
        for (var x = 38; x < 62; x++) {
          mask[y * 100 + x] = 255;
        }
      }
      final measured = HeadPoints.measure(_face, 1000, 800, mask: SubjectMask(100, 80, mask));
      expect(measured.crown.$2, closeTo(150, 1), reason: 'hair top at row 15 of 80');
      expect(measured.chin.$2, closeTo(480, 0.01));
    });

    test('framing: head at the target share, centred, eyes made level', () {
      // Head tilted 6° clockwise.
      final t = 6 * math.pi / 180;
      final tilted = FoundFace(
        left: 0.40,
        top: 0.30,
        width: 0.20,
        height: 0.30,
        eyeA: (0.5 - 0.05 * math.cos(t), 0.40 - 0.05 * math.sin(t) * 1000 / 800),
        eyeB: (0.5 + 0.05 * math.cos(t), 0.40 + 0.05 * math.sin(t) * 1000 / 800),
        chinY: 0.60,
      );
      final head = HeadPoints.measure(tilted, 1000, 800);
      expect(head.tiltDegrees, closeTo(6, 0.1));
      const rule = HeadRule(0.70, 0.80);
      final f = examFraming(head: head, width: 1000, height: 800, aspect: 35 / 45, rule: rule);
      expect(f.orientation.fineRotation, closeTo(-6, 0.1));
      final checks = examChecklist(
        scan: FaceScan(1.25, [tilted]),
        head: head,
        width: 1000,
        height: 800,
        orientation: f.orientation,
        crop: f.crop,
        whiteBackground: true,
        rule: rule,
        withinSize: true,
      );
      expect(checks.map((c) => c.level), everyElement(CheckLevel.ok), reason: checks.map((c) => c.text).join('; '));
      expect(checks.map((c) => c.text), contains('Head size 75% of the height (70–80%)'));
    });

    test('the checklist says what is wrong', () {
      final head = HeadPoints.measure(_face, 1000, 800);
      List<String> texts(NormRect crop, {bool white = true, bool? within}) => examChecklist(
        scan: const FaceScan(1.25, [_face, _face]),
        head: head,
        width: 1000,
        height: 800,
        orientation: PhotoOrientation.none,
        crop: crop,
        whiteBackground: white,
        rule: HeadRule.general,
        withinSize: within,
        sizeMessage: 'Over 50 KB',
      ).map((c) => c.text).toList();
      expect(texts(NormRect.full), contains('Head is small: 41% of the height (needs 60–75%)'));
      expect(texts(const NormRect(0.3, 0.25, 0.4, 0.5)), contains('Top of the head is cut off'));
      expect(texts(const NormRect(0.0, 0.1, 0.4, 0.5)), contains('Face is off-centre (right)'));
      final all = texts(NormRect.full, white: false, within: false);
      expect(all, containsAll(['2 faces in the photo; the largest is used.', 'Background not replaced', 'Over 50 KB']));
      expect(
        examChecklist(
          scan: const FaceScan(1, []),
          head: null,
          width: 10,
          height: 10,
          orientation: PhotoOrientation.none,
          crop: NormRect.full,
          whiteBackground: true,
          rule: HeadRule.general,
        ).first.level,
        CheckLevel.fail,
      );
    });

    test('a preset can set its own head-size rule', () {
      final passport = defaultPresets().firstWhere((p) => p.id == 'passport-photo-print');
      expect((headRuleFor(passport).min, headRuleFor(passport).max), (0.70, 0.80));
      expect(headRuleFor(null), HeadRule.general);
    });
  });

  group('face finders', () {
    test('YuNet output is decoded like OpenCV does, overlaps removed', () {
      // 64×64 input: stride 8 has 8×8 cells, 16 has 4×4, 32 has 2×2.
      Map<String, OnnxTensor> tensors() => {
        for (final s in YuNet.strides) ...{
          'cls_$s': OnnxTensor(Float32List((64 ~/ s) * (64 ~/ s)), const []),
          'obj_$s': OnnxTensor(Float32List((64 ~/ s) * (64 ~/ s)), const []),
          'bbox_$s': OnnxTensor(Float32List((64 ~/ s) * (64 ~/ s) * 4), const []),
          'kps_$s': OnnxTensor(Float32List((64 ~/ s) * (64 ~/ s) * 10), const []),
        },
      };
      final t = tensors();
      // Cell (row 1, col 2) at stride 16, and its neighbour seeing the same face.
      for (final (i, score) in [(1 * 4 + 2, 0.9), (1 * 4 + 3, 0.8)]) {
        t['cls_16']!.data[i] = score;
        t['obj_16']!.data[i] = score;
        t['bbox_16']!.data
          ..[i * 4] = i == 6 ? 0.5 : -0.5
          ..[i * 4 + 1] = 0.5
          ..[i * 4 + 2] = math.log(2)
          ..[i * 4 + 3] = math.log(2);
        t['kps_16']!.data
          ..[i * 10] = 0.2
          ..[i * 10 + 1] = 0.3
          ..[i * 10 + 2] = 0.8
          ..[i * 10 + 3] = 0.3;
      }
      final faces = YuNet.decode(t, 64, 64);
      expect(faces, hasLength(1), reason: 'the weaker overlapping box is dropped');
      final f = faces.single;
      expect(f.score, closeTo(0.9, 1e-6));
      for (final (actual, expected) in [(f.x, 24.0), (f.y, 8.0), (f.w, 32.0), (f.h, 32.0)]) {
        expect(actual, closeTo(expected, 1e-4));
      }
      expect(f.eye1.$1, closeTo(35.2, 1e-4));
      expect(f.eye1.$2, closeTo(20.8, 1e-4));
      final n = f.normalise(64, 32);
      expect(n.chinY, closeTo(40 / 32, 1e-9));
    });

    test("Vision's answer is read", () {
      final scan = parseVisionFaces({
        'aspect': 1.5,
        'faces': [
          {
            'left': 0.4,
            'top': 0.2,
            'width': 0.1,
            'height': 0.2,
            'eyes': [0.42, 0.25, 0.48, 0.26],
            'chin': 0.39,
            'score': 0.97,
          },
        ],
      });
      expect(scan.aspect, 1.5);
      expect(scan.main!.eyeB, (0.48, 0.26));
      expect(scan.main!.chinY, 0.39);
    });

    test('Windows offers face finding only with the face model', () {
      const win = AppPlatform(DesktopPlatform.windows);
      expect(PlatformFaceFinder(win).isAvailable, isFalse);
      expect(PlatformFaceFinder(win, files: const MattingFiles('r', 'm')).isAvailable, isFalse);
      expect(PlatformFaceFinder(win, files: const MattingFiles('r', 'm', faceModel: 'f')).isAvailable, isTrue);
      expect(PlatformFaceFinder(const AppPlatform(DesktopPlatform.macos)).isAvailable, isTrue);
    });
  });

  test(
    'Make exam-ready with the real models: passport photo passes the checklist',
    () async {
      final files = MattingFiles(
        _env['CSC_ONNX_RUNTIME']!,
        _env['CSC_MATTING_MODEL']!,
        faceModel: _env['CSC_FACE_MODEL'],
      );
      const win = AppPlatform(DesktopPlatform.windows);
      final c = ProviderContainer(
        overrides: [
          subjectSegmenterProvider.overrideWithValue(PlatformSubjectSegmenter(win, matting: files)),
          faceFinderProvider.overrideWithValue(PlatformFaceFinder(win, files: files)),
        ],
      );
      addTearDown(c.dispose);
      final photoPath = _env['CSC_MATTING_PHOTO'];
      final photo = photoPath != null ? File(photoPath).readAsBytesSync() : _drawnPortrait();
      final ctl = c.read(photoEditorProvider.notifier);
      await ctl.loadBytes(photo, 'portrait.jpg');
      ctl.applyPreset(defaultPresets().firstWhere((p) => p.id == 'passport-photo-print'));
      await ctl.makeExamReady();
      var s = c.read(photoEditorProvider);
      expect(s.examMessage, isNull);
      expect(s.head, isNotNull, reason: 'face found');
      // Wait for the photo to be rendered.
      for (var i = 0; i < 200 && c.read(photoEditorProvider).result?.value == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      for (var i = 0; i < 200 && c.read(photoEditorProvider).result!.isLoading; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      s = c.read(photoEditorProvider);
      final checks = s.examChecks!;
      // ignore: avoid_print
      print(checks.map((c) => '${c.level.name}: ${c.text}').join('\n'));
      final out = _env['CSC_MATTING_OUT'];
      if (out != null) File('$out/exam_ready.jpg').writeAsBytesSync(s.result!.value!.encoded.bytes);
      expect(checks.where((c) => c.level == CheckLevel.fail), isEmpty);
      expect(checks.map((c) => c.text).any((t) => t.startsWith('Head size')), isTrue);
      final r = img.decodeJpg(s.result!.value!.encoded.bytes)!;
      expect((r.width, r.height), (413, 531), reason: '35×45 mm at 300 dpi');
      final corner = r.getPixel(4, 4);
      expect(corner.r, greaterThan(240), reason: 'background made white');
    },
    timeout: const Timeout(Duration(minutes: 2)),
    skip: _env['CSC_ONNX_RUNTIME'] == null || _env['CSC_MATTING_MODEL'] == null || _env['CSC_FACE_MODEL'] == null
        ? 'Set CSC_ONNX_RUNTIME, CSC_MATTING_MODEL and CSC_FACE_MODEL to run the models'
        : false,
  );
}

/// A simple drawn face: skin oval, dark eyes, hair, shoulders.
Uint8List _drawnPortrait() {
  final im = img.Image(width: 600, height: 800)..clear(img.ColorRgb8(120, 150, 110));
  img.fillRect(im, x1: 120, y1: 560, x2: 480, y2: 799, color: img.ColorRgb8(40, 50, 90));
  img.fillCircle(im, x: 300, y: 290, radius: 140, color: img.ColorRgb8(30, 25, 20));
  _ellipse(im, 300, 340, 110, 145, img.ColorRgb8(205, 160, 130));
  for (final x in [255, 345]) {
    _ellipse(im, x, 310, 18, 9, img.ColorRgb8(250, 250, 250));
    img.fillCircle(im, x: x, y: 310, radius: 7, color: img.ColorRgb8(40, 30, 20));
  }
  _ellipse(im, 300, 420, 35, 10, img.ColorRgb8(150, 70, 70));
  return img.encodeJpg(im);
}

void _ellipse(img.Image im, int cx, int cy, int rx, int ry, img.Color colour) {
  for (var y = cy - ry; y <= cy + ry; y++) {
    for (var x = cx - rx; x <= cx + rx; x++) {
      final dx = (x - cx) / rx, dy = (y - cy) / ry;
      if (dx * dx + dy * dy <= 1) im.setPixel(x, y, colour);
    }
  }
}
