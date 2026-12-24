import 'dart:convert';
import 'dart:io';

import 'package:cscsmartdesk/app/storage_startup.dart';
import 'package:cscsmartdesk/core/constants/app_constants.dart';
import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/database/encrypted_database.dart';
import 'package:cscsmartdesk/features/backup/data/backup_archive.dart';
import 'package:cscsmartdesk/features/backup/data/backup_service.dart';
import 'package:cscsmartdesk/features/snippets/data/snippet_seeds.dart';
import 'package:cscsmartdesk/security/data_cipher.dart';
import 'package:cscsmartdesk/services/storage/app_directories.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import '../helpers/fakes.dart';

/// One "computer": data folders, credential store and preferences.
class Machine {
  Machine._(this.dirs, this.secure, this.prefs);
  final AppDirectories dirs;
  final InMemorySecureStorage secure;
  final SharedPreferences prefs;

  static Future<Machine> create({Map<String, Object> prefs = const {}}) async {
    SharedPreferences.setMockInitialValues(prefs);
    return Machine._(await tempAppDirectories(), InMemorySecureStorage(), await SharedPreferences.getInstance());
  }

  Future<StorageStartup> start() => prepareStorage(dirs, secure, prefs);

  AppDatabase open(String key) => AppDatabase(
    NativeDatabase(dirs.databaseFile, setup: (db) => applyDatabaseKey(db, key)),
    const [],
    const [],
    const [],
    const [],
    const [],
    const [],
    snippetSeedRows(),
  );

  BackupService backups(AppDatabase db) =>
      BackupService(db: db, dirs: dirs, secure: secure, prefs: prefs, appVersion: () async => '1.0.0');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('database encryption', () {
    test('an existing unencrypted database is encrypted in place, keeping its data', () async {
      final m = await Machine.create();
      final plain = sqlite3.open(m.dirs.databaseFile.path);
      plain.execute("PRAGMA user_version = 11; CREATE TABLE t (a TEXT); INSERT INTO t VALUES ('Sunita Devi 98123');");
      plain.close();
      expect(databaseFileState(m.dirs.databaseFile), DatabaseFileState.plain);

      final s = await m.start();
      expect(s.detail, '');
      expect(s.problem, isNull);
      expect(s.encryptedNow, isTrue);
      expect(m.secure.values[SecureKeys.databaseKey], s.databaseKey);
      expect(databaseFileState(m.dirs.databaseFile), DatabaseFileState.encrypted);
      final raw = latin1.decode(await m.dirs.databaseFile.readAsBytes());
      expect(raw.contains('Sunita'), isFalse, reason: 'no readable text in the file');
      expect(File('${m.dirs.databaseFile.path}.before-encryption').existsSync(), isFalse);
      expect(databaseOpensWith(m.dirs.databaseFile, s.databaseKey!), isTrue);
      expect(databaseOpensWith(m.dirs.databaseFile, newDatabaseKey()), isFalse);

      final db = sqlite3.open(m.dirs.databaseFile.path);
      applyDatabaseKey(db, s.databaseKey!);
      expect(db.select('SELECT a FROM t').single['a'], 'Sunita Devi 98123');
      db.close();

      // Second start: nothing to do.
      final again = await m.start();
      expect((again.problem, again.encryptedNow, again.databaseKey), (null, false, s.databaseKey));
    });

    test('a new install gets a key and an encrypted database; problems are reported, not crashed on', () async {
      final m = await Machine.create();
      final s = await m.start();
      final db = m.open(s.databaseKey!);
      await db.customSelect('SELECT 1').get();
      await db.close();
      expect(databaseFileState(m.dirs.databaseFile), DatabaseFileState.encrypted);

      final key = m.secure.values.remove(SecureKeys.databaseKey)!;
      expect((await m.start()).problem, StartupProblem.keyMissing);
      m.secure.values[SecureKeys.databaseKey] = newDatabaseKey();
      expect((await m.start()).problem, StartupProblem.keyMismatch);

      // Starting fresh keeps the unreadable file aside.
      final aside = await startFresh(m.dirs, m.secure);
      expect(databaseOpensWith(File(aside), key), isTrue);
      expect((await m.start()).problem, isNull);
    });
  });

