import 'dart:io';

import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/documents/data/drift_documents_repository.dart';
import 'package:cscsmartdesk/features/documents/domain/document_item.dart';
import 'package:cscsmartdesk/services/files/file_service.dart';
import 'package:cscsmartdesk/services/storage/app_directories.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/fakes.dart';

void main() {
  late AppDatabase db;
  late AppDirectories dirs;
  late DriftDocumentsRepository repo;
  late Directory external;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dirs = await tempAppDirectories();
    repo = DriftDocumentsRepository(db.documentsDao, FileService(dirs));
    external = await Directory.systemTemp.createTemp('external');
  });

  tearDown(() async {
    await db.close();
    await dirs.support.delete(recursive: true);
    await external.delete(recursive: true);
  });

  test('import copies the file into managed storage and records it', () async {
    final source = await File(p.join(external.path, 'Aadhaar Scan.PDF')).writeAsBytes([1, 2, 3, 4]);

    final item = await repo.import(source.path, DocumentSource.drop);

    expect(item.displayName, 'Aadhaar Scan.PDF');
    expect(item.mimeType, 'application/pdf');
    expect(item.sizeBytes, 4);
    expect(await source.exists(), isTrue, reason: 'original must be left alone');
    expect(await repo.fileFor(item).readAsBytes(), [1, 2, 3, 4]);
    expect(p.isWithin(dirs.managedFiles.path, repo.fileFor(item).path), isTrue);

    final all = await repo.watchAll().first;
    expect(all.single, item.copyWith(createdAt: all.single.createdAt));
  });

  test('deleteSource removes the staging file (scanner flow)', () async {
    final scan = await File(p.join(external.path, 'scan.png')).writeAsBytes([9]);
    await repo.import(scan.path, DocumentSource.scanner, deleteSource: true);
    expect(await scan.exists(), isFalse);
  });

  test('delete removes both row and managed file', () async {
    final source = await File(p.join(external.path, 'a.jpg')).writeAsBytes([1]);
    final item = await repo.import(source.path, DocumentSource.picker);
    await repo.delete(item);
    expect(await repo.watchAll().first, isEmpty);
    expect(await repo.fileFor(item).exists(), isFalse);
  });

  test('rejects unsupported file types', () async {
    final source = await File(p.join(external.path, 'virus.exe')).writeAsBytes([1]);
    expect(() => repo.import(source.path, DocumentSource.drop), throwsA(isA<Exception>()));
  });
}
