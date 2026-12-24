import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../../../database/daos/documents_dao.dart';
import '../../../services/files/file_service.dart';
import '../../../utils/file_utils.dart';
import '../domain/document_item.dart';
import '../domain/documents_repository.dart';

/// SHA-256 of a file, read in chunks.
Future<String> fileHash(File f) async => (await sha256.bind(f.openRead()).first).toString();

class DriftDocumentsRepository implements DocumentsRepository {
  DriftDocumentsRepository(this._dao, this._files);

  final DocumentsDao _dao;
  final FileService _files;

  AppDatabase get _db => _dao.attachedDatabase;

  @override
  Stream<List<DocumentItem>> watchAll() => _dao.watchAll().map((rows) => rows.map(_toDomain).toList());

  Future<DocumentItem?> _byHash(String hash) async {
    final row =
        await (_db.select(_db.documents)
              ..where((t) => t.contentHash.equals(hash))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<ImportResult> importFile(
    String sourcePath,
    DocumentSource source, {
    bool deleteSource = false,
    bool allowDuplicate = false,
    String? customerId,
    String? serviceId,
  }) async {
    final hash = await fileHash(File(sourcePath));
    if (!allowDuplicate) {
      final existing = await _byHash(hash);
      if (existing != null) {
        if (deleteSource) await File(sourcePath).delete();
        return ImportResult(null, duplicateOf: existing);
      }
    }
    final managed = await _files.importFile(sourcePath, deleteSource: deleteSource);
    final item = DocumentItem(
      id: managed.id,
      displayName: managed.displayName,
      relativePath: managed.relativePath,
      originalPath: managed.originalPath,
      mimeType: mimeTypeFor(managed.relativePath),
      sizeBytes: managed.sizeBytes,
      source: source,
      createdAt: DateTime.now(),
      customerId: customerId,
      serviceId: serviceId,
      docType: DocType.guess(managed.displayName),
      contentHash: hash,
    );
    try {
      await _dao.insertDocument(
        DocumentsCompanion.insert(
          id: item.id,
          displayName: item.displayName,
          storedPath: item.relativePath,
          originalPath: Value(item.originalPath),
          mimeType: item.mimeType,
          sizeBytes: item.sizeBytes,
          source: item.source.name,
          createdAt: item.createdAt,
          customerId: Value(customerId),
          serviceId: Value(serviceId),
          docType: Value(item.docType.name),
          contentHash: Value(hash),
        ),
      );
    } catch (_) {
      // Don't leave an orphaned copy if the row could not be written.
      await _files.deleteManaged(managed.relativePath);
      rethrow;
    }
    return ImportResult(item);
  }

  @override
  Future<DocumentItem> import(String sourcePath, DocumentSource source, {bool deleteSource = false}) async =>
      (await importFile(sourcePath, source, deleteSource: deleteSource, allowDuplicate: true)).item!;

  @override
  Future<void> update(String id, DocumentChanges c) async {
    final name = c.displayName?.trim();
    await (_db.update(_db.documents)..where((t) => t.id.equals(id))).write(
      DocumentsCompanion(
        displayName: name == null || name.isEmpty ? const Value.absent() : Value(FileUtils.sanitizeFileName(name)),
        customerId: c.clear.contains('customer')
            ? const Value(null)
            : (c.customerId == null ? const Value.absent() : Value(c.customerId)),
        serviceId: c.clear.contains('service')
            ? const Value(null)
            : (c.serviceId == null ? const Value.absent() : Value(c.serviceId)),
        docType: c.docType == null ? const Value.absent() : Value(c.docType!.name),
        expiresOn: c.clear.contains('expiry')
            ? const Value(null)
            : (c.expiresOn == null ? const Value.absent() : Value(c.expiresOn)),
        note: c.note == null ? const Value.absent() : Value(c.note!.trim()),
      ),
    );
  }

  @override
  Future<void> markOpened(String id) => (_db.update(
    _db.documents,
  )..where((t) => t.id.equals(id))).write(DocumentsCompanion(lastOpenedAt: Value(DateTime.now())));

  @override
  Future<void> delete(DocumentItem item) async {
    final versions = await (_db.select(_db.documentVersions)..where((t) => t.documentId.equals(item.id))).get();
    await _dao.deleteById(item.id); // versions go with it (cascade)
    await _files.deleteManaged(item.relativePath);
    for (final v in versions) {
      await _files.deleteManaged(v.storedPath);
    }
  }

  @override
  File fileFor(DocumentItem item) => _files.resolve(item.relativePath);

  @override
  File fileForVersion(DocumentVersion v) => _files.resolve(v.relativePath);

  Future<void> _keepAsVersion(DocumentItem item, String note) => _db
      .into(_db.documentVersions)
      .insert(
        DocumentVersionsCompanion.insert(
          documentId: item.id,
          version: item.version,
          storedPath: item.relativePath,
          displayName: item.displayName,
          sizeBytes: item.sizeBytes,
          contentHash: Value(item.contentHash),
          createdAt: DateTime.now(),
          note: Value(note),
        ),
      );

  @override
  Future<void> addVersion(DocumentItem item, String sourcePath, {String note = 'Replaced by a new file'}) async {
    final hash = await fileHash(File(sourcePath));
    final managed = await _files.importFile(sourcePath);
    await _db.transaction(() async {
      await _keepAsVersion(item, note);
      await (_db.update(_db.documents)..where((t) => t.id.equals(item.id))).write(
        DocumentsCompanion(
          storedPath: Value(managed.relativePath),
          mimeType: Value(mimeTypeFor(managed.relativePath)),
          sizeBytes: Value(managed.sizeBytes),
          contentHash: Value(hash),
          version: Value(item.version + 1),
        ),
      );
    });
  }

  @override
  Future<void> restoreVersion(DocumentItem item, DocumentVersion v) async {
    final row = await (_db.select(_db.documentVersions)..where((t) => t.id.equals(v.id))).getSingle();
    await _db.transaction(() async {
      await _keepAsVersion(item, 'Replaced when version ${v.version} was restored');
      await (_db.update(_db.documents)..where((t) => t.id.equals(item.id))).write(
        DocumentsCompanion(
          storedPath: Value(row.storedPath),
          mimeType: Value(mimeTypeFor(row.storedPath)),
          sizeBytes: Value(row.sizeBytes),
          contentHash: Value(row.contentHash),
          version: Value(item.version + 1),
        ),
      );
      // The restored file is current now; its old version row goes.
      await (_db.delete(_db.documentVersions)..where((t) => t.id.equals(v.id))).go();
    });
  }

  @override
  Future<void> deleteVersion(DocumentVersion v) async {
    await (_db.delete(_db.documentVersions)..where((t) => t.id.equals(v.id))).go();
    await _files.deleteManaged(v.relativePath);
  }

  @override
  Stream<List<DocumentVersion>> watchVersions(String documentId) =>
      (_db.select(_db.documentVersions)
            ..where((t) => t.documentId.equals(documentId))
            ..orderBy([(t) => OrderingTerm.desc(t.version)]))
          .watch()
          .map(
            (rows) => [
              for (final r in rows)
                DocumentVersion(
                  id: r.id,
                  documentId: r.documentId,
                  version: r.version,
                  relativePath: r.storedPath,
                  displayName: r.displayName,
                  sizeBytes: r.sizeBytes,
                  createdAt: r.createdAt,
                  note: r.note,
                ),
            ],
          );

  @override
  Future<int> backfillHashes() async {
    final rows = await (_db.select(_db.documents)..where((t) => t.contentHash.isNull())).get();
    var n = 0;
    for (final r in rows) {
      final f = _files.resolve(r.storedPath);
      if (!f.existsSync()) continue;
      await (_db.update(_db.documents)..where((t) => t.id.equals(r.id))).write(
        DocumentsCompanion(
          contentHash: Value(await fileHash(f)),
          docType: r.docType == 'other' ? Value(DocType.guess(r.displayName).name) : const Value.absent(),
        ),
      );
      n++;
    }
    return n;
  }

  static DocumentItem _toDomain(DocumentRow row) => DocumentItem(
    id: row.id,
    displayName: row.displayName,
    relativePath: row.storedPath,
    originalPath: row.originalPath,
    mimeType: row.mimeType,
    sizeBytes: row.sizeBytes,
    source: DocumentSource.values.asNameMap()[row.source] ?? DocumentSource.picker,
    createdAt: row.createdAt,
    customerId: row.customerId,
    serviceId: row.serviceId,
    docType: DocType.parse(row.docType),
    contentHash: row.contentHash,
    expiresOn: row.expiresOn,
    lastOpenedAt: row.lastOpenedAt,
    note: row.note,
    version: row.version,
  );
}

final documentsRepositoryProvider = Provider<DocumentsRepository>((ref) {
  return DriftDocumentsRepository(ref.watch(appDatabaseProvider).documentsDao, ref.watch(fileServiceProvider));
});
