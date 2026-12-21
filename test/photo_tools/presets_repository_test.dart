import 'package:cscsmartdesk/core/errors/app_exception.dart';
import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/photo_tools/data/presets_repository.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('new database is seeded with built-ins, all unverified', () async {
    final db = AppDatabase(NativeDatabase.memory(), presetSeedRows());
    final presets = await PresetsRepository(db.imagePresetsDao).watchAll().first;
    expect(
      presets.map((p) => p.portal).toSet(),
      containsAll([
        'NSDL PAN (Protean)',
        'UTIITSL PAN',
        'Passport Seva',
        'SSC',
        'UPSC',
        'Haryana Saral',
        'Haryana e-District',
        'Parivahan (Sarathi)',
        'PM-Kisan',
        'Ayushman Bharat',
        'E-Shram',
        'Voter ID (ECI)',
        'Other portals',
      ]),
    );
    expect(presets.every((p) => p.builtIn && !p.isVerified), isTrue, reason: 'nothing ships as verified');
    await db.close();
  });

  test('upgrading a v1 database adds and seeds presets, keeping documents', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE documents (id TEXT NOT NULL PRIMARY KEY, display_name TEXT NOT NULL, '
            'stored_path TEXT NOT NULL, original_path TEXT, mime_type TEXT NOT NULL, size_bytes INTEGER NOT NULL, '
            'source TEXT NOT NULL, created_at INTEGER NOT NULL)',
          );
          raw.execute("INSERT INTO documents VALUES ('d1','a.pdf','a.pdf',NULL,'application/pdf',1,'picker',0)");
          raw.execute('PRAGMA user_version = 1');
        },
      ),
      presetSeedRows(),
    );
    expect(await db.documentsDao.findById('d1'), isNotNull);
    expect(await db.imagePresetsDao.getAll(), isNotEmpty);
    await db.close();
  });

  test('edit, verify, export and import round-trip', () async {
    final db = AppDatabase(NativeDatabase.memory(), presetSeedRows());
    final repo = PresetsRepository(db.imagePresetsDao);
    final ssc = (await repo.watchAll().first).firstWhere((p) => p.id == 'ssc-photo');
    final verified = ssc.copyWith(maxKb: 45, source: 'https://ssc.gov.in/notice', lastVerified: DateTime(2026, 12, 1));
    await repo.save(verified);

    final json = repo.exportJson([verified]);
    await repo.delete('ssc-photo');
    expect((await repo.watchAll().first).any((p) => p.id == 'ssc-photo'), isFalse);

    final result = await repo.importJson(json);
    expect(result.imported, 1);
    final back = (await repo.watchAll().first).firstWhere((p) => p.id == 'ssc-photo');
    expect(back.maxKb, 45);
    expect(back.isVerified, isTrue);
    expect(back.source, 'https://ssc.gov.in/notice');
    await db.close();
  });

  test('import rejects foreign files; restore brings back deleted built-ins', () async {
    final db = AppDatabase(NativeDatabase.memory(), presetSeedRows());
    final repo = PresetsRepository(db.imagePresetsDao);
    expect(() => repo.importJson('{"hello": 1}'), throwsA(isA<AppException>()));
    expect(() => repo.importJson('not json'), throwsA(isA<AppException>()));

    await repo.delete('upsc-photo');
    expect(await repo.restoreMissingBuiltIns(), 1);
    expect((await repo.watchAll().first).any((p) => p.id == 'upsc-photo'), isTrue);
    await db.close();
  });
}
