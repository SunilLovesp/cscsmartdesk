import 'package:cscsmartdesk/services/imaging/deskew.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// A page of "text": many thin dark lines of varying length.
img.Image textPage() {
  // 4 channels: rotated corners become transparent and are then filled white.
  final page = img.Image(width: 1240, height: 1754, numChannels: 4)..clear(img.ColorRgba8(250, 250, 248, 255));
  for (var line = 0; line < 45; line++) {
    final y = 140 + line * 34;
    img.fillRect(page, x1: 120, y1: y, x2: 300 + (line * 97) % 800, y2: y + 10, color: img.ColorRgb8(25, 25, 25));
  }
  return page;
}

void main() {
  test('a level page reads as level', () {
    expect(estimateSkewDegrees(textPage()).abs(), lessThan(0.3));
  });

  for (final angle in [3.0, -2.0, 5.5]) {
    test('detects a $angle° tilt', () {
      final tilted = img.copyRotate(textPage(), angle: angle, interpolation: img.Interpolation.linear);
      // Fill the rotated corners white like a scanner bed.
      for (final p in tilted) {
        if (p.a == 0) {
          p
            ..r = 250
            ..g = 250
            ..b = 248
            ..a = 255;
        }
      }
      expect(estimateSkewDegrees(tilted), closeTo(angle, 0.4));
    });
  }

  test('a blank page is left alone', () {
    expect(estimateSkewDegrees(img.Image(width: 800, height: 1100)..clear(img.ColorRgb8(255, 255, 255))), 0);
  });
}
