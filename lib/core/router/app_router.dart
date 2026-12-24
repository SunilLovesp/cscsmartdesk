import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/debug_hooks.dart';
import '../../features/applications/presentation/application_tracker_screen.dart';
import '../../features/autofill/presentation/autofill_screen.dart';
import '../../features/backup/presentation/backup_screen.dart';
import '../../features/billing/presentation/billing_screen.dart';
import '../../features/billing/presentation/cashbook_screen.dart';
import '../../features/billing/presentation/khata_screen.dart';
import '../../features/billing/presentation/reports_screen.dart';
import '../../features/crm/presentation/customer_detail_screen.dart';
import '../../features/customers/presentation/customers_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/documents/presentation/document_preview_screen.dart';
import '../../features/documents/presentation/documents_screen.dart';
import '../../features/guide/presentation/service_guide_screen.dart';
import '../../features/hindi/presentation/hindi_typing_screen.dart';
import '../../features/id_cards/presentation/id_cards_screen.dart';
import '../../features/license/presentation/license_screen.dart';
import '../../features/lock/presentation/lock_screen.dart';
import '../../features/pdf_tools/presentation/pdf_tools_screen.dart';
import '../../features/photo_tools/presentation/photo_tools_screen.dart';
import '../../features/portals/presentation/portal_dashboard_screen.dart';
import '../../features/scanner/presentation/scanner_screen.dart';
import '../../features/sections/presentation/planned_section_screen.dart';
import '../../features/security_privacy/presentation/security_privacy_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/smart_browser/presentation/screens/smart_browser_screen.dart';
import '../../features/snippets/presentation/snippets_screen.dart';
import '../../features/tools/presentation/age_calculator_screen.dart';
import '../../features/tools/presentation/office_tools_screen.dart';
import '../../features/wallet/presentation/wallet_screen.dart';
import '../../security/app_lock_controller.dart';
import '../../widgets/shell/app_shell.dart';
import '../navigation/app_sections.dart';
import '../theme/app_tokens.dart';
import 'app_routes.dart';

/// Navigator above the shell; used for dialogs opened from shortcuts.
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Screens for sections that are built. Everything else in [AppSections.all]
/// gets [PlannedSectionScreen].
Widget? _screenFor(AppSection section) => switch (section.id) {
  'dashboard' => const DashboardScreen(),
  'document-studio' => const DocumentsScreen(),
  'id-card-formatter' => const IdCardsScreen(),
  'pdf-tools' => const PdfToolsScreen(),
  'customers' => const CustomersScreen(),
  'auto-fill' => const AutofillScreen(),
  'portals' => const PortalDashboardScreen(),
  'smart-browser' => const SmartBrowserScreen(),
  'whatsapp' => const SmartBrowserScreen(),
  'service-guide' => const ServiceGuideScreen(),
  'billing' => const BillingScreen(),
  'khata' => const KhataScreen(),
  'cashbook' => const CashbookScreen(),
  'wallet' => const WalletScreen(),
  'backup' => const BackupScreen(),
  'license' => const LicenseScreen(),
  'snippets' => const SnippetsScreen(),
  'age-calculator' => const AgeCalculatorScreen(),
  'hindi-typing' => const HindiTypingScreen(),
  'reports' => const ReportsScreen(),
  'scanner' => const ScannerScreen(),
  'security' => const SecurityPrivacyScreen(),
  'settings' => const SettingsScreen(),
  _ => null,
};

/// Quick fade with a slight upward slide between pages.
Page<void> _fadePage(GoRouterState state, Widget child) => CustomTransitionPage<void>(
  key: state.pageKey,
  child: child,
  transitionDuration: AppDurations.medium,
  reverseTransitionDuration: AppDurations.fast,
  transitionsBuilder: (context, animation, _, child) {
    final curved = CurvedAnimation(parent: animation, curve: AppDurations.curve);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.012), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  },
);

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever the lock state changes.
  final refresh = ValueNotifier<int>(0);
  ref.listen(appLockProvider.select((s) => s.locked), (_, _) => refresh.value++);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    refreshListenable: refresh,
    redirect: (context, state) {
      final locked = ref.read(appLockProvider).locked;
      final atLock = state.matchedLocation == AppRoutes.lock;
      if (locked && !atLock) return AppRoutes.lock;
      if (!locked && atLock) return AppRoutes.dashboard;
      if (state.matchedLocation == '/') return AppRoutes.dashboard;
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.dashboard),
      GoRoute(path: AppRoutes.lock, pageBuilder: (_, state) => _fadePage(state, const LockScreen())),
      ShellRoute(
        builder: (context, state, child) => AppShell(location: state.matchedLocation, child: child),
        routes: [
          for (final section in AppSections.all)
            GoRoute(
              path: section.path,
              pageBuilder: (_, state) => _fadePage(
                state,
                LicenseGate(
                  section: section,
                  child: switch (section) {
                    AppSections.photoResizer => PhotoToolsScreen(documentId: state.uri.queryParameters['doc']),
                    AppSections.applicationTracker => ApplicationTrackerScreen(
                      initialTab: TrackerTab.parse(state.uri.queryParameters['tab']),
                    ),
                    AppSections.officeTools => OfficeToolsScreen(
                      initial: OfficeTool.parse(state.uri.queryParameters['tool']),
                    ),
                    _ => _screenFor(section) ?? PlannedSectionScreen(section: section),
                  },
                ),
              ),
              routes: [
                if (section == AppSections.documentStudio)
                  GoRoute(
                    path: ':id',
                    pageBuilder: (_, state) => _fadePage(
                      state,
                      LicenseGate(
                        section: section,
                        child: DocumentPreviewScreen(documentId: state.pathParameters['id']!),
                      ),
                    ),
                  ),
                if (section == AppSections.customers)
                  GoRoute(
                    path: ':id',
                    pageBuilder: (_, state) => _fadePage(
                      state,
                      CustomerDetailScreen(
                        customerId: state.pathParameters['id']!,
                        initialTab: CustomerTab.parse(state.uri.queryParameters['tab']),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    ],
  );

  registerDebugHooks(ref, router);
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
