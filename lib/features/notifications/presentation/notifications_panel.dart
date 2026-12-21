import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../domain/app_notification.dart';
import 'notifications_controller.dart';

/// Shared so the keyboard shortcut toggles the same popover as the bell.
final notificationsPopoverProvider = Provider<OverlayPortalController>((ref) => OverlayPortalController());

/// Bell icon with unread badge; toggles the notifications popover, which
/// is right-aligned under the bell and closes on outside click or Esc.
class NotificationsButton extends ConsumerStatefulWidget {
  const NotificationsButton({super.key, required this.tooltip});
  final String tooltip;

  @override
  ConsumerState<NotificationsButton> createState() => _NotificationsButtonState();
}

class _NotificationsButtonState extends ConsumerState<NotificationsButton> {
  final _link = LayerLink();
  static const _tapGroup = 'notifications-popover';

  @override
  Widget build(BuildContext context) {
    final unread = ref.watch(unreadNotificationsProvider);
    final popover = ref.watch(notificationsPopoverProvider);
    final scheme = Theme.of(context).colorScheme;

    return OverlayPortal(
      controller: popover,
      overlayChildBuilder: (context) => Align(
        alignment: Alignment.topLeft,
        child: CompositedTransformFollower(
          link: _link,
          targetAnchor: Alignment.bottomRight,
          followerAnchor: Alignment.topRight,
          offset: const Offset(0, AppSpacing.sm),
          child: TapRegion(
            groupId: _tapGroup,
            onTapOutside: (_) => popover.hide(),
            child: CallbackShortcuts(
              bindings: {const SingleActivator(LogicalKeyboardKey.escape): popover.hide},
              child: Focus(
                autofocus: true,
                child: Material(
                  color: scheme.surface,
                  elevation: 12,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.lgAll,
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: const NotificationsPanel(),
                ),
              ),
            ),
          ),
        ),
      ),
      child: CompositedTransformTarget(
        link: _link,
        child: TapRegion(
          groupId: _tapGroup,
          child: IconButton(
            tooltip: widget.tooltip,
            onPressed: popover.toggle,
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text(unread > 9 ? '9+' : '$unread'),
              child: Icon(unread > 0 ? Icons.notifications_rounded : Icons.notifications_none_rounded),
            ),
          ),
        ),
      ),
    );
  }
}

class NotificationsPanel extends ConsumerWidget {
  const NotificationsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final items = ref.watch(notificationsProvider);
    final controller = ref.read(notificationsProvider.notifier);

    return SizedBox(
      width: 380,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.sm, AppSpacing.sm),
            child: Row(
              children: [
                Expanded(child: Text('Notifications', style: theme.textTheme.titleMedium)),
                if (items.any((n) => !n.read))
                  TextButton(onPressed: controller.markAllRead, child: const Text('Mark all read')),
                if (items.isNotEmpty)
                  IconButton(tooltip: 'Clear all', onPressed: controller.clear, icon: const Icon(Icons.clear_all)),
              ],
            ),
          ),
          const Divider(),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                children: [
                  Icon(Icons.notifications_off_outlined, size: 32, color: theme.colorScheme.outline),
                  const SizedBox(height: AppSpacing.sm),
                  Text("You're all caught up", style: theme.textTheme.bodyMedium),
                ],
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 440),
              // Menus measure intrinsic size, which lazy lists cannot report.
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(children: [for (final n in items) _NotificationTile(item: n)]),
              ),
            ),
        ],
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.item});
  final AppNotification item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final (icon, color) = switch (item.level) {
      NotificationLevel.info => (Icons.info_outline_rounded, c.info),
      NotificationLevel.success => (Icons.check_circle_outline_rounded, c.success),
      NotificationLevel.warning => (Icons.warning_amber_rounded, c.warning),
      NotificationLevel.error => (Icons.error_outline_rounded, c.danger),
    };
    return InkWell(
      onTap: () {
        ref.read(notificationsProvider.notifier).markRead(item.id);
        ref.read(notificationsPopoverProvider).hide();
        if (item.route != null) GoRouter.of(context).go(item.route!);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: item.read ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(item.message, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(_ago(item.createdAt), style: theme.textTheme.labelSmall),
                ],
              ),
            ),
            if (!item.read)
              Container(
                margin: const EdgeInsets.only(top: 6, left: AppSpacing.sm),
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
              ),
          ],
        ),
      ),
    );
  }

  static String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'Just now';
    if (d.inHours < 1) return '${d.inMinutes} min ago';
    if (d.inDays < 1) return '${d.inHours} h ago';
    return '${d.inDays} d ago';
  }
}