  group('backups', () {
    Future<(Machine, AppDatabase, String)> populated() async {
      final m = await Machine.create(
        prefs: {
          PrefKeys.appSettings: jsonEncode({'centreName': 'Sharma CSC'}),
        },
      );
      final key = (await m.start()).databaseKey!;
      final db = m.open(key);
      await db.customStatement(
        'INSERT INTO documents (id, display_name, stored_path, mime_type, size_bytes, source, created_at) '
        "VALUES ('d1', 'Aadhaar.pdf', 'd1.pdf', 'application/pdf', 5, 'picker', 0)",
      );
      await File(p.join(m.dirs.managedFiles.path, 'd1.pdf')).writeAsString('%PDF-');
      await Directory(m.dirs.customerFiles.path).create();
      await File(p.join(m.dirs.customerFiles.path, 'f1')).writeAsBytes([1, 2, 3, 4]);
      m.secure.values[DataCipher.keyName] = base64Encode(List.filled(32, 7));
      m.secure.values[SecureKeys.pinHash] = 'hash';
      m.secure.values[SecureKeys.pinSalt] = 'salt';
      return (m, db, key);
    }

    test('backup → restore on another computer with different keys', () async {
      final (m, db, _) = await populated();
      final out = File(p.join(m.dirs.backups.path, backupFileName(DateTime(2026, 12, 21, 18))));
      final r = await m.backups(db).create(out, password: 'counter-2026', destination: BackupDestination.thisComputer);
      expect(r.manifest.counts['documents'], 1);
      expect(
        r.manifest.files.map((f) => f.path),
        containsAll(['database/database.sqlite', 'files/managed_files/d1.pdf', 'files/customer_files/f1']),
      );
      expect(latin1.decode(await out.readAsBytes()).contains('Aadhaar'), isFalse);
      final history = await m.backups(db).watchHistory().first;
      expect((history.single.action, history.single.ok, history.single.sizeBytes), ('backup', true, r.sizeBytes));
      await db.close();

      // A new computer: its own database key, nothing else.
      final other = await Machine.create();
      final otherKey = (await other.start()).databaseKey!;
      final fresh = other.open(otherKey);
      await expectLater(other.backups(fresh).stageRestore(out, 'wrong-password'), throwsA(isA<WrongBackupPassword>()));
      final staged = await other.backups(fresh).stageRestore(out, 'counter-2026');
      expect(staged.counts['documents'], 1);
      expect(other.backups(fresh).restorePending, isTrue);
      await fresh.close();

      final s = await other.start();
      expect(s.problem, isNull);
      expect(s.restored?.summary, contains('1 documents'));
      expect(s.databaseKey, otherKey, reason: 'the restored database is re-encrypted with this computer\'s key');
      final restored = other.open(otherKey);
      final doc = await restored.customSelect('SELECT display_name FROM documents').getSingle();
      expect(doc.read<String>('display_name'), 'Aadhaar.pdf');
      await restored.close();
      expect(File(p.join(other.dirs.managedFiles.path, 'd1.pdf')).readAsStringSync(), '%PDF-');
      expect(File(p.join(other.dirs.customerFiles.path, 'f1')).readAsBytesSync(), [1, 2, 3, 4]);
      expect(other.secure.values[DataCipher.keyName], m.secure.values[DataCipher.keyName]);
      expect(other.secure.values[SecureKeys.pinHash], 'hash');
      expect(jsonDecode(other.prefs.getString(PrefKeys.appSettings)!)['centreName'], 'Sharma CSC');
      expect(other.secure.values.keys.where((k) => k.startsWith('restore.pending')), isEmpty);
      expect(other.dirs.restoreStaging.existsSync(), isFalse);
      expect(other.dirs.beforeRestore.existsSync(), isTrue, reason: 'the data from before is kept aside');
    });

    test('tampered, cut-off and foreign files are refused', () async {
      final (m, db, _) = await populated();
      final out = File(p.join(m.dirs.backups.path, 'b.$backupExtension'));
      await m.backups(db).create(out, password: 'counter-2026', destination: BackupDestination.thisComputer);
      final bytes = await out.readAsBytes();

      final tampered = File('${out.path}.t')..writeAsBytesSync([...bytes]..[bytes.length - 40] ^= 1);
      final opened = await OpenedBackup.open(tampered, 'counter-2026');
      await expectLater(opened.extractTo(await Directory.systemTemp.createTemp()), throwsA(isA<BackupError>()));

      final cut = File('${out.path}.c')..writeAsBytesSync(bytes.sublist(0, bytes.length - 30));
      await expectLater(
        (await OpenedBackup.open(cut, 'counter-2026')).extractTo(await Directory.systemTemp.createTemp()),
        throwsA(isA<BackupError>()),
      );
      final foreign = File('${out.path}.x')..writeAsStringSync('hello');
      await expectLater(OpenedBackup.open(foreign, 'x'), throwsA(isA<BackupError>()));
      // Weak passwords are refused before anything is written.
      await expectLater(
        m.backups(db).create(File('${out.path}.w'), password: '12345678', destination: BackupDestination.folder),
        throwsA(isA<BackupError>()),
      );
      await db.close();
    });

    test('automatic backups keep the newest seven; cloud folders are recognised', () async {
      final (m, db, _) = await populated();
      final svc = m.backups(db);
      for (var i = 0; i < 9; i++) {
        await svc.create(
          File(p.join(m.dirs.backups.path, backupFileName(DateTime(2026, 12, 1 + i), automatic: true))),
          password: 'counter-2026',
          destination: BackupDestination.thisComputer,
          automatic: true,
        );
      }
      final left = svc.localBackups().map((f) => p.basename(f.path)).toList();
      expect(left.length, 7);
      expect(left.first, contains('2026-12-09'));
      expect(left.last, contains('2026-12-03'));
      expect(await svc.lastAutomatic(), isNotNull);
      await db.close();

      expect(looksCloudSynced(r'C:\Users\op\OneDrive\Backups'), isTrue);
      expect(looksCloudSynced('/Users/op/Library/CloudStorage/GoogleDrive-x/My Drive'), isTrue);
      expect(looksCloudSynced('/Volumes/USB/Backups'), isFalse);
    });
  });
}
