import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../portals/data/portal_repository.dart';
import '../../../portals/domain/portal.dart';
import '../providers/browser_tabs_provider.dart';

/// Opens [p] in a new tab and counts it as recently opened.
Future<void> _open(WidgetRef ref, Portal p) async {
  if (!await openPortal(ref, p)) showAppMessage('Could not open ${p.host}', error: true);
}

/// The Portal Dashboard inside the browser: favourites, recently opened,
/// and every portal by category, each opening in a new tab.
class PortalsMenuButton extends ConsumerWidget {
  const PortalsMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portals = ref.watch(portalsProvider).value ?? const <Portal>[];
    final favourites = portals.where((p) => p.favorite).toList();
    final recent = [...portals.where((p) => p.lastOpenedAt != null && !p.favorite)]
      ..sort((a, b) => b.lastOpenedAt!.compareTo(a.lastOpenedAt!));
    final byCategory = <PortalCategory, List<Portal>>{};
    for (final p in portals) {
      (byCategory[p.category] ??= []).add(p);
    }

    Widget item(Portal p) => MenuItemButton(
      leadingIcon: Icon(p.iconData, size: 18, color: p.category.color),
      onPressed: () => _open(ref, p),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Text(p.name, overflow: TextOverflow.ellipsis),
      ),
    );
    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Text(text, style: Theme.of(context).textTheme.labelMedium),
    );

    return MenuAnchor(
      menuChildren: portals.isEmpty
          ? [const MenuItemButton(child: Text('No portals. Add them in the Portal Dashboard.'))]
          : [
              if (favourites.isNotEmpty) ...[header('Favourites'), ...favourites.map(item), const Divider()],
              if (recent.isNotEmpty) ...[header('Recently opened'), ...recent.take(5).map(item), const Divider()],
              for (final MapEntry(key: category, value: list) in byCategory.entries)
                SubmenuButton(
                  leadingIcon: Icon(category.icon, size: 18, color: category.color),
                  menuChildren: list.map(item).toList(),
                  child: Text(category.label),
                ),
            ],
      builder: (context, menu, _) => IconButton(
        tooltip: 'Government portals',
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        icon: const Icon(Icons.account_balance_outlined),
      ),
    );
  }
}

/// In the address bar: the page is on a portal from the Portal Dashboard
/// (the operator's list of official addresses). Helps spot look-alike sites.
class OfficialPortalBadge extends ConsumerWidget {
  const OfficialPortalBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(browserProvider.select((t) => t.url));
    final portals = ref.watch(portalsProvider).value ?? const <Portal>[];
    final portal = portalForUrl(portals, url);
    if (portal == null) return const SizedBox.shrink();
    final colors = context.appColors;
    final verified = !verificationStale(portal.lastVerifiedOn, DateTime.now());
    final loc = MaterialLocalizations.of(context);
    return Tooltip(
      message: verified
          ? '${portal.name}: an official address in your Portal Dashboard '
                '(checked ${loc.formatMediumDate(portal.lastVerifiedOn!)}).'
          : '${portal.name}: in your Portal Dashboard, but not verified recently. '
                'Check the address before entering details.',
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: verified ? colors.successContainer : colors.warningContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              verified ? Icons.verified_rounded : Icons.help_outline_rounded,
              size: 14,
              color: verified ? colors.success : colors.warning,
            ),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 180),
              child: Text(
                portal.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: verified ? colors.success : colors.warning, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
