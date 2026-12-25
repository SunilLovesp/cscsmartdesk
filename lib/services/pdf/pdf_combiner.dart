import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';

import '../../core/errors/app_exception.dart';
import 'pdf_engine.dart';

/// One document to combine: a PDF, or an image that becomes an A4 page.
typedef CombineInput = ({String name, Uint8List bytes, bool isPdf});

/// Asks for the password of a protected PDF; null to cancel.
typedef CombinePassword = Future<String?> Function(String fileName, {required bool wrong});

/// The user cancelled a password prompt.
class CombineCancelled extends AppException {
  const CombineCancelled() : super('Cancelled');
}

/// Joins [inputs] into one PDF in the order given: every page of each PDF
/// (copied as is: text stays selectable), and each image as an A4 page.
/// Protected PDFs are opened with the password [askPassword] provides.
Future<Uint8List> combineDocuments(PdfEngine engine, List<CombineInput> inputs, {CombinePassword? askPassword}) async {
  if (inputs.isEmpty) throw const AppException('Choose at least one document.');
  final docs = <PdfDocument>[];
  try {
    final pages = <PageRef>[];
    for (final input in inputs) {
      final bytes = input.isPdf ? input.bytes : await engine.imagesToPdf([input.bytes], fitA4: true, marginMm: 8);
      final doc = await _open(engine, bytes, input.name, askPassword);
      docs.add(doc);
      pages.addAll([for (final page in doc.pages) PageRef(page)]);
    }
    return await engine.assemble(pages);
  } finally {
    for (final d in docs) {
      await d.dispose();
    }
  }
}

Future<PdfDocument> _open(PdfEngine engine, Uint8List bytes, String name, CombinePassword? askPassword) async {
  String? password;
  var wrong = false;
  while (true) {
    try {
      return await engine.open(bytes, name: name, password: password);
    } on PdfPasswordRequired catch (e) {
      if (askPassword == null) rethrow;
      password = await askPassword(name, wrong: wrong || e.wrongPassword);
      if (password == null) throw const CombineCancelled();
      wrong = true;
    }
  }
}
