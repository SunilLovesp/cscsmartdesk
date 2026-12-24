import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_messenger.dart';
import '../../data/repositories/bookmarks_repository.dart';
import '../../data/repositories/browser_settings_repository.dart';
import '../../domain/address_input.dart';
import '../../domain/browser_url_policy.dart';
import '../../domain/models/bookmark.dart';
import '../providers/browser_tabs_provider.dart';

/// Bookmarks of [url], if any.
List<Bookmark> bookmarksOf(List<Bookmark> all, Uri url) => [
  for (final b in all)
    if (!b.isFolder && b.url == url) b,
];

/// Bookmarks the page in front (☆ / ⌘D): adds it to the bookmarks bar, or
/// opens its bookmark for editing if it is already bookmarked.
Future<void> bookmarkCurrentPage(BuildContext context, WidgetRef ref) async {
  final tab = ref.read(browserProvider);
  if (decideUrl(tab.url, mainFrame: true) != UrlDecision.load || tab.url.host.isEmpty) {
    showAppMessage('Only web pages can be bookmarked.');
    return;
  }
  final repo = ref.read(bookmarksRepositoryProvider);
  final existing = bookmarksOf(await repo.all(), tab.url);
  if (existing.isNotEmpty) {
    if (context.mounted) await showBookmarkEditor(context, ref, existing.first);
    return;
  }
  await repo.add(title: tab.displayTitle, url: tab.url);
  showAppMessage('Bookmarked "${tab.displayTitle}" on the bookmarks bar');
}

/// Edit a bookmark (name, address, folder) or a folder (name); delete.
Future<void> showBookmarkEditor(BuildContext context, WidgetRef ref, Bookmark b) async {
  final all = await ref.read(bookmarksRepositoryProvider).all();
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (_) => _BookmarkEditor(
      bookmark: b,
      folders: [
        for (final f in all)
          if (f.isFolder && f.id != b.id) f,
      ],
    ),
  );
}

/// Folder choices: the two roots, then each folder.
typedef _Place = ({BookmarkRoot root, String? folderId, String label});

class _BookmarkEditor extends ConsumerStatefulWidget {
  const _BookmarkEditor({required this.bookmark, required this.folders});
  final Bookmark bookmark;
  final List<Bookmark> folders;

  @override
  ConsumerState<_BookmarkEditor> createState() => _BookmarkEditorState();
}

class _BookmarkEditorState extends ConsumerState<_BookmarkEditor> {
  late final _title = TextEditingController(text: widget.bookmark.title);
  late final _url = TextEditingController(text: widget.bookmark.url?.toString() ?? '');
  late String _place = _key(widget.bookmark.root, widget.bookmark.parentId);
  String? _error;

  static String _key(BookmarkRoot root, String? folder) => folder ?? 'root:${root.name}';

