import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../security/app_lock_controller.dart';
import '../../../services/cloud/cloud_service.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../documents/domain/document_item.dart';
import '../../documents/presentation/document_import.dart';
import '../../documents/presentation/documents_controller.dart';
import '../../documents/presentation/widgets/file_drop_zone.dart';
import '../../drop/global_drop.dart';
import '../../settings/presentation/settings_controller.dart';

/// Tools featured on the dashboard, in order.
const _quickTools = [
  AppSections.documentStudio,
  AppSections.scanner,
  AppSections.photoResizer,
  AppSections.idCardFormatter,
  AppSections.pdfTools,
  AppSections.billing,
];

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static String _greeting(DateTime now) => switch (now.hour) {
    < 12 => 'Good morning',
    < 17 => 'Good afternoon',
    _ => 'Good evening',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final loc = MaterialLocalizations.of(context);
    final docs = ref.watch(documentsListProvider).value;
    final platform = ref.watch(appPlatformProvider);

    return PageScaffold(
      title: _greeting(now),
      subtitle: '${loc.formatFullDate(now)} · Here is what is happening at your counter',
      actions: [
        OutlinedButton.icon(
          onPressed: () => context.go(AppRoutes.scanner),
          icon: const Icon(Icons.document_scanner_outlined, size: 18),
          label: const Text('Scan'),
        ),
        FilledButton.icon(
          onPressed: () => importWithPicker(ref),
          icon: const Icon(Icons.upload_file_rounded, size: 18),
          label: const Text('Import files'),
        ),
      ],
      padBody: false,
      body: FileDropZone(
        label: 'Drop photos, PDFs or folders: choose what to do next',
        onFiles: (paths) => showOpenWith(context, ref, paths),
        child: ListView(
          padding: pageScrollPadding,
          children: [
            _KpiRow(docs: docs),
            const SizedBox(height: AppSpacing.lg),
            const _CustomerPulse(),
            const SizedBox(height: AppSpacing.xl),
            Text('Quick tools', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            ResponsiveGrid(
              minItemWidth: 230,
              maxColumns: 3,
              children: [for (final s in _quickTools) _ToolCard(section: s)],
            ),
            const SizedBox(height: AppSpacing.xl),
            LayoutBuilder(
              builder: (context, c) {
                final recent = _RecentDocuments(docs: docs);
                const status = _SystemStatus();
                if (c.maxWidth < 760) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      recent,
                      const SizedBox(height: AppSpacing.xl),
                      status,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: recent),
                    const SizedBox(width: AppSpacing.xl),
                    const Expanded(flex: 2, child: status),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            _DropHint(platformName: platform.isMacOS ? 'Finder' : 'File Explorer'),
          ],
        ),
      ),
    );
  }
}

class _KpiRow extends ConsumerWidget {
  const _KpiRow({required this.docs});
  final List<DocumentItem>? docs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final printer = ref.watch(settingsControllerProvider.select((s) => s.preferredPrinterName));
    final c = context.appColors;
    final today = DateTime.now();
    bool isToday(DateTime d) => d.year == today.year && d.month == today.month && d.day == today.day;
    final todays = docs?.where((d) => isToday(d.createdAt)).toList();
    final scansToday = todays?.where((d) => d.source == DocumentSource.scanner).length;
    final totalBytes = docs?.fold<int>(0, (sum, d) => sum + d.sizeBytes);
    String n(int? v) => v == null ? '–' : '$v';

    return ResponsiveGrid(
      minItemWidth: 220,
      children: [
        StatTile(
          label: 'Documents stored',
          value: n(docs?.length),
          caption: totalBytes == null ? null : FileUtils.formatBytes(totalBytes),
          icon: Icons.folder_copy_outlined,
        ),
        StatTile(
          label: 'Added today',
          value: n(todays?.length),
          caption: 'Imported or scanned',
          icon: Icons.today_outlined,
          color: c.success,
        ),
        StatTile(
          label: 'Scans today',
          value: n(scansToday),
          caption: 'From the scanner',
          icon: Icons.document_scanner_outlined,
          color: Colors.indigo,
        ),
        StatTile(
          label: 'Quick-print printer',
          value: printer ?? 'Not set',
          caption: printer == null ? 'System dialog is used' : 'Ready for quick print',
          icon: Icons.print_outlined,
          color: c.warning,
        ),
      ],
    );
  }
}

