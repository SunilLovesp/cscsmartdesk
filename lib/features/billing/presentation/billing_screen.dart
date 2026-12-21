import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../crm/presentation/customer_detail_screen.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../customers/presentation/privacy_gate.dart';
import '../../settings/presentation/settings_controller.dart';
import 'bill_composer.dart';
import 'receipt_preview.dart';

/// Billing & Receipts: bills for walk-ins and customers, receipts, and the
/// counter price list.
class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({super.key});

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = ref.watch(customerPrivacyProvider);
    return PageScaffold(
      title: AppSections.billing.label,
      subtitle: AppSections.billing.description,
      actions: [
        OutlinedButton.icon(
          onPressed: () => showReceiptSettings(context),
          icon: const Icon(Icons.tune, size: 18),
          label: const Text('Receipt settings'),
        ),
        if (unlocked)
          FilledButton.icon(
            onPressed: () => showBillComposer(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New bill'),
          ),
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
                        Tab(height: 46, text: 'Bills'),
                        Tab(height: 46, text: 'Price list'),
                      ],
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: TabBarView(controller: _tabs, children: const [_Bills(), _PriceList()]),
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
    return ResponsiveGrid(
      minItemWidth: 220,
      children: [
        StatTile(
          label: 'Collected today',
          value: s == null ? '–' : formatInr(s.collectedTodayPaise),
          icon: Icons.payments_outlined,
          color: c.success,
          caption: 'All payment modes',
        ),
        StatTile(
          label: 'Pending payments',
          value: s == null ? '–' : formatInr(s.pendingPaise),
          icon: Icons.hourglass_bottom,
          color: s != null && s.pendingPaise > 0 ? Theme.of(context).colorScheme.error : c.warning,
          caption: s == null ? null : '${s.billsWithDues} unpaid bill${s.billsWithDues == 1 ? '' : 's'}',
        ),
        StatTile(
          label: 'Customers with dues',
          value: s == null ? '–' : '${s.customersWithDues}',
          icon: Icons.auto_stories_outlined,
          caption: 'See the Daily Khata',
        ),
      ],
    );
  }
}

enum _Period {
  today('Today', 0),
  week('Last 7 days', 7),
  month('Last 30 days', 30),
  all('All', null);

  const _Period(this.label, this.days);
  final String label;
  final int? days;
}

enum _Status {
  all('All'),
  unpaid('Unpaid'),
  part('Part paid'),
  paid('Paid');

  const _Status(this.label);
  final String label;
}

class _Bills extends ConsumerStatefulWidget {
  const _Bills();

  @override
  ConsumerState<_Bills> createState() => _BillsState();
}

class _BillsState extends ConsumerState<_Bills> {
  var _period = _Period.today;
  var _status = _Status.all;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prefix = ref.watch(settingsControllerProvider.select((s) => s.receiptPrefix));
    final profiles = {
      for (final p in ref.watch(customersProvider).value?.profiles ?? const <CustomerProfile>[]) p.id: p,
    };
    return ref
        .watch(billingProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (all) {
            final now = DateTime.now();
            final since = _period.days == null
                ? null
                : DateTime(now.year, now.month, now.day).subtract(Duration(days: _period.days!));
            final q = _query;
            final shown = all.where((b) {
              if (since != null && b.bill.createdAt.isBefore(since)) return false;
              final ok = switch (_status) {
                _Status.all => true,
                _Status.unpaid => b.paidPaise == 0 && !b.settled,
                _Status.part => b.paidPaise > 0 && !b.settled,
                _Status.paid => b.settled,
              };
              if (!ok) return false;
              if (q.isEmpty) return true;
              final name = b.bill.customerId == null
                  ? b.bill.walkInName
                  : (profiles[b.bill.customerId]?.fullName ?? '');
              return b.bill.receiptNo(prefix).toLowerCase().contains(q) ||
                  '${b.bill.number}' == q ||
                  name.toLowerCase().contains(q) ||
                  b.bill.items.any((i) => i.description.toLowerCase().contains(q));
            }).toList();
            final total = shown.fold(0, (s, b) => s + b.bill.totalPaise);
            final paid = shown.fold(0, (s, b) => s + b.paidPaise);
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
                        width: 300,
                        child: TextField(
                          decoration: const InputDecoration(
                            hintText: 'Receipt no., customer or service',
                            prefixIcon: Icon(Icons.search, size: 20),
                          ),
                          onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                        ),
                      ),
                      for (final p in _Period.values)
                        ChoiceChip(
                          label: Text(p.label),
                          selected: _period == p,
                          onSelected: (_) => setState(() => _period = p),
                        ),
                      const SizedBox(width: AppSpacing.md),
                      for (final s in _Status.values)
                        ChoiceChip(
                          label: Text(s.label),
                          selected: _status == s,
                          onSelected: (_) => setState(() => _status = s),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: shown.isEmpty
                      ? EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: all.isEmpty ? 'No bills yet' : 'No bills match',
                          message: all.isEmpty
                              ? 'Bill a walk-in customer or a saved customer, then print the receipt.'
                              : null,
                          action: FilledButton.icon(
                            onPressed: () => showBillComposer(context),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('New bill'),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          itemCount: shown.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, i) =>
                              _BillRow(entry: shown[i], customer: profiles[shown[i].bill.customerId], prefix: prefix),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.sm),
                  child: Text(
                    '${shown.length} bill${shown.length == 1 ? '' : 's'} · billed ${formatInr(total)} · '
                    'received ${formatInr(paid)}${total > paid ? ' · due ${formatInr(total - paid)}' : ''}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            );
          },
        );
  }
}

