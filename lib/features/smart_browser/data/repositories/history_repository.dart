import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../database/app_database.dart';
import '../../domain/models/browser_history.dart';
import 'browser_settings_repository.dart';

/// Where visits are recorded. A fake in tests.
abstract interface class HistoryStore {
  /// Records a visit to [url] (already made safe with historySafeUrl). A
  /// visit to the same page as the latest one updates it instead.
  Future<void> record(Uri url, String title, DateTime at);

  /// The page's title arrived after the visit was recorded.
  Future<void> updateTitle(Uri url, String title);
}

/// Browsing history in the encrypted database.
class HistoryRepository implements HistoryStore {
  HistoryRepository(this._db);
  final AppDatabase _db;

  $BrowserHistoryTable get _t => _db.browserHistory;

  static HistoryEntry _toEntry(BrowserHistoryRow r) =>
      HistoryEntry(id: r.id, url: Uri.parse(r.url), title: r.title, visitedAt: r.visitedAt);

  Future<BrowserHistoryRow?> _latest() =>
      (_db.select(_t)
            ..orderBy([(t) => OrderingTerm.desc(t.visitedAt), (t) => OrderingTerm.desc(t.id)])
            ..limit(1))
          .getSingleOrNull();

  @override
  Future<void> record(Uri url, String title, DateTime at) async {
    final latest = await _latest();
    if (latest != null && latest.url == url.toString()) {
      await (_db.update(_t)..where((t) => t.id.equals(latest.id))).write(
        BrowserHistoryCompanion(visitedAt: Value(at), title: title.isEmpty ? const Value.absent() : Value(title)),
      );
      return;
    }
    await _db.into(_t).insert(BrowserHistoryCompanion.insert(url: url.toString(), title: Value(title), visitedAt: at));
  }

  @override
  Future<void> updateTitle(Uri url, String title) async {
    if (title.trim().isEmpty) return;
    final latest = await _latest();
    if (latest != null && latest.url == url.toString()) {
      await (_db.update(_t)..where((t) => t.id.equals(latest.id))).write(BrowserHistoryCompanion(title: Value(title)));
    }
  }

  /// Newest first; [query] matches the title or the address.
  Stream<List<HistoryEntry>> watch({String query = '', int limit = 2000}) {
    final q = _db.select(_t)
      ..orderBy([(t) => OrderingTerm.desc(t.visitedAt), (t) => OrderingTerm.desc(t.id)])
      ..limit(limit);
    final text = query.trim();
    if (text.isNotEmpty) {
      final like = '%${text.replaceAll('%', r'\%').replaceAll('_', r'\_')}%';
      q.where((t) => t.title.like(like) | t.url.like(like));
    }
    return q.watch().map((rows) => rows.map(_toEntry).toList());
  }

  Future<void> delete(int id) => (_db.delete(_t)..where((t) => t.id.equals(id))).go();

  Future<int> clear() => _db.delete(_t).go();

  /// Removes visits older than [retention] (all of them when history is off).
  Future<int> prune(HistoryRetention retention, {DateTime? now}) {
    if (retention == HistoryRetention.off) return clear();
    final cutoff = (now ?? DateTime.now()).subtract(Duration(days: retention.days));
    return (_db.delete(_t)..where((t) => t.visitedAt.isSmallerThanValue(cutoff))).go();
  }
}

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => HistoryRepository(ref.watch(appDatabaseProvider)),
);

/// Where the tabs record visits (the database; a fake in tests).
final historyStoreProvider = Provider<HistoryStore>((ref) => ref.watch(historyRepositoryProvider));

/// Trims history to the chosen period: when SmartDesk starts and whenever
/// the setting changes. Watched by the app shell.
final historyMaintenanceProvider = Provider<void>((ref) {
  final retention = ref.watch(browserSettingsProvider.select((s) => s.historyRetention));
  Future.microtask(() async {
    try {
      final removed = await ref.read(historyRepositoryProvider).prune(retention);
      if (removed > 0) _log.info('Removed $removed old history entries');
    } catch (e, st) {
      _log.warning('Could not trim history', e, st);
    }
  });
});

final _log = Logger('BrowserHistory');
