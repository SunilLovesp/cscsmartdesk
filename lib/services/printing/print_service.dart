import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../core/errors/app_exception.dart';

/// Printing through the OS print system:
/// - Windows: the Win32 print dialog and spooler; direct (dialog-less)
///   printing to a saved printer is supported for fast counter workflows.
/// - macOS: the native NSPrintPanel / CUPS.
///
/// Capabilities are queried from the plugin rather than assumed per OS.
class PrintService {
  static final _log = Logger('PrintService');

  Future<PrintingInfo> info() => Printing.info();

  Future<List<Printer>> listPrinters() async {
    final info = await Printing.info();
    if (!info.canListPrinters) return const [];
    return Printing.listPrinters();
  }

  /// Shows the system print dialog. Returns false if the user cancelled.
  Future<bool> printWithDialog(
    Uint8List pdfBytes, {
    required String jobName,
    PdfPageFormat format = PdfPageFormat.standard,
  }) async {
    try {
      return await Printing.layoutPdf(name: jobName, format: format, onLayout: (_) async => pdfBytes);
    } catch (e, st) {
      _log.severe('Print failed', e, st);
      throw AppException('Printing failed', cause: e);
    }
  }

  /// Prints without a dialog to the printer identified by [printerUrl].
  /// Falls back to the dialog if direct printing is unavailable or the
  /// printer is offline.
  Future<bool> printDirect(
    Uint8List pdfBytes, {
    required String printerUrl,
    required String jobName,
    PdfPageFormat format = PdfPageFormat.a4,
  }) async {
    final info = await Printing.info();
    if (!info.directPrint) return printWithDialog(pdfBytes, jobName: jobName, format: format);

    final printers = await Printing.listPrinters();
    final printer = printers.where((p) => p.url == printerUrl && p.isAvailable).firstOrNull;
    if (printer == null) {
      _log.info('Preferred printer unavailable, falling back to dialog');
      return printWithDialog(pdfBytes, jobName: jobName, format: format);
    }
    return Printing.directPrintPdf(printer: printer, name: jobName, format: format, onLayout: (_) async => pdfBytes);
  }
}

final printServiceProvider = Provider<PrintService>((ref) => PrintService());

final printersProvider = FutureProvider<List<Printer>>((ref) => ref.watch(printServiceProvider).listPrinters());
