import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../../../database/daos/documents_dao.dart';
import '../../../services/files/file_service.dart';
import '../../../utils/file_utils.dart';
import '../domain/document_item.dart';
import '../domain/documents_repository.dart';

class DriftDocumentsRepository implements DocumentsRepository {
  DriftDocumentsRepository(this._dao, this._files);

  final DocumentsDao _dao;
  final FileService _files;

  @override
  Stream<List<DocumentItem>> watchAll() => _dao.watchAll().map((rows) => rows.map(_toDomain).toList());

  @override
  Future<DocumentItem> import(String sourcePath, DocumentSource source, {bool deleteSource = false}) async {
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
        ),
      );
    } catch (_) {
      // Don't leave an orphaned copy if the row could not be written.
      await _files.deleteManaged(managed.relativePath);
      rethrow;
    }
    return item;
  }

  @override
  Future<void> delete(DocumentItem item) async {
    await _dao.deleteById(item.id);
    await _files.deleteManaged(item.relativePath);
  }

  @override
  File fileFor(DocumentItem item) => _files.resolve(item.relativePath);

  static DocumentItem _toDomain(DocumentRow row) => DocumentItem(
    id: row.id,
    displayName: row.displayName,
    relativePath: row.storedPath,
    originalPath: row.originalPath,
    mimeType: row.mimeType,
    sizeBytes: row.sizeBytes,
    source: DocumentSource.values.asNameMap()[row.source] ?? DocumentSource.picker,
    createdAt: row.createdAt,
  );
}

final documentsRepositoryProvider = Provider<DocumentsRepository>((ref) {
  return DriftDocumentsRepository(ref.watch(appDatabaseProvider).documentsDao, ref.watch(fileServiceProvider));
});
