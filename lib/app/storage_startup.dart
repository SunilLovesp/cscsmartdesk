import 'dart:convert';
import 'dart:io';

import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../database/encrypted_database.dart';
import '../security/data_cipher.dart';
import '../security/secure_storage_service.dart';
import '../services/storage/app_directories.dart';

/// Where things live in the app's private data folder.
extension StoragePaths on AppDirectories {
  File get databaseFile => File(p.join(support.path, '${AppConstants.databaseName}.sqlite'));
  Directory get customerFiles => Directory(p.join(support.path, 'customer_files'));
  Directory get backups => Directory(p.join(support.path, 'Backups'));
  Directory get restoreStaging => Directory(p.join(support.path, 'restore_staging'));
  Directory get beforeRestore => Directory(p.join(support.path, 'before_restore'));
  File get restoreMarker => File(p.join(restoreStaging.path, 'restore.json'));
}

enum StartupProblem {
  /// The credential store could not be read.
  keychainUnavailable,

  /// The database is encrypted but its key is not in the credential store.
  keyMissing,

  /// The key in the credential store does not open the database.
  keyMismatch,

  /// Encrypting the old unencrypted database failed (it was left as it was).
  encryptionFailed,
}

/// What happened while preparing storage, for the UI to report.
class StorageStartup {
  const StorageStartup({this.databaseKey, this.problem, this.detail = '', this.encryptedNow = false, this.restored});
  final String? databaseKey;
  final StartupProblem? problem;
  final String detail;

  /// The database was unencrypted and has just been encrypted.
  final bool encryptedNow;

  /// A restore was completed: the backup's "created at" and summary.
  final ({DateTime createdAt, String summary})? restored;
}

final _log = Logger('StorageStartup');

/// Runs before the database is opened: finishes a staged restore, makes
/// sure the database is encrypted, and checks that its key opens it.
Future<StorageStartup> prepareStorage(AppDirectories dirs, SecureStorageService secure, SharedPreferences prefs) async {
  ({DateTime createdAt, String summary})? restored;
  try {
    restored = await applyPendingRestore(dirs, secure, prefs);
  } catch (e, st) {
    // The current data is only moved once everything checked out, so it is
    // still in place; the staged restore is kept for another try.
    _log.severe('Applying the restore failed', e, st);
  }

  final file = dirs.databaseFile;
  String? key;
  try {
    key = await secure.read(SecureKeys.databaseKey);
  } catch (e) {
    return StorageStartup(problem: StartupProblem.keychainUnavailable, detail: '$e');
  }
  final state = databaseFileState(file);
  if (key == null) {
    if (state == DatabaseFileState.encrypted) return const StorageStartup(problem: StartupProblem.keyMissing);
    key = newDatabaseKey();
    await secure.write(SecureKeys.databaseKey, key);
  }
  var encryptedNow = false;
  if (state == DatabaseFileState.plain) {
    try {
      await encryptPlainDatabase(file, key);
      encryptedNow = true;
    } catch (e, st) {
      _log.severe('Encrypting the database failed', e, st);
      return StorageStartup(problem: StartupProblem.encryptionFailed, detail: '$e');
    }
  } else if (state == DatabaseFileState.encrypted) {
    final bool opens;
    try {
      opens = databaseOpensWith(file, key);
    } catch (e) {
      return StorageStartup(problem: StartupProblem.encryptionFailed, detail: '$e');
    }
    if (!opens) return const StorageStartup(problem: StartupProblem.keyMismatch);
  }
  return StorageStartup(databaseKey: key, encryptedNow: encryptedNow, restored: restored);
}

/// Moves an unreadable database aside and starts with a new, empty one.
Future<String> startFresh(AppDirectories dirs, SecureStorageService secure) async {
  final stamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
  final aside = File(p.join(dirs.support.path, 'unreadable-$stamp.sqlite'));
  if (dirs.databaseFile.existsSync()) await dirs.databaseFile.rename(aside.path);
  await secure.write(SecureKeys.databaseKey, newDatabaseKey());
  return aside.path;
}

