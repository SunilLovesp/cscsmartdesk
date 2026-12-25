import 'dart:io';
import 'dart:typed_data';

import 'package:cscsmartdesk/core/platform/app_platform.dart';
import 'package:cscsmartdesk/features/photo_tools/domain/image_preset.dart';
import 'package:cscsmartdesk/services/imaging/photo_pipeline.dart';
import 'package:cscsmartdesk/services/imaging/portrait_matting.dart';
import 'package:cscsmartdesk/services/imaging/subject_segmenter.dart';
import 'package:cscsmartdesk/services/imaging/target_size_encoder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// The real model runs when these are set (CI on Windows sets them, with
/// the runtime and model the app ships):
///   CSC_ONNX_RUNTIME  path to onnxruntime.dll / libonnxruntime.dylib
///   CSC_MATTING_MODEL path to the MODNet model
///   CSC_MATTING_PHOTO optional photo of a person (else a drawn one)
///   CSC_MATTING_OUT   optional folder to write the result for a look
final _runtime = Platform.environment['CSC_ONNX_RUNTIME'];
final _model = Platform.environment['CSC_MATTING_MODEL'];

void main() {
  test('photos are scaled for the model: shortest side 512, multiples of 32', () {
    expect(PortraitMatting.modelSize(1024, 683), (768, 512));
    expect(PortraitMatting.modelSize(413, 531), (512, 672));
    expect(PortraitMatting.modelSize(4000, 3000), (672, 512));
  });

  test('the matte becomes a mask without background haze', () {
    final mask = PortraitMatting.toMask(Float32List.fromList([0, 0.05, 0.5, 0.95, 1]), 5, 1);
    expect(mask.alpha, [0, 0, 128, 255, 255]);
  });

  test('the input is RGB from −1 to 1, channels first', () {
    final photo = img.Image(width: 2, height: 1)
      ..setPixelRgb(0, 0, 255, 0, 0)
      ..setPixelRgb(1, 0, 0, 0, 255);
    final input = PortraitMatting.toInput(photo, 2, 1);
    expect(input, [1, -1, -1, -1, -1, 1]);
  });

  test('Windows without the AI files offers plain removal and says why', () {
    final s = PlatformSubjectSegmenter(const AppPlatform(DesktopPlatform.windows));
    expect(s.isAvailable, isFalse);
    expect(s.unavailableReason, contains('Reinstall'));
    expect(
      PlatformSubjectSegmenter(
        const AppPlatform(DesktopPlatform.windows),
        matting: const MattingFiles('a', 'b'),
      ).isAvailable,
      isTrue,
    );
  });

  test('Windows: the segmenter runs the model in the background', () async {
    final s = PlatformSubjectSegmenter(
      const AppPlatform(DesktopPlatform.windows),
      matting: MattingFiles(_runtime!, _model!),
    );
    final im = img.Image(width: 300, height: 400)..clear(img.ColorRgb8(90, 140, 90));
    img.fillCircle(im, x: 150, y: 140, radius: 60, color: img.ColorRgb8(205, 160, 130));
    img.fillRect(im, x1: 50, y1: 230, x2: 250, y2: 399, color: img.ColorRgb8(30, 40, 90));
    final mask = await s.segment(img.encodePng(im));
    expect(mask, isNotNull);
    expect((mask!.width, mask.height), PortraitMatting.modelSize(300, 400));
  }, skip: _runtime == null || _model == null ? 'Set CSC_ONNX_RUNTIME and CSC_MATTING_MODEL to run the model' : false);

  test('the real model finds the person and the background is replaced', () {
    final photoPath = Platform.environment['CSC_MATTING_PHOTO'];
    final Uint8List photo;
    if (photoPath != null) {
      photo = File(photoPath).readAsBytesSync();
    } else {
      // A drawn head and shoulders on a busy background.
      final im = img.Image(width: 480, height: 640);
      for (final p in im) {
        final stripe = (p.x ~/ 24 + p.y ~/ 24).isEven;
        p
          ..r = stripe ? 40 : 200
          ..g = stripe ? 160 : 90
          ..b = stripe ? 60 : 30;
      }
      img.fillCircle(im, x: 240, y: 230, radius: 95, color: img.ColorRgb8(205, 160, 130));
      img.fillRect(im, x1: 90, y1: 380, x2: 390, y2: 639, color: img.ColorRgb8(30, 40, 90));
      photo = img.encodePng(im);
    }
    final watch = Stopwatch()..start();
    final mask = PortraitMatting.run(runtimePath: _runtime!, modelPath: _model!, photoBytes: photo);
    final took = watch.elapsedMilliseconds;
    expect(mask, isNotNull, reason: 'a person was found');
    final subject = mask!.alpha.where((a) => a > 128).length / mask.alpha.length;
    expect(subject, inInclusiveRange(0.05, 0.9), reason: 'part of the photo is the person, not all of it');

    final result = processPhotoSync(
      PhotoJob(
        source: photo,
        edits: PhotoEdits(
          replaceBackground: true,
          backgroundRemoverId: 'ai',
          subjectMask: mask,
          backgroundColor: 0xFF2E6BE6,
        ),
        encode: const EncodeSpec(format: OutputFormat.png),
      ),
    );
    final out = img.decodePng(result.encoded.bytes)!;
    final corner = out.getPixel(3, 3);
    expect((corner.r, corner.g, corner.b), (0x2E, 0x6B, 0xE6), reason: 'top corner is background');
    final dir = Platform.environment['CSC_MATTING_OUT'];
    if (dir != null) File('$dir/matting_result.png').writeAsBytesSync(result.encoded.bytes);
    // ignore: avoid_print
    print('Matting took $took ms; person covers ${(subject * 100).round()}% of the photo');
  }, skip: _runtime == null || _model == null ? 'Set CSC_ONNX_RUNTIME and CSC_MATTING_MODEL to run the model' : false);
}
