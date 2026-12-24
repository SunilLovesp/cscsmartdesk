/// The standard bookmarks file (Netscape format) that Chrome, Edge,
/// Firefox and Safari import and export.
library;

import 'browser_url_policy.dart';
import 'models/bookmark.dart';

/// A bookmark or folder read from a file, with its contents.
class ImportedBookmark {
  ImportedBookmark.folder(this.title) : url = null, children = [];
  ImportedBookmark.link(this.title, Uri this.url) : children = const [];

  final String title;
  final Uri? url;
  final List<ImportedBookmark> children;
  bool get isFolder => url == null;

  int get linkCount => isFolder ? children.fold(0, (n, c) => n + c.linkCount) : 1;
}

String _decode(String s) => s
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&#x27;', "'")
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .trim();

String _encode(String s) =>
    s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

/// Reads a bookmarks file. Only web addresses are kept (bookmarklets,
/// `file:` and other links are skipped). Tolerant of the small differences
/// between browsers.
List<ImportedBookmark> parseBookmarkFile(String html) {
  final top = <ImportedBookmark>[];
  final stack = <List<ImportedBookmark>>[top];
  ImportedBookmark? pendingFolder;
  final token = RegExp(
    r'<H3[^>]*>(.*?)</H3>|<A\s+([^>]*)>(.*?)</A>|<DL[^>]*>|</DL>',
    caseSensitive: false,
    dotAll: true,
  );
  final href = RegExp(r'''HREF\s*=\s*("([^"]*)"|'([^']*)')''', caseSensitive: false);
  for (final m in token.allMatches(html)) {
    final text = m.group(0)!;
    final upper = text.toUpperCase();
    if (m.group(1) != null) {
      pendingFolder = ImportedBookmark.folder(_decode(m.group(1)!));
      stack.last.add(pendingFolder);
    } else if (m.group(2) != null) {
      final h = href.firstMatch(m.group(2)!);
      final raw = h == null ? null : _decode(h.group(2) ?? h.group(3) ?? '');
      final url = raw == null ? null : Uri.tryParse(raw);
      if (url != null && url.host.isNotEmpty && decideUrl(url, mainFrame: true) == UrlDecision.load) {
        stack.last.add(ImportedBookmark.link(_decode(m.group(3)!), url));
      }
    } else if (upper.startsWith('<DL')) {
      // The list that follows a folder heading holds its contents.
      if (pendingFolder != null) {
        stack.add(pendingFolder.children);
        pendingFolder = null;
      } else if (stack.length > 1 || top.isNotEmpty) {
        stack.add(stack.last);
      }
    } else if (upper.startsWith('</DL')) {
      if (stack.length > 1) stack.removeLast();
    }
  }
  return top;
}

/// Writes the bookmark trees as a bookmarks file. The bookmarks bar is the
/// folder other browsers recognise as their own bar.
String writeBookmarkFile(Map<BookmarkRoot, List<BookmarkNode>> tree, {required DateTime now}) {
  final out = StringBuffer()
    ..writeln('<!DOCTYPE NETSCAPE-Bookmark-file-1>')
    ..writeln('<!-- Exported from CSC SmartDesk Smart Browser. -->')
    ..writeln('<META HTTP-EQUIV="Content-Type" CONTENT="text/html; charset=UTF-8">')
    ..writeln('<TITLE>Bookmarks</TITLE>')
    ..writeln('<H1>Bookmarks</H1>')
    ..writeln('<DL><p>');
  final stamp = now.millisecondsSinceEpoch ~/ 1000;
  void nodes(List<BookmarkNode> list, String indent) {
    for (final n in list) {
      final b = n.bookmark;
      if (b.isFolder) {
        out
          ..writeln('$indent<DT><H3 ADD_DATE="$stamp">${_encode(b.displayTitle)}</H3>')
          ..writeln('$indent<DL><p>');
        nodes(n.children, '$indent    ');
        out.writeln('$indent</DL><p>');
      } else if (b.url != null) {
        out.writeln(
          '$indent<DT><A HREF="${_encode(b.url.toString())}" '
          'ADD_DATE="${b.createdAt.millisecondsSinceEpoch ~/ 1000}">${_encode(b.displayTitle)}</A>',
        );
      }
    }
  }

  for (final root in BookmarkRoot.values) {
    out
      ..writeln(
        '    <DT><H3 ADD_DATE="$stamp"${root == BookmarkRoot.bar ? ' PERSONAL_TOOLBAR_FOLDER="true"' : ''}>'
        '${root.label}</H3>',
      )
      ..writeln('    <DL><p>');
    nodes(tree[root] ?? const [], '        ');
    out.writeln('    </DL><p>');
  }
  out.writeln('</DL><p>');
  return out.toString();
}
