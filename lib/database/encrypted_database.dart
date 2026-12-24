import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

// The database file is encrypted as a whole by SQLite3 Multiple Ciphers
// (ChaCha20-Poly1305 by default, page-level). package:sqlite3 is built as
// sqlite3mc through the `hooks: user_defines` section of pubspec.yaml. The
// 256-bit key is random and kept in the OS credential store (Keychain /
// Windows Credential Manager), never in a file.
//
// Customer free text is additionally sealed with AES-256-GCM by DataCipher,
// so it stays unreadable even to someone who has the database key.

/// What is on disk at a database path.
enum DatabaseFileState { missing, plain, encrypted }

class DatabaseKeyError implements Exception {
  const DatabaseKeyError(this.message);
  final String message;
  @override
  String toString() => message;
}

const _sqliteHeader = 'SQLite format 3\u0000';

DatabaseFileState databaseFileState(File file) {
  if (!file.existsSync() || file.lengthSync() == 0) return DatabaseFileState.missing;
  final raf = file.openSync();
  try {
    final head = raf.readSync(16);
    return String.fromCharCodes(head) == _sqliteHeader ? DatabaseFileState.plain : DatabaseFileState.encrypted;
  } finally {
    raf.closeSync();
  }
}

/// A new random 256-bit key as 64 hex characters.
String newDatabaseKey() {
  final r = Random.secure();
  return List.generate(32, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

bool _isHexKey(String k) => RegExp(r'^[0-9a-f]{64}$').hasMatch(k);

/// Unlocks [db] with [hexKey]. Fails closed: refuses to continue on a SQLite
/// build without encryption, rather than silently writing plain data.
void applyDatabaseKey(Database db, String hexKey) {
  if (!_isHexKey(hexKey)) throw const DatabaseKeyError('The database key is malformed.');
  // Plain SQLite ignores the key pragma, so check for the cipher build
  // after setting it (before, an encrypted file cannot even be queried).
  db.execute("PRAGMA hexkey = '$hexKey'");
  try {
    db.select('SELECT sqlite3mc_version()');
  } on SqliteException catch (e) {
    if (e.message.contains('no such function')) {
      throw const DatabaseKeyError('This build of SmartDesk has no database encryption.');
    }
    rethrow;
  }
  // Reading the schema fails here when the key is wrong.
  db.select('SELECT count(*) FROM sqlite_master');
}

/// Whether [file] opens with [hexKey].
bool databaseOpensWith(File file, String hexKey) {
  final db = sqlite3.open(file.path);
  try {
    applyDatabaseKey(db, hexKey);
    return true;
  } on SqliteException {
    return false;
  } finally {
    db.close();
  }
}

/// Facts compared before and after a conversion.
({int version, int tables, String integrity}) _fingerprint(Database db) => (
  version: db.select('PRAGMA user_version').first.values.first as int,
  tables: db.select("SELECT count(*) AS n FROM sqlite_master WHERE type = 'table'").first['n'] as int,
  integrity: db.select('PRAGMA integrity_check').first.values.first as String,
);

/// Encrypts an existing unencrypted database in place with [hexKey].
///
/// A copy of the original is kept until the encrypted file has been opened
/// with the key and checked (same schema version and tables, integrity ok);
/// on any failure the original is put back. The copy is then deleted with
/// the normal file delete (not a secure erase).
Future<void> encryptPlainDatabase(File file, String hexKey) async {
  if (databaseFileState(file) != DatabaseFileState.plain) return;
  final safety = File('${file.path}.before-encryption');
  await file.copy(safety.path);
  try {
    final plain = sqlite3.open(file.path);
    final before = _fingerprint(plain);
    try {
      plain.select('SELECT sqlite3mc_version()');
    } on SqliteException catch (e) {
      plain.close();
      if (e.message.contains('no such function')) {
        throw const DatabaseKeyError('This build of SmartDesk has no database encryption.');
      }
      rethrow;
    }
    plain.execute('PRAGMA journal_mode = DELETE');
    plain.execute("PRAGMA hexrekey = '$hexKey'");
    plain.close();

    final enc = sqlite3.open(file.path);
    try {
      applyDatabaseKey(enc, hexKey);
      final after = _fingerprint(enc);
      if (after.integrity != 'ok' || after.version != before.version || after.tables != before.tables) {
        throw DatabaseKeyError('The encrypted database did not check out ($after vs $before).');
      }
    } finally {
      enc.close();
    }
    if (databaseFileState(file) != DatabaseFileState.encrypted) {
      throw const DatabaseKeyError('The database file is still unencrypted.');
    }
    await safety.delete();
  } catch (_) {
    if (await safety.exists()) {
      for (final suffix in ['', '-journal', '-wal', '-shm']) {
        final f = File('${file.path}$suffix');
        if (suffix.isNotEmpty && await f.exists()) await f.delete();
      }
      await safety.rename(file.path);
    }
    rethrow;
  }
}

/// Opens the encrypted database on a background isolate.
QueryExecutor openEncryptedDatabase(File file, String hexKey) =>
    NativeDatabase.createInBackground(file, setup: (db) => applyDatabaseKey(db, hexKey));

/// Re-encrypts an open-able database at [file] from [fromKey] to [toKey].
void rekeyDatabase(File file, {required String fromKey, required String toKey}) {
  if (fromKey == toKey) return;
  final db = sqlite3.open(file.path);
  try {
    applyDatabaseKey(db, fromKey);
    db.execute("PRAGMA hexrekey = '$toKey'");
  } finally {
    db.close();
  }
  if (!databaseOpensWith(file, toKey)) throw const DatabaseKeyError('Re-encrypting the database failed.');
}
