import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import 'pdf_engine.dart';

/// A PDF page rendered to an image.
class RasterPage {
  const RasterPage(this.index, this.jpeg, this.width, this.height);
  final int index;
  final Uint8List jpeg;
  final int width;
  final int height;
}

/// Renders the first pages of a PDF to JPEGs (PDFium via [PdfEngine]).
/// Password-protected PDFs need [password]; without it (or with a wrong one)
/// this throws [PdfPasswordRequired] so the caller can ask the operator.
class PdfRasterizer {
  PdfRasterizer([PdfEngine? engine]) : _engine = engine ?? PdfEngine();
  final PdfEngine _engine;
  static const maxPages = 6;

  Future<List<RasterPage>> rasterize(
    Uint8List pdf, {
    double dpi = 300,
    String? password,
    String name = 'document.pdf',
  }) async {
    final doc = await _engine.open(pdf, name: name, password: password);
    try {
      final pages = <RasterPage>[];
      for (final (i, page) in doc.pages.take(maxPages).indexed) {
        final jpeg = await _engine.renderPage(page, dpi: dpi, quality: 95);
        pages.add(RasterPage(i, jpeg, (page.width * dpi / 72).round(), (page.height * dpi / 72).round()));
      }
      return pages;
    } finally {
      await doc.dispose();
    }
  }
}

/// Encodes raw RGBA pixels as JPEG.
///
/// [pixels] can be a view into a larger buffer (platform rasters often are),
/// so exactly its bytes are copied; reading the whole underlying buffer
/// would start at the wrong offset and shift the colour channels.
Uint8List rgbaToJpeg(int width, int height, Uint8List pixels, {int quality = 95}) {
  final rgba = Uint8List.fromList(pixels);
  final image = img.Image.fromBytes(
    width: width,
    height: height,
    bytes: rgba.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
  return img.encodeJpg(image, quality: quality);
}

final pdfRasterizerProvider = Provider<PdfRasterizer>((ref) => PdfRasterizer(ref.watch(pdfEngineProvider)));
