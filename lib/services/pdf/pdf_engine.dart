import 'dart:ffi' as ffi;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' as pdfw;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfium_dart/pdfium_dart.dart' as pdfium;
import 'package:pdfrx/pdfrx.dart';

import '../../core/errors/app_exception.dart';
import '../imaging/crop_math.dart';
import 'stamp_geometry.dart';

/// The PDF needs a password, or the one given was wrong.
class PdfPasswordRequired extends AppException {
  const PdfPasswordRequired({required this.wrongPassword})
    : super(wrongPassword ? 'That password is not correct.' : 'This PDF is password-protected.');
  final bool wrongPassword;
}

enum ImageFormat { jpeg, png }

/// One page in an assembled output: a page of an open document, plus extra
/// rotation and an optional crop (normalised to the page as displayed).
class PageRef {
  const PageRef(this.page, {this.extraQuarterTurns = 0, this.crop});
  final PdfPage page;
  final int extraQuarterTurns;
  final NormRect? crop;
}

/// PDF operations on top of PDFium (via pdfrx): open (with passwords),
/// render, assemble (merge / split / reorder / rotate / crop), unlock.
///
/// Page operations copy pages as they are, so text stays selectable and
/// vector content stays sharp. Only compression and image export rasterise.
class PdfEngine {
  /// Opens [bytes]. Throws [PdfPasswordRequired] if a password is needed or
  /// [password] is wrong, and [AppException] for unreadable files.
  Future<PdfDocument> open(Uint8List bytes, {String name = 'document.pdf', String? password}) async {
    try {
      return await PdfDocument.openData(
        bytes,
        sourceName: '$name#${identityHashCode(bytes)}',
        passwordProvider: password == null ? null : createSimplePasswordProvider(password),
      );
    } on PdfPasswordException {
      throw PdfPasswordRequired(wrongPassword: password != null);
    } on PdfException catch (e) {
      throw AppException('This file could not be opened as a PDF.', cause: e);
    }
  }

  /// Renders [page] at [dpi] (as displayed, i.e. with its rotation) and
  /// encodes it. White background.
  Future<Uint8List> renderPage(
    PdfPage page, {
    double dpi = 150,
    ImageFormat format = ImageFormat.jpeg,
    int quality = 90,
    bool grayscale = false,
  }) async {
    final w = page.width * dpi / 72, h = page.height * dpi / 72;
    final image = await page.render(fullWidth: w, fullHeight: h, backgroundColor: 0xFFFFFFFF);
    if (image == null) throw const AppException('This page could not be rendered.');
    final (iw, ih, pixels) = (image.width, image.height, Uint8List.fromList(image.pixels));
    image.dispose();
    return Isolate.run(
      () => encodeBgra(iw, ih, pixels, format: format, quality: quality, grayscale: grayscale, dpi: dpi),
    );
  }

  /// Renders part of [page] ([region], normalised) at [dpi], as PNG; for
  /// close-up previews such as checking text readability.
  Future<Uint8List> renderRegion(PdfPage page, NormRect region, {double dpi = 110}) async {
    final fw = page.width * dpi / 72, fh = page.height * dpi / 72;
    final image = await page.render(
      x: (region.left * fw).round(),
      y: (region.top * fh).round(),
      width: (region.width * fw).round(),
      height: (region.height * fh).round(),
      fullWidth: fw,
      fullHeight: fh,
      backgroundColor: 0xFFFFFFFF,
    );
    if (image == null) throw const AppException('This page could not be rendered.');
    final (iw, ih, pixels) = (image.width, image.height, Uint8List.fromList(image.pixels));
    image.dispose();
    return Isolate.run(() => encodeBgra(iw, ih, pixels, format: ImageFormat.png));
  }

  /// A small PNG of [page], [width] pixels wide, for thumbnails.
  Future<Uint8List> thumbnail(PdfPage page, {double width = 220}) async {
    final image = await page.render(
      fullWidth: width,
      fullHeight: width * page.height / page.width,
      backgroundColor: 0xFFFFFFFF,
    );
    if (image == null) throw const AppException('This page could not be rendered.');
    final (iw, ih, pixels) = (image.width, image.height, Uint8List.fromList(image.pixels));
    image.dispose();
    return Isolate.run(() => encodeBgra(iw, ih, pixels, format: ImageFormat.png));
  }

