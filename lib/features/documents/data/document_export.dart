import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../utils/file_utils.dart';
import '../domain/document_item.dart';

enum ExportLayout {
  byCustomer('Customer / service folders'),
  flat('All in one folder');

  const ExportLayout(this.label);
  final String label;
}

class ExportResult {
  const ExportResult(this.folder, this.files, this.bytes, this.failed);
  final String folder;
  final int files;
  final int bytes;
  final List<String> failed;
}

String _folderName(String s) {
  final clean = FileUtils.sanitizeFileName(s.trim());
  return clean.isEmpty ? 'Unnamed' : clean;
}

/// Copies [docs] into a new dated folder inside [target] (e.g. a USB drive):
/// `SmartDesk export 2026-12-21 1530/<Customer>/<Service>/<file>`, or all in
/// that folder. Names that clash get " (2)", " (3)"…; nothing is overwritten.
Future<ExportResult> exportDocuments(
  List<DocumentItem> docs,
  String target, {
  required File Function(DocumentItem) fileFor,
  ExportLayout layout = ExportLayout.byCustomer,
  Map<String, String> customerNames = const {},
  Map<String, String> serviceNames = const {},
  DateTime? now,
}) async {
  final t = now ?? DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  var root = Directory(
    p.join(target, 'SmartDesk export ${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}${two(t.minute)}'),
  );
  for (var n = 2; root.existsSync(); n++) {
    root = Directory('${root.path} ($n)');
  }
  await root.create(recursive: true);
  var files = 0, bytes = 0;
  final failed = <String>[];
  for (final d in docs) {
    var dir = root.path;
    if (layout == ExportLayout.byCustomer) {
      dir = p.joinAll([
        dir,
        d.customerId == null ? 'Not filed' : _folderName(customerNames[d.customerId] ?? 'Customer'),
        if (d.serviceId != null && serviceNames[d.serviceId] != null) _folderName(serviceNames[d.serviceId]!),
      ]);
    }
    await Directory(dir).create(recursive: true);
    final name = FileUtils.sanitizeFileName(d.displayName);
    final base = p.basenameWithoutExtension(name), ext = p.extension(name);
    var out = File(p.join(dir, name));
    for (var n = 2; out.existsSync(); n++) {
      out = File(p.join(dir, '$base ($n)$ext'));
    }
    try {
      await fileFor(d).copy(out.path);
      files++;
      bytes += await out.length();
    } on FileSystemException {
      failed.add(d.displayName);
    }
  }
  return ExportResult(root.path, files, bytes, failed);
}
