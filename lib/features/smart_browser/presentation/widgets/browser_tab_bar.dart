import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/internal_pages.dart';
import '../../domain/models/browser_tab.dart';
import '../providers/browser_tabs_provider.dart';

/// Chrome-style tab strip: one tab per page (icon or spinner, title,
/// close), and a button for a new tab. Tabs shrink to share the width and
/// scroll when there are many. Middle-click closes; right-click for more.
class BrowserTabBar extends ConsumerWidget {
  const BrowserTabBar({super.key});

  static const _height = 38.0;
  static const _minTab = 96.0;
  static const _maxTab = 220.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(browserTabsProvider.select((s) => [for (final t in s.tabs) t.id]));
    final activeId = ref.watch(browserTabsProvider.select((s) => s.activeId));
    final temporary = ref.watch(browserTabsProvider.select((s) => s.temporarySession));
    final tabs = ref.read(browserTabsProvider.notifier);
    final mac = ref.watch(appPlatformProvider).isMacOS;
    final theme = Theme.of(context);

    return Container(
      height: _height,
      color: theme.colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.only(left: AppSpacing.sm, top: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const addWidth = 40.0;
          final available = constraints.maxWidth - addWidth - AppSpacing.sm - (temporary ? 210 : 0);
          final width = (available / ids.length).clamp(_minTab, _maxTab);
          return Row(
            children: [
              Flexible(
                // Drag a tab to move it.
                child: ReorderableListView.builder(
                  scrollDirection: Axis.horizontal,
                  shrinkWrap: true,
                  buildDefaultDragHandles: false,
                  itemCount: ids.length,
                  onReorderItem: tabs.moveTab,
                  proxyDecorator: (child, _, _) => Material(color: Colors.transparent, elevation: 4, child: child),
                  itemBuilder: (_, i) => ReorderableDragStartListener(
                    key: ValueKey(ids[i]),
                    index: i,
                    child: SizedBox(
                      width: width,
                      child: _TabChip(
                        id: ids[i],
                        active: ids[i] == activeId,
                        onSelect: () => tabs.select(ids[i]),
                        onClose: () => tabs.closeTab(ids[i]),
                      ),
                    ),
                  ),
                ),
              ),
              if (temporary)
                Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.xs),
                  child: ActionChip(
                    avatar: const Icon(Icons.visibility_off_rounded, size: 16),
                    label: const Text('Temporary session · End'),
                    tooltip: 'Every new tab is private. End: close them all.',
                    visualDensity: VisualDensity.compact,
                    onPressed: tabs.endTemporarySession,
                  ),
                ),
              SizedBox(
                width: addWidth,
                child: IconButton(
                  tooltip: 'New tab (${mac ? '⌘T' : 'Ctrl+T'})',
                  iconSize: 18,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => tabs.newTab(focusAddressBar: true),
                  icon: const Icon(Icons.add_rounded),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TabChip extends ConsumerStatefulWidget {
  const _TabChip({required this.id, required this.active, required this.onSelect, required this.onClose});

  final String id;
  final bool active;
  final VoidCallback onSelect;
  final VoidCallback onClose;

  @override
  ConsumerState<_TabChip> createState() => _TabChipState();
}

class _TabChipState extends ConsumerState<_TabChip> {
  var _hover = false;

  Future<void> _menu(Offset position) async {
    final tabs = ref.read(browserTabsProvider.notifier);
    final canReopen = ref.read(browserTabsProvider).closed.isNotEmpty;
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(position & const Size(1, 1), Offset.zero & overlay.size),
      items: [
        const PopupMenuItem(value: 'reload', child: Text('Reload')),
        const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
        const PopupMenuDivider(),
        const PopupMenuItem(value: 'close', child: Text('Close tab')),
        const PopupMenuItem(value: 'others', child: Text('Close other tabs')),
        PopupMenuItem(value: 'reopen', enabled: canReopen, child: const Text('Reopen closed tab')),
      ],
    );
    switch (choice) {
      case 'reload':
        tabs.reloadTab(widget.id);
      case 'duplicate':
        tabs.duplicateTab(widget.id);
      case 'close':
        tabs.closeTab(widget.id);
      case 'others':
        tabs.closeOtherTabs(widget.id);
      case 'reopen':
        tabs.reopenClosedTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(browserTabProvider(widget.id));
    if (tab == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final active = widget.active;
    // Private tabs are tinted so they are never mistaken for normal ones.
    final private = theme.colorScheme.tertiaryContainer;
    final background = tab.private
        ? (active ? private : private.withValues(alpha: _hover ? 0.7 : 0.45))
        : active
        ? theme.colorScheme.surface
        : (_hover ? theme.colorScheme.surfaceContainerHighest : Colors.transparent);

    return Tooltip(
      message: '${tab.displayTitle}\n${tab.url.host}',
      waitDuration: const Duration(milliseconds: 600),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Listener(
          // Middle-click closes, as in other browsers.
          onPointerDown: (e) {
            if (e.buttons == kMiddleMouseButton) widget.onClose();
          },
          child: GestureDetector(
            onTap: widget.onSelect,
            onSecondaryTapUp: (d) => _menu(d.globalPosition),
            child: AnimatedContainer(
              duration: AppDurations.fast,
              margin: const EdgeInsets.only(right: 2),
              padding: const EdgeInsets.only(left: AppSpacing.md, right: 4),
              decoration: BoxDecoration(
                color: background,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: Row(
                children: [
                  _TabIcon(tab: tab),
                  if (tab.private) ...[
                    const SizedBox(width: 4),
                    Tooltip(
                      message: 'Private tab: nothing is recorded; sign-ins end when it closes',
                      child: Icon(Icons.visibility_off_rounded, size: 13, color: theme.colorScheme.onTertiaryContainer),
                    ),
                  ],
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      tab.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                        color: active ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  SizedBox.square(
                    dimension: 24,
                    child: IconButton(
                      tooltip: 'Close tab',
                      padding: EdgeInsets.zero,
                      iconSize: 14,
                      onPressed: widget.onClose,
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon({required this.tab});
  final BrowserTab tab;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(Icons.public_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant);
    final internal = internalPageOf(tab.url);
    if (internal != null) {
      return Icon(
        switch (internal) {
          InternalPage.start => Icons.travel_explore_rounded,
          InternalPage.history => Icons.history_rounded,
          InternalPage.bookmarks => Icons.bookmarks_outlined,
          InternalPage.downloads => Icons.download_rounded,
          InternalPage.settings => Icons.tune_rounded,
        },
        size: 16,
        color: Theme.of(context).colorScheme.primary,
      );
    }
    return SizedBox.square(
      dimension: 16,
      child: tab.loading
          ? const CircularProgressIndicator(strokeWidth: 2)
          : tab.favicon == null
          ? fallback
          : Image.network(
              tab.favicon.toString(),
              width: 16,
              height: 16,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
