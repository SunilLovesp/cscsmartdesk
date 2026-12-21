import 'dart:typed_data';

import 'package:printing/printing.dart';
// ignore: implementation_imports
import 'package:printing/src/interface.dart';

/// Stands in for the native printing plugin in widget tests: renders every
/// PDF as one small white page and reports no printers.
class FakePrinting extends PrintingPlatform {
  @override
  Future<PrintingInfo> info() async => const PrintingInfo(canRaster: true, canListPrinters: true);

  @override
  Stream<PdfRaster> raster(Uint8List document, List<int>? pages, double dpi) async* {
    yield PdfRaster(20, 28, Uint8List.fromList(List.filled(20 * 28 * 4, 255)));
  }

  @override
  Future<List<Printer>> listPrinters() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void installFakePrinting() => PrintingPlatform.instance = FakePrinting();
