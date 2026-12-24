import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../platform/app_platform.dart';

/// Where a command appears in the macOS menu bar and the shortcuts sheet.
enum CommandGroup {
  file('File'),
  view('View'),
  go('Go'),
  browser('Browser'),
  help('Help');

  const CommandGroup(this.label);
  final String label;
}

/// A user command, optionally with a keyboard shortcut.
///
/// One list of these drives the Windows/Linux key bindings, the macOS menu
/// bar, the search palette and the shortcuts help sheet, so a shortcut is
/// defined exactly once.
class AppCommand {
  const AppCommand({
    required this.id,
    required this.label,
    required this.group,
    required this.onInvoke,
    this.icon,
    this.key,
    this.shift = false,
    this.alt = false,
    this.enabled = true,
    this.keywords = const [],
    this.subtitle,
  });

  final String id;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final CommandGroup group;
  final LogicalKeyboardKey? key;
  final bool shift;

  /// Option (⌥) on macOS, Alt elsewhere.
  final bool alt;
  final bool enabled;
  final List<String> keywords;
  final VoidCallback onInvoke;

  bool get hasShortcut => key != null;

  /// ⌘ on macOS, Ctrl elsewhere.
  SingleActivator? activator(AppPlatform platform) => key == null
      ? null
      : SingleActivator(
          key!,
          meta: platform.usesMetaModifier,
          control: !platform.usesMetaModifier,
          shift: shift,
          alt: alt,
        );

  /// Individual key caps, e.g. ['⇧', '⌘', 'K'] or ['Ctrl', 'Shift', 'K'].
  List<String> shortcutKeys(AppPlatform platform) {
    if (key == null) return const [];
    final k = switch (key!) {
      LogicalKeyboardKey.arrowLeft => '←',
      LogicalKeyboardKey.arrowRight => '→',
      final key when key.keyLabel.length == 1 => key.keyLabel.toUpperCase(),
      final key => key.keyLabel,
    };
    if (platform.isMacOS) return [if (alt) '⌥', if (shift) '⇧', '⌘', k];
    return ['Ctrl', if (alt) 'Alt', if (shift) 'Shift', k];
  }

  String shortcutLabel(AppPlatform platform) {
    final keys = shortcutKeys(platform);
    return platform.isMacOS ? keys.join() : keys.join('+');
  }

  bool matches(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return true;
    return label.toLowerCase().contains(q) ||
        (subtitle?.toLowerCase().contains(q) ?? false) ||
        keywords.any((k) => k.toLowerCase().contains(q));
  }
}

/// Binds [commands] to the keyboard on platforms without a native menu bar,
/// and to the menu bar on macOS. On macOS the menu owns the key equivalents,
/// so they are not also registered with [Shortcuts] (that would double-fire).
class AppCommandScope extends StatelessWidget {
  const AppCommandScope({
    super.key,
    required this.platform,
    required this.commands,
    required this.appName,
    required this.child,
    this.settingsCommandId,
  });

  final AppPlatform platform;
  final List<AppCommand> commands;
  final String appName;

  /// On macOS this command goes in the app menu ("Settings…  ⌘,").
  final String? settingsCommandId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (platform.hasNativeMenuBar) {
      return PlatformMenuBar(menus: _macMenus(), child: child);
    }
    return CallbackShortcuts(
      bindings: {
        for (final c in commands)
          if (c.enabled && c.hasShortcut) c.activator(platform)!: c.onInvoke,
      },
      child: Focus(autofocus: true, child: child),
    );
  }

  List<PlatformMenuItem> _macMenus() {
    PlatformMenuItem item(AppCommand c, {String? label}) => PlatformMenuItem(
      label: label ?? c.label,
      shortcut: c.activator(platform),
      onSelected: c.enabled ? c.onInvoke : null,
    );
    List<PlatformMenuItem> group(CommandGroup g) => [
      for (final c in commands)
        if (c.group == g && c.id != settingsCommandId) item(c),
    ];
    final settings = commands.where((c) => c.id == settingsCommandId).firstOrNull;

    return [
      PlatformMenu(
        label: appName,
        menus: [
          if (PlatformProvidedMenuItem.hasMenu(PlatformProvidedMenuItemType.about))
            const PlatformMenuItemGroup(members: [PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.about)]),
          if (settings != null) PlatformMenuItemGroup(members: [item(settings, label: 'Settings…')]),
          if (PlatformProvidedMenuItem.hasMenu(PlatformProvidedMenuItemType.servicesSubmenu))
            const PlatformMenuItemGroup(
              members: [PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.servicesSubmenu)],
            ),
          if (PlatformProvidedMenuItem.hasMenu(PlatformProvidedMenuItemType.hide))
            const PlatformMenuItemGroup(
              members: [
                PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.hide),
                PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.hideOtherApplications),
                PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.showAllApplications),
              ],
            ),
          if (PlatformProvidedMenuItem.hasMenu(PlatformProvidedMenuItemType.quit))
            const PlatformMenuItemGroup(members: [PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.quit)]),
        ],
      ),
      for (final g in CommandGroup.values)
        if (group(g).isNotEmpty || g == CommandGroup.view)
          PlatformMenu(
            label: g.label,
            menus: [
              ...group(g),
              if (g == CommandGroup.view &&
                  PlatformProvidedMenuItem.hasMenu(PlatformProvidedMenuItemType.toggleFullScreen))
                const PlatformMenuItemGroup(
                  members: [PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.toggleFullScreen)],
                ),
            ],
          ),
      if (PlatformProvidedMenuItem.hasMenu(PlatformProvidedMenuItemType.minimizeWindow))
        const PlatformMenu(
          label: 'Window',
          menus: [
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.minimizeWindow),
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.zoomWindow),
            PlatformProvidedMenuItem(type: PlatformProvidedMenuItemType.arrangeWindowsInFront),
          ],
        ),
    ];
  }
}