  List<_Place> get _places => [
    for (final r in BookmarkRoot.values) (root: r, folderId: null, label: r.label),
    for (final f in widget.folders) (root: f.root, folderId: f.id, label: '    ${f.displayTitle}'),
  ];

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final b = widget.bookmark;
    Uri? url;
    if (!b.isFolder) {
      url = parseWebAddress(_url.text);
      if (url == null) {
        setState(() => _error = 'Enter a web address, for example saralharyana.gov.in');
        return;
      }
    }
    final place = _places.firstWhere((p) => _key(p.root, p.folderId) == _place);
    try {
      await ref
          .read(bookmarksRepositoryProvider)
          .update(
            b.id,
            title: _title.text.trim(),
            url: url,
            parentId: place.folderId,
            root: place.root,
            move: _place != _key(b.root, b.parentId),
          );
      if (mounted) Navigator.pop(context);
    } on ArgumentError {
      setState(() => _error = 'A folder cannot go inside itself.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.bookmark;
    return AlertDialog(
      title: Text(b.isFolder ? 'Edit folder' : 'Edit bookmark'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            if (!b.isFolder) ...[
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _url,
                decoration: InputDecoration(labelText: 'Address', errorText: _error),
                keyboardType: TextInputType.url,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _place,
              decoration: const InputDecoration(labelText: 'Folder'),
              items: [
                for (final p in _places)
                  DropdownMenuItem(
                    value: _key(p.root, p.folderId),
                    child: Text(p.label, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _place = v ?? _place),
            ),
            if (b.isFolder && _error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await ref.read(bookmarksRepositoryProvider).delete(b.id);
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(b.isFolder ? 'Delete folder' : 'Remove bookmark'),
        ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

/// ☆ in the address bar: filled when the page is bookmarked.
class BookmarkStar extends ConsumerWidget {
  const BookmarkStar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(browserProvider.select((t) => t.url));
    if (decideUrl(url, mainFrame: true) != UrlDecision.load || url.host.isEmpty) return const SizedBox.shrink();
    final all = ref.watch(bookmarksProvider).value ?? const <Bookmark>[];
    final marked = bookmarksOf(all, url).isNotEmpty;
    final mac = ref.watch(appPlatformProvider).isMacOS;
    return IconButton(
      tooltip: '${marked ? 'Edit bookmark' : 'Bookmark this page'} (${mac ? '⌘D' : 'Ctrl+D'})',
      visualDensity: VisualDensity.compact,
      iconSize: 18,
      onPressed: () => bookmarkCurrentPage(context, ref),
      icon: Icon(
        marked ? Icons.star_rounded : Icons.star_border_rounded,
        color: marked ? Colors.amber.shade700 : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// The bookmarks bar under the toolbar: bookmarks open in the tab in
/// front (⌘/Ctrl-click: a new tab); folders open as menus.
class BookmarkBar extends ConsumerWidget {
  const BookmarkBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(browserSettingsProvider.select((s) => s.showBookmarksBar))) return const SizedBox.shrink();
    final all = ref.watch(bookmarksProvider).value ?? const <Bookmark>[];
    final bar = bookmarkTree(all)[BookmarkRoot.bar] ?? const [];
    final theme = Theme.of(context);
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5))),
      ),
      child: bar.isEmpty
          ? Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                child: Text(
                  'For quick access, bookmark pages with ☆ in the address bar. They appear here.',
                  style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.muted),
                ),
              ),
            )
          : ListView(
              scrollDirection: Axis.horizontal,
              children: [for (final n in bar) _BarItem(node: n)],
            ),
    );
  }
}

class _BarItem extends ConsumerWidget {
  const _BarItem({required this.node});
  final BookmarkNode node;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = node.bookmark;
    final style = Theme.of(context).textTheme.bodySmall;
    if (b.isFolder) {
      return MenuAnchor(
        menuChildren: node.children.isEmpty
            ? [const MenuItemButton(child: Text('(empty)'))]
            : [for (final c in node.children) _menuEntry(context, ref, c)],
        builder: (context, menu, _) => TextButton.icon(
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          onLongPress: () => showBookmarkEditor(context, ref, b),
          icon: const Icon(Icons.folder_outlined, size: 16),
          label: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(b.displayTitle, overflow: TextOverflow.ellipsis, style: style),
          ),
        ),
      );
    }
    return GestureDetector(
      onSecondaryTap: () => showBookmarkEditor(context, ref, b),
      child: Tooltip(
        message: '${b.displayTitle}\n${b.url}',
        waitDuration: const Duration(milliseconds: 600),
        child: TextButton.icon(
          onPressed: () => openBookmark(ref, b),
          icon: const Icon(Icons.public_rounded, size: 14),
          label: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(b.displayTitle, overflow: TextOverflow.ellipsis, style: style),
          ),
        ),
      ),
    );
  }
}

Widget _menuEntry(BuildContext context, WidgetRef ref, BookmarkNode n) {
  final b = n.bookmark;
  if (b.isFolder) {
    return SubmenuButton(
      leadingIcon: const Icon(Icons.folder_outlined, size: 16),
      menuChildren: n.children.isEmpty
          ? [const MenuItemButton(child: Text('(empty)'))]
          : [for (final c in n.children) _menuEntry(context, ref, c)],
      child: Text(b.displayTitle),
    );
  }
  return MenuItemButton(
    leadingIcon: const Icon(Icons.public_rounded, size: 16),
    onPressed: () => openBookmark(ref, b),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Text(b.displayTitle, overflow: TextOverflow.ellipsis),
    ),
  );
}

/// Opens a bookmark: in the tab in front, or a new tab when ⌘ (macOS) /
/// Ctrl (Windows) is held.
void openBookmark(WidgetRef ref, Bookmark b, {bool? newTab}) {
  final url = b.url;
  if (url == null) return;
  final keys = HardwareKeyboard.instance;
  final inNewTab = newTab ?? (keys.isMetaPressed || keys.isControlPressed);
  final tabs = ref.read(browserTabsProvider.notifier);
  if (inNewTab) {
    tabs.newTab(url: url);
  } else {
    tabs.openHere(url);
  }
}
