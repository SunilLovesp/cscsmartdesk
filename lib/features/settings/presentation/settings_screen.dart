import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../services/cloud/cloud_service.dart';
import '../../../services/device/device_info_service.dart';
import '../../../services/printing/print_service.dart';
import '../../../services/system/desktop_integration_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/page_scaffold.dart';
import '../domain/app_settings.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const gap = SizedBox(height: AppSpacing.xl);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PageScaffold(
      title: AppSections.settings.label,
      subtitle: AppSections.settings.description,
      padBody: false,
      body: ListView(
        padding: pageScrollPadding,
        children: [
          const SectionCard(title: 'Appearance', child: _AppearanceSettings()),
          gap,
          SectionCard(
            title: 'Security',
            child: ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: const Text('App lock, PIN and privacy'),
              subtitle: const Text('Moved to Security & Privacy'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(AppRoutes.security),
            ),
          ),
          gap,
          const SectionCard(title: 'Printing', child: _PrintingSettings()),
          gap,
          const SectionCard(title: 'This computer', child: _DesktopSettings()),
          gap,
          const SectionCard(title: 'About', child: _AboutSection()),
        ],
      ),
    );
  }
}

class _AppearanceSettings extends ConsumerWidget {
  const _AppearanceSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.contrast_rounded),
          title: const Text('Theme'),
          subtitle: const Text('System follows your Windows / macOS setting'),
          trailing: SegmentedButton<AppThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: AppThemeMode.system,
                label: Text('System'),
                icon: Icon(Icons.brightness_auto_outlined),
              ),
              ButtonSegment(value: AppThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
              ButtonSegment(value: AppThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => controller.setThemeMode(s.first),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.view_sidebar_outlined),
          title: const Text('Sidebar'),
          subtitle: const Text('Automatic collapses the sidebar on narrow windows'),
          trailing: SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 'auto', label: Text('Automatic')),
              ButtonSegment(value: 'expanded', label: Text('Expanded')),
              ButtonSegment(value: 'compact', label: Text('Compact')),
            ],
            selected: {
              switch (settings.sidebarCollapsed) {
                null => 'auto',
                false => 'expanded',
                true => 'compact',
              },
            },
            onSelectionChanged: (s) => controller.setSidebarCollapsed(switch (s.first) {
              'expanded' => false,
              'compact' => true,
              _ => null,
            }),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}

class _PrintingSettings extends ConsumerWidget {
  const _PrintingSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final printers = ref.watch(printersProvider);
    final selected = ref.watch(settingsControllerProvider.select((s) => s.preferredPrinterUrl));
    final controller = ref.read(settingsControllerProvider.notifier);

    return ListTile(
      leading: const Icon(Icons.print_outlined),
      title: const Text('Quick-print printer'),
      subtitle: const Text('Used by "Quick print" to skip the print dialog'),
      trailing: printers.when(
        loading: () => const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
        error: (e, _) => const Text('Printers unavailable'),
        data: (list) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<String?>(
              value: list.any((p) => p.url == selected) ? selected : null,
              hint: const Text('System dialog'),
              items: [
                const DropdownMenuItem(value: null, child: Text('None (always ask)')),
                for (final p in list)
                  DropdownMenuItem(value: p.url, child: Text(p.isDefault ? '${p.name} (default)' : p.name)),
              ],
              onChanged: (url) {
                final printer = list.where((p) => p.url == url).firstOrNull;
                controller.setPreferredPrinter(url: printer?.url, name: printer?.name);
              },
            ),
            IconButton(
              tooltip: 'Refresh printers',
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.invalidate(printersProvider),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopSettings extends ConsumerWidget {
  const _DesktopSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final desktop = ref.watch(desktopIntegrationProvider);
    final dirs = ref.watch(appDirectoriesProvider);
    final platform = ref.watch(appPlatformProvider);
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.folder_outlined),
          title: const Text('Data folder'),
          subtitle: Text(dirs.support.path, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: TextButton(
            onPressed: () async {
              try {
                await desktop.revealInFileManager(dirs.managedFiles.path);
              } catch (e) {
                showAppMessage('$e', error: true);
              }
            },
            child: Text(platform.isMacOS ? 'Show in Finder' : 'Open folder'),
          ),
        ),
        if (desktop.canCreateDesktopShortcut)
          ListTile(
            leading: const Icon(Icons.add_to_home_screen),
            title: const Text('Desktop shortcut'),
            subtitle: const Text('Add a ${AppConstants.appName} icon to the Windows desktop'),
            trailing: TextButton(
              onPressed: () async {
                try {
                  await desktop.createDesktopShortcut(name: AppConstants.appName);
                  showAppMessage('Shortcut created on the desktop');
                } catch (e) {
                  showAppMessage('$e', error: true);
                }
              },
              child: const Text('Create'),
            ),
          ),
      ],
    );
  }
}

class _AboutSection extends ConsumerWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(deviceProfileProvider);
    final cloud = ref.watch(cloudServiceProvider);
    return profile.when(
      loading: () => const ListTile(title: Text('Loading…')),
      error: (e, _) => ListTile(title: const Text('Device information unavailable'), subtitle: Text('$e')),
      data: (p) => Column(
        children: [
          _InfoTile('Version', '${p.appVersion} (${AppConfig.environment})'),
          _InfoTile('Computer', p.computerName),
          _InfoTile('Operating system', '${p.osName} ${p.osVersion}'.trim()),
          _InfoTile('Installation ID', p.installId, copyable: true),
          _InfoTile('Cloud', cloud.status.name),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(this.label, this.value, {this.copyable = false});
  final String label;
  final String value;
  final bool copyable;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    title: Text(label),
    subtitle: SelectableText(value.isEmpty ? '—' : value),
    trailing: copyable
        ? IconButton(
            tooltip: 'Copy',
            icon: const Icon(Icons.copy, size: 18),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              showAppMessage('Copied');
            },
          )
        : null,
  );
}
