import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/storage_startup.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../../../database/encrypted_database.dart';
import '../../../security/data_cipher.dart';
import '../../../security/secure_storage_service.dart';
import '../../../services/storage/app_directories.dart';
import 'backup_archive.dart';

enum BackupDestination {
  thisComputer('This computer'),
  folder('Folder or external drive'),
  cloud('Cloud-synced folder');

  const BackupDestination(this.label);
  final String label;

  static BackupDestination parse(String s) => values.firstWhere((d) => d.name == s, orElse: () => folder);
}

/// Path pieces of folders that cloud apps sync. Backups saved under them
/// leave the computer, so they need the operator's consent.
const _cloudMarkers = [
  'onedrive',
  'google drive',
  'googledrive',
  'my drive',
  'icloud',
  'mobile documents',
  'cloudstorage',
  'dropbox',
  'box sync',
  'mega',
];

bool looksCloudSynced(String path) {
  final lower = path.toLowerCase();
  return _cloudMarkers.any(lower.contains);
}

String backupFileName(DateTime at, {bool automatic = false}) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'CSCSmartDesk-${automatic ? 'auto-' : ''}${at.year}-${two(at.month)}-${two(at.day)}-'
      '${two(at.hour)}${two(at.minute)}${two(at.second)}.$backupExtension';
}

class BackupResult {
  const BackupResult(this.file, this.sizeBytes, this.manifest);
  final File file;
  final int sizeBytes;
  final BackupManifest manifest;
}

/// Backups of everything SmartDesk keeps (database, customer files,
/// Document Studio files, settings, the keys that unlock the data), as one
/// password-encrypted file; and restores of such a file.
class BackupService {
  BackupService({
    required this.db,
    required this.dirs,
    required this.secure,
    required this.prefs,
    Future<String> Function()? appVersion,
  }) : _appVersion = appVersion ?? _platformVersion;

  static Future<String> _platformVersion() async {
    try {
      return (await PackageInfo.fromPlatform()).version;
    } catch (_) {
      return 'unknown';
    }
  }

  final AppDatabase db;
  final AppDirectories dirs;
  final SecureStorageService secure;
  final SharedPreferences prefs;
  final Future<String> Function() _appVersion;

  static const automaticToKeep = 7;

  // ----------------------------------------------------------------- make

  Future<Map<String, int>> counts() async {
    Future<int> n(String table) async =>
        (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle()).read<int>('n');
    return {
      'customers': await n('customer_records'),
      'applications': await n('customer_applications'),
      'bills': await n('customer_bills'),
      'payments': await n('customer_payments'),
      'documents': await n('documents'),
      'walletEntries': await n('wallet_entries'),
      'snippets': await n('snippets'),
    };
  }

  static String summarise(Map<String, int> c) => [
    '${c['customers'] ?? 0} customers',
    '${c['applications'] ?? 0} applications',
    '${c['bills'] ?? 0} bills',
    '${c['documents'] ?? 0} documents',
  ].join(', ');

  Iterable<(String, File)> _filesUnder(Directory dir, String prefix) sync* {
    if (!dir.existsSync()) return;
    for (final e in dir.listSync(recursive: true, followLinks: false)) {
      if (e is! File) continue;
      final rel = p.relative(e.path, from: dir.path).split(p.separator).join('/');
      if (p.basename(e.path).startsWith('.')) continue;
      yield ('$prefix/$rel', e);
    }
  }