class _BillRow extends ConsumerWidget {
  const _BillRow({required this.entry, required this.customer, required this.prefix});
  final BillWithPayments entry;
  final CustomerProfile? customer;
  final String prefix;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final b = entry.bill;
    final ok = await ref
        .read(customerPrivacyProvider.notifier)
        .confirmSensitive(
          context,
          title: 'Delete receipt ${b.receiptNo(prefix)}?',
          message:
              'The bill (${formatInr(b.totalPaise)})'
              '${entry.payments.isEmpty ? '' : ' and its ${entry.payments.length} payment${entry.payments.length == 1 ? '' : 's'}'}'
              ' will be removed from your accounts. This is recorded in the access log.',
          action: 'Delete bill',
        );
    if (!ok) return;
    try {
      await ref.read(crmRepositoryProvider).deleteBill(b);
      showAppMessage('Bill deleted');
    } on AppException catch (e) {
      showAppMessage(e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final b = entry.bill;
    final who = b.customerId != null
        ? (customer?.fullName ?? 'Customer')
        : (b.walkInName.isNotEmpty ? '${b.walkInName} (walk-in)' : 'Walk-in');
    final modes = {for (final p in entry.payments) p.method.label}.join(' + ');
    return ListTile(
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Icon(b.customerId == null ? Icons.directions_walk : Icons.person_outline, size: 18),
      ),
      title: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(b.receiptNo(prefix), style: theme.textTheme.titleSmall),
          Text(who),
          if (entry.settled)
            const StatusPill('Paid', tone: PillTone.success, compact: true)
          else
            StatusPill(
              '${formatInr(entry.duePaise)} due',
              tone: entry.paidPaise == 0 ? PillTone.danger : PillTone.warning,
              compact: true,
            ),
          if (b.discountPaise > 0) StatusPill('Discount ${formatInr(b.discountPaise)}', compact: true),
        ],
      ),
      subtitle: Text(
        '${loc.formatShortDate(b.createdAt)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(b.createdAt))} · '
        '${b.items.map((i) => i.quantity > 1 ? '${i.description} ×${i.quantity}' : i.description).join(', ')}'
        '${modes.isEmpty ? '' : ' · $modes'}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatInr(b.totalPaise, forceDecimals: true), style: theme.textTheme.titleSmall),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            tooltip: 'Receipt',
            onPressed: () => showReceiptPreview(context, b.id),
            icon: const Icon(Icons.receipt_long_outlined, size: 20),
          ),
          if (!entry.settled)
            IconButton(
              tooltip: 'Record payment',
              onPressed: () => showPaymentDialog(context, entry),
              icon: const Icon(Icons.payments_outlined, size: 20),
            ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) {
              if (v == 'customer' && b.customerId != null) {
                context.go(customerPath(b.customerId!, tab: CustomerTab.billing));
              } else if (v == 'delete') {
                _delete(context, ref);
              }
            },
            itemBuilder: (_) => [
              if (b.customerId != null)
                const PopupMenuItem(
                  value: 'customer',
                  child: ListTile(leading: Icon(Icons.person_outline), title: Text('Open customer')),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Delete…')),
              ),
            ],
          ),
        ],
      ),
      onTap: () => showReceiptPreview(context, b.id),
    );
  }
}

