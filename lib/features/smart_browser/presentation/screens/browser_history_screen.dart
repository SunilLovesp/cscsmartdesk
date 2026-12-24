import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_messenger.dart';
import '../../data/repositories/browser_settings_repository.dart';
import '../../data/repositories/history_repository.dart';
import '../../domain/models/browser_history.dart';
import '../providers/browser_tabs_provider.dart';

/// History matching a search, newest first.
final historySearchProvider = StreamProvider.family<List<HistoryEntry>, String>(
  (ref, query) => ref.watch(historyRepositoryProvider).watch(query: query),
);

/// The History page (a SmartDesk tab): search, grouped by day, reopen,
/// delete, clear, and how long history is kept.
class BrowserHistoryScreen extends ConsumerStatefulWidget {
  const BrowserHistoryScreen({super.key});

  @override
  ConsumerState<BrowserHistoryScreen> createState() => _BrowserHistoryScreenState();
}

class _BrowserHistoryScreenState extends ConsumerState<BrowserHistoryScreen> {
  var _query = '';

  Future<void> _clearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all history?'),
        content: const Text('Every visited page is removed from the Smart Browser history. Bookmarks stay.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear history')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(historyRepositoryProvider).clear();
    showAppMessage('History cleared');
  }

  String _dayLabel(DateTime day, MaterialLocalizations loc) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (day == today) return 'Today';
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return loc.formatFullDate(day);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final entries = ref.watch(historySearchProvider(_query));
    final retention = ref.watch(browserSettingsProvider.select((s) => s.historyRetention));
    final colors = context.appColors;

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
                Text('History', style: theme.textTheme.headlineSmall),
                SizedBox(
                  width: 320,
                  child: TextField(
                    decoration: const InputDecoration(
                      isDense: true,
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Search history',
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                DropdownButton<HistoryRetention>(
                  value: retention,
                  items: [
                    for (final r in HistoryRetention.values)
                      DropdownMenuItem(value: r, child: Text(r == HistoryRetention.off ? r.label : 'Keep ${r.label}')),
                  ],
                  onChanged: (r) async {
                    if (r == null) return;
                    await ref.read(browserSettingsProvider.notifier).setHistoryRetention(r);
                    final removed = await ref.read(historyRepositoryProvider).prune(r);
                    if (removed > 0) showAppMessage('Removed $removed older ${removed == 1 ? 'visit' : 'visits'}');
                  },
                ),
                OutlinedButton.icon(
                  onPressed: _clearAll,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('Clear all history'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Text(
              retention == HistoryRetention.off
                  ? 'History is off: visited pages are not recorded.'
                  : 'Pages are kept for ${retention.label}. Passwords, OTPs, tokens and ID numbers in addresses are '
                        'never recorded.',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.muted),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: switch (entries) {
              AsyncData(value: final list) when list.isEmpty => Center(
                child: Text(_query.isEmpty ? 'No history yet.' : 'Nothing matches "$_query".'),
              ),
              AsyncData(value: final list) => ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
                children: [
                  for (final (day, items) in historyByDay(list)) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.lg, 0, AppSpacing.xs),
                      child: Text(_dayLabel(day, loc), style: theme.textTheme.titleSmall),
                    ),
                    for (final e in items) _HistoryRow(entry: e),
                  ],
                ],
              ),
              AsyncError(:final error) => Center(child: Text('History could not be read: $error')),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends ConsumerWidget {
  const _HistoryRow({required this.entry});
  final HistoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final time = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(entry.visitedAt));
    return ListTile(
      dense: true,
      leading: SizedBox(
        width: 64,
        child: Text(time, style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.muted)),
      ),
      title: Text(entry.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(entry.url.toString(), maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () => ref.read(browserTabsProvider.notifier).openHere(entry.url),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Open in a new tab',
            onPressed: () => ref.read(browserTabsProvider.notifier).newTab(url: entry.url),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
          ),
          IconButton(
            tooltip: 'Remove from history',
            onPressed: () => ref.read(historyRepositoryProvider).delete(entry.id),
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}
