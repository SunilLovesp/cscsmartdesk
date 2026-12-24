import 'dart:io';

import 'document_item.dart';

/// A document's earlier file.
class DocumentVersion {
  const DocumentVersion({
    required this.id,
    required this.documentId,
    required this.version,
    required this.relativePath,
    required this.displayName,
    required this.sizeBytes,
    required this.createdAt,
    this.note = '',
  });
  final int id;
  final String documentId;
  final int version;
  final String relativePath;
  final String displayName;
  final int sizeBytes;
  final DateTime createdAt;
  final String note;
}

/// The result of importing one file.
class ImportResult {
  const ImportResult(this.item, {this.duplicateOf});
  final DocumentItem? item;

  /// Set when the same file is already in the Document Studio (nothing was
  /// imported).
  final DocumentItem? duplicateOf;
}

/// Filing details; null fields are left as they are, [clear] ones emptied.
class DocumentChanges {
  const DocumentChanges({
    this.displayName,
    this.customerId,
    this.serviceId,
    this.docType,
    this.expiresOn,
    this.note,
    this.clear = const {},
  });
  final String? displayName;
  final String? customerId;
  final String? serviceId;
  final DocType? docType;
  final DateTime? expiresOn;
  final String? note;

  /// Of 'customer', 'service', 'expiry'.
  final Set<String> clear;
}

/// Contract for document storage. Presentation depends on this, not on
/// Drift or the file system directly.
abstract interface class DocumentsRepository {
  Stream<List<DocumentItem>> watchAll();

  /// Copies the file into managed storage and records it. The same file
  /// (same content) is not imported twice unless [allowDuplicate].
  Future<ImportResult> importFile(
    String sourcePath,
    DocumentSource source, {
    bool deleteSource = false,
    bool allowDuplicate = false,
    String? customerId,
    String? serviceId,
  });

  /// Older form of [importFile]: always imports and returns the document.
  Future<DocumentItem> import(String sourcePath, DocumentSource source, {bool deleteSource = false});

  Future<void> update(String id, DocumentChanges changes);

  /// For "Recently used".
  Future<void> markOpened(String id);

  Future<void> delete(DocumentItem item);

  File fileFor(DocumentItem item);
  File fileForVersion(DocumentVersion v);

  /// Makes [sourcePath] the current file; the current one becomes a version.
  Future<void> addVersion(DocumentItem item, String sourcePath, {String note = 'Replaced by a new file'});

  /// Makes an earlier version current again (the current file is kept as a
  /// version too, so nothing is lost).
  Future<void> restoreVersion(DocumentItem item, DocumentVersion version);
  Future<void> deleteVersion(DocumentVersion version);
  Stream<List<DocumentVersion>> watchVersions(String documentId);

  /// Fills in content hashes for documents from before duplicate detection.
  Future<int> backfillHashes();
}
