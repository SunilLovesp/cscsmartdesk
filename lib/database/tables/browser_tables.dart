import 'package:drift/drift.dart';

/// Smart Browser tabs that were open when SmartDesk last ran (v13), so they
/// come back at the next start. Web addresses and page titles only; private
/// tabs are never stored. Lives in the encrypted database.
@DataClassName('BrowserSessionTab')
class BrowserSessionTabs extends Table {
  TextColumn get id => text()();

  /// Order in the tab strip, from 0.
  IntColumn get position => integer()();
  TextColumn get url => text()();
  TextColumn get title => text().withDefault(const Constant(''))();

  /// The tab that was in front.
  BoolColumn get active => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Smart Browser bookmarks and their folders (v14). Each sits in a folder
/// ([parentId]) or at the top of the bookmarks bar / other bookmarks
/// ([root]).
@DataClassName('BrowserBookmarkRow')
class BrowserBookmarks extends Table {
  TextColumn get id => text()();

  /// The folder it is in, or null at the top of [root].
  TextColumn get parentId => text().nullable().references(BrowserBookmarks, #id, onDelete: KeyAction.cascade)();

  /// 'bar' (shown under the toolbar) or 'other'.
  TextColumn get root => text().withDefault(const Constant('bar'))();
  BoolColumn get isFolder => boolean().withDefault(const Constant(false))();
  TextColumn get title => text()();

  /// Empty for folders.
  TextColumn get url => text().withDefault(const Constant(''))();
  IntColumn get position => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Pages visited in the Smart Browser (v14), kept for the chosen number of
/// days. Addresses are stored without anything that looks like a password,
/// OTP, token or ID number (see historySafeUrl); private tabs are never
/// recorded.
@DataClassName('BrowserHistoryRow')
@TableIndex(name: 'browser_history_visited', columns: {#visitedAt})
@TableIndex(name: 'browser_history_url', columns: {#url})
class BrowserHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get url => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  DateTimeColumn get visitedAt => dateTime()();
}

/// Files downloaded in the Smart Browser (v15), for the downloads list.
/// The address is stored without secrets (see historySafeUrl); deleting an
/// entry never deletes the file.
@DataClassName('BrowserDownloadRow')
@TableIndex(name: 'browser_downloads_started', columns: {#startedAt})
class BrowserDownloads extends Table {
  TextColumn get id => text()();
  TextColumn get fileName => text()();

  /// Where it came from (empty for files the page made itself).
  TextColumn get url => text().withDefault(const Constant(''))();
  TextColumn get savedPath => text().nullable()();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();

  /// DownloadStatus.name.
  TextColumn get status => text()();

  /// StudioResult.name, when finished.
  TextColumn get studio => text().nullable()();
  TextColumn get documentId => text().nullable()();
  TextColumn get error => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
