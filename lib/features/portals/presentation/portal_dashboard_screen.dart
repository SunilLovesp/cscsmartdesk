import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../data/portal_repository.dart';
import '../domain/portal.dart';
import 'portal_editor.dart';

/// What the left-hand list shows.
sealed class _View {
  const _View();
}

class _Home extends _View {
  const _Home();
}

class _Favorites extends _View {
  const _Favorites();
}

class _Recent extends _View {
  const _Recent();
}

class _Category extends _View {
  const _Category(this.category);
  final PortalCategory category;

  @override
  bool operator ==(Object other) => other is _Category && other.category == category;

  @override
  int get hashCode => category.hashCode;
}

/// Portal launcher: one click opens an official portal in the default
/// browser. SmartDesk does not sign in to, fill or automate portals.
class PortalDashboardScreen extends ConsumerStatefulWidget {
  const PortalDashboardScreen({super.key});

  @override
  ConsumerState<PortalDashboardScreen> createState() => _PortalDashboardScreenState();
}

class _PortalDashboardScreenState extends ConsumerState<PortalDashboardScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  _View _view = const _Home();

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<Portal> _matches(List<Portal> all) {
    final q = _query;
    if (q.isEmpty) return const [];
    return all
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.host.toLowerCase().contains(q) ||
              p.category.label.toLowerCase().contains(q) ||
              p.notes.toLowerCase().contains(q),
        )
        .toList()
      ..sort((a, b) {
        // Name starts-with first, then most used.
        final sa = a.name.toLowerCase().startsWith(q), sb = b.name.toLowerCase().startsWith(q);
        if (sa != sb) return sa ? -1 : 1;
        return b.openCount.compareTo(a.openCount);
      });
  }

  Future<void> _restore() async {
    final n = await ref.read(portalRepositoryProvider).restoreStarters();
    showAppMessage(n == 0 ? 'All starter portals are already here' : 'Restored $n starter portal${n == 1 ? '' : 's'}');
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(portalsProvider).value ?? const <Portal>[];
    final theme = Theme.of(context);
    return PageScaffold(
      title: AppSections.portals.label,
      subtitle: AppSections.portals.description,
      actions: [
        FilledButton.icon(
          onPressed: () => showPortalEditor(context),
          icon: const Icon(Icons.add_link, size: 18),
          label: const Text('Add portal'),
        ),
        PopupMenuButton<String>(
          tooltip: 'More',
          onSelected: (v) {
            if (v == 'restore') _restore();
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: 'restore',
              child: ListTile(leading: Icon(Icons.restore), title: Text('Restore starter portals')),
            ),
          ],
        ),
      ],
      body: AppCard(
        padding: EdgeInsets.zero,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 250,
              child: _Sidebar(all: all, view: _view, onView: (v) => setState(() => _view = v)),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: CallbackShortcuts(
                      bindings: {
                        const SingleActivator(LogicalKeyboardKey.escape): () => setState(() {
                          _search.clear();
                          _query = '';
                        }),
                      },
                      child: TextField(
                        controller: _search,
                        focusNode: _searchFocus,
                        decoration: const InputDecoration(
                          hintText: 'Search portals — press Enter to open the first match',
                          prefixIcon: Icon(Icons.search, size: 20),
                        ),
                        onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                        onSubmitted: (_) async {
                          final first = _matches(all).firstOrNull;
                          if (first != null) await _launch(first);
                        },
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(child: _content(all, theme)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                    color: theme.colorScheme.surfaceContainerLow,
                    child: Row(
                      children: [
                        Icon(Icons.open_in_new, size: 14, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Portals open in your default browser. You sign in yourself; SmartDesk never enters '
                            'passwords, OTPs or CAPTCHAs, or automates anything on government sites.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launch(Portal p) async {
    if (!await openPortal(ref, p)) showAppMessage('Could not open ${p.host}');
  }

  Widget _content(List<Portal> all, ThemeData theme) {
    if (all.isEmpty) {
      return EmptyState(
        icon: Icons.link_off,
        title: 'No portals',
        message: 'Add the portals you use, or restore the starter list of official portals.',
        action: FilledButton(onPressed: _restore, child: const Text('Restore starter portals')),
      );
    }
    if (_query.isNotEmpty) {
      final found = _matches(all);
      if (found.isEmpty) {
        return EmptyState(
          icon: Icons.search_off,
          title: 'No portals match "$_query"',
          action: OutlinedButton.icon(
            onPressed: () => showPortalEditor(context),
            icon: const Icon(Icons.add_link, size: 18),
            label: const Text('Add a portal'),
          ),
        );
      }
      return _grid(found);
    }
    final now = DateTime.now();
    final recent = [
      for (final p in all)
        if (p.lastOpenedAt != null) p,
    ]..sort((a, b) => b.lastOpenedAt!.compareTo(a.lastOpenedAt!));
    final favorites = all.where((p) => p.favorite).toList();
    switch (_view) {
      case _Favorites():
        return favorites.isEmpty
            ? const EmptyState(
                icon: Icons.star_border,
                title: 'No favourites yet',
                message: 'Star the portals you open most; they stay at the top of the home view.',
              )
            : _grid(favorites);
      case _Recent():
        return recent.isEmpty
            ? const EmptyState(icon: Icons.history, title: 'Nothing opened yet')
            : _grid(recent.take(24).toList(), showLastOpened: true);
      case _Category(:final category):
        return _grid(all.where((p) => p.category == category).toList());
      case _Home():
        final sections = <Widget>[
          if (favorites.isNotEmpty) ..._section('Favourites', Icons.star, favorites),
          if (recent.isNotEmpty)
            ..._section('Recently opened', Icons.history, recent.take(6).toList(), lastOpened: true),
          for (final c in PortalCategory.values)
            if (all.any((p) => p.category == c))
              ..._section(c.label, c.icon, all.where((p) => p.category == c).toList()),
        ];
        final stale = all.where((p) => verificationStale(p.lastVerifiedOn, now)).length;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (stale > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  '$stale portal${stale == 1 ? ' has' : 's have'} not been verified in the last six months. Open '
                  'and check them, then use "Mark verified".',
                  style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.warning),
                ),
              ),
            ...sections,
          ],
        );
    }
  }

  List<Widget> _section(String title, IconData icon, List<Portal> list, {bool lastOpened = false}) => [
    Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.md, AppSpacing.xs, AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Text(title, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    ),
    ResponsiveGrid(
      minItemWidth: 270,
      maxColumns: 4,
      children: [for (final p in list) PortalTile(portal: p, onOpen: () => _launch(p), showLastOpened: lastOpened)],
    ),
  ];

  Widget _grid(List<Portal> list, {bool showLastOpened = false}) => ListView(
    padding: const EdgeInsets.all(AppSpacing.md),
    children: [
      ResponsiveGrid(
        minItemWidth: 270,
        maxColumns: 4,
        children: [
          for (final p in list) PortalTile(portal: p, onOpen: () => _launch(p), showLastOpened: showLastOpened),
        ],
      ),
    ],
  );
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.all, required this.view, required this.onView});
  final List<Portal> all;
  final _View view;
  final ValueChanged<_View> onView;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget item(_View v, IconData icon, String label, int count, {Color? color}) => ListTile(
      dense: true,
      selected: view == v || (view.runtimeType == v.runtimeType && v is! _Category),
      selectedTileColor: theme.colorScheme.primary.withValues(alpha: 0.08),
      leading: Icon(icon, size: 20, color: color),
      title: Text(label, overflow: TextOverflow.ellipsis),
      trailing: Text('$count', style: theme.textTheme.bodySmall),
      onTap: () => onView(v),
    );
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      children: [
        item(const _Home(), Icons.dashboard_outlined, 'All portals', all.length),
        item(const _Favorites(), Icons.star_outline, 'Favourites', all.where((p) => p.favorite).length),
        item(const _Recent(), Icons.history, 'Recently opened', all.where((p) => p.lastOpenedAt != null).length),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xs),
          child: Text('CATEGORIES', style: theme.textTheme.labelSmall),
        ),
        for (final c in PortalCategory.values)
          item(_Category(c), c.icon, c.label, all.where((p) => p.category == c).length, color: c.color),
      ],
    );
  }
}

