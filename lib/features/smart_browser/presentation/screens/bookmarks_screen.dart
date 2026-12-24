import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_messenger.dart';
import '../../data/repositories/bookmarks_repository.dart';
import '../../domain/bookmark_file.dart';
import '../../domain/models/bookmark.dart';
import '../providers/browser_tabs_provider.dart';
import '../widgets/bookmark_bar.dart';

/// The Bookmarks page (a SmartDesk tab): folders, search, edit, delete,
/// new folder, import from and export to other browsers.
class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  var _query = '';

  Future<void> _newFolder() async {
    final name = TextEditingController();
    var root = BookmarkRoot.bar;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('New folder'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Folder name'),
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<BookmarkRoot>(
                segments: [for (final r in BookmarkRoot.values) ButtonSegment(value: r, label: Text(r.label))],
                selected: {root},
                onSelectionChanged: (s) => setState(() => root = s.first),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Create')),
          ],
        ),
      ),
    );
    final title = name.text.trim();
    name.dispose();
    if (ok == true && title.isNotEmpty) await ref.read(bookmarksRepositoryProvider).addFolder(title: title, root: root);
  }

  Future<void> _import() async {
    final picked = await FilePicker.pickFiles(
      dialogTitle: 'Choose a bookmarks file exported from Chrome, Edge, Firefox or Safari',
      type: FileType.custom,
      allowedExtensions: const ['html', 'htm'],
    );
    final path = picked.isEmpty ? null : picked.first.path;
    if (path == null) return;
    try {
      final items = parseBookmarkFile(await File(path).readAsString());
      final count = items.fold(0, (n, i) => n + i.linkCount);
      if (count == 0) {
        showAppMessage('No web bookmarks found in that file.', error: true);
        return;
      }
      final loc = mounted ? MaterialLocalizations.of(context) : null;
      final folder = 'Imported ${loc?.formatMediumDate(DateTime.now()) ?? ''}'.trim();
      await ref.read(bookmarksRepositoryProvider).import(items, folderTitle: folder);
      showAppMessage('Imported $count ${count == 1 ? 'bookmark' : 'bookmarks'} into "$folder" (Other bookmarks)');
    } catch (e) {
      showAppMessage('That file could not be read as bookmarks.', error: true);
    }
  }

  Future<void> _export() async {
    final all = await ref.read(bookmarksRepositoryProvider).all();
    if (all.where((b) => !b.isFolder).isEmpty) {
      showAppMessage('There are no bookmarks to export yet.');
      return;
    }
    final html = writeBookmarkFile(bookmarkTree(all), now: DateTime.now());
    final saved = await FilePicker.saveFile(
      dialogTitle: 'Export bookmarks',
      fileName: 'SmartDesk bookmarks.html',
      bytes: Uint8List.fromList(utf8.encode(html)),
      mimeType: 'text/html',
    );
    if (saved != null) showAppMessage('Bookmarks exported. Other browsers can import this file.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = ref.watch(bookmarksProvider);
    return Material(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.md),
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Bookmarks', style: theme.textTheme.headlineSmall),
                SizedBox(
                  width: 320,
                  child: TextField(
                    decoration: const InputDecoration(
                      isDense: true,
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Search bookmarks',
                    ),
                    onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _newFolder,
                  icon: const Icon(Icons.create_new_folder_outlined),
                  label: const Text('New folder'),
                ),
                OutlinedButton.icon(
                  onPressed: _import,
                  icon: const Icon(Icons.file_download_outlined),
                  label: const Text('Import'),
                ),
                OutlinedButton.icon(
                  onPressed: _export,
                  icon: const Icon(Icons.file_upload_outlined),
                  label: const Text('Export'),
                ),
              ],
            ),
          ),
          Expanded(
            child: switch (all) {
              AsyncData(value: final list) => _query.isEmpty ? _tree(list) : _results(list),
              AsyncError(:final error) => Center(child: Text('Bookmarks could not be read: $error')),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }

  Widget _tree(List<Bookmark> list) {
    final tree = bookmarkTree(list);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      children: [
        for (final root in BookmarkRoot.values) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.lg, 0, AppSpacing.xs),
            child: Text(root.label, style: Theme.of(context).textTheme.titleSmall),
          ),
          if ((tree[root] ?? const []).isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(
                root == BookmarkRoot.bar ? 'Bookmark pages with ☆ in the address bar.' : 'Nothing here yet.',
                style: TextStyle(color: context.appColors.muted),
              ),
            ),
          for (final n in tree[root] ?? const <BookmarkNode>[]) _NodeTile(node: n, depth: 0),
        ],
      ],
    );
  }

  Widget _results(List<Bookmark> list) {
    final found = [
      for (final b in list)
        if (!b.isFolder &&
            (b.title.toLowerCase().contains(_query) || (b.url?.toString().toLowerCase().contains(_query) ?? false)))
          b,
    ];
    if (found.isEmpty) return Center(child: Text('No bookmarks match "$_query".'));
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      children: [for (final b in found) _NodeTile(node: BookmarkNode(b), depth: 0)],
    );
  }
}

class _NodeTile extends ConsumerWidget {
  const _NodeTile({required this.node, required this.depth});
  final BookmarkNode node;
  final int depth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = node.bookmark;
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!b.isFolder)
          IconButton(
            tooltip: 'Open in a new tab',
            onPressed: () => openBookmark(ref, b, newTab: true),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
          ),
        IconButton(
          tooltip: 'Edit',
          onPressed: () => showBookmarkEditor(context, ref, b),
          icon: const Icon(Icons.edit_outlined, size: 18),
        ),
        IconButton(
          tooltip: b.isFolder ? 'Delete folder and its bookmarks' : 'Delete',
          onPressed: () => ref.read(bookmarksRepositoryProvider).delete(b.id),
          icon: const Icon(Icons.delete_outline, size: 18),
        ),
      ],
    );
    final indent = EdgeInsets.only(left: depth * 20.0);
    if (b.isFolder) {
      return Padding(
        padding: indent,
        child: ExpansionTile(
          dense: true,
          leading: const Icon(Icons.folder_outlined),
          title: Text(b.displayTitle),
          subtitle: Text('${node.children.length} ${node.children.length == 1 ? 'item' : 'items'}'),
          trailing: actions,
          shape: const Border(),
          children: [for (final c in node.children) _NodeTile(node: c, depth: depth + 1)],
        ),
      );
    }
    return Padding(
      padding: indent,
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.public_rounded),
        title: Text(b.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(b.url.toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: () => ref.read(browserTabsProvider.notifier).openHere(b.url!),
        trailing: actions,
      ),
    );
  }
}
