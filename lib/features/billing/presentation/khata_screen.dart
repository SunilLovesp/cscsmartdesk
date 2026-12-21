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
import '../../applications/presentation/application_widgets.dart';
import '../../crm/data/crm_repository.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../crm/presentation/customer_detail_screen.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../customers/presentation/privacy_gate.dart';
import '../../settings/presentation/settings_controller.dart';

/// Daily Khata: who owes what, and taking payments against dues.
class KhataScreen extends ConsumerWidget {
  const KhataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(crmStatsProvider).value;
    return PageScaffold(
      title: AppSections.khata.label,
      subtitle: AppSections.khata.description,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResponsiveGrid(
            minItemWidth: 220,
            children: [
              StatTile(
                label: 'Total outstanding',
                value: s == null ? '–' : formatInr(s.pendingPaise),
                icon: Icons.account_balance_wallet_outlined,
                color: theme.colorScheme.error,
                caption: s == null ? null : '${s.billsWithDues} unpaid bill${s.billsWithDues == 1 ? '' : 's'}',
              ),
              StatTile(
                label: 'Customers owing',
                value: s == null ? '–' : '${s.customersWithDues}',
                icon: Icons.people_outline,
                caption: 'Saved customers',
              ),
              StatTile(
                label: 'Collected today',
                value: s == null ? '–' : formatInr(s.collectedTodayPaise),
                icon: Icons.payments_outlined,
                color: context.appColors.success,
                caption: 'All modes',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Expanded(
            child: PrivacyGate(
              child: AppCard(padding: EdgeInsets.zero, child: _Ledger()),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ledger extends ConsumerWidget {
  const _Ledger();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final prefix = ref.watch(settingsControllerProvider.select((s) => s.receiptPrefix));
    final profiles = {
      for (final p in ref.watch(customersProvider).value?.profiles ?? const <CustomerProfile>[]) p.id: p,
    };
    final unpaid = [
      for (final b in ref.watch(billingProvider).value ?? const <BillWithPayments>[])
        if (!b.settled) b,
    ]..sort((a, b) => a.bill.billedOn.compareTo(b.bill.billedOn));
    final byCustomer = <String, List<BillWithPayments>>{};
    final walkIns = <BillWithPayments>[];
    for (final b in unpaid) {
      final id = b.bill.customerId;
      if (id == null) {
        walkIns.add(b);
      } else {
        byCustomer.putIfAbsent(id, () => []).add(b);
      }
    }
    final owing = byCustomer.entries.toList()
      ..sort((a, b) => b.value.fold(0, (s, x) => s + x.duePaise).compareTo(a.value.fold(0, (s, x) => s + x.duePaise)));
    if (owing.isEmpty && walkIns.isEmpty) {
      return const EmptyState(
        icon: Icons.task_alt,
        title: 'Nothing outstanding',
        message: 'Bills saved as part paid or pending appear here until they are paid.',
      );
    }
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (owing.isNotEmpty) Text('Customers', style: theme.textTheme.titleSmall),
        for (final e in owing)
          _CustomerDues(customer: profiles[e.key], customerId: e.key, bills: e.value, prefix: prefix),
        if (walkIns.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text('Walk-in customers', style: theme.textTheme.titleSmall),
          for (final b in walkIns)
            ListTile(
              leading: const Icon(Icons.directions_walk),
              title: Text('${b.bill.receiptNo(prefix)} · ${b.bill.walkInName.isEmpty ? 'Walk-in' : b.bill.walkInName}'),
              subtitle: Text(
                '${loc.formatShortDate(b.bill.billedOn)} · ${now.difference(b.bill.billedOn).inDays} days · '
                'billed ${formatInr(b.bill.totalPaise)}, paid ${formatInr(b.paidPaise)}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatInr(b.duePaise, forceDecimals: true),
                    style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.error),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton.tonal(onPressed: () => showPaymentDialog(context, b), child: const Text('Receive')),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _CustomerDues extends ConsumerWidget {
  const _CustomerDues({required this.customer, required this.customerId, required this.bills, required this.prefix});
  final CustomerProfile? customer;
  final String customerId;
  final List<BillWithPayments> bills;
  final String prefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final due = bills.fold(0, (s, b) => s + b.duePaise);
    final oldest = bills.first.bill.billedOn;
    final days = DateTime.now().difference(oldest).inDays;
    return Card(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ExpansionTile(
        shape: const Border(),
        leading: CircleAvatar(child: Text((customer?.fullName ?? '?').characters.first.toUpperCase())),
        title: Row(
          children: [
            Expanded(child: Text(customer?.fullName ?? 'Customer')),
            if (days >= 30) const StatusPill('Over 30 days', tone: PillTone.danger, compact: true),
          ],
        ),
        subtitle: Text(
          '${bills.length} unpaid bill${bills.length == 1 ? '' : 's'} · oldest ${loc.formatShortDate(oldest)}'
          '${customer?.mobile.isNotEmpty == true ? ' · ${customer!.maskedMobile}' : ''}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatInr(due, forceDecimals: true),
              style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.error),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.tonal(onPressed: () => _receive(context, ref, due), child: const Text('Receive')),
            if (customer != null && customer!.mobile.isNotEmpty)
              IconButton(
                tooltip: 'Message about dues',
                onPressed: () => showCustomerMessage(context, customer!),
                icon: const Icon(Icons.chat_outlined, size: 20),
              ),
            IconButton(
              tooltip: 'Open customer',
              onPressed: () => context.go(customerPath(customerId, tab: CustomerTab.billing)),
              icon: const Icon(Icons.open_in_new, size: 20),
            ),
          ],
        ),
        children: [
          for (final b in bills)
            ListTile(
              dense: true,
              title: Text('${b.bill.receiptNo(prefix)} · ${b.bill.items.map((i) => i.description).join(', ')}'),
              subtitle: Text(
                '${loc.formatShortDate(b.bill.billedOn)} · billed ${formatInr(b.bill.totalPaise)}, paid ${formatInr(b.paidPaise)}',
              ),
              trailing: Text(formatInr(b.duePaise, forceDecimals: true)),
            ),
        ],
      ),
    );
  }

  /// One payment against all the customer's dues, oldest bill first.
  Future<void> _receive(BuildContext context, WidgetRef ref, int due) async {
    final amount = TextEditingController(text: rupeesText(due));
    final reference = TextEditingController();
    var method = PaymentMethod.cash;
    String? error;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text('Receive from ${customer?.fullName ?? 'customer'}'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${formatInr(due, forceDecimals: true)} due. The payment settles the oldest bills first.'),
                const SizedBox(height: AppSpacing.md),
                AmountField(controller: amount, autofocus: true),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    for (final m in PaymentMethod.values)
                      ChoiceChip(
                        label: Text(m.label),
                        selected: method == m,
                        onSelected: (_) => setLocal(() => method = m),
                      ),
                  ],
                ),
                if (method != PaymentMethod.cash)
                  TextField(
                    controller: reference,
                    decoration: const InputDecoration(labelText: 'Transaction ref. (optional)'),
                  ),
                if (error != null) ...[const SizedBox(height: AppSpacing.sm), ErrorBox(error!)],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final paise = parseInr(amount.text);
                if (paise == null || paise <= 0) return setLocal(() => error = 'Enter the amount received.');
                try {
                  final n = await ref
                      .read(crmRepositoryProvider)
                      .receiveAgainstDues(customerId, PaymentNow(paise, method: method, reference: reference.text));
                  if (context.mounted) Navigator.pop(context);
                  showAppMessage('${formatInr(paise)} received · ${plural(n, 'bill')} updated');
                } on AppException catch (e) {
                  setLocal(() => error = e.message);
                }
              },
              child: const Text('Record payment'),
            ),
          ],
        ),
      ),
    );
  }
}

String plural(int n, String one) => '$n ${n == 1 ? one : '${one}s'}';
