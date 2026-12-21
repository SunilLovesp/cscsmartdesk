import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../autofill/presentation/autofill_navigation.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../crm/presentation/customer_detail_screen.dart';
import '../../crm/presentation/tabs/applications_tab.dart';
import '../domain/customer_profile.dart';
import 'customer_editor_dialog.dart';
import 'customer_privacy.dart';
import 'privacy_gate.dart';

/// Customer management: dashboard counts, pending work and the customer
/// list. Counts come from plain columns and show while locked; names and
/// details need the privacy lock opened.
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _add({bool temporary = false}) async {
    final saved = await showCustomerEditor(context, temporary: temporary);
    if (saved != null && mounted) context.go(customerPath(saved.id));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(legacyNotesMigrationProvider);
    final unlocked = ref.watch(customerPrivacyProvider);
    return PageScaffold(
      title: AppSections.customers.label,
      subtitle: AppSections.customers.description,
      actions: [
        if (unlocked) ...[
          OutlinedButton.icon(
            onPressed: () => _add(temporary: true),
            icon: const Icon(Icons.timer_outlined, size: 18),
            label: const Text('Temporary customer'),
          ),
          FilledButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.person_add_alt, size: 18),
            label: const Text('New customer'),
          ),
          IconButton(
            tooltip: 'Lock customer data now',
            onPressed: ref.read(customerPrivacyProvider.notifier).lock,
            icon: const Icon(Icons.lock_outline),
          ),
        ],
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Kpis(),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: PrivacyGate(
              child: AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TabBar(
                      controller: _tabs,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      tabs: const [
                        Tab(height: 46, text: 'Today\'s work'),
                        Tab(height: 46, text: 'All customers'),
                      ],
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: TabBarView(controller: _tabs, children: const [_PendingWork(), _CustomerList()]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Kpis extends ConsumerWidget {
  const _Kpis();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(crmStatsProvider).value;
    final c = context.appColors;
    String n(int? v) => v == null ? '–' : '$v';
    return ResponsiveGrid(
      minItemWidth: 200,
      maxColumns: 5,
      children: [
        StatTile(
          label: 'Total customers',
          value: n(s?.totalCustomers),
          icon: Icons.people_alt_outlined,
          caption: 'Saved and temporary',
        ),
        StatTile(
          label: 'New today',
          value: n(s?.newToday),
          icon: Icons.person_add_alt,
          color: c.success,
          caption: s == null ? null : '${s.servedToday} served today',
        ),
        StatTile(
          label: 'Pending applications',
          value: n(s?.pendingApplications),
          icon: Icons.assignment_outlined,
          color: Colors.indigo,
          caption: s == null || s.followUpsDue == 0 ? 'No follow-ups due' : '${s.followUpsDue} follow-up due',
        ),
        StatTile(
          label: 'Pending payments',
          value: s == null ? '–' : formatInr(s.pendingPaise),
          icon: Icons.currency_rupee,
          color: s != null && s.pendingPaise > 0 ? Theme.of(context).colorScheme.error : c.warning,
          caption: s == null
              ? null
              : '${s.billsWithDues} bill${s.billsWithDues == 1 ? '' : 's'} · '
                    '${s.customersWithDues} customer${s.customersWithDues == 1 ? '' : 's'}',
        ),
        StatTile(
          label: 'Collected today',
          value: s == null ? '–' : formatInr(s.collectedTodayPaise),
          icon: Icons.payments_outlined,
          color: c.success,
          caption: 'Payments recorded today',
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ today's work

class _PendingWork extends ConsumerWidget {
  const _PendingWork();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(customersProvider).value?.profiles ?? const <CustomerProfile>[];
    final byId = {for (final p in profiles) p.id: p};
    final summaries = ref.watch(customerSummariesProvider);
    final apps = ref.watch(applicationsProvider).value ?? const <ServiceApplication>[];
    final now = DateTime.now();

    final recent = [
      for (final p in profiles)
        if (p.lastUsedAt != null) p,
    ]..sort((a, b) => b.lastUsedAt!.compareTo(a.lastUsedAt!));
    final owing = [
      for (final e in summaries.entries)
        if (e.value.duePaise > 0 && byId.containsKey(e.key)) (byId[e.key]!, e.value),
    ]..sort((a, b) => b.$2.duePaise.compareTo(a.$2.duePaise));
    // Applications needing attention: overdue first, then those with a
    // follow-up due, then by expected date.
    final followUpApps = {
      for (final r in ref.watch(remindersProvider).value ?? const <CustomerReminder>[])
        if (r.isDue(now) && r.applicationId != null) r.applicationId!,
    };
    int rank(ServiceApplication a) => a.isOverdue(now) ? 0 : (followUpApps.contains(a.id) ? 1 : 2);
    final open =
        [
          for (final a in apps)
            if (a.status.isActive && byId.containsKey(a.customerId)) a,
        ]..sort((a, b) {
          final r = rank(a).compareTo(rank(b));
          if (r != 0) return r;
          final byExpected = (a.expectedOn ?? DateTime(9999)).compareTo(b.expectedOn ?? DateTime(9999));
          return byExpected != 0 ? byExpected : a.createdAt.compareTo(b.createdAt);
        });

    final recentCard = _Panel(
      title: 'Recently served',
      icon: Icons.history,
      empty: 'Customers you bill, file applications for or fill forms for appear here.',
      children: [
        for (final p in recent.take(10))
          ListTile(
            dense: true,
            leading: CircleAvatar(radius: 16, child: Text(p.fullName.isEmpty ? '?' : p.fullName[0].toUpperCase())),
            title: Text(p.fullName, overflow: TextOverflow.ellipsis),
            subtitle: Text(relativeTime(context, p.lastUsedAt!)),
            trailing: (summaries[p.id]?.duePaise ?? 0) > 0
                ? StatusPill('${formatInr(summaries[p.id]!.duePaise)} due', tone: PillTone.danger, compact: true)
                : null,
            onTap: () => context.go(customerPath(p.id)),
          ),
      ],
    );
    final paymentsCard = _Panel(
      title: 'Pending payments',
      icon: Icons.currency_rupee,
      empty: 'Nobody owes anything.',
      children: [
        for (final (p, s) in owing.take(15))
          ListTile(
            dense: true,
            title: Text(p.fullName, overflow: TextOverflow.ellipsis),
            subtitle: Text('${s.billsWithDues} unpaid bill${s.billsWithDues == 1 ? '' : 's'}'),
            trailing: Text(
              formatInr(s.duePaise, forceDecimals: true),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.error),
            ),
            onTap: () => context.go(customerPath(p.id, tab: CustomerTab.billing)),
          ),
        if (owing.length > 15) _More(owing.length - 15),
      ],
    );
    final appsCard = _Panel(
      title: 'Active applications',
      icon: Icons.assignment_outlined,
      empty: 'No active applications.',
      children: [
        for (final a in open.take(15))
          ListTile(
            dense: true,
            title: Text(a.service, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              [
                byId[a.customerId]!.fullName,
                if (a.isOverdue(now))
                  'overdue since ${MaterialLocalizations.of(context).formatShortMonthDay(a.expectedOn!)}'
                else if (followUpApps.contains(a.id))
                  'follow-up due'
                else if (a.expectedOn != null)
                  'expected ${MaterialLocalizations.of(context).formatShortMonthDay(a.expectedOn!)}',
              ].join(' · '),
              overflow: TextOverflow.ellipsis,
            ),
            leading: a.isOverdue(now)
                ? Icon(Icons.schedule, color: Theme.of(context).colorScheme.error, size: 20)
                : followUpApps.contains(a.id)
                ? Icon(Icons.notification_important_outlined, color: context.appColors.warning, size: 20)
                : const Icon(Icons.assignment_outlined, size: 20),
            trailing: StatusPill(a.status.label, tone: statusTone(a.status), compact: true),
            onTap: () => context.go(customerPath(a.customerId, tab: CustomerTab.applications)),
          ),
        if (open.length > 15) _More(open.length - 15),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 900) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              SizedBox(height: 320, child: appsCard),
              const SizedBox(height: AppSpacing.md),
              SizedBox(height: 320, child: paymentsCard),
              const SizedBox(height: AppSpacing.md),
              SizedBox(height: 320, child: recentCard),
            ],
          );
        }
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: appsCard),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: paymentsCard),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: recentCard),
            ],
          ),
        );
      },
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.icon, required this.empty, required this.children});
  final String title;
  final IconData icon;
  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
            child: Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(title, style: theme.textTheme.titleSmall),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: children.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(empty, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    children: children,
                  ),
          ),
        ],
      ),
    );
  }
}