  /// Builds a new PDF from [pages] (from any open documents). Always
  /// assembles into a fresh document: reordering pages within the source
  /// document does not save in the new order with this PDFium binding.
  Future<Uint8List> assemble(List<PageRef> pages) async {
    if (pages.isEmpty) throw const AppException('There are no pages to save.');
    final out = await PdfDocument.createNew(sourceName: 'assembled#${DateTime.now().microsecondsSinceEpoch}');
    try {
      out.pages = [
        for (final r in pages)
          r.extraQuarterTurns % 4 == 0 ? r.page : r.page.rotatedBy(PdfPageRotation.values[r.extraQuarterTurns % 4]),
      ];
      var bytes = await out.encodePdf();
      if (pages.any((r) => r.crop != null)) {
        bytes = await _applyCrops(bytes, [for (final r in pages) r.crop]);
      }
      return bytes;
    } finally {
      await out.dispose();
    }
  }

  /// Sets each page's crop box. [crops] are normalised to the page as shown
  /// (rotation applied); they are mapped back to the unrotated page space.
  Future<Uint8List> _applyCrops(Uint8List bytes, List<NormRect?> crops) async {
    final doc = await open(bytes, name: 'crop');
    try {
      final rotations = [for (final p in doc.pages) p.rotation.index];
      // Same PDFium library pdfrx uses (already loaded, same module path).
      final api = pdfium.getPdfium(modulePath: Pdfrx.pdfiumModulePath);
      await doc.useNativeDocumentHandle((handle) {
        final d = pdfium.FPDF_DOCUMENT.fromAddress(handle);
        final box = calloc<ffi.Float>(4);
        try {
          for (var i = 0; i < crops.length; i++) {
            final crop = crops[i];
            if (crop == null || crop == NormRect.full) continue;
            final page = api.FPDF_LoadPage(d, i);
            if (page == ffi.nullptr) continue;
            // Current visible area: crop box if set, else media box.
            final has =
                api.FPDFPage_GetCropBox(page, box, box + 1, box + 2, box + 3) != 0 ||
                api.FPDFPage_GetMediaBox(page, box, box + 1, box + 2, box + 3) != 0;
            if (has) {
              final (l, b, r, t) = (box[0], box[1], box[2], box[3]);
              final u = unrotateCrop(crop, rotations[i]);
              final w = r - l, h = t - b;
              final left = l + u.left * w, right = left + u.width * w;
              final top = t - u.top * h, bottom = top - u.height * h;
              api.FPDFPage_SetCropBox(page, left, bottom, right, top);
            }
            api.FPDF_ClosePage(page);
          }
        } finally {
          calloc.free(box);
        }
      });
      await doc.reloadPages();
      return await doc.encodePdf();
    } finally {
      await doc.dispose();
    }
  }

  /// Puts [stampPng] (a PNG; transparency kept) on [pages] (0-based) at
  /// [corner], upright as the page is seen. The page content is untouched:
  /// text stays selectable. Returns the new PDF.
  Future<Uint8List> stamp(
    Uint8List pdf, {
    required Uint8List stampPng,
    required Set<int> pages,
    StampCorner corner = StampCorner.bottomRight,
    double widthFraction = 0.3,
    String? password,
  }) async {
    final decoded = await Isolate.run(() => img.decodePng(stampPng));
    if (decoded == null) throw const AppException('The stamp image could not be read.');
    final rgba = decoded.convert(numChannels: 4);
    final iw = rgba.width, ih = rgba.height;
    // PDFium wants BGRA rows.
    final bgra = Uint8List(iw * ih * 4);
    var i = 0;
    for (final px in rgba) {
      bgra[i++] = px.b.toInt();
      bgra[i++] = px.g.toInt();
      bgra[i++] = px.r.toInt();
      bgra[i++] = px.a.toInt();
    }
    final doc = await open(pdf, name: 'stamp', password: password);
    try {
      final api = pdfium.getPdfium(modulePath: Pdfrx.pdfiumModulePath);
      await doc.useNativeDocumentHandle((handle) {
        final d = pdfium.FPDF_DOCUMENT.fromAddress(handle);
        final box = calloc<ffi.Float>(4);
        final buffer = calloc<ffi.Uint8>(bgra.length);
        buffer.asTypedList(bgra.length).setAll(0, bgra);
        final bitmap = api.FPDFBitmap_CreateEx(iw, ih, pdfium.FPDFBitmap_BGRA, buffer.cast(), iw * 4);
        try {
          for (final index in pages) {
            if (index < 0 || index >= doc.pages.length) continue;
            final page = api.FPDF_LoadPage(d, index);
            if (page == ffi.nullptr) continue;
            try {
              final has =
                  api.FPDFPage_GetCropBox(page, box, box + 1, box + 2, box + 3) != 0 ||
                  api.FPDFPage_GetMediaBox(page, box, box + 1, box + 2, box + 3) != 0;
              if (!has) continue;
              final m = stampMatrix(
                left: box[0],
                bottom: box[1],
                right: box[2],
                top: box[3],
                quarterTurns: api.FPDFPage_GetRotation(page),
                imageWidth: iw,
                imageHeight: ih,
                corner: corner,
                widthFraction: widthFraction,
              );
              final image = api.FPDFPageObj_NewImageObj(d);
              if (api.FPDFImageObj_SetBitmap(ffi.nullptr, 0, image, bitmap) == 0) {
                api.FPDFPageObj_Destroy(image);
                continue;
              }
              api.FPDFImageObj_SetMatrix(image, m[0], m[1], m[2], m[3], m[4], m[5]);
              api.FPDFPage_InsertObject(page, image);
              api.FPDFPage_GenerateContent(page);
            } finally {
              api.FPDF_ClosePage(page);
            }
          }
        } finally {
          api.FPDFBitmap_Destroy(bitmap);
          calloc.free(buffer);
          calloc.free(box);
        }
      });
      await doc.reloadPages();
      return await doc.encodePdf(removeSecurity: password != null);
    } finally {
      await doc.dispose();
    }
  }

