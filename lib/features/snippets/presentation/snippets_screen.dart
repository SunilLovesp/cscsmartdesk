import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/snippet_repository.dart';
import '../domain/snippet.dart';
import 'snippet_actions.dart';

/// Clipboard & Snippets: saved text copied in one click. Centre and
/// operator details fill in from Settings; customer templates fill in from
/// the chosen customer when copying.
class SnippetsScreen extends ConsumerStatefulWidget {
  const SnippetsScreen({super.key});

  @override
  ConsumerState<SnippetsScreen> createState() => _SnippetsScreenState();
}

/// null: all; otherwise a category. [_pinnedOnly] overrides.
class _SnippetsScreenState extends ConsumerState<SnippetsScreen> {
  SnippetCategory? _category;
  var _pinnedOnly = false;
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<Snippet> _visible(List<Snippet> all) => [
    for (final s in all)
      if ((!_pinnedOnly || s.pinned) && (_category == null || s.category == _category) && s.matches(_query.text)) s,
  ]..sort((a, b) => a.pinned == b.pinned ? 0 : (a.pinned ? -1 : 1));

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(snippetsProvider).value;
    final settings = ref.watch(settingsControllerProvider);
    final platform = ref.watch(appPlatformProvider);
    final centreMissing = settings.centreName.trim().isEmpty || settings.centreAddress.trim().isEmpty;
    final visible = _visible(all ?? const []);
    final theme = Theme.of(context);

    Widget filter(String label, IconData icon, int count, bool selected, VoidCallback onTap) => ListTile(
      dense: true,
      selected: selected,
      selectedTileColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      leading: Icon(icon, size: 20),
      title: Text(label),
      trailing: Text('$count', style: theme.textTheme.bodySmall),
      onTap: onTap,
    );

    return PageScaffold(
      title: AppSections.snippets.label,
      subtitle: AppSections.snippets.description,
      actions: [
        OutlinedButton.icon(
          onPressed: () => showQuickCopy(context),
          icon: const Icon(Icons.bolt, size: 18),
          label: Text('Quick copy  ${platform.isMacOS ? '⇧⌘C' : 'Ctrl+Shift+C'}'),
        ),
        FilledButton.icon(
          onPressed: () => showSnippetEditor(context, category: _category),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('New snippet'),
        ),
      ],
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 250,
            child: ListView(
              children: [
                filter('All snippets', Icons.select_all, all?.length ?? 0, _category == null && !_pinnedOnly, () {
                  setState(() {
                    _category = null;
                    _pinnedOnly = false;
                  });
                }),
                filter('Pinned', Icons.push_pin_outlined, all?.where((s) => s.pinned).length ?? 0, _pinnedOnly, () {
                  setState(() {
                    _category = null;
                    _pinnedOnly = true;
                  });
                }),
                const Divider(),
                for (final c in SnippetCategory.values)
                  filter(
                    c.label,
                    c.icon,
                    all?.where((s) => s.category == c).length ?? 0,
                    _category == c && !_pinnedOnly,
                    () {
                      setState(() {
                        _category = c;
                        _pinnedOnly = false;
                      });
                    },
                  ),
                const Divider(),
                TextButton.icon(
                  onPressed: () async {
                    final n = await ref.read(snippetRepositoryProvider).restoreStarters();
                    showAppMessage(
                      n == 0 ? 'All starter snippets are there' : 'Restored $n starter snippet${n == 1 ? '' : 's'}',
                    );
                  },
                  icon: const Icon(Icons.restore, size: 18),
                  label: const Text('Restore starter snippets'),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _query,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search, size: 20),
                    hintText: 'Search snippets · Enter copies the first one',
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) {
                    if (visible.isNotEmpty) copySnippet(context, ref, visible.first);
                  },
                ),
                if (centreMissing) ...[
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Icons.storefront_outlined),
                      title: const Text('Add your centre details to fill {centre}, {centre_address} and others'),
                      trailing: TextButton(
                        onPressed: () => context.go(AppSections.settings.path),
                        child: const Text('Open Settings'),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: all == null
                      ? const Center(child: CircularProgressIndicator())
                      : visible.isEmpty
                      ? EmptyState(
                          icon: Icons.content_paste_outlined,
                          title: _query.text.isEmpty ? 'No snippets here yet' : 'No snippets match',
                          action: FilledButton(
                            onPressed: () => showSnippetEditor(context, category: _category),
                            child: const Text('New snippet'),
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, cons) {
                            final columns = (cons.maxWidth / 340).floor().clamp(1, 4);
                            return GridView.builder(
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisExtent: 190,
                                crossAxisSpacing: AppSpacing.md,
                                mainAxisSpacing: AppSpacing.md,
                              ),
                              itemCount: visible.length,
                              itemBuilder: (context, i) => _SnippetCard(visible[i]),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SnippetCard extends ConsumerWidget {
  const _SnippetCard(this.snippet);
  final Snippet snippet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = snippet;
    final theme = Theme.of(context);
    final repo = ref.read(snippetRepositoryProvider);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: () => copySnippet(context, ref, s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(s.category.icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
              ),
              IconButton(
                tooltip: s.pinned ? 'Unpin' : 'Pin',
                visualDensity: VisualDensity.compact,
                onPressed: () => repo.setPinned(s.id, !s.pinned),
                icon: Icon(s.pinned ? Icons.push_pin : Icons.push_pin_outlined, size: 18),
              ),
              PopupMenuButton<String>(
                tooltip: 'More',
                iconSize: 18,
                onSelected: (v) async {
                  if (v == 'edit') await showSnippetEditor(context, original: s);
                  if (v == 'delete') {
                    await repo.delete(s.id);
                    showAppMessage('Deleted "${s.title}"');
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: Text(
              s.body,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              if (s.needsCustomer)
                const StatusPill('Asks for a customer', icon: Icons.person_outline, compact: true, tone: PillTone.info),
              const Spacer(),
              if (s.useCount > 0) Text('Copied ${s.useCount}×', style: theme.textTheme.bodySmall),
              const SizedBox(width: AppSpacing.sm),
              FilledButton.tonalIcon(
                onPressed: () => copySnippet(context, ref, s),
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Copy'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