/// Customer counts at a glance. Counts only (no names), so it shows while
/// customer data is locked.
class _CustomerPulse extends ConsumerWidget {
  const _CustomerPulse();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(crmStatsProvider).value;
    final theme = Theme.of(context);
    final c = context.appColors;
    if (s == null) return const SizedBox.shrink();
    Widget figure(String value, String label, {Color? color}) => Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.textTheme.titleLarge?.copyWith(color: color)),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
    return AppCard(
      onTap: () => context.go(AppSections.customers.path),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      child: Row(
        children: [
          const IconBadge(Icons.people_alt_outlined, size: 44),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Wrap(
              runSpacing: AppSpacing.sm,
              children: [
                figure('${s.totalCustomers}', 'customers'),
                figure('${s.newToday}', 'new today', color: c.success),
                figure(
                  '${s.pendingApplications}',
                  s.followUpsDue > 0
                      ? 'pending applications · ${s.followUpsDue} follow-up due'
                      : 'pending applications',
                  color: s.followUpsDue > 0 ? c.warning : null,
                ),
                figure(
                  formatInr(s.pendingPaise),
                  'pending payments',
                  color: s.pendingPaise > 0 ? theme.colorScheme.error : null,
                ),
                figure(formatInr(s.collectedTodayPaise), 'collected today'),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.section});
  final AppSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: () => context.go(section.path),
      padding: const EdgeInsets.all(AppSpacing.lg + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(section.icon, size: 44),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        section.label,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!section.available) ...[const SizedBox(width: AppSpacing.sm), const StatusPill('Soon')],
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  section.description,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentDocuments extends StatelessWidget {
  const _RecentDocuments({required this.docs});
  final List<DocumentItem>? docs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final recent = docs?.take(5).toList();
    return SectionCard(
      title: 'Recent documents',
      trailing: TextButton(onPressed: () => context.go(AppRoutes.documents), child: const Text('View all')),
      child: switch (recent) {
        null => const Padding(
          padding: EdgeInsets.all(AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
        [] => Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            children: [
              Icon(Icons.inbox_outlined, size: 36, color: theme.colorScheme.outline),
              const SizedBox(height: AppSpacing.sm),
              Text('No documents yet', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text('Imported and scanned files will appear here.', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        final items => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            children: [
              for (final d in items)
                ListTile(
                  leading: IconBadge(d.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined, size: 34),
                  title: Text(d.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    '${FileUtils.formatBytes(d.sizeBytes)} · ${loc.formatShortDate(d.createdAt)} '
                    '${loc.formatTimeOfDay(TimeOfDay.fromDateTime(d.createdAt))}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(AppRoutes.documentPreview(d.id)),
                ),
            ],
          ),
        ),
      },
    );
  }
}

class _SystemStatus extends ConsumerWidget {
  const _SystemStatus();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pin = ref.watch(appLockProvider.select((s) => s.pinConfigured));
    final cloud = ref.watch(cloudServiceProvider);
    final printer = ref.watch(settingsControllerProvider.select((s) => s.preferredPrinterName));

    Widget row(IconData icon, String title, String detail, StatusPill pill, String route) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(detail),
      trailing: pill,
      onTap: () => context.go(route),
    );

    return SectionCard(
      title: 'System status',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          children: [
            row(
              Icons.shield_outlined,
              'App lock',
              pin ? 'PIN protection is on' : 'Anyone can open the app',
              pin ? const StatusPill('On', tone: PillTone.success) : const StatusPill('Off', tone: PillTone.warning),
              AppRoutes.security,
            ),
            row(
              Icons.print_outlined,
              'Quick print',
              printer ?? 'No printer chosen',
              printer != null ? const StatusPill('Ready', tone: PillTone.success) : const StatusPill('Set up'),
              AppRoutes.settings,
            ),
            row(
              Icons.cloud_outlined,
              'Cloud backup',
              switch (cloud.status) {
                CloudStatus.ready => 'Connected',
                CloudStatus.disabled => 'Data stays on this computer',
                CloudStatus.notConfigured => 'Enabled but not configured',
                CloudStatus.failed => 'Could not connect',
              },
              switch (cloud.status) {
                CloudStatus.ready => const StatusPill('On', tone: PillTone.success),
                CloudStatus.failed => const StatusPill('Error', tone: PillTone.danger),
                _ => const StatusPill('Off'),
              },
              AppSections.backup.path,
            ),
          ],
        ),
      ),
    );
  }
}

class _DropHint extends StatelessWidget {
  const _DropHint({required this.platformName});
  final String platformName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: theme.colorScheme.outlineVariant, style: BorderStyle.solid),
        color: theme.colorScheme.primary.withValues(alpha: 0.04),
      ),
      child: Row(
        children: [
          Icon(Icons.file_download_outlined, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Tip: drag PDFs or images from $platformName anywhere onto this page to import them.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
