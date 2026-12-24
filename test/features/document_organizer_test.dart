import 'dart:io';

import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/documents/data/document_export.dart';
import 'package:cscsmartdesk/features/documents/data/drift_documents_repository.dart';
import 'package:cscsmartdesk/features/documents/domain/document_folders.dart';
import 'package:cscsmartdesk/features/documents/domain/document_item.dart';
import 'package:cscsmartdesk/features/documents/domain/documents_repository.dart';
import 'package:cscsmartdesk/features/documents/presentation/documents_controller.dart';
import 'package:cscsmartdesk/services/files/file_service.dart';
import 'package:cscsmartdesk/services/storage/app_directories.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/fakes.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('types, names and folders', () {
    test('document types are guessed from file names, whole words only', () {
      expect(DocType.guess('Ramesh_Aadhaar_front.pdf'), DocType.aadhaar);
      expect(DocType.guess('e-aadhaar 2026.pdf'), DocType.aadhaar);
      expect(DocType.guess('PAN card.jpg'), DocType.pan);
      expect(DocType.guess('company profile.pdf'), DocType.other, reason: '"company" is not a PAN card');
      expect(DocType.guess('passport_photo.jpg'), DocType.passport);
      expect(DocType.guess('signature.png'), DocType.signature);
      expect(DocType.guess('income certificate.pdf'), DocType.incomeCertificate);
      expect(DocType.guess('scan0001.pdf'), DocType.other);
    });

    final d = DocumentItem(
      id: '1',
      displayName: 'scan0001.PDF',
      relativePath: 'x.pdf',
      mimeType: 'application/pdf',
      sizeBytes: 1,
      source: DocumentSource.scanner,
      createdAt: DateTime(2026, 12, 21),
      docType: DocType.aadhaar,
    );

    test('name patterns: customer, type, date, number; empty parts tidied; extension kept', () {
      expect(
        nameFromPattern(defaultFilingPattern, d, 0, customer: 'Sunita Devi'),
        'Sunita Devi - Aadhaar - 2026-12-21.PDF',
      );
      expect(nameFromPattern('{customer} - {type} - {n}', d, 2, customer: 'Sunita'), 'Sunita - Aadhaar - 3.PDF');
      expect(nameFromPattern('{customer} - {service} - {type}', d, 0, customer: 'Sunita'), 'Sunita - Aadhaar.PDF');
      expect(nameFromPattern('{name}_copy', d, 0), 'scan0001_copy.PDF');
      expect(nameFromPattern('{service}', d, 0), 'scan0001.PDF', reason: 'an empty result keeps the old name');
    });

    test('folders and search by file, customer and service name', () {
      final now = DateTime(2026, 12, 21);
      final docs = [
        d.copyWith(id: 'a', customerId: 'c1', contentHash: 'h1', lastOpenedAt: DateTime(2026, 12, 20)),
        d.copyWith(id: 'b', displayName: 'photo.jpg', docType: DocType.photo, contentHash: 'h1', serviceId: 's1'),
        d.copyWith(
          id: 'c',
          displayName: 'income.pdf',
          customerId: 'c2',
          expiresOn: DateTime(2027, 1, 5),
          contentHash: 'h2',
        ),
        d.copyWith(id: 'e', displayName: 'old.pdf', expiresOn: DateTime(2026, 12, 1)),
      ];
      List<String> ids(DocFolder f, {String q = ''}) => [
        for (final x in documentsIn(
          docs,
          f,
          query: q,
          customerNames: {'c1': 'Sunita Devi', 'c2': 'Ramesh Kumar'},
          serviceNames: {'s1': 'PAN card – new'},
          now: now,
        ))
          x.id,
      ];
      expect(ids(DocFolder.unfiled), containsAll(['b', 'e']));
      expect(ids(const DocFolder.customer('c1')), ['a']);
      expect(ids(const DocFolder.service('s1')), ['b']);
      expect(ids(DocFolder.recent), ['a']);
      expect(ids(DocFolder.expiring), ['e', 'c'], reason: 'expired first, then by date');
      expect(ids(DocFolder.duplicates), unorderedEquals(['a', 'b']));
      expect(ids(const DocFolder.ofType(DocType.photo)), ['b']);
      expect(ids(DocFolder.all, q: 'ramesh'), ['c'], reason: 'customer name');
      expect(ids(DocFolder.all, q: 'pan card'), ['b'], reason: 'service name');
      expect(ids(DocFolder.all, q: 'income'), ['c'], reason: 'file name');
    });
  });

  group('repository', () {
    late AppDatabase db;
    late AppDirectories dirs;
    late DriftDocumentsRepository repo;
    late Directory ext;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      dirs = await tempAppDirectories();
      repo = DriftDocumentsRepository(db.documentsDao, FileService(dirs));
      ext = await Directory.systemTemp.createTemp('ext');
    });
    tearDown(() async {
      await db.close();
      await dirs.support.delete(recursive: true);
      await ext.delete(recursive: true);
    });

    Future<File> file(String name, List<int> bytes) => File(p.join(ext.path, name)).writeAsBytes(bytes);

    test('the same file is not imported twice; type guessed; filed on import', () async {
      final a = await repo.importFile((await file('Aadhaar.pdf', [1, 2, 3])).path, DocumentSource.picker);
      expect(a.item!.docType, DocType.aadhaar);
      expect(a.item!.contentHash, isNotNull);
      final again = await repo.importFile((await file('copy of aadhaar.pdf', [1, 2, 3])).path, DocumentSource.drop);
      expect(again.item, isNull);
      expect(again.duplicateOf!.id, a.item!.id);
      await db.customStatement("INSERT INTO service_catalog (id, name, updated_at) VALUES ('s1', 'PAN', 0)");
      final filed = await repo.importFile((await file('pan.jpg', [9])).path, DocumentSource.picker, serviceId: 's1');
      expect(filed.item!.serviceId, 's1');
      expect((await repo.watchAll().first).length, 2);
    });

    test('folder import searches subfolders and reports duplicates', () async {
      await Directory(p.join(ext.path, 'Sunita', 'PAN')).create(recursive: true);
      await File(p.join(ext.path, 'Sunita', 'photo.jpg')).writeAsBytes([1]);
      await File(p.join(ext.path, 'Sunita', 'PAN', 'pan.pdf')).writeAsBytes([2]);
      await File(p.join(ext.path, 'Sunita', 'PAN', 'pan copy.pdf')).writeAsBytes([2]);
      await File(p.join(ext.path, 'Sunita', '.hidden.jpg')).writeAsBytes([3]);
      final paths = expandImportPaths([p.join(ext.path, 'Sunita')]);
      expect(paths.map(p.basename), unorderedEquals(['photo.jpg', 'pan.pdf', 'pan copy.pdf']));
      var imported = 0, dup = 0;
      for (final path in paths) {
        final r = await repo.importFile(path, DocumentSource.drop);
        r.item == null ? dup++ : imported++;
      }
      expect((imported, dup), (2, 1));
    });

    test('versions: replace, restore and delete; nothing is lost', () async {
      final v1 = (await repo.importFile(
        (await file('form.pdf', [1]).then((f) => f)).path,
        DocumentSource.picker,
      )).item!;
      await repo.addVersion(v1, (await file('form-new.pdf', [1, 1])).path);
      var current = (await repo.watchAll().first).single;
      expect((current.version, current.sizeBytes), (2, 2));
      var versions = await repo.watchVersions(v1.id).first;
      expect(versions.single.version, 1);
      expect(repo.fileForVersion(versions.single).readAsBytesSync(), [1]);

      await repo.restoreVersion(current, versions.single);
      current = (await repo.watchAll().first).single;
      expect(current.version, 3);
      expect(repo.fileFor(current).readAsBytesSync(), [1]);
      versions = await repo.watchVersions(v1.id).first;
      expect(versions.single.version, 2, reason: 'the replaced file is kept');

      final versionFile = repo.fileForVersion(versions.single);
      await repo.delete(current);
      expect(versionFile.existsSync(), isFalse, reason: 'deleting the document removes its versions');
    });

    test('filing details can be set and cleared; old documents get hashes', () async {
      final d = (await repo.importFile((await file('x.pdf', [5])).path, DocumentSource.picker)).item!;
      await repo.update(
        d.id,
        DocumentChanges(displayName: 'Income: cert?.pdf', expiresOn: DateTime(2027), note: 'original seen'),
      );
      var now = (await repo.watchAll().first).single;
      expect((now.displayName, now.expiresOn, now.note), ('Income_ cert_.pdf', DateTime(2027), 'original seen'));
      await repo.update(d.id, const DocumentChanges(clear: {'expiry'}));
      now = (await repo.watchAll().first).single;
      expect(now.expiresOn, isNull);

      await db.customStatement('UPDATE documents SET content_hash = NULL');
      expect(await repo.backfillHashes(), 1);
      expect((await repo.watchAll().first).single.contentHash, isNotNull);
    });

    test('export to a drive: customer and service folders, clashes numbered, a dated folder', () async {
      final a = (await repo.importFile((await file('a.pdf', [1])).path, DocumentSource.picker)).item!;
      final b = (await repo.importFile((await file('a2.pdf', [2])).path, DocumentSource.picker)).item!;
      final c = (await repo.importFile((await file('c.jpg', [3])).path, DocumentSource.picker)).item!;
      final docs = [
        a.copyWith(customerId: 'c1', serviceId: 's1', displayName: 'Aadhaar.pdf'),
        b.copyWith(customerId: 'c1', serviceId: 's1', displayName: 'Aadhaar.pdf'),
        c,
      ];
      final usb = await Directory.systemTemp.createTemp('usb');
      addTearDown(() => usb.delete(recursive: true));
      final r = await exportDocuments(
        docs,
        usb.path,
        fileFor: repo.fileFor,
        customerNames: {'c1': 'Sunita Devi'},
        serviceNames: {'s1': 'PAN card / new'},
        now: DateTime(2026, 12, 21, 15, 30),
      );
      expect(r.files, 3);
      expect(p.basename(r.folder), 'SmartDesk export 2026-12-21 1530');
      final files = Directory(r.folder)
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) => p.relative(f.path, from: r.folder))
          .toSet();
      expect(files, {
        p.join('Sunita Devi', 'PAN card _ new', 'Aadhaar.pdf'),
        p.join('Sunita Devi', 'PAN card _ new', 'Aadhaar (2).pdf'),
        p.join('Not filed', 'c.jpg'),
      });
    });
  });
}