/// One portal: click to open, star to favourite, menu to edit.
class PortalTile extends ConsumerWidget {
  const PortalTile({super.key, required this.portal, required this.onOpen, this.showLastOpened = false});
  final Portal portal;
  final VoidCallback onOpen;
  final bool showLastOpened;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = portal;
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final stale = verificationStale(p.lastVerifiedOn, DateTime.now());
    final repo = ref.read(portalRepositoryProvider);
    return Tooltip(
      message: 'Open ${p.url}',
      waitDuration: const Duration(milliseconds: 600),
      child: AppCard(
        onTap: onOpen,
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: p.category.color.withValues(alpha: 0.12), borderRadius: AppRadius.mdAll),
              child: Icon(p.iconData, color: p.category.color, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        p.governmentDomain ? Icons.verified_user_outlined : Icons.public,
                        size: 13,
                        color: p.governmentDomain ? context.appColors.success : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          p.host,
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    showLastOpened && p.lastOpenedAt != null
                        ? 'Opened ${loc.formatShortMonthDay(p.lastOpenedAt!)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(p.lastOpenedAt!))}'
                        : p.lastVerifiedOn == null
                        ? 'Not verified'
                        : 'Verified ${loc.formatShortDate(p.lastVerifiedOn!)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: !showLastOpened && stale ? context.appColors.warning : null,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: p.favorite ? 'Remove from favourites' : 'Add to favourites',
              onPressed: () => repo.setFavorite(p.id, !p.favorite),
              icon: Icon(
                p.favorite ? Icons.star : Icons.star_border,
                color: p.favorite ? Colors.amber.shade700 : null,
                size: 20,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'More',
              iconSize: 20,
              onSelected: (v) async {
                switch (v) {
                  case 'external':
                    final ok =
                        portalUrlProblem(p.url) == null &&
                        await ref.read(portalLauncherProvider).openExternally(Uri.parse(p.url.trim()));
                    if (ok) {
                      await repo.recordOpened(p.id);
                    } else {
                      showAppMessage('Could not open ${p.host}', error: true);
                    }
                  case 'copy':
                    await Clipboard.setData(ClipboardData(text: p.url));
                    showAppMessage('Link copied');
                  case 'edit':
                    if (context.mounted) await showPortalEditor(context, original: p);
                  case 'verify':
                    if (context.mounted) await showVerifyDialog(context, ref, p);
                  case 'delete':
                    if (context.mounted) await _delete(context, ref);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'external',
                  child: ListTile(leading: Icon(Icons.open_in_new), title: Text('Open in default browser')),
                ),
                PopupMenuItem(
                  value: 'copy',
                  child: ListTile(leading: Icon(Icons.link), title: Text('Copy link')),
                ),
                PopupMenuItem(
                  value: 'edit',
                  child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Edit')),
                ),
                PopupMenuItem(
                  value: 'verify',
                  child: ListTile(leading: Icon(Icons.fact_check_outlined), title: Text('Mark verified…')),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${portal.name}?'),
        content: Text(
          portal.builtIn
              ? 'It can be brought back later with "Restore starter portals".'
              : 'Services linked to it keep their portal name.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(portalRepositoryProvider).delete(portal.id);
      showAppMessage('${portal.name} deleted');
    }
  }
}
