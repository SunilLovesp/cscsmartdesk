import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../../widgets/empty_state.dart';
import '../../../../widgets/ui_bits.dart';
import '../../../customers/data/customer_repository.dart';
import '../../../customers/presentation/customer_privacy.dart';
import '../../domain/crm_models.dart';
import '../crm_dialogs.dart';
import '../crm_providers.dart';

/// Bills and payments for one customer, with what is still due.
class BillingTab extends ConsumerWidget {
  const BillingTab({super.key, required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return ref
        .watch(billingProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (all) {
            final bills = [
              for (final b in all)
                if (b.bill.customerId == customerId) b,
            ];
            final billed = bills.fold(0, (s, b) => s + b.bill.totalPaise);
            final paid = bills.fold(0, (s, b) => s + b.paidPaise);
            final c = context.appColors;
            Widget figure(String label, int paise, {Color? color}) => Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelMedium),
                  Text(
                    formatInr(paise, forceDecimals: true),
                    style: theme.textTheme.titleMedium?.copyWith(color: color),
                  ),
                ],
              ),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      figure('Billed', billed),
                      figure('Received', paid, color: c.success),
                      figure('Due', billed - paid, color: billed > paid ? theme.colorScheme.error : null),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () => showBillEditor(context, customerId: customerId),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('New bill'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: bills.isEmpty
                      ? const EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No bills yet',
                          message:
                              'Bill a service and record what the customer paid. Anything unpaid shows as pending.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: bills.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, i) => BillCard(entry: bills[i]),
                        ),
                ),
              ],
            );
          },
        );
  }
}

class BillCard extends ConsumerWidget {
  const BillCard({super.key, required this.entry});
  final BillWithPayments entry;

  Future<void> _deleteBill(BuildContext context, WidgetRef ref) async {
    final b = entry.bill;
    final ok = await ref
        .read(customerPrivacyProvider.notifier)
        .confirmSensitive(
          context,
          title: 'Delete ${b.label}?',
          message:
              'The bill (${formatInr(b.totalPaise)})'
              '${entry.payments.isEmpty ? '' : ' and ${entry.payments.length} payment${entry.payments.length == 1 ? '' : 's'} recorded against it'}'
              ' will be deleted. This is recorded in the access log.',
          action: 'Delete bill',
        );
    if (!ok) return;
    await ref.read(crmRepositoryProvider).deleteBill(b);
    showAppMessage('${b.label} deleted');
  }

  Future<void> _deletePayment(BuildContext context, WidgetRef ref, CustomerPayment p) async {
    final ok = await ref
        .read(customerPrivacyProvider.notifier)
        .confirmSensitive(
          context,
          title: 'Delete this payment?',
          message:
              '${formatInr(p.amountPaise)} by ${p.method.label} will be removed from ${entry.bill.label}, '
              'and the amount will show as due again. This is recorded in the access log.',
          action: 'Delete payment',
        );
    if (!ok) return;
    await ref.read(crmRepositoryProvider).deletePayment(p, bill: entry.bill);
    showAppMessage('Payment deleted');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final b = entry.bill;
    final apps = ref.watch(applicationsProvider).value ?? const [];
    final app = b.applicationId == null ? null : apps.where((a) => a.id == b.applicationId).firstOrNull;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(b.label, style: theme.textTheme.titleSmall),
              const SizedBox(width: AppSpacing.sm),
              Text(loc.formatMediumDate(b.billedOn), style: theme.textTheme.bodySmall),
              if (app != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text('· ${app.service}', style: theme.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                ),
              ],
              const Spacer(),
              if (entry.settled)
                const StatusPill('Paid', tone: PillTone.success, icon: Icons.check, compact: true)
              else
                StatusPill(
                  '${formatInr(entry.duePaise, forceDecimals: true)} due',
                  tone: entry.paidPaise == 0 ? PillTone.danger : PillTone.warning,
                  compact: true,
                ),
              const SizedBox(width: AppSpacing.sm),
              if (!entry.settled)
                FilledButton.tonal(
                  onPressed: () => showPaymentDialog(context, entry),
                  child: const Text('Record payment'),
                ),
              IconButton(
                tooltip: 'Delete bill',
                onPressed: () => _deleteBill(context, ref),
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final item in b.items)
            Row(
              children: [
                Expanded(child: Text(item.description)),
                Text(formatInr(item.amountPaise, forceDecimals: true)),
              ],
            ),
          if (b.items.length > 1) ...[
            const Divider(),
            Row(
              children: [
                const Expanded(child: Text('Total')),
                Text(formatInr(b.totalPaise, forceDecimals: true), style: theme.textTheme.titleSmall),
              ],
            ),
          ],
          if (b.note.isNotEmpty) Text(b.note, style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          if (entry.payments.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            for (final p in entry.payments)
              Row(
                children: [
                  Icon(Icons.subdirectory_arrow_right, size: 16, color: theme.colorScheme.outline),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Received ${formatInr(p.amountPaise, forceDecimals: true)} by ${p.method.label} · '
                      '${loc.formatMediumDate(p.receivedAt)}'
                      '${p.reference.isEmpty ? '' : ' · ref ${p.reference}'}'
                      '${p.note.isEmpty ? '' : ' · ${p.note}'}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Delete payment',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _deletePayment(context, ref, p),
                    icon: const Icon(Icons.close, size: 16),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