/// The centre's own prices for counter and application services.
class _PriceList extends ConsumerWidget {
  const _PriceList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final list = [...ref.watch(catalogProvider).value ?? const <CatalogService>[]]
      ..sort((a, b) {
        final k = (a.serviceKind == 'counter' ? 0 : 1).compareTo(b.serviceKind == 'counter' ? 0 : 1);
        return k != 0 ? k : a.name.compareTo(b.name);
      });
    final unpriced = list.where((c) => c.serviceKind == 'counter' && c.serviceChargePaise == 0).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Your own prices. They fill in when you add the service to a bill and can be changed on each bill.'
                  '${unpriced > 0 ? ' $unpriced counter service${unpriced == 1 ? ' has' : 's have'} no price yet.' : ''}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              FilledButton.icon(
                onPressed: () => showPriceEditor(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add service'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final c = list[i];
              return ListTile(
                dense: true,
                leading: Icon(
                  c.serviceKind == 'counter' ? Icons.storefront_outlined : Icons.assignment_outlined,
                  size: 20,
                ),
                title: Text(c.archived ? '${c.name} (hidden)' : c.name),
                subtitle: Text(
                  [
                    c.serviceKind == 'counter' ? 'Counter service' : 'Application service',
                    if (c.governmentFeePaise > 0) 'govt fee ${formatInr(c.governmentFeePaise)}',
                  ].join(' · '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      c.serviceChargePaise == 0
                          ? 'No price'
                          : '${formatInr(c.serviceChargePaise, forceDecimals: true)}${c.unit.isEmpty ? '' : ' / ${c.unit}'}',
                      style: c.serviceChargePaise == 0
                          ? theme.textTheme.bodySmall?.copyWith(color: context.appColors.warning)
                          : theme.textTheme.titleSmall,
                    ),
                    IconButton(
                      tooltip: 'Edit price',
                      onPressed: () => showPriceEditor(context, original: c),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                    ),
                  ],
                ),
                onTap: () => showPriceEditor(context, original: c),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Name, unit and the centre's price for a service.
Future<void> showPriceEditor(BuildContext context, {CatalogService? original}) => showDialog<void>(
  context: context,
  builder: (_) => _PriceEditor(original: original),
);

class _PriceEditor extends ConsumerStatefulWidget {
  const _PriceEditor({this.original});
  final CatalogService? original;

  @override
  ConsumerState<_PriceEditor> createState() => _PriceEditorState();
}

class _PriceEditorState extends ConsumerState<_PriceEditor> {
  late final _name = TextEditingController(text: widget.original?.name ?? '');
  late final _unit = TextEditingController(text: widget.original?.unit ?? '');
  late final _price = TextEditingController(
    text: (widget.original?.serviceChargePaise ?? 0) == 0 ? '' : rupeesText(widget.original!.serviceChargePaise),
  );
  late bool _archived = widget.original?.archived ?? false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _unit, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final price = _price.text.trim().isEmpty ? 0 : parseInr(_price.text);
    if (price == null) return setState(() => _error = 'Check the price.');
    final o = widget.original;
    try {
      await ref
          .read(crmRepositoryProvider)
          .saveCatalogService(
            (o ?? CatalogService(id: ref.read(sealedStoreProvider).newId(), name: '', serviceKind: 'counter')).copyWith(
              name: _name.text,
              unit: _unit.text,
              serviceChargePaise: price,
              archived: _archived,
            ),
          );
      if (mounted) Navigator.pop(context);
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.original;
    return AlertDialog(
      title: Text(o == null ? 'Add counter service' : 'Price for ${o.name}'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              autofocus: o == null,
              decoration: const InputDecoration(labelText: 'Service'),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AmountField(controller: _price, label: 'Your price (₹)'),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TextField(
                    controller: _unit,
                    decoration: const InputDecoration(labelText: 'Per (optional)', hintText: 'page, copy, set…'),
                  ),
                ),
              ],
            ),
            if (o != null && o.serviceKind == 'application') ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Government fee, documents and the official source are edited in the Service & Fee Guide.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hide from bills'),
              value: _archived,
              onChanged: (v) => setState(() => _archived = v),
            ),
            if (_error != null) ErrorBox(_error!),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
