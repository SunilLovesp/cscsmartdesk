import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navigation/app_sections.dart';
import '../../core/providers/core_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/shortcuts/app_commands.dart';
import '../../features/documents/presentation/document_import.dart';
import '../../features/notifications/presentation/notifications_panel.dart';
import '../../features/search/presentation/command_palette.dart';
import '../../features/search/presentation/shortcuts_sheet.dart';
import '../../features/security_privacy/presentation/cleanup_dialog.dart';
import '../../features/settings/presentation/settings_controller.dart';
import '../../features/snippets/presentation/snippet_actions.dart';
import '../../features/tools/presentation/calculator.dart';
import '../../security/app_lock_controller.dart';

const _digitKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9,
];

const settingsCommandId = 'go.settings';

/// Every app-level command. The first nine sections get ⌘/Ctrl+1…9 in
/// sidebar order; Settings gets ⌘/Ctrl+, (the convention on both OSes).
List<AppCommand> buildShellCommands(WidgetRef ref, {required VoidCallback toggleSidebar}) {
  final platform = ref.read(appPlatformProvider);
  final pinConfigured = ref.watch(appLockProvider.select((s) => s.pinConfigured));
  final router = ref.read(routerProvider);
  BuildContext? dialogContext() => rootNavigatorKey.currentContext;

  late final List<AppCommand> commands;
  commands = [
    AppCommand(
      id: 'search',
      label: 'Search…',
      icon: Icons.search,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyK,
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showCommandPalette(ctx, commands);
      },
    ),
    AppCommand(
      id: 'import',
      label: 'Import files…',
      subtitle: 'Add PDFs and images to the Document Studio',
      icon: Icons.upload_file_rounded,
      group: CommandGroup.file,
      key: LogicalKeyboardKey.keyO,
      keywords: const ['add', 'open', 'upload'],
      onInvoke: () {
        router.go(AppSections.documentStudio.path);
        importWithPicker(ref);
      },
    ),
    AppCommand(
      id: 'lock',
      label: 'Lock SmartDesk',
      icon: Icons.lock_outline_rounded,
      group: CommandGroup.file,
      key: LogicalKeyboardKey.keyL,
      enabled: pinConfigured,
      onInvoke: () => ref.read(appLockProvider.notifier).lock(),
    ),
    AppCommand(
      id: 'sidebar',
      label: 'Toggle sidebar',
      icon: Icons.view_sidebar_outlined,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyB,
      onInvoke: toggleSidebar,
    ),
    AppCommand(
      id: 'theme',
      label: 'Switch theme (system / light / dark)',
      icon: Icons.contrast_rounded,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyD,
      shift: true,
      keywords: const ['dark mode', 'light mode', 'appearance'],
      onInvoke: () => ref.read(settingsControllerProvider.notifier).cycleThemeMode(),
    ),
    AppCommand(
      id: 'notifications',
      label: 'Notifications',
      icon: Icons.notifications_none_rounded,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyN,
      shift: true,
      onInvoke: () {
        ref.read(notificationsPopoverProvider).toggle();
      },
    ),
    for (final (i, s) in AppSections.all.indexed)
      AppCommand(
        id: 'go.${s.id}',
        label: s.label,
        subtitle: s.description,
        icon: s.icon,
        group: CommandGroup.go,
        key: s == AppSections.settings ? LogicalKeyboardKey.comma : (i < _digitKeys.length ? _digitKeys[i] : null),
        keywords: s.keywords,
        onInvoke: () => router.go(s.path),
      ),
    AppCommand(
      id: 'quick-copy',
      label: 'Quick copy…',
      subtitle: 'Find a snippet and copy it',
      icon: Icons.content_paste_search_outlined,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyC,
      shift: true,
      keywords: const ['snippet', 'clipboard', 'copy', 'address', 'remark'],
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showQuickCopy(ctx);
      },
    ),
    AppCommand(
      id: 'calculator',
      label: 'Calculator…',
      icon: Icons.calculate_outlined,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyM,
      shift: true,
      keywords: const ['calculate', 'maths', 'sum', 'total', 'percent'],
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showCalculatorDialog(ctx);
      },
    ),
    AppCommand(
      id: 'cleanup',
      label: 'End-of-day cleanup…',
      subtitle: 'Remove temporary files, images, PDFs and auto-fill data',
      icon: Icons.cleaning_services_outlined,
      group: CommandGroup.file,
      keywords: const ['clean', 'delete', 'temporary', 'close day', 'privacy'],
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showCleanupDialog(ctx);
      },
    ),
    AppCommand(
      id: 'backup-now',
      label: 'Back up now…',
      icon: Icons.backup_outlined,
      group: CommandGroup.file,
      keywords: const ['backup', 'save', 'usb'],
      onInvoke: () => router.go(AppSections.backup.path),
    ),
    AppCommand(
      id: 'shortcuts',
      label: 'Keyboard shortcuts',
      icon: Icons.keyboard_outlined,
      group: CommandGroup.help,
      key: LogicalKeyboardKey.slash,
      keywords: const ['help', 'keys'],
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showShortcutsSheet(ctx, commands, platform);
      },
    ),
  ];
  return commands;
}