  /// Makes a backup at [out]. The database is copied with `VACUUM INTO`
  /// (still encrypted with the database key, which goes into the encrypted
  /// part of the backup together with the customer-data key and the PIN).
  Future<BackupResult> create(
    File out, {
    required String password,
    required BackupDestination destination,
    bool automatic = false,
    void Function(int done, int total)? onProgress,
  }) async {
    final problem = backupPasswordProblem(password);
    if (problem != null) throw BackupError(problem);
    final work = Directory(p.join(dirs.support.path, 'backup_work'));
    if (work.existsSync()) await work.delete(recursive: true);
    await work.create(recursive: true);
    final snapshot = File(p.join(work.path, 'database.sqlite'));
    try {
      await db.customStatement('VACUUM INTO ?', [snapshot.path]);
      final sources = <String, File>{'database/database.sqlite': snapshot};
      for (final (path, file) in [
        ..._filesUnder(dirs.managedFiles, 'files/managed_files'),
        ..._filesUnder(dirs.customerFiles, 'files/customer_files'),
      ]) {
        sources[path] = file;
      }
      final secrets = <String, String>{
        if (databaseFileState(snapshot) == DatabaseFileState.encrypted)
          'dbKey': (await secure.read(SecureKeys.databaseKey))!,
        'dataKey': ?await secure.read(DataCipher.keyName),
        'pinHash': ?await secure.read(SecureKeys.pinHash),
        'pinSalt': ?await secure.read(SecureKeys.pinSalt),
      };
      final manifest = BackupManifest(
        createdAt: DateTime.now(),
        appVersion: await _appVersion(),
        schemaVersion: db.schemaVersion,
        counts: await counts(),
        files: [for (final e in sources.entries) BackupFile(e.key, await e.value.length())],
        secrets: secrets,
        settingsJson: prefs.getString(PrefKeys.appSettings),
        automatic: automatic,
      );
      await out.parent.create(recursive: true);
      final size = await writeBackup(
        out: out,
        password: password,
        manifest: manifest,
        sources: sources,
        onProgress: onProgress,
      );
      await _history('backup', destination, automatic, out.path, size, true, summarise(manifest.counts));
      if (automatic) await pruneAutomatic();
      return BackupResult(out, size, manifest);
    } catch (e) {
      await _history(
        'backup',
        destination,
        automatic,
        out.path,
        0,
        false,
        e is BackupError ? e.message : 'Backup failed: $e',
      );
      rethrow;
    } finally {
      if (work.existsSync()) await work.delete(recursive: true);
    }
  }

  /// Keeps the newest [automaticToKeep] automatic backups on this computer.
  Future<void> pruneAutomatic() async {
    final dir = dirs.backups;
    if (!dir.existsSync()) return;
    final auto =
        dir
            .listSync()
            .whereType<File>()
            .where((f) => p.basename(f.path).startsWith('CSCSmartDesk-auto-') && f.path.endsWith('.$backupExtension'))
            .toList()
          ..sort((a, b) => b.path.compareTo(a.path));
    for (final f in auto.skip(automaticToKeep)) {
      await f.delete();
    }
  }

  /// Backups saved on this computer, newest first.
  List<File> localBackups() {
    final dir = dirs.backups;
    if (!dir.existsSync()) return const [];
    return dir.listSync().whereType<File>().where((f) => f.path.endsWith('.$backupExtension')).toList()
      ..sort((a, b) => b.path.compareTo(a.path));
  }

  // -------------------------------------------------------------- restore

  /// Checks the password and stages the backup for the next start:
  /// unpacks it, checks the database opens and is sound, and keeps its keys
  /// in the credential store. Nothing current is touched until the app
  /// starts again (see applyPendingRestore).
  Future<BackupManifest> stageRestore(File file, String password, {void Function(int, int)? onProgress}) async {
    final m = await stageBackupForRestore(
      dirs: dirs,
      secure: secure,
      file: file,
      password: password,
      onProgress: onProgress,
    );
    await _history(
      'restore',
      BackupDestination.folder,
      false,
      file.path,
      await file.length(),
      true,
      'Staged: ${summarise(m.counts)} (backup of ${m.createdAt.toIso8601String().substring(0, 16).replaceAll('T', ' ')})',
    );
    return m;
  }

  bool get restorePending => dirs.restoreMarker.existsSync();

  Future<void> cancelStagedRestore() => cancelStagedRestoreIn(dirs, secure);

  // -------------------------------------------------------------- history

  Future<void> _history(
    String action,
    BackupDestination destination,
    bool automatic,
    String path,
    int size,
    bool ok,
    String message,
  ) => db
      .into(db.backupHistory)
      .insert(
        BackupHistoryCompanion.insert(
          at: DateTime.now(),
          action: action,
          destination: destination.name,
          automatic: Value(automatic),
          path: Value(path),
          sizeBytes: Value(size),
          ok: ok,
          message: Value(message),
        ),
      );

