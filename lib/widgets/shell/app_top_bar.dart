import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/navigation/app_sections.dart';
import '../../core/providers/core_providers.dart';
import '../../core/shortcuts/app_commands.dart';
import '../../core/theme/app_tokens.dart';
import '../../features/notifications/presentation/notifications_panel.dart';
import '../../features/settings/domain/app_settings.dart';
import '../../features/settings/presentation/settings_controller.dart';
import '../../features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import '../../security/app_lock_controller.dart';
import '../ui_bits.dart';

/// Search, theme, help, notifications and lock.
class AppTopBar extends ConsumerWidget {
  const AppTopBar({super.key, required this.commands});

  final List<AppCommand> commands;

  AppCommand _cmd(String id) => commands.firstWhere((c) => c.id == id);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final platform = ref.watch(appPlatformProvider);
    final theme = Theme.of(context);
    final themeMode = ref.watch(settingsControllerProvider.select((s) => s.themeMode));
    final pinConfigured = ref.watch(appLockProvider.select((s) => s.pinConfigured));
    String tip(String label, String id) => '$label (${_cmd(id).shortcutLabel(platform)})';

    return Container(
      height: AppSizes.topBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page - AppSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: _SearchTrigger(keys: _cmd('search').shortcutKeys(platform), onTap: _cmd('search').onInvoke),
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: tip(switch (themeMode) {
              AppThemeMode.system => 'Theme: system',
              AppThemeMode.light => 'Theme: light',
              AppThemeMode.dark => 'Theme: dark',
            }, 'theme'),
            onPressed: _cmd('theme').onInvoke,
            icon: AnimatedSwitcher(
              duration: AppDurations.medium,
              transitionBuilder: (child, a) => RotationTransition(
                turns: Tween(begin: 0.75, end: 1.0).animate(a),
                child: FadeTransition(opacity: a, child: child),
              ),
              child: Icon(key: ValueKey(themeMode), switch (themeMode) {
                AppThemeMode.system => Icons.brightness_auto_outlined,
                AppThemeMode.light => Icons.light_mode_outlined,
                AppThemeMode.dark => Icons.dark_mode_outlined,
              }),
            ),
          ),
          IconButton(
            tooltip: tip('Keyboard shortcuts', 'shortcuts'),
            onPressed: _cmd('shortcuts').onInvoke,
            icon: const Icon(Icons.keyboard_outlined),
          ),
          const _WhatsAppButton(),
          NotificationsButton(tooltip: tip('Notifications', 'notifications')),
          if (pinConfigured) ...[
            const SizedBox(width: AppSpacing.xs),
            FilledButton.tonalIcon(
              onPressed: _cmd('lock').onInvoke,
              icon: const Icon(Icons.lock_outline_rounded, size: 18),
              label: const Text('Lock'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchTrigger extends StatefulWidget {
  const _SearchTrigger({required this.keys, required this.onTap});
  final List<String> keys;
  final VoidCallback onTap;

  @override
  State<_SearchTrigger> createState() => _SearchTriggerState();
}

class _SearchTriggerState extends State<_SearchTrigger> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: 'Search',
      child: MouseRegion(
        cursor: SystemMouseCursors.text,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: _hover ? scheme.outline : scheme.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(Icons.search, size: 20, color: scheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Search sections, actions, documents…',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                ShortcutKeys(widget.keys),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// WhatsApp Web, one click away from any module, with the unread count
/// WhatsApp shows in its title.
class _WhatsAppButton extends ConsumerWidget {
  const _WhatsAppButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(whatsappUnreadProvider);
    return IconButton(
      tooltip: unread > 0 ? 'WhatsApp Web: $unread unread' : 'WhatsApp Web',
      onPressed: () => context.go(AppSections.whatsapp.path),
      icon: Badge(
        isLabelVisible: unread > 0,
        backgroundColor: const Color(0xFF25D366),
        label: Text(unread > 99 ? '99+' : '$unread'),
        child: const Icon(Icons.chat_outlined),
      ),
    );
  }
}
