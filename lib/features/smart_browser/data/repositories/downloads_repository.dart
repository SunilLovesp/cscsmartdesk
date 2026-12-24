import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../database/app_database.dart';
import '../../domain/models/browser_download.dart';
import '../../domain/models/browser_history.dart';

/// Finished, failed and stopped downloads, kept for the downloads list.
abstract interface class DownloadsStore {
  Future<void> save(BrowserDownload d);
}

class DownloadsRepository implements DownloadsStore {
  DownloadsRepository(this._db);
  final AppDatabase _db;

  $BrowserDownloadsTable get _t => _db.browserDownloads;

  @override
  Future<void> save(BrowserDownload d) => _db
      .into(_t)
      .insertOnConflictUpdate(
        BrowserDownloadsCompanion.insert(
          id: d.id,
          fileName: d.fileName,
          // Without secrets; nothing for files the page made itself.
          url: Value(historySafeUrl(d.url)?.toString() ?? ''),
          savedPath: Value(d.savedPath),
          sizeBytes: Value(d.received),
          status: d.status.name,
          studio: Value(d.studio?.name),
          documentId: Value(d.documentId),
          error: Value(d.error),
          startedAt: d.startedAt,
        ),
      );

  /// Newest first.
  Stream<List<BrowserDownload>> watch({int limit = 300}) =>
      (_db.select(_t)
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
            ..limit(limit))
          .watch()
          .map((rows) => rows.map(_toDownload).toList());

  static BrowserDownload _toDownload(BrowserDownloadRow r) {
    final status = DownloadStatus.values.asNameMap()[r.status] ?? DownloadStatus.failed;
    return BrowserDownload(
      id: r.id,
      fileName: r.fileName,
      url: Uri.tryParse(r.url) ?? Uri(),
      startedAt: r.startedAt,
      // A download that was running when SmartDesk closed did not finish.
      status: status == DownloadStatus.running || status == DownloadStatus.paused ? DownloadStatus.failed : status,
      received: r.sizeBytes,
      total: r.sizeBytes > 0 ? r.sizeBytes : null,
      savedPath: r.savedPath,
      studio: r.studio == null ? null : StudioResult.values.asNameMap()[r.studio],
      documentId: r.documentId,
      error: status == DownloadStatus.running || status == DownloadStatus.paused
          ? 'Interrupted when SmartDesk closed'
          : r.error,
    );
  }

  /// Removes an entry from the list (the file stays).
  Future<void> delete(String id) => (_db.delete(_t)..where((t) => t.id.equals(id))).go();

  /// Empties the list (the files stay).
  Future<int> clear() => _db.delete(_t).go();
}

final downloadsRepositoryProvider = Provider<DownloadsRepository>(
  (ref) => DownloadsRepository(ref.watch(appDatabaseProvider)),
);

/// Where finished downloads are kept (the database; a fake in tests).
final downloadsStoreProvider = Provider<DownloadsStore>((ref) => ref.watch(downloadsRepositoryProvider));

/// Past downloads from the database, newest first.
final downloadHistoryProvider = StreamProvider<List<BrowserDownload>>(
  (ref) => ref.watch(downloadsRepositoryProvider).watch(),
);
