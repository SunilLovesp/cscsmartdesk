import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../autofill/presentation/autofill_navigation.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_editor_dialog.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../customers/presentation/privacy_gate.dart';
import '../../documents/domain/document_folders.dart';
import '../../documents/presentation/organizer.dart';
import '../domain/crm_models.dart';
import 'crm_providers.dart';
import 'tabs/applications_tab.dart';
import 'tabs/billing_tab.dart';
import 'tabs/documents_tab.dart';
import 'tabs/history_tab.dart';
import 'tabs/notes_tab.dart';
import 'tabs/profile_tab.dart';

/// Tabs on the customer page, in order. Used in links (?tab=billing).
enum CustomerTab {
  history('History', Icons.history),
  applications('Applications', Icons.assignment_outlined),
  billing('Billing', Icons.receipt_long_outlined),
  documents('Documents', Icons.folder_outlined),
  notes('Notes', Icons.sticky_note_2_outlined),
  profile('Profile', Icons.badge_outlined);

  const CustomerTab(this.label, this.icon);
  final String label;
  final IconData icon;

  static CustomerTab parse(String? name) => values.where((t) => t.name == name).firstOrNull ?? history;
}

String customerPath(String id, {CustomerTab? tab}) =>
    '${AppSections.customers.path}/$id${tab == null ? '' : '?tab=${tab.name}'}';

/// Everything about one customer: history, applications, billing,
/// documents, notes and profile.
class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customerId, this.initialTab = CustomerTab.history});
  final String customerId;
  final CustomerTab initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(legacyNotesMigrationProvider);
    final unlocked = ref.watch(customerPrivacyProvider);
    final profile = ref.watch(customerByIdProvider(customerId));
    final p = profile.value;
    final back = IconButton(
      tooltip: 'All customers',
      onPressed: () => context.go(AppSections.customers.path),
      icon: const Icon(Icons.arrow_back),
    );
    if (!unlocked || p == null) {
      return PageScaffold(
        title: 'Customer',
        actions: [back],
        body: PrivacyGate(
          child: profile.isLoading
              ? const Center(child: CircularProgressIndicator())
              : EmptyState(
                  icon: Icons.person_off_outlined,
                  title: 'Customer not found',
                  message: 'They may have been deleted, or removed by cleanup.',
                  action: FilledButton(
                    onPressed: () => context.go(AppSections.customers.path),
                    child: const Text('All customers'),
                  ),
                ),
        ),
      );
    }
    return PageScaffold(
      title: p.fullName,
      subtitle: p.temporary ? 'Temporary customer' : 'Customer since ${_date(context, p.createdAt)}',
      padBody: false,
      actions: [
        back,
        OutlinedButton.icon(
          onPressed: () => showCustomerEditor(context, profile: p),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Edit'),
        ),
        OutlinedButton.icon(
          onPressed: () {
            ref.read(docFolderProvider.notifier).set(DocFolder.customer(p.id));
            ref.read(docSelectionProvider.notifier).set(const {});
            context.go(AppSections.documentStudio.path);
          },
          icon: const Icon(Icons.folder_shared_outlined, size: 18),
          label: const Text('Document folder'),
        ),
        FilledButton.tonalIcon(
          onPressed: () {
            ref.read(autofillNavProvider.notifier).fillFor(p.id);
            context.go(AppSections.autoFill.path);
          },
          icon: const Icon(Icons.edit_note, size: 18),
          label: const Text('Fill a form'),
        ),
        PopupMenuButton<String>(
          tooltip: 'More',
          onSelected: (v) async {
            if (v == 'permanent') {
              await ref.read(customerRepositoryProvider).save(p.copyWith(temporary: false, expiresAt: null));
              showAppMessage('${p.fullName} is now a saved customer');
            } else if (v == 'delete' && context.mounted) {
              await deleteCustomerFlow(context, ref, p);
            }
          },
          itemBuilder: (_) => [
            if (p.temporary)
              const PopupMenuItem(
                value: 'permanent',
                child: ListTile(leading: Icon(Icons.push_pin_outlined), title: Text('Keep as saved customer')),
              ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete customer…')),
            ),
          ],
        ),
      ],
      body: PrivacyGate(
        child: _DetailBody(profile: p, initialTab: initialTab),
      ),
    );
  }
}

String _date(BuildContext context, DateTime d) => MaterialLocalizations.of(context).formatMediumDate(d);

/// Asks (with the PIN when set) and deletes a customer with everything
/// linked to them.
Future<bool> deleteCustomerFlow(BuildContext context, WidgetRef ref, CustomerProfile p) async {
  final repo = ref.read(customerRepositoryProvider);
  final f = await repo.footprint(p.id);
  if (!context.mounted) return false;
  final also = f.describe();
  final warnings = [
    if (f.duePaise > 0) '${formatInr(f.duePaise)} is still due from them.',
    if (f.openApplications > 0)
      '${f.openApplications} application${f.openApplications == 1 ? ' is' : 's are'} still open.',
  ];
  final ok = await ref
      .read(customerPrivacyProvider.notifier)
      .confirmSensitive(
        context,
        title: 'Delete ${p.fullName}?',
        message: [
          'Their profile${also.isEmpty ? '' : ', $also'} and history will be permanently deleted from this computer.',
          if (f.bills > 0)
            'Their ${f.bills == 1 ? 'bill stays' : '${f.bills} bills stay'} in your accounts and reports, without their name.',
          ...warnings,
        ].join('\n\n'),
        action: 'Delete',
      );
  if (!ok) return false;
  await repo.delete(p.id);
  showAppMessage('${p.fullName} deleted');
  if (context.mounted) context.go(AppSections.customers.path);
  return true;
}

