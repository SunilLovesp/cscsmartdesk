import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/navigation/app_sections.dart';
import '../../core/providers/core_providers.dart';
import '../../core/shortcuts/app_commands.dart';
import '../../core/theme/app_tokens.dart';
import '../../features/backup/presentation/backup_jobs.dart';
import '../../features/crm/presentation/crm_providers.dart';
import '../../features/customers/presentation/customer_privacy.dart';
import '../../features/documents/presentation/organizer.dart';
import '../../features/drop/global_drop.dart';
import '../../features/license/presentation/license_screen.dart';
import '../../features/notifications/presentation/notifications_controller.dart';
import '../../features/settings/presentation/settings_controller.dart';
import '../../features/smart_browser/data/repositories/history_repository.dart';
import '../../features/smart_browser/presentation/screens/smart_browser_screen.dart';
import 'app_sidebar.dart';
import 'app_top_bar.dart';
import 'shell_commands.dart';

/// Main window frame: sidebar, top bar, keyboard shortcuts / menu bar and
/// the routed page.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(systemNoticesProvider);
    ref.watch(customerCleanupProvider);
    ref.watch(reminderAlertsProvider);
    ref.watch(billSplitBackfillProvider);
    ref.watch(storageNoticesProvider);
    ref.watch(autoBackupProvider);
    ref.watch(documentExpiryAlertsProvider);
    ref.watch(historyMaintenanceProvider);
    final platform = ref.watch(appPlatformProvider);
    final userCollapsed = ref.watch(settingsControllerProvider.select((s) => s.sidebarCollapsed));
    final narrow = MediaQuery.sizeOf(context).width < AppBreakpoints.sidebarAutoCollapse;
    // Until the user chooses, the sidebar follows the window width.
    final collapsed = userCollapsed ?? narrow;

    final commands = buildShellCommands(
      ref,
      location: location,
      toggleSidebar: () => ref.read(settingsControllerProvider.notifier).setSidebarCollapsed(!collapsed),
    );
    final byId = {for (final c in commands) c.id: c};

    return AppCommandScope(
      platform: platform,
      appName: AppConstants.appName,
      commands: commands,
      settingsCommandId: settingsCommandId,
      child: Scaffold(
        body: GlobalDropCatcher(
          child: Row(
            children: [
              AppSidebar(
                selected: AppSections.forLocation(location),
                collapsed: collapsed,
                onSelect: (s) => context.go(s.path),
                onToggle: byId['sidebar']!.onInvoke,
                shortcutFor: (s) {
                  final c = byId['go.${s.id}'];
                  return c != null && c.hasShortcut ? c.shortcutLabel(platform) : null;
                },
              ),
              Expanded(
                child: Column(
                  children: [
                    AppTopBar(commands: commands),
                    const LicenseBanner(),
                    Expanded(
                      child: ClipRect(
                        // The browser stays alive (tabs, pages) while other modules are open.
                        child: SmartBrowserHost(
                          visible: const {
                            AppSections.smartBrowser,
                            AppSections.whatsapp,
                          }.contains(AppSections.forLocation(location)),
                          whatsapp: AppSections.forLocation(location) == AppSections.whatsapp,
                          child: child,
                        ),
                      ),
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
