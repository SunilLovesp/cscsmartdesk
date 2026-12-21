import 'dart:io';

import 'document_item.dart';

/// Contract for document storage. Presentation depends on this, not on
/// Drift or the file system directly.
abstract interface class DocumentsRepository {
  Stream<List<DocumentItem>> watchAll();

  /// Copies the file into managed storage and records it.
  /// With [deleteSource], the original is removed (used for scanner temp files).
  Future<DocumentItem> import(String sourcePath, DocumentSource source, {bool deleteSource = false});

  Future<void> delete(DocumentItem item);

  File fileFor(DocumentItem item);
}