class _DetailBody extends ConsumerStatefulWidget {
  const _DetailBody({required this.profile, required this.initialTab});
  final CustomerProfile profile;
  final CustomerTab initialTab;

  @override
  ConsumerState<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends ConsumerState<_DetailBody> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: CustomerTab.values.length,
    vsync: this,
    initialIndex: widget.initialTab.index,
  );

  @override
  void didUpdateWidget(covariant _DetailBody old) {
    super.didUpdateWidget(old);
    if (old.initialTab != widget.initialTab) _tabs.animateTo(widget.initialTab.index);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    return Padding(
      padding: pageScrollPadding.copyWith(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(profile: p),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TabBar(
                    controller: _tabs,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      for (final t in CustomerTab.values)
                        Tab(
                          height: 46,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [Icon(t.icon, size: 18), const SizedBox(width: 8), Text(t.label)],
                          ),
                        ),
                    ],
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: TabBarView(
                      controller: _tabs,
                      children: [
                        HistoryTab(customerId: p.id),
                        ApplicationsTab(customerId: p.id),
                        BillingTab(customerId: p.id),
                        DocumentsTab(customerId: p.id),
                        NotesTab(customerId: p.id),
                        ProfileTab(profile: p),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends ConsumerStatefulWidget {
  const _Header({required this.profile});
  final CustomerProfile profile;

  @override
  ConsumerState<_Header> createState() => _HeaderState();
}

class _HeaderState extends ConsumerState<_Header> {
  bool _revealed = false;
  Timer? _hide;

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _toggle() {
    _hide?.cancel();
    setState(() => _revealed = !_revealed);
    if (_revealed) {
      _hide = Timer(const Duration(seconds: 20), () {
        if (mounted) setState(() => _revealed = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final s = ref.watch(customerSummariesProvider)[p.id] ?? const CustomerSummary();
    final files = ref.watch(customerFilesProvider(p.id)).value?.length;
    final c = context.appColors;
    final contact = [
      if (p.mobile.isNotEmpty) _revealed ? p.mobile : p.maskedMobile,
      if (p.email.isNotEmpty) _revealed ? p.email : maskEmail(p.email),
      if (p.address.district.isNotEmpty) p.address.district,
    ].where((x) => x.isNotEmpty).join('  ·  ');

    Widget stat(String label, String value, {Color? color, IconData? icon}) => Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: color), const SizedBox(width: 4)],
              Text(value, style: theme.textTheme.titleMedium?.copyWith(color: color)),
            ],
          ),
        ],
      ),
    );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            child: Text(p.fullName.isEmpty ? '?' : p.fullName[0].toUpperCase(), style: theme.textTheme.titleLarge),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(contact.isEmpty ? 'No contact details' : contact)),
                    IconButton(
                      tooltip: _revealed ? 'Hide' : 'Show for 20 seconds',
                      visualDensity: VisualDensity.compact,
                      onPressed: _toggle,
                      icon: Icon(_revealed ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                    ),
                    if (p.temporary) ...[
                      const SizedBox(width: AppSpacing.sm),
                      StatusPill(
                        p.expiresAt == null
                            ? 'Temporary'
                            : 'Temporary · deletes ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(p.expiresAt!))}'
                                  '${DateUtils.isSameDay(p.expiresAt, DateTime.now()) ? '' : ' ${loc.formatShortMonthDay(p.expiresAt!)}'}',
                        tone: PillTone.warning,
                        icon: Icons.timer_outlined,
                        compact: true,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  runSpacing: AppSpacing.sm,
                  children: [
                    stat(
                      'Open applications',
                      '${s.openApplications}',
                      color: s.followUpsDue > 0 ? c.warning : null,
                      icon: s.followUpsDue > 0 ? Icons.notification_important_outlined : null,
                    ),
                    stat(
                      'Due',
                      s.duePaise > 0 ? formatInr(s.duePaise) : 'Nothing',
                      color: s.duePaise > 0 ? theme.colorScheme.error : c.success,
                    ),
                    stat('Total billed', formatInr(s.billedPaise)),
                    stat('Documents', files == null ? '–' : '$files'),
                    stat('Last served', p.lastUsedAt == null ? 'Not yet' : _relative(context, p.lastUsedAt!)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Today 3:40 PM", "Yesterday", "12 Dec".
String _relative(BuildContext context, DateTime t) {
  final loc = MaterialLocalizations.of(context);
  final now = DateTime.now();
  if (DateUtils.isSameDay(t, now)) return 'Today ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(t))}';
  if (DateUtils.isSameDay(t, now.subtract(const Duration(days: 1)))) return 'Yesterday';
  return loc.formatMediumDate(t);
}

String relativeTime(BuildContext context, DateTime t) => _relative(context, t);

/// "ramesh@example.com" → "r•••••@example.com".
String maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 0) return maskValue(email);
  return '${email[0]}${'•' * (at - 1).clamp(3, 8)}${email.substring(at)}';
}
