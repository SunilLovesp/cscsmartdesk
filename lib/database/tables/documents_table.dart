import 'package:drift/drift.dart';

import 'crm_tables.dart';
import 'json_records_tables.dart';

/// Files the operator has imported or scanned. The file itself lives in
/// app-managed storage; this row is the metadata.
@DataClassName('DocumentRow')
@TableIndex(name: 'documents_customer', columns: {#customerId})
@TableIndex(name: 'documents_hash', columns: {#contentHash})
@TableIndex(name: 'documents_expires', columns: {#expiresOn})
class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().withLength(min: 1, max: 255)();

  /// Path relative to the managed files folder, so the data directory can be
  /// moved or restored from backup without rewriting rows.
  TextColumn get storedPath => text()();
  TextColumn get originalPath => text().nullable()();
  TextColumn get mimeType => text()();
  IntColumn get sizeBytes => integer()();

  /// How the file entered the app: picker, drop, scanner.
  TextColumn get source => text()();
  DateTimeColumn get createdAt => dateTime()();

  // ---- v12: filing ----

  /// The customer's folder (documents stay, unfiled, if the customer goes).
  TextColumn get customerId => text().nullable().references(CustomerRecords, #id, onDelete: KeyAction.setNull)();

  /// The service it is for (PAN card, ration card…).
  TextColumn get serviceId => text().nullable().references(ServiceCatalog, #id, onDelete: KeyAction.setNull)();

  /// DocType.name: aadhaar, pan, photo, signature, certificate…
  TextColumn get docType => text().withDefault(const Constant('other'))();

  /// SHA-256 of the current file, to find duplicates.
  TextColumn get contentHash => text().nullable()();

  /// When the document stops being valid (certificates, licences).
  DateTimeColumn get expiresOn => dateTime().nullable()();
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Current version number (1 for a new document).
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Earlier versions of a document (v12). The current file is on the
/// document row; replaced files are kept here.
@DataClassName('DocumentVersionRow')
@TableIndex(name: 'document_versions_document', columns: {#documentId})
class DocumentVersions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get documentId => text().references(Documents, #id, onDelete: KeyAction.cascade)();
  IntColumn get version => integer()();
  TextColumn get storedPath => text()();
  TextColumn get displayName => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get contentHash => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  /// Why it was replaced: "Replaced by a new file", "Edited in Photo tools"…
  TextColumn get note => text().withDefault(const Constant(''))();
}
