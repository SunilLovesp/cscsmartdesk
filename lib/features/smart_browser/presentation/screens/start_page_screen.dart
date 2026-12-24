import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_sections.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../portals/data/portal_repository.dart';
import '../../../portals/domain/portal.dart';
import '../providers/browser_tabs_provider.dart';

/// What a new tab shows: search, and the operator's portals one click away.
class StartPageScreen extends ConsumerStatefulWidget {
  const StartPageScreen({super.key});

  @override
  ConsumerState<StartPageScreen> createState() => _StartPageScreenState();
}

class _StartPageScreenState extends ConsumerState<StartPageScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Opens [p] in this tab and counts it as recently opened.
  Future<void> _openPortal(Portal p) async {
    final url = Uri.tryParse(p.url.trim());
    if (url == null || portalUrlProblem(p.url) != null) return;
    ref.read(browserTabsProvider.notifier).openHere(url);
    await ref.read(portalRepositoryProvider).recordOpened(p.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final portals = ref.watch(portalsProvider).value ?? const <Portal>[];
    final favourites = [
      for (final p in portals)
        if (p.favorite) p,
    ];
    final recent = [
      for (final p in portals)
        if (p.lastOpenedAt != null && !p.favorite) p,
    ]..sort((a, b) => b.lastOpenedAt!.compareTo(a.lastOpenedAt!));
    final byCategory = <PortalCategory, List<Portal>>{};
    for (final p in portals) {
      (byCategory[p.category] ??= []).add(p);
    }

    Widget section(String title, List<Portal> list) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [for (final p in list) _PortalTile(portal: p, onTap: () => _openPortal(p))],
          ),
        ],
      ),
    );

    return Material(
      color: theme.colorScheme.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xxxl, AppSpacing.xl, AppSpacing.xxl),
            children: [
              Icon(Icons.travel_explore_rounded, size: 44, color: theme.colorScheme.primary),
              const SizedBox(height: AppSpacing.sm),
              Text('CSC Smart Browser', textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: TextField(
                    controller: _search,
                    autofocus: true,
                    textInputAction: TextInputAction.go,
                    onSubmitted: (text) => ref.read(browserTabsProvider.notifier).submitAddress(text),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: 'Search Google or type a web address',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                  ),
                ),
              ),
              if (portals.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxl),
                  child: Text(
                    'Your portals from the Portal Dashboard appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.appColors.muted),
                  ),
                ),
              if (favourites.isNotEmpty) section('Favourite portals', favourites),
              if (recent.isNotEmpty) section('Recently opened', recent.take(8).toList()),
              for (final MapEntry(key: category, value: list) in byCategory.entries) section(category.label, list),
              const SizedBox(height: AppSpacing.xl),
              Center(
                child: TextButton.icon(
                  onPressed: () => context.go(AppSections.portals.path),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Add or change portals in the Portal Dashboard'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PortalTile extends StatelessWidget {
  const _PortalTile({required this.portal, required this.onTap});
  final Portal portal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = portal;
    return Tooltip(
      message: p.url,
      waitDuration: const Duration(milliseconds: 600),
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onTap: onTap,
        child: Container(
          width: 220,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: p.category.color.withValues(alpha: 0.12),
                child: Icon(p.iconData, size: 18, color: p.category.color),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
                    Text(
                      p.host,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
