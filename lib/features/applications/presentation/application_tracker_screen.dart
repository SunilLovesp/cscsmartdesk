import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../customers/presentation/privacy_gate.dart';
import 'application_editor.dart';
import 'application_widgets.dart';

/// Tabs of the tracker, also used in links (?tab=follow-ups).
enum TrackerTab {
  applications('applications'),
  followUps('follow-ups');

  const TrackerTab(this.slug);
  final String slug;

  static TrackerTab parse(String? s) => values.where((t) => t.slug == s).firstOrNull ?? applications;
}

/// Application Status Tracker: every application across customers, with
/// dashboard counts, search, filters and follow-up reminders.
class ApplicationTrackerScreen extends ConsumerStatefulWidget {
  const ApplicationTrackerScreen({super.key, this.initialTab = TrackerTab.applications});
  final TrackerTab initialTab;

  @override
  ConsumerState<ApplicationTrackerScreen> createState() => _ApplicationTrackerScreenState();
}

class _ApplicationTrackerScreenState extends ConsumerState<ApplicationTrackerScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: TrackerTab.values.length,
    vsync: this,
    initialIndex: widget.initialTab.index,
  );

  /// Set by tapping a dashboard tile.
  _Quick? _quick;

  @override
  void didUpdateWidget(covariant ApplicationTrackerScreen old) {
    super.didUpdateWidget(old);
    if (old.initialTab != widget.initialTab) _tabs.animateTo(widget.initialTab.index);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _show(_Quick q) {
    setState(() => _quick = q);
    _tabs.animateTo(q == _Quick.followUps ? TrackerTab.followUps.index : TrackerTab.applications.index);
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = ref.watch(customerPrivacyProvider);
    return PageScaffold(
      title: AppSections.applicationTracker.label,
      subtitle: AppSections.applicationTracker.description,
      actions: [
        if (unlocked) ...[
          OutlinedButton.icon(
            onPressed: () => showReminderEditor(context),
            icon: const Icon(Icons.notification_add_outlined, size: 18),
            label: const Text('Reminder'),
          ),
          FilledButton.icon(
            onPressed: () => showApplicationEditor(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New application'),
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
          _Kpis(onTap: _show),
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
                        Tab(height: 46, text: 'Applications'),
                        Tab(height: 46, text: 'Follow-ups'),
                      ],
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: TabBarView(
                        controller: _tabs,
                        children: [
                          _ApplicationsList(key: ValueKey(_quick), quick: _quick),
                          const _FollowUps(),
                        ],
                      ),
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

/// Dashboard tiles that jump to a filtered list.
enum _Quick { pending, completed, rejected, today, overdue, followUps }

class _Kpis extends ConsumerWidget {
  const _Kpis({required this.onTap});
  final ValueChanged<_Quick> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(crmStatsProvider).value;
    final unlocked = ref.watch(customerPrivacyProvider);
    final c = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    String n(int? v) => v == null ? '–' : '$v';
    Widget tile(_Quick q, Widget child) =>
        unlocked ? InkWell(borderRadius: AppRadius.lgAll, onTap: () => onTap(q), child: child) : child;
    return ResponsiveGrid(
      minItemWidth: 160,
      maxColumns: 6,
      children: [
        tile(
          _Quick.pending,
          StatTile(
            label: 'Pending',
            value: n(s?.pendingApplications),
            icon: Icons.hourglass_top,
            color: scheme.primary,
            caption: 'Draft to review',
          ),
        ),
        tile(
          _Quick.completed,
          StatTile(
            label: 'Completed',
            value: n(s?.completedApplications),
            icon: Icons.task_alt,
            color: c.success,
            caption: 'Incl. delivered',
          ),
        ),
        tile(
          _Quick.rejected,
          StatTile(
            label: 'Rejected',
            value: n(s?.rejectedApplications),
            icon: Icons.block,
            color: scheme.error,
            caption: 'Not approved',
          ),
        ),
        tile(
          _Quick.today,
          StatTile(
            label: 'Submitted today',
            value: n(s?.submittedToday),
            icon: Icons.send_outlined,
            color: Colors.indigo,
            caption: 'Today\'s submissions',
          ),
        ),
        tile(
          _Quick.overdue,
          StatTile(
            label: 'Overdue',
            value: n(s?.overdueApplications),
            icon: Icons.schedule,
            color: (s?.overdueApplications ?? 0) > 0 ? scheme.error : c.warning,
            caption: 'Past due date',
          ),
        ),
        tile(
          _Quick.followUps,
          StatTile(
            label: 'Follow-ups due',
            value: n(s?.followUpsDue),
            icon: Icons.notifications_active_outlined,
            color: c.warning,
            caption: 'Today or earlier',
          ),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------- applications

enum _Group {
  all('All'),
  pending('Pending'),
  overdue('Overdue'),
  today('Submitted today'),
  completed('Completed'),
  rejected('Rejected'),
  cancelled('Cancelled');

  const _Group(this.label);
  final String label;

  bool test(ServiceApplication a, DateTime now) => switch (this) {
    all => true,
    pending => a.status.isPending,
    overdue => a.isOverdue(now),
    today => a.submittedOnDay(now),
    completed => a.status.isCompleted,
    rejected => a.status == ApplicationStatus.rejected,
    cancelled => a.status == ApplicationStatus.cancelled,
  };
}

enum _Period {
  any('Any time', null),
  week('Last 7 days', 7),
  month('Last 30 days', 30),
  quarter('Last 90 days', 90);

  const _Period(this.label, this.days);
  final String label;
  final int? days;
}

enum _Sort {
  newest('Newest first'),
  expected('Expected date'),
  customer('Customer name');

  const _Sort(this.label);
  final String label;
}

class _ApplicationsList extends ConsumerStatefulWidget {
  const _ApplicationsList({super.key, this.quick});
  final _Quick? quick;

  @override
  ConsumerState<_ApplicationsList> createState() => _ApplicationsListState();
}

class _ApplicationsListState extends ConsumerState<_ApplicationsList> {
  final _search = TextEditingController();
  String _query = '';
  late var _group = switch (widget.quick) {
    _Quick.pending => _Group.pending,
    _Quick.completed => _Group.completed,
    _Quick.rejected => _Group.rejected,
    _Quick.today => _Group.today,
    _Quick.overdue => _Group.overdue,
    _ => _Group.all,
  };
  ApplicationStatus? _status;
  String? _portal;
  String? _service;
  PaymentStatus? _payment;
  var _period = _Period.any;
  var _sort = _Sort.newest;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _filtered =>
      _query.isNotEmpty ||
      _group != _Group.all ||
      _status != null ||
      _portal != null ||
      _service != null ||
      _payment != null ||
      _period != _Period.any;

  void _clear() => setState(() {
    _search.clear();
    _query = '';
    _group = _Group.all;
    _status = null;
    _portal = null;
    _service = null;
    _payment = null;
    _period = _Period.any;
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final apps = ref.watch(applicationsProvider);
    final profiles = ref.watch(customersProvider).value?.profiles ?? const <CustomerProfile>[];
    final byId = {for (final p in profiles) p.id: p};
    final money = ref.watch(applicationMoneyProvider);
    return apps.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (all) {
        final portals = {
          for (final a in all)
            if (a.portal.isNotEmpty) a.portal,
        }.toList()..sort();
        final services = {for (final a in all) a.service}.toList()..sort();
        final q = _query;
        final digits = q.replaceAll(RegExp(r'\D'), '');
        final cutoff = _period.days == null ? null : DateUtils.dateOnly(now).subtract(Duration(days: _period.days!));
        final shown = all.where((a) {
          if (!_group.test(a, now)) return false;
          if (_status != null && a.status != _status) return false;
          if (_portal != null && a.portal != _portal) return false;
          if (_service != null && a.service != _service) return false;
          if (_payment != null && (money[a.id] ?? const ApplicationMoney()).statusFor(a) != _payment) return false;
          if (cutoff != null && (a.submittedOn ?? a.createdAt).isBefore(cutoff)) return false;
          if (q.isEmpty) return true;
          final c = byId[a.customerId];
          return a.service.toLowerCase().contains(q) ||
              a.portal.toLowerCase().contains(q) ||
              a.referenceNumber.toLowerCase().contains(q) ||
              a.notes.toLowerCase().contains(q) ||
              (c != null &&
                  (c.fullName.toLowerCase().contains(q) || (digits.length >= 3 && c.mobile.contains(digits))));
        }).toList();
        switch (_sort) {
          case _Sort.newest:
            shown.sort((a, b) => (b.submittedOn ?? b.createdAt).compareTo(a.submittedOn ?? a.createdAt));
          case _Sort.expected:
            shown.sort((a, b) => (a.expectedOn ?? DateTime(9999)).compareTo(b.expectedOn ?? DateTime(9999)));
          case _Sort.customer:
            shown.sort(
              (a, b) => (byId[a.customerId]?.fullName ?? '').toLowerCase().compareTo(
                (byId[b.customerId]?.fullName ?? '').toLowerCase(),
              ),
            );
        }

        Widget menu<T>(String label, T? value, List<(T, String)> options, ValueChanged<T?> onChanged) =>
            PopupMenuButton<T?>(
              tooltip: label,
              initialValue: value,
              onSelected: onChanged,
              itemBuilder: (_) => [
                PopupMenuItem<T?>(child: Text('Any ${label.toLowerCase()}')),
                for (final (v, l) in options) PopupMenuItem<T?>(value: v, child: Text(l)),
              ],
              child: Chip(
                avatar: Icon(Icons.filter_list, size: 16, color: value == null ? null : theme.colorScheme.primary),
                label: Text(value == null ? label : options.firstWhere((o) => o.$1 == value).$2),
                side: value == null ? null : BorderSide(color: theme.colorScheme.primary),
              ),
            );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 360,
                    child: TextField(
                      controller: _search,
                      decoration: const InputDecoration(
                        hintText: 'Search customer, mobile, service, portal or application no.',
                        prefixIcon: Icon(Icons.search, size: 20),
                      ),
                      onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                    ),
                  ),
                  for (final g in _Group.values)
                    ChoiceChip(
                      label: Text(g.label),
                      selected: _group == g,
                      onSelected: (_) => setState(() => _group = g),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  menu<ApplicationStatus>('Status', _status, [
                    for (final s in ApplicationStatus.values) (s, s.label),
                  ], (v) => setState(() => _status = v)),
                  menu<String>('Portal', _portal, [
                    for (final p in portals) (p, p),
                  ], (v) => setState(() => _portal = v)),
                  menu<String>('Service', _service, [
                    for (final s in services) (s, s),
                  ], (v) => setState(() => _service = v)),
                  menu<PaymentStatus>('Payment', _payment, [
                    for (final p in PaymentStatus.values) (p, p.label),
                  ], (v) => setState(() => _payment = v)),
                  menu<_Period>('Submitted', _period == _Period.any ? null : _period, [
                    for (final p in _Period.values.skip(1)) (p, p.label),
                  ], (v) => setState(() => _period = v ?? _Period.any)),
                  if (_filtered)
                    TextButton.icon(
                      onPressed: _clear,
                      icon: const Icon(Icons.clear, size: 18),
                      label: const Text('Clear filters'),
                    ),
                  const SizedBox(width: AppSpacing.lg),
                  DropdownButton<_Sort>(
                    value: _sort,
                    underline: const SizedBox.shrink(),
                    items: [for (final s in _Sort.values) DropdownMenuItem(value: s, child: Text(s.label))],
                    onChanged: (s) => setState(() => _sort = s!),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: shown.isEmpty
                  ? EmptyState(
                      icon: Icons.assignment_outlined,
                      title: all.isEmpty ? 'No applications yet' : 'No applications match',
                      message: all.isEmpty
                          ? 'Record each application with its number, dates and charges, then update the status '
                                'as it moves.'
                          : null,
                      action: all.isEmpty
                          ? FilledButton.icon(
                              onPressed: () => showApplicationEditor(context),
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('New application'),
                            )
                          : TextButton(onPressed: _clear, child: const Text('Clear filters')),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, i) =>
                          ApplicationTile(app: shown[i], customer: byId[shown[i].customerId], showCustomer: true),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.sm),
              child: Text('${shown.length} of ${all.length} applications', style: theme.textTheme.bodySmall),
            ),
          ],
        );
      },
    );
  }
}

// ------------------------------------------------------------- follow-ups

class _FollowUps extends ConsumerWidget {
  const _FollowUps();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final reminders = ref.watch(remindersProvider).value ?? const <CustomerReminder>[];
    final profiles = {
      for (final p in ref.watch(customersProvider).value?.profiles ?? const <CustomerProfile>[]) p.id: p,
    };
    final apps = {for (final a in ref.watch(applicationsProvider).value ?? const <ServiceApplication>[]) a.id: a};

    final overdue = reminders.where((r) => r.isOverdue(now)).toList();
    final today = reminders.where((r) => r.isDue(now) && !r.isOverdue(now)).toList();
    final upcoming = reminders.where((r) => !r.done && !r.isDue(now)).toList();
    final done = reminders.where((r) => r.done).toList()..sort((a, b) => b.doneAt!.compareTo(a.doneAt!));

    Widget section(String title, List<CustomerReminder> list, {Color? color}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xs),
          child: Text('$title · ${list.length}', style: theme.textTheme.labelLarge?.copyWith(color: color)),
        ),
        for (final r in list)
          ReminderTile(
            reminder: r,
            customer: profiles[r.customerId],
            application: r.applicationId == null ? null : apps[r.applicationId],
          ),
      ],
    );

    if (reminders.isEmpty) {
      return EmptyState(
        icon: Icons.notifications_none,
        title: 'No follow-ups',
        message: 'Set a reminder when you save an application, or add one here, to call the customer back on time.',
        action: FilledButton.icon(
          onPressed: () => showReminderEditor(context),
          icon: const Icon(Icons.notification_add_outlined, size: 18),
          label: const Text('Add reminder'),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        if (overdue.isNotEmpty) section('Overdue', overdue, color: theme.colorScheme.error),
        if (today.isNotEmpty) section('Today', today, color: context.appColors.warning),
        if (upcoming.isNotEmpty) section('Upcoming', upcoming),
        if (overdue.isEmpty && today.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text('Nothing due today.', style: theme.textTheme.bodyMedium),
          ),
        if (done.isNotEmpty) section('Done recently', done.take(20).toList()),
      ],
    );
  }
}
