import 'package:flutter/material.dart';

import '../../../core/platform/app_platform.dart';
import '../../../core/shortcuts/app_commands.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/ui_bits.dart';

/// Lists every command that has a keyboard shortcut.
Future<void> showShortcutsSheet(BuildContext context, List<AppCommand> commands, AppPlatform platform) {
  final withKeys = commands.where((c) => c.hasShortcut).toList();
  return showDialog<void>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return AlertDialog(
        title: const Text('Keyboard shortcuts'),
        content: SizedBox(
          width: 520,
          // AlertDialog measures intrinsic size, which lazy lists cannot report.
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final g in CommandGroup.values)
                  if (withKeys.any((c) => c.group == g)) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
                      child: Text(g.label.toUpperCase(), style: theme.textTheme.labelSmall),
                    ),
                    for (final c in withKeys.where((c) => c.group == g))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                        child: Row(
                          children: [
                            Expanded(child: Text(c.label)),
                            ShortcutKeys(c.shortcutKeys(platform)),
                          ],
                        ),
                      ),
                  ],
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.lg),
                  child: Row(
                    children: [
                      const Expanded(child: Text('Print (document preview)')),
                      ShortcutKeys(platform.isMacOS ? ['⌘', 'P'] : ['Ctrl', 'P']),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      );
    },
  );
}
