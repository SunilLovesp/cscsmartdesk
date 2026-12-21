import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Writes DPI into a JPEG's JFIF header.
///
/// `package:image` always writes a JFIF APP0 segment straight after SOI with
/// "no units, 1×1". We patch units = dots per inch and the X/Y density in
/// place. Returns [jpeg] unchanged if it has no JFIF header at the expected
/// position.
Uint8List setJpegDpi(Uint8List jpeg, int dpi) {
  const jfif = [0x4A, 0x46, 0x49, 0x46, 0x00]; // "JFIF\0"
  final hasJfif =
      jpeg.length > 18 &&
      jpeg[0] == 0xFF &&
      jpeg[1] == 0xD8 &&
      jpeg[2] == 0xFF &&
      jpeg[3] == 0xE0 &&
      List.generate(jfif.length, (i) => jpeg[6 + i] == jfif[i]).every((match) => match);
  if (!hasJfif) return jpeg;
  final d = dpi.clamp(1, 65535);
  return Uint8List.fromList(jpeg)
    ..[13] =
        1 // units: dots per inch
    ..[14] = d >> 8
    ..[15] = d & 0xFF
    ..[16] = d >> 8
    ..[17] = d & 0xFF;
}

/// Reads the DPI from a JPEG JFIF header, or null if absent/unspecified.
int? readJpegDpi(Uint8List jpeg) {
  if (jpeg.length < 18 || jpeg[3] != 0xE0 || jpeg[13] != 1) return null;
  return (jpeg[14] << 8) | jpeg[15];
}

/// Encodes PNG with a pHYs chunk so the DPI is recorded.
Uint8List encodePngWithDpi(img.Image image, int dpi, {int level = 9}) {
  final pxPerMetre = (dpi / 0.0254).round();
  return img.PngEncoder(
    level: level,
    pixelDimensions: img.PngPhysicalPixelDimensions(
      xPxPerUnit: pxPerMetre,
      yPxPerUnit: pxPerMetre,
      unitSpecifier: img.PngPhysicalPixelDimensions.unitMeter,
    ),
  ).encode(image);
}

Uint8List encodeJpegWithDpi(img.Image image, int quality, int dpi) =>
    setJpegDpi(img.encodeJpg(image, quality: quality, chroma: img.JpegChroma.yuv420), dpi);