class _More extends StatelessWidget {
  const _More(this.count);
  final int count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Text('and $count more — see All customers', style: Theme.of(context).textTheme.bodySmall),
  );
}

// ------------------------------------------------------------ customer list

enum _Filter {
  all('All'),
  dues('With dues'),
  open('Open applications'),
  followUp('Follow-up due'),
  temporary('Temporary');

  const _Filter(this.label);
  final String label;
}

enum _Sort {
  recent('Recently served'),
  name('Name'),
  newest('Newest');

  const _Sort(this.label);
  final String label;
}

class _CustomerList extends ConsumerStatefulWidget {
  const _CustomerList();

  @override
  ConsumerState<_CustomerList> createState() => _CustomerListState();
}

class _CustomerListState extends ConsumerState<_CustomerList> {
  String _query = '';
  var _filter = _Filter.all;
  var _sort = _Sort.recent;

  /// Why [p] matches the search, or null. Searches profile details and the
  /// customer's applications (service, reference number, portal).
  String? _match(CustomerProfile p, List<ServiceApplication> apps) {
    final q = _query;
    if (q.isEmpty) return '';
    final digits = q.replaceAll(RegExp(r'\D'), '');
    bool has(String v) => v.toLowerCase().contains(q);
    if (has(p.fullName) || has(p.fatherOrSpouseName)) return '';
    if (digits.length >= 3 && p.mobile.contains(digits)) return '';
    if (has(p.email) || has(p.address.singleLine)) return '';
    for (final d in p.documents) {
      if (d.number.isNotEmpty && has(d.number)) return 'Matched ${d.type.label}';
    }
    for (final a in apps) {
      if (a.referenceNumber.isNotEmpty && has(a.referenceNumber)) return 'Matched ref. ${a.referenceNumber}';
      if (has(a.service) || has(a.portal)) return 'Applied for ${a.service}';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summaries = ref.watch(customerSummariesProvider);
    final appsByCustomer = <String, List<ServiceApplication>>{};
    for (final a in ref.watch(applicationsProvider).value ?? const <ServiceApplication>[]) {
      appsByCustomer.putIfAbsent(a.customerId, () => []).add(a);
    }
    return ref
        .watch(customersProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (list) {
            final shown = <(CustomerProfile, String)>[];
            for (final p in list.profiles) {
              final s = summaries[p.id] ?? const CustomerSummary();
              final ok = switch (_filter) {
                _Filter.all => true,
                _Filter.dues => s.duePaise > 0,
                _Filter.open => s.openApplications > 0,
                _Filter.followUp => s.followUpsDue > 0,
                _Filter.temporary => p.temporary,
              };
              if (!ok) continue;
              final why = _match(p, appsByCustomer[p.id] ?? const []);
              if (why != null) shown.add((p, why));
            }
            switch (_sort) {
              case _Sort.recent:
                break; // Already ordered by last served / updated.
              case _Sort.name:
                shown.sort((a, b) => a.$1.fullName.toLowerCase().compareTo(b.$1.fullName.toLowerCase()));
              case _Sort.newest:
                shown.sort((a, b) => b.$1.createdAt.compareTo(a.$1.createdAt));
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: 340,
                        child: TextField(
                          decoration: const InputDecoration(
                            hintText: 'Search name, mobile, document or application no.',
                            prefixIcon: Icon(Icons.search, size: 20),
                          ),
                          onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                        ),
                      ),
                      for (final f in _Filter.values)
                        ChoiceChip(
                          label: Text(f.label),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      DropdownButton<_Sort>(
                        value: _sort,
                        underline: const SizedBox.shrink(),
                        items: [for (final s in _Sort.values) DropdownMenuItem(value: s, child: Text(s.label))],
                        onChanged: (s) => setState(() => _sort = s!),
                      ),
                      TextButton.icon(
                        onPressed: () => closeTheDay(ref),
                        icon: const Icon(Icons.nightlight_outlined, size: 18),
                        label: const Text('Close the day'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (list.unreadable > 0)
                  Container(
                    margin: const EdgeInsets.all(AppSpacing.md),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(color: context.appColors.dangerContainer, borderRadius: AppRadius.mdAll),
                    child: Text(
                      '${list.unreadable} record${list.unreadable == 1 ? '' : 's'} could not be decrypted (the key may have been '
                      'reset). They can be removed with "Erase all customer data" in Security & Privacy.',
                    ),
                  ),
                Expanded(
                  child: shown.isEmpty
                      ? EmptyState(
                          icon: Icons.people_outline,
                          title: list.profiles.isEmpty ? 'No customers yet' : 'No customers match',
                          message: list.profiles.isEmpty
                              ? 'Add a customer once, then track their applications, bills and documents in one place.'
                              : null,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          itemCount: shown.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 2),
                          itemBuilder: (context, i) => _CustomerTile(
                            profile: shown[i].$1,
                            matched: shown[i].$2,
                            summary: summaries[shown[i].$1.id] ?? const CustomerSummary(),
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
                  child: Text(
                    '${shown.length} of ${list.profiles.length} customer${list.profiles.length == 1 ? '' : 's'}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            );
          },
        );
  }
}

class _CustomerTile extends ConsumerStatefulWidget {
  const _CustomerTile({required this.profile, required this.summary, this.matched = ''});
  final CustomerProfile profile;
  final CustomerSummary summary;
  final String matched;

  @override
  ConsumerState<_CustomerTile> createState() => _CustomerTileState();
}

class _CustomerTileState extends ConsumerState<_CustomerTile> {
  bool _revealed = false;
  Timer? _hide;

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _reveal() {
    setState(() => _revealed = true);
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 20), () {
      if (mounted) setState(() => _revealed = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final s = widget.summary;
    final loc = MaterialLocalizations.of(context);
    final contact = [
      if (p.mobile.isNotEmpty) _revealed ? p.mobile : p.maskedMobile,
      if (p.address.district.isNotEmpty) p.address.district,
      if (p.dateOfBirth != null) _revealed ? 'DOB ${loc.formatCompactDate(p.dateOfBirth!)}' : 'DOB ••/••/••••',
      if (widget.matched.isNotEmpty) widget.matched,
    ].join(' · ');
    return ListTile(
      leading: CircleAvatar(child: Text(p.fullName.isEmpty ? '?' : p.fullName[0].toUpperCase())),
      title: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(p.fullName, overflow: TextOverflow.ellipsis),
          if (p.temporary)
            StatusPill(
              p.expiresAt == null
                  ? 'Temporary'
                  : 'Deletes ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(p.expiresAt!))}',
              tone: PillTone.warning,
              icon: Icons.timer_outlined,
              compact: true,
            ),
          if (s.duePaise > 0) StatusPill('${formatInr(s.duePaise)} due', tone: PillTone.danger, compact: true),
          if (s.openApplications > 0)
            StatusPill(
              '${s.openApplications} open',
              tone: s.followUpsDue > 0 ? PillTone.warning : PillTone.info,
              icon: s.followUpsDue > 0 ? Icons.notification_important_outlined : Icons.assignment_outlined,
              compact: true,
            ),
        ],
      ),
      subtitle: Text(contact),
      onTap: () => context.go(customerPath(p.id)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: _revealed ? 'Hide details' : 'Show details for 20 seconds',
            onPressed: _revealed ? () => setState(() => _revealed = false) : _reveal,
            icon: Icon(_revealed ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
          ),
          FilledButton.tonal(
            onPressed: () {
              ref.read(autofillNavProvider.notifier).fillFor(p.id);
              context.go(AppSections.autoFill.path);
            },
            child: const Text('Fill a form'),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) async {
              switch (v) {
                case 'edit':
                  await showCustomerEditor(context, profile: p);
                case 'delete':
                  await deleteCustomerFlow(context, ref, p);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: ListTile(leading: Icon(Icons.edit_outlined), title: Text('Edit')),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete…')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
