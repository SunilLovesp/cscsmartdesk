import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// The self-attestation stamp as a PNG with a transparent background: the
/// signature (its paper-white made see-through) above [lines] of text in
/// dark blue ink. Null [signature]: text only.
Uint8List composeStamp({Uint8List? signature, required List<String> lines}) {
  const width = 600;
  const ink = (r: 20, g: 40, b: 120);
  final font = img.arial48;
  final lineHeight = font.lineHeight + 6;

  img.Image? sig;
  if (signature != null) {
    final decoded = img.decodeImage(signature);
    if (decoded != null) {
      var s = decoded.convert(numChannels: 4);
      // Fit 600 wide, at most 220 high.
      final scale = [width / s.width, 220 / s.height].reduce((a, b) => a < b ? a : b);
      s = img.copyResize(
        s,
        width: (s.width * scale).round(),
        height: (s.height * scale).round(),
        interpolation: img.Interpolation.average,
      );
      // Paper and light background: see-through, so nothing under it is hidden.
      for (final px in s) {
        final light = (px.r + px.g + px.b) / 3;
        if (light > 200) {
          px.a = 0;
        } else {
          px
            ..r = ink.r
            ..g = ink.g
            ..b = ink.b;
        }
      }
      sig = s;
    }
  }

  final textLines = [
    for (final l in lines)
      if (l.trim().isNotEmpty) l.trim(),
  ];
  final sigHeight = sig?.height ?? 0;
  final height = sigHeight + (sig != null && textLines.isNotEmpty ? 8 : 0) + textLines.length * lineHeight;
  final canvas = img.Image(width: width, height: height < 1 ? 1 : height, numChannels: 4);
  if (sig != null) img.compositeImage(canvas, sig, dstX: 0, dstY: 0);
  var y = sigHeight + (sig != null ? 8 : 0);
  for (final line in textLines) {
    img.drawString(canvas, line, font: font, x: 0, y: y, color: img.ColorRgba8(ink.r, ink.g, ink.b, 255));
    y += lineHeight;
  }
  return img.encodePng(canvas);
}
