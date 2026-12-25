import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cscsmartdesk/features/photo_tools/domain/image_preset.dart';
import 'package:cscsmartdesk/features/photo_tools/domain/output_settings.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/signature/signature_controller.dart';
import 'package:cscsmartdesk/services/imaging/signature_cleaner.dart';
import 'package:cscsmartdesk/services/imaging/target_size_encoder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// A phone photo of a signature: blue-black ink on cream paper, lit from
/// the left with a shadow across the right, paper grain and a few specks.
img.Image signaturePhoto({int width = 1200, int height = 800}) {
  final r = math.Random(7);
  final im = img.Image(width: width, height: height);
  for (final p in im) {
    final light = 1.0 - 0.35 * p.x / width - (p.x > width * 0.7 && p.y > height * 0.4 ? 0.18 : 0);
    final grain = r.nextInt(9) - 4;
    p
      ..r = (238 * light + grain).clamp(0, 255)
      ..g = (230 * light + grain).clamp(0, 255)
      ..b = (205 * light + grain).clamp(0, 255);
  }
  // Cursive-like stroke: a wave with loops, about 4 px thick.
  final ink = img.ColorRgb8(30, 35, 70);
  for (var t = 0.0; t < 1; t += 0.0005) {
    final x = width * (0.2 + 0.6 * t) + 40 * math.sin(t * 40);
    final y = height * 0.5 + height * 0.12 * math.sin(t * 13) + 30 * math.cos(t * 40);
    img.fillCircle(im, x: x.round(), y: y.round(), radius: 2, color: ink);
  }
  // Specks of dust.
  for (final (x, y) in [(80, 90), (1100, 120), (150, 700), (900, 720)]) {
    img.fillCircle(im, x: x, y: y, radius: 1, color: img.ColorRgb8(60, 60, 60));
  }
  return im;
}

/// The ink's bounding box in [im] (dark pixels).
(int, int, int, int) inkBox(img.Image im, {int threshold = 128}) {
  var x0 = im.width, y0 = im.height, x1 = -1, y1 = -1;
  for (final p in im) {
    final dark = im.numChannels == 4 ? p.a > threshold : p.r < threshold;
    if (dark) {
      x0 = math.min(x0, p.x);
      y0 = math.min(y0, p.y);
      x1 = math.max(x1, p.x);
      y1 = math.max(y1, p.y);
    }
  }
  return (x0, y0, x1, y1);
}

void main() {
  test('paper becomes white, shadow and specks go, ink stays, cropped close', () {
    final out = SignatureCleaner.clean(signaturePhoto());
    final out2 = Platform.environment['CSC_MATTING_OUT'];
    if (out2 != null) {
      File('$out2/signature_in.jpg').writeAsBytesSync(img.encodeJpg(signaturePhoto()));
      File('$out2/signature_out.png').writeAsBytesSync(img.encodePng(out));
    }
    final (x0, y0, x1, y1) = inkBox(out);
    expect(x1, greaterThan(0), reason: 'ink kept');
    // Cropped close: a margin of a few percent on each side.
    expect(x0, inInclusiveRange(4, out.width * 0.1));
    expect(out.width - 1 - x1, inInclusiveRange(4, out.width * 0.1));
    expect(y0, inInclusiveRange(4, out.height * 0.15));
    // Ink width about 60% of the photo + the wave: much smaller than the photo.
    expect(out.width, lessThan(1000));
    var paper = 0, grey = 0;
    for (final p in out) {
      if (p.r > 245) paper++;
      if (p.r > 140 && p.r < 245) grey++;
    }
    expect(paper / (out.width * out.height), greaterThan(0.8), reason: 'paper, shadow included, is white');
    expect(grey / (out.width * out.height), lessThan(0.05), reason: 'only the stroke edges are in between');
    final corner = out.getPixel(1, 1);
    expect((corner.r, corner.g, corner.b), (255, 255, 255));
  });

  test('blue ink and a transparent background', () {
    final out = SignatureCleaner.clean(signaturePhoto(), ink: InkColour.blue, transparent: true);
    expect(out.numChannels, 4);
    expect(out.getPixel(1, 1).a, 0, reason: 'paper is transparent');
    final solid = out.where((p) => p.a == 255).toList();
    expect(solid, isNotEmpty);
    expect((solid.first.r, solid.first.g, solid.first.b), (18, 44, 150));
  });

  test('a blank page says no signature was found', () {
    final blank = img.Image(width: 400, height: 300)..clear(img.ColorRgb8(235, 232, 220));
    expect(() => SignatureCleaner.clean(blank), throwsA(isA<SignatureNotFound>()));
  });

  test('fitted into the preset size without stretching, within the KB limit', () {
    final r = processSignatureSync(
      SignatureJob(
        source: img.encodeJpg(signaturePhoto()),
        encode: const EncodeSpec(maxBytes: 20 * 1024, dpi: 200),
        width: 354,
        height: 157,
      ),
    );
    expect((r.encoded.width, r.encoded.height), (354, 157));
    expect(r.encoded.withinLimits, isTrue);
    expect(r.encoded.bytes.length, lessThanOrEqualTo(20 * 1024));
    final out = img.decodeJpg(r.encoded.bytes)!;
    final (x0, y0, x1, y1) = inkBox(out);
    // The signature is wider than 354:157, so it fills the width.
    expect(x1 - x0, greaterThan(354 * 0.8));
    expect(y0, greaterThan(5), reason: 'room above (not stretched)');
    expect(y1, lessThan(157 - 5));
  });

  test('the tab: preset size, transparency forces PNG, result arrives', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final ctl = c.read(signatureProvider.notifier);
    ctl.applyPreset(
      const ImagePreset(
        id: 'sig',
        portal: 'Test',
        name: 'Signature',
        kind: PresetKind.signature,
        width: 4.5,
        height: 2,
        unit: SizeUnit.cm,
        dpi: 200,
        maxKb: 30,
      ),
    );
    ctl.loadBytes(Uint8List.fromList(img.encodeJpg(signaturePhoto())), 'sign.jpg');
    ctl.setTransparent(true);
    expect(c.read(signatureProvider).effectiveSettings.format, OutputFormat.png);
    expect(c.read(signatureProvider).outputName, 'sign_clean.png');
    for (var i = 0; i < 200; i++) {
      final r = c.read(signatureProvider).result;
      if (r != null && !r.isLoading) break;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    final r = c.read(signatureProvider).result!;
    expect(r.hasValue, isTrue, reason: '${r.error}');
    expect((r.value!.encoded.width, r.value!.encoded.height), (354, 157));
    expect(img.decodePng(r.value!.encoded.bytes)!.numChannels, 4);
    expect(const OutputSettings().copyWith(format: OutputFormat.png).format, OutputFormat.png);
  });
}
