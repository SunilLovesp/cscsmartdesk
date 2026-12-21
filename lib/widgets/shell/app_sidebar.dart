import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/navigation/app_sections.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../ui_bits.dart';

/// Main navigation: grouped sections, collapsible to an icon rail.
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.selected,
    required this.collapsed,
    required this.onSelect,
    required this.onToggle,
    required this.shortcutFor,
  });

  final AppSection? selected;
  final bool collapsed;
  final ValueChanged<AppSection> onSelect;
  final VoidCallback onToggle;

  /// Shortcut label for a section (for tooltips), or null.
  final String? Function(AppSection) shortcutFor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AnimatedContainer(
      duration: AppDurations.medium,
      curve: AppDurations.curve,
      width: collapsed ? AppSizes.sidebarCollapsed : AppSizes.sidebarExpanded,
      decoration: BoxDecoration(
        color: colors.sidebar,
        border: Border(right: BorderSide(color: colors.sidebarBorder)),
      ),
      // Lay content out at its final width and clip, so the expanded layout
      // never renders squeezed while the width animates.
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: collapsed ? AppSizes.sidebarCollapsed : AppSizes.sidebarExpanded,
          maxWidth: collapsed ? AppSizes.sidebarCollapsed : AppSizes.sidebarExpanded,
          child: Column(
            children: [
              _Brand(collapsed: collapsed),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
                  children: [
                    for (final MapEntry(key: group, value: sections) in AppSections.grouped.entries) ...[
                      _GroupLabel(group: group, collapsed: collapsed),
                      for (final s in sections)
                        _SidebarItem(
                          section: s,
                          selected: s == selected,
                          collapsed: collapsed,
                          shortcut: shortcutFor(s),
                          onTap: () => onSelect(s),
                        ),
                    ],
                  ],
                ),
              ),
              Divider(color: colors.sidebarBorder),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Align(
                  alignment: collapsed ? Alignment.center : Alignment.centerRight,
                  child: IconButton(
                    tooltip: collapsed ? 'Expand sidebar' : 'Collapse sidebar',
                    onPressed: onToggle,
                    icon: Icon(
                      collapsed ? Icons.keyboard_double_arrow_right_rounded : Icons.keyboard_double_arrow_left_rounded,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.collapsed});
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final logo = Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, Color.lerp(scheme.primary, Colors.indigo, 0.45)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.mdAll,
        boxShadow: [
          BoxShadow(color: scheme.primary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: const Icon(Icons.desk_rounded, color: Colors.white, size: 22),
    );
    return SizedBox(
      height: AppSizes.topBarHeight + 8,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : AppSpacing.lg + 2),
        child: Row(
          mainAxisAlignment: collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            logo,
            if (!collapsed) ...[
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      softWrap: false,
                    ),
                    Text(
                      'Service Centre Suite',
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      softWrap: false,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.group, required this.collapsed});
  final SectionGroup group;
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    if (collapsed) {
      return group == SectionGroup.values.first
          ? const SizedBox(height: AppSpacing.sm)
          : const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.md),
              child: Divider(),
            );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        group == SectionGroup.values.first ? AppSpacing.sm : AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Text(
        group.label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.clip,
        softWrap: false,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  const _SidebarItem({
    required this.section,
    required this.selected,
    required this.collapsed,
    required this.onTap,
    this.shortcut,
  });

  final AppSection section;
  final bool selected;
  final bool collapsed;
  final String? shortcut;
  final VoidCallback onTap;

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final s = widget.section;
    final selected = widget.selected;
    final fg = selected ? scheme.primary : scheme.onSurfaceVariant;
    final bg = selected
        ? scheme.primary.withValues(alpha: theme.brightness == Brightness.dark ? 0.18 : 0.09)
        : _hover
        ? scheme.onSurface.withValues(alpha: 0.05)
        : Colors.transparent;

    final item = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          height: 40,
          margin: const EdgeInsets.symmetric(vertical: 1),
          padding: EdgeInsets.symmetric(horizontal: widget.collapsed ? 0 : 10),
          decoration: BoxDecoration(color: bg, borderRadius: AppRadius.mdAll),
          child: Row(
            mainAxisAlignment: widget.collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Icon(selected ? s.selectedIcon : s.icon, size: 20, color: fg),
              if (!widget.collapsed) ...[
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    s.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5,
                      color: selected ? scheme.primary : scheme.onSurface,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (!s.available) ...[const SizedBox(width: 6), const StatusPill('Soon', compact: true)],
              ],
            ],
          ),
        ),
      ),
    );

    final tooltip = [
      if (widget.collapsed) s.label,
      if (!s.available && widget.collapsed) '(coming soon)',
      if (widget.shortcut != null) widget.shortcut!,
    ].join('  ');
    return Semantics(
      selected: selected,
      button: true,
      label: s.label,
      child: tooltip.isEmpty ? item : Tooltip(message: tooltip, child: item),
    );
  }
}
