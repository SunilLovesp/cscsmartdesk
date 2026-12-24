import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../database/app_database.dart';
import '../../domain/bookmark_file.dart';
import '../../domain/models/bookmark.dart';

/// Bookmarks and folders in the encrypted database.
class BookmarksRepository {
  BookmarksRepository(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  $BrowserBookmarksTable get _t => _db.browserBookmarks;

  Stream<List<Bookmark>> watchAll() => _db.select(_t).watch().map((rows) => rows.map(_toBookmark).toList());

  Future<List<Bookmark>> all() async => (await _db.select(_t).get()).map(_toBookmark).toList();

  static Bookmark _toBookmark(BrowserBookmarkRow r) => Bookmark(
    id: r.id,
    title: r.title,
    url: r.isFolder ? null : Uri.tryParse(r.url),
    parentId: r.parentId,
    root: BookmarkRoot.parse(r.root),
    isFolder: r.isFolder,
    position: r.position,
    createdAt: r.createdAt,
  );

  Future<int> _nextPosition(String? parentId, BookmarkRoot root) async {
    final max = _t.position.max();
    final q = _db.selectOnly(_t)..addColumns([max]);
    q.where(parentId == null ? _t.parentId.isNull() & _t.root.equals(root.name) : _t.parentId.equals(parentId));
    return ((await q.getSingle()).read(max) ?? -1) + 1;
  }

  /// Adds a bookmark at the end of [parentId] (or [root]). Returns its id.
  Future<String> add({
    required String title,
    required Uri url,
    String? parentId,
    BookmarkRoot root = BookmarkRoot.bar,
  }) async {
    final id = _uuid.v4();
    await _db
        .into(_t)
        .insert(
          BrowserBookmarksCompanion.insert(
            id: id,
            title: title,
            url: Value(url.toString()),
            parentId: Value(parentId),
            root: Value(root.name),
            position: Value(await _nextPosition(parentId, root)),
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Future<String> addFolder({required String title, String? parentId, BookmarkRoot root = BookmarkRoot.bar}) async {
    final id = _uuid.v4();
    await _db
        .into(_t)
        .insert(
          BrowserBookmarksCompanion.insert(
            id: id,
            title: title,
            isFolder: const Value(true),
            parentId: Value(parentId),
            root: Value(root.name),
            position: Value(await _nextPosition(parentId, root)),
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  /// Renames, changes the address, or moves (to the end of the new place).
  Future<void> update(
    String id, {
    String? title,
    Uri? url,
    String? parentId,
    BookmarkRoot? root,
    bool move = false,
  }) async {
    final row = await (_db.select(_t)..where((t) => t.id.equals(id))).getSingle();
    final targetRoot = root ?? BookmarkRoot.parse(row.root);
    if (move && parentId != null && await _isInside(parentId, id)) {
      throw ArgumentError('A folder cannot go inside itself');
    }
    await (_db.update(_t)..where((t) => t.id.equals(id))).write(
      BrowserBookmarksCompanion(
        title: title == null ? const Value.absent() : Value(title),
        url: url == null ? const Value.absent() : Value(url.toString()),
        parentId: move ? Value(parentId) : const Value.absent(),
        root: move ? Value(targetRoot.name) : const Value.absent(),
        position: move ? Value(await _nextPosition(parentId, targetRoot)) : const Value.absent(),
      ),
    );
  }

  /// True if [folderId] is [id] or inside it.
  Future<bool> _isInside(String folderId, String id) async {
    String? current = folderId;
    final seen = <String>{};
    while (current != null && seen.add(current)) {
      if (current == id) return true;
      final row = await (_db.select(_t)..where((t) => t.id.equals(current!))).getSingleOrNull();
      current = row?.parentId;
    }
    return false;
  }

  /// Deletes a bookmark, or a folder with everything in it.
  Future<void> delete(String id) => (_db.delete(_t)..where((t) => t.id.equals(id))).go();

  /// Removes every bookmark of [url] (the ☆ toggled off).
  Future<void> deleteUrl(Uri url) => (_db.delete(_t)..where((t) => t.url.equals(url.toString()))).go();

  /// Adds what a bookmarks file holds into a new folder in Other bookmarks
  /// (nothing existing is changed). Returns how many bookmarks came in.
  Future<int> import(List<ImportedBookmark> items, {required String folderTitle}) => _db.transaction(() async {
    final folder = await addFolder(title: folderTitle, root: BookmarkRoot.other);
    var count = 0;
    Future<void> put(List<ImportedBookmark> list, String parent) async {
      for (final item in list) {
        if (item.isFolder) {
          final sub = await addFolder(title: item.title, parentId: parent, root: BookmarkRoot.other);
          await put(item.children, sub);
        } else {
          await add(title: item.title, url: item.url!, parentId: parent, root: BookmarkRoot.other);
          count++;
        }
      }
    }

    await put(items, folder);
    return count;
  });
}

final bookmarksRepositoryProvider = Provider<BookmarksRepository>(
  (ref) => BookmarksRepository(ref.watch(appDatabaseProvider)),
);

final bookmarksProvider = StreamProvider<List<Bookmark>>((ref) => ref.watch(bookmarksRepositoryProvider).watchAll());
