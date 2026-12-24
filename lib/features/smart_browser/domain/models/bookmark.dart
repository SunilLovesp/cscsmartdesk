import 'package:flutter/foundation.dart';

/// Where a top-level bookmark lives.
enum BookmarkRoot {
  /// Shown under the toolbar.
  bar('Bookmarks bar'),

  /// Only in the Bookmarks page and menus.
  other('Other bookmarks');

  const BookmarkRoot(this.label);
  final String label;

  static BookmarkRoot parse(String s) => s == 'other' ? other : bar;
}

/// A bookmark or a folder of bookmarks.
@immutable
class Bookmark {
  const Bookmark({
    required this.id,
    required this.title,
    required this.createdAt,
    this.url,
    this.parentId,
    this.root = BookmarkRoot.bar,
    this.isFolder = false,
    this.position = 0,
  });

  final String id;
  final String title;

  /// Null for folders.
  final Uri? url;

  /// The folder it is in; null at the top of [root].
  final String? parentId;
  final BookmarkRoot root;
  final bool isFolder;
  final int position;
  final DateTime createdAt;

  String get displayTitle {
    final t = title.trim();
    if (t.isNotEmpty) return t;
    return url?.host ?? 'Untitled';
  }
}

/// A node of the bookmark tree (folders with their contents).
@immutable
class BookmarkNode {
  const BookmarkNode(this.bookmark, [this.children = const []]);
  final Bookmark bookmark;
  final List<BookmarkNode> children;
}

/// Bookmarks arranged as trees under each root, in position order.
Map<BookmarkRoot, List<BookmarkNode>> bookmarkTree(List<Bookmark> all) {
  final byParent = <String?, List<Bookmark>>{};
  for (final b in all) {
    (byParent[b.parentId] ??= []).add(b);
  }
  for (final list in byParent.values) {
    list.sort(
      (a, b) => a.position != b.position ? a.position.compareTo(b.position) : a.createdAt.compareTo(b.createdAt),
    );
  }
  List<BookmarkNode> build(String? parent, Set<String> seen) => [
    for (final b in byParent[parent] ?? const <Bookmark>[])
      if (seen.add(b.id)) BookmarkNode(b, b.isFolder ? build(b.id, seen) : const []),
  ];
  final seen = <String>{};
  final top = build(null, seen);
  return {for (final r in BookmarkRoot.values) r: top.where((n) => n.bookmark.root == r).toList()};
}