/// Swaps in a restore staged by BackupService.stageRestore, if there is one.
/// The current database and files go to `before_restore/` (the previous
/// restore's copy is replaced), with the old data key kept in the
/// credential store so they stay readable.
Future<({DateTime createdAt, String summary})?> applyPendingRestore(
  AppDirectories dirs,
  SecureStorageService secure,
  SharedPreferences prefs,
) async {
  final marker = dirs.restoreMarker;
  if (!marker.existsSync()) return null;
  final info = jsonDecode(await marker.readAsString()) as Map<String, dynamic>;
  final staging = dirs.restoreStaging;
  final stagedDb = File(p.join(staging.path, 'database', 'database.sqlite'));
  final backupDataKey = await secure.read(SecureKeys.restoreDataKey);
  final backupDbKey = await secure.read(SecureKeys.restoreDbKey);
  if (!stagedDb.existsSync()) throw StateError('The staged restore has no database');

  // 1. The staged database, encrypted with this computer's key.
  var localKey = await secure.read(SecureKeys.databaseKey);
  if (localKey == null) {
    localKey = newDatabaseKey();
    await secure.write(SecureKeys.databaseKey, localKey);
  }
  switch (databaseFileState(stagedDb)) {
    case DatabaseFileState.plain:
      await encryptPlainDatabase(stagedDb, localKey);
    case DatabaseFileState.encrypted:
      if (backupDbKey == null) throw StateError('The staged restore has no database key');
      rekeyDatabase(stagedDb, fromKey: backupDbKey, toKey: localKey);
    case DatabaseFileState.missing:
      throw StateError('The staged database is empty');
  }

  // 2. Current data aside.
  final before = dirs.beforeRestore;
  if (before.existsSync()) await before.delete(recursive: true);
  await before.create(recursive: true);
  Future<void> moveAside(FileSystemEntity e) async {
    if (e.existsSync()) await e.rename(p.join(before.path, p.basename(e.path)));
  }

  await moveAside(dirs.databaseFile);
  for (final suffix in ['-journal', '-wal', '-shm']) {
    await moveAside(File('${dirs.databaseFile.path}$suffix'));
  }
  await moveAside(dirs.managedFiles);
  await moveAside(dirs.customerFiles);
  final currentDataKey = await secure.read(DataCipher.keyName);
  if (currentDataKey != null) await secure.write(SecureKeys.previousDataKey, currentDataKey);

  // 3. Restored data in.
  await stagedDb.rename(dirs.databaseFile.path);
  for (final (name, target) in [('managed_files', dirs.managedFiles), ('customer_files', dirs.customerFiles)]) {
    final staged = Directory(p.join(staging.path, 'files', name));
    if (staged.existsSync()) {
      await staged.rename(target.path);
    } else {
      await target.create(recursive: true);
    }
  }
  if (backupDataKey != null) {
    await secure.write(DataCipher.keyName, backupDataKey);
  } else {
    await secure.delete(DataCipher.keyName);
  }
  final pinHash = await secure.read(SecureKeys.restorePinHash);
  final pinSalt = await secure.read(SecureKeys.restorePinSalt);
  if (pinHash != null && pinSalt != null) {
    await secure.write(SecureKeys.pinHash, pinHash);
    await secure.write(SecureKeys.pinSalt, pinSalt);
  }
  final settings = info['settings'] as String?;
  if (settings != null) await prefs.setString(PrefKeys.appSettings, settings);

  // 4. Tidy up.
  for (final k in [
    SecureKeys.restoreDataKey,
    SecureKeys.restoreDbKey,
    SecureKeys.restorePinHash,
    SecureKeys.restorePinSalt,
  ]) {
    await secure.delete(k);
  }
  await staging.delete(recursive: true);
  return (createdAt: DateTime.parse(info['createdAt'] as String).toLocal(), summary: info['summary'] as String? ?? '');
}