  /// Saves an unprotected copy of a password-protected PDF.
  Future<Uint8List> unlock(Uint8List bytes, String password) async {
    final doc = await open(bytes, password: password);
    try {
      return await doc.encodePdf(removeSecurity: true);
    } finally {
      await doc.dispose();
    }
  }

  /// Pages are kept at their own pixel size at [dpi] (e.g. a 300-DPI scan of
  /// A4 makes an A4 page), or fitted onto A4 with [fitA4].
  Future<Uint8List> imagesToPdf(
    List<Uint8List> images, {
    double dpi = 300,
    bool fitA4 = false,
    double marginMm = 0,
  }) async {
    if (images.isEmpty) throw const AppException('There are no images to convert.');
    final doc = pw.Document(creator: 'CSC SmartDesk');
    for (final bytes in images) {
      final size = await Isolate.run(() => imageSize(bytes));
      final image = pw.MemoryImage(bytes);
      final format = fitA4
          ? (size.$1 > size.$2 ? pdfw.PdfPageFormat.a4.landscape : pdfw.PdfPageFormat.a4)
          : pdfw.PdfPageFormat(size.$1 * 72 / dpi, size.$2 * 72 / dpi);
      doc.addPage(
        pw.Page(
          pageFormat: format.copyWith(
            marginLeft: marginMm * pdfw.PdfPageFormat.mm,
            marginRight: marginMm * pdfw.PdfPageFormat.mm,
            marginTop: marginMm * pdfw.PdfPageFormat.mm,
            marginBottom: marginMm * pdfw.PdfPageFormat.mm,
          ),
          build: (_) => pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
        ),
      );
    }
    return doc.save();
  }
}

/// Maps a crop given on the displayed (rotated) page back to the unrotated
/// page, both normalised with a top-left origin. [rotation] is in clockwise
/// quarter turns.
NormRect unrotateCrop(NormRect c, int rotation) => switch (rotation % 4) {
  1 => NormRect(c.top, 1 - c.left - c.width, c.height, c.width),
  2 => NormRect(1 - c.left - c.width, 1 - c.top - c.height, c.width, c.height),
  3 => NormRect(1 - c.top - c.height, c.left, c.height, c.width),
  _ => c,
};

(int, int) imageSize(Uint8List bytes) {
  final decoder = img.findDecoderForData(bytes);
  final info = decoder?.startDecode(bytes);
  if (info != null) return (info.width, info.height);
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const AppException('Unsupported image');
  return (decoded.width, decoded.height);
}

/// Encodes BGRA pixels (as PDFium renders them).
Uint8List encodeBgra(
  int width,
  int height,
  Uint8List bgra, {
  ImageFormat format = ImageFormat.jpeg,
  int quality = 90,
  bool grayscale = false,
  double? dpi,
}) {
  var image = img.Image.fromBytes(
    width: width,
    height: height,
    bytes: bgra.buffer,
    bytesOffset: bgra.offsetInBytes,
    numChannels: 4,
    order: img.ChannelOrder.bgra,
  );
  image = image.convert(numChannels: 3);
  if (grayscale) image = img.grayscale(image);
  return switch (format) {
    ImageFormat.jpeg => img.encodeJpg(image, quality: quality, chroma: img.JpegChroma.yuv420),
    ImageFormat.png => img.encodePng(image, level: 6),
  };
}

final pdfEngineProvider = Provider<PdfEngine>((ref) => PdfEngine());
