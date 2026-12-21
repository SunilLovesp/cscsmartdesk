import 'dart:typed_data';

import 'package:cscsmartdesk/services/pdf/pdf_rasterizer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('RGBA pixels in a view with an offset keep their colours', () {
    // One orange pixel, stored at byte offset 1 of a larger buffer, as the
    // platform raster can deliver it.
    final backing = Uint8List.fromList([9, 230, 120, 40, 255, 7, 7]);
    final view = Uint8List.sublistView(backing, 1, 5);
    final p = img.decodeJpg(rgbaToJpeg(1, 1, view, quality: 100))!.getPixel(0, 0);
    expect(p.r, closeTo(230, 6));
    expect(p.g, closeTo(120, 6));
    expect(p.b, closeTo(40, 6));
  });
}
