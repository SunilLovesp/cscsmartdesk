import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../database/app_database.dart';

/// A tab as saved for the next start.
typedef SavedTab = ({String id, String url, String title, bool active});

/// Where the open tabs are kept between runs. A fake in tests.
abstract interface class BrowserSessionStore {
  Future<List<SavedTab>> load();

  /// Replaces what was saved with [tabs] (in tab-strip order).
  Future<void> save(List<SavedTab> tabs);
}

/// The open tabs in the encrypted database (browser_session_tabs).
class DriftBrowserSessionStore implements BrowserSessionStore {
  DriftBrowserSessionStore(this._db);
  final AppDatabase _db;

  @override
  Future<List<SavedTab>> load() async {
    final rows = await (_db.select(_db.browserSessionTabs)..orderBy([(t) => OrderingTerm.asc(t.position)])).get();
    return [for (final r in rows) (id: r.id, url: r.url, title: r.title, active: r.active)];
  }

  @override
  Future<void> save(List<SavedTab> tabs) => _db.transaction(() async {
    await _db.delete(_db.browserSessionTabs).go();
    await _db.batch(
      (b) => b.insertAll(_db.browserSessionTabs, [
        for (final (i, t) in tabs.indexed)
          BrowserSessionTabsCompanion.insert(
            id: t.id,
            position: i,
            url: t.url,
            title: Value(t.title),
            active: Value(t.active),
          ),
      ]),
    );
  });
}

final browserSessionStoreProvider = Provider<BrowserSessionStore>(
  (ref) => DriftBrowserSessionStore(ref.watch(appDatabaseProvider)),
);