  Future<void> recordRestoreApplied(DateTime backupCreatedAt, String summary) =>
      _history('restored', BackupDestination.folder, false, '', 0, true, 'Restored: $summary');

  Stream<List<BackupHistoryRow>> watchHistory() =>
      (db.select(db.backupHistory)
            ..orderBy([(t) => OrderingTerm.desc(t.at), (t) => OrderingTerm.desc(t.id)])
            ..limit(100))
          .watch();

  Future<DateTime?> lastAutomatic() async {
    final row =
        await (db.select(db.backupHistory)
              ..where((t) => t.automatic.equals(true) & t.ok.equals(true) & t.action.equals('backup'))
              ..orderBy([(t) => OrderingTerm.desc(t.at)])
              ..limit(1))
            .getSingleOrNull();
    return row?.at;
  }
}

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    db: ref.watch(appDatabaseProvider),
    dirs: ref.watch(appDirectoriesProvider),
    secure: ref.watch(secureStorageProvider),
    prefs: ref.watch(sharedPreferencesProvider),
  ),
);

final backupHistoryProvider = StreamProvider<List<BackupHistoryRow>>(
  (ref) => ref.watch(backupServiceProvider).watchHistory(),
);

Future<void> cancelStagedRestoreIn(AppDirectories dirs, SecureStorageService secure) async {
  if (dirs.restoreStaging.existsSync()) await dirs.restoreStaging.delete(recursive: true);
  for (final k in [
    SecureKeys.restoreDataKey,
    SecureKeys.restoreDbKey,
    SecureKeys.restorePinHash,
    SecureKeys.restorePinSalt,
  ]) {
    await secure.delete(k);
  }
}

/// Checks the password and stages [file] for the next start: unpacks it,
/// checks the database opens and is sound, and keeps its keys in the
/// credential store. Nothing current is touched until applyPendingRestore
/// runs at start-up. Works without an open database (start-up recovery).
Future<BackupManifest> stageBackupForRestore({
  required AppDirectories dirs,
  required SecureStorageService secure,
  required File file,
  required String password,
  void Function(int, int)? onProgress,
}) async {
  final opened = await OpenedBackup.open(file, password);
  final m = opened.manifest;
  if (m.schemaVersion > AppDatabase.currentSchemaVersion) {
    throw const BackupError('This backup was made by a newer SmartDesk. Update SmartDesk first.');
  }
  await cancelStagedRestoreIn(dirs, secure);
  final staging = dirs.restoreStaging;
  await staging.create(recursive: true);
  try {
    await opened.extractTo(staging, onProgress: onProgress);
    final stagedDb = File(p.join(staging.path, 'database', 'database.sqlite'));
    final dbKey = m.secrets['dbKey'];
    final ok = switch (databaseFileState(stagedDb)) {
      DatabaseFileState.encrypted => dbKey != null && databaseOpensWith(stagedDb, dbKey),
      DatabaseFileState.plain => true,
      DatabaseFileState.missing => false,
    };
    if (!ok) throw const BackupError('The database in this backup cannot be opened.');
    Future<void> keep(String key, String? value) async => value == null ? secure.delete(key) : secure.write(key, value);
    await keep(SecureKeys.restoreDbKey, dbKey);
    await keep(SecureKeys.restoreDataKey, m.secrets['dataKey']);
    await keep(SecureKeys.restorePinHash, m.secrets['pinHash']);
    await keep(SecureKeys.restorePinSalt, m.secrets['pinSalt']);
    await dirs.restoreMarker.writeAsString(
      jsonEncode({
        'createdAt': m.createdAt.toUtc().toIso8601String(),
        'summary': BackupService.summarise(m.counts),
        'settings': m.settingsJson,
      }),
    );
    return m;
  } catch (_) {
    await cancelStagedRestoreIn(dirs, secure);
    rethrow;
  }
}
