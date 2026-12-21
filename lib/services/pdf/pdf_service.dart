import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/errors/app_exception.dart';
import '../../utils/file_utils.dart';

/// Produces print-ready PDF bytes from stored files.
class PdfService {
  /// PDFs pass through unchanged; images are placed on a page, scaled to fit.
  Future<Uint8List> pdfForFile(File file, {PdfPageFormat format = PdfPageFormat.a4}) async {
    final bytes = await file.readAsBytes();
    if (FileUtils.isPdf(file.path)) return bytes;
    if (FileUtils.isImage(file.path)) return imagesToPdf([bytes], format: format);
    throw const AppException('This file type cannot be printed');
  }

  /// One image per page, centred, aspect ratio preserved.
  Future<Uint8List> imagesToPdf(
    List<Uint8List> images, {
    PdfPageFormat format = PdfPageFormat.a4,
    double margin = 24,
  }) async {
    final doc = pw.Document();
    for (final bytes in images) {
      final image = pw.MemoryImage(bytes);
      doc.addPage(
        pw.Page(
          pageFormat: format,
          margin: pw.EdgeInsets.all(margin),
          build: (_) => pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
        ),
      );
    }
    return doc.save();
  }
}

final pdfServiceProvider = Provider<PdfService>((ref) => PdfService());
