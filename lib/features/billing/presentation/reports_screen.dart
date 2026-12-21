import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../services/files/file_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_providers.dart';
import '../data/accounts_repository.dart';

enum ReportPeriod {
  day('Daily'),
  week('Weekly'),
  month('Monthly'),
  year('Yearly (FY)');

  const ReportPeriod(this.label);
  final String label;

  /// [from, to) containing [anchor]. Weeks start on Monday; years are
  /// Indian financial years (April–March).
  (DateTime, DateTime) range(DateTime anchor) {
    final d = dayStart(anchor);
    return switch (this) {
      day => (d, d.add(const Duration(days: 1))),
      week => (
        d.subtract(Duration(days: d.weekday - 1)),
        d.subtract(Duration(days: d.weekday - 1)).add(const Duration(days: 7)),
      ),
      month => (DateTime(d.year, d.month), DateTime(d.year, d.month + 1)),
      year =>
        d.month >= 4 ? (DateTime(d.year, 4), DateTime(d.year + 1, 4)) : (DateTime(d.year - 1, 4), DateTime(d.year, 4)),
    };
  }

  DateTime step(DateTime anchor, int by) => switch (this) {
    day => anchor.add(Duration(days: by)),
    week => anchor.add(Duration(days: 7 * by)),
    month => DateTime(anchor.year, anchor.month + by, 1),
    year => DateTime(anchor.year + by, anchor.month, 1),
  };
}

typedef _Key = ({DateTime from, DateTime to, bool monthly});

final _reportProvider = StreamProvider.family<ProfitAndLoss, _Key>(
  (ref, k) => ref.watch(accountsRepositoryProvider).watchProfitAndLoss(k.from, k.to, monthlyBuckets: k.monthly),
);

/// Reports: profit and loss on money received, by payment mode, by service,
/// expenses and the trend. Amounts only; no customer details.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  var _period = ReportPeriod.month;
  DateTime _anchor = DateTime.now();

  String _title(MaterialLocalizations loc, DateTime from, DateTime to) => switch (_period) {
    ReportPeriod.day => loc.formatFullDate(from),
    ReportPeriod.week =>
      '${loc.formatMediumDate(from)} – ${loc.formatMediumDate(to.subtract(const Duration(days: 1)))}',
    ReportPeriod.month => loc.formatMonthYear(from),
    ReportPeriod.year => 'FY ${from.year}-${(from.year + 1) % 100}',
  };

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final (from, to) = _period.range(_anchor);
    final key = (from: from, to: to, monthly: _period == ReportPeriod.year);
    final report = ref.watch(_reportProvider(key));
    final nowEnd = _period.range(DateTime.now()).$2;
    return PageScaffold(
      title: AppSections.reports.label,
      subtitle: AppSections.reports.description,
      padBody: false,
      actions: [
        OutlinedButton.icon(
          onPressed: report.value == null ? null : () => _export(report.value!, _title(loc, from, to)),
          icon: const Icon(Icons.download_outlined, size: 18),
          label: const Text('Export CSV'),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.sm),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SegmentedButton<ReportPeriod>(
                  segments: [for (final p in ReportPeriod.values) ButtonSegment(value: p, label: Text(p.label))],
                  selected: {_period},
                  onSelectionChanged: (s) => setState(() => _period = s.first),
                ),
                const SizedBox(width: AppSpacing.md),
                IconButton(
                  tooltip: 'Previous',
                  onPressed: () => setState(() => _anchor = _period.step(_anchor, -1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Text(_title(loc, from, to), style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  tooltip: 'Next',
                  onPressed: to.isBefore(nowEnd) ? () => setState(() => _anchor = _period.step(_anchor, 1)) : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Expanded(
            child: report.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (r) => _Report(report: r, period: _period),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _export(ProfitAndLoss r, String title) async {
    final names = {for (final c in ref.read(catalogProvider).value ?? const <CatalogService>[]) c.id: c.name};
    String rs(int p) => (p / 100).toStringAsFixed(2);
    String q(String s) => '"${s.replaceAll('"', '""')}"';
    final b = StringBuffer()
      ..writeln('${q('Report')},${q(title)}')
      ..writeln()
      ..writeln('Profit and loss (money received),Amount')
      ..writeln('Gross receipts,${rs(r.grossReceiptsPaise)}')
      ..writeln('Less: government fees collected,${rs(r.govtFeesCollectedPaise)}')
      ..writeln('Service revenue,${rs(r.serviceRevenuePaise)}')
      ..writeln('Less: business expenses,${rs(r.businessExpensesPaise)}')
      ..writeln('Net profit,${rs(r.netProfitPaise)}')
      ..writeln()
      ..writeln('Payment mode,Amount');
    for (final m in PaymentMethod.values) {
      b.writeln('${m.label},${rs(r.received.of(m))}');
    }
    b
      ..writeln()
      ..writeln('Service,Quantity,Service charges,Government fees,Bills');
    for (final s in r.services) {
      b.writeln(
        '${q(s.serviceId == null ? 'Typed-in items' : (names[s.serviceId] ?? 'Deleted service'))},${s.quantity},'
        '${rs(s.servicePaise)},${rs(s.govtFeePaise)},${s.bills}',
      );
    }
    b
      ..writeln()
      ..writeln('Expense,Kind,Amount');
    for (final e in r.expensesByCategory.entries) {
      b.writeln('${q(e.key.label)},${e.key.nature.name},${rs(e.value)}');
    }
    final saved = await ref
        .read(fileServiceProvider)
        .saveCopy(
          suggestedName: 'SmartDesk report ${title.replaceAll(RegExp(r'[^\w -]'), '')}.csv',
          bytes: utf8.encode(b.toString()),
          mimeType: 'text/csv',
        );
    if (saved) showAppMessage('Report exported');
  }
}

class _Report extends ConsumerWidget {
  const _Report({required this.report, required this.period});
  final ProfitAndLoss report;
  final ReportPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = report;
    final theme = Theme.of(context);
    final c = context.appColors;
    return ListView(
      padding: pageScrollPadding,
      children: [
        ResponsiveGrid(
          minItemWidth: 200,
          maxColumns: 5,
          children: [
            StatTile(
              label: 'Gross receipts',
              value: formatInr(r.grossReceiptsPaise),
              icon: Icons.payments_outlined,
              caption: 'All money received',
            ),
            StatTile(
              label: 'Service revenue',
              value: formatInr(r.serviceRevenuePaise),
              icon: Icons.storefront_outlined,
              color: c.success,
              caption: 'Your income',
            ),
            StatTile(
              label: 'Government fees',
              value: formatInr(r.govtFeesCollectedPaise),
              icon: Icons.account_balance_outlined,
              color: c.warning,
              caption: 'Collected, passed on',
            ),
            StatTile(
              label: 'Expenses',
              value: formatInr(r.businessExpensesPaise),
              icon: Icons.remove_circle_outline,
              color: theme.colorScheme.error,
              caption: 'Business costs',
            ),
            StatTile(
              label: 'Net profit',
              value: formatInr(r.netProfitPaise),
              icon: Icons.trending_up,
              color: r.netProfitPaise >= 0 ? c.success : theme.colorScheme.error,
              caption: 'Revenue − expenses',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, cons) {
            final left = Column(
              children: [
                _ProfitAndLossCard(report: r),
                const SizedBox(height: AppSpacing.lg),
                _TrendCard(report: r, monthly: period == ReportPeriod.year),
              ],
            );
            final right = Column(
              children: [
                _ModesCard(report: r),
                const SizedBox(height: AppSpacing.lg),
                _ExpensesCard(report: r),
              ],
            );
            if (cons.maxWidth < 1000) {
              return Column(
                children: [
                  left,
                  const SizedBox(height: AppSpacing.lg),
                  right,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: left),
                const SizedBox(width: AppSpacing.lg),
                Expanded(flex: 2, child: right),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        _ServicesCard(report: r),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(
    this.label,
    this.paise, {
    this.bold = false,
    this.indent = false,
    this.note,
    this.color,
    this.minus = false,
  });
  final String label;
  final int paise;
  final bool bold;
  final bool indent;
  final bool minus;
  final String? note;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = (bold ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium)?.copyWith(color: color);
    return Padding(
      padding: EdgeInsets.fromLTRB(indent ? AppSpacing.lg : 0, 5, 0, 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: style),
                if (note != null) Text(note!, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Text('${minus ? '− ' : ''}${formatInr(paise, forceDecimals: true)}', style: style),
        ],
      ),
    );
  }
}

String? _joinOrNull(List<String> parts) => parts.isEmpty ? null : parts.join(' · ');

class _ProfitAndLossCard extends StatelessWidget {
  const _ProfitAndLossCard({required this.report});
  final ProfitAndLoss report;

  @override
  Widget build(BuildContext context) {
    final r = report;
    final theme = Theme.of(context);
    final c = context.appColors;
    return SectionCard(
      title: 'Profit and loss',
      subtitle: 'On money received in the period (cash basis)',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Line('Gross receipts', r.grossReceiptsPaise, bold: true, note: 'Everything customers paid, all modes'),
            _Line(
              'Government fees collected',
              r.govtFeesCollectedPaise,
              indent: true,
              minus: true,
              note: 'Collected for departments and portals: not your income',
            ),
            const Divider(),
            _Line(
              'Service revenue',
              r.serviceRevenuePaise,
              bold: true,
              color: c.success,
              note: 'Your own charges received, after discounts',
            ),
            _Line('Business expenses', r.businessExpensesPaise, indent: true, minus: true),
            const Divider(),
            _Line(
              'Net profit',
              r.netProfitPaise,
              bold: true,
              color: r.netProfitPaise >= 0 ? c.success : theme.colorScheme.error,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Not part of profit', style: theme.textTheme.labelLarge),
            _Line(
              'Government fees paid out',
              r.govtFeesPaidOutPaise,
              indent: true,
              note: _joinOrNull([
                if (r.walletTopUpsPaise > 0)
                  'incl. ${formatInr(r.walletTopUpsPaise)} wallet top-ups in Wallet Reconciliation',
                if (r.govtFeesHeldPaise > 0) '${formatInr(r.govtFeesHeldPaise)} collected but not yet paid out',
              ]),
            ),
            _Line('Cash deposited in bank', r.expensesOf(ExpenseNature.transfer), indent: true),
            _Line('Owner withdrawals', r.expensesOf(ExpenseNature.drawing), indent: true),
            const SizedBox(height: AppSpacing.lg),
            Text('Bills raised in the period (${r.billCount})', style: theme.textTheme.labelLarge),
            _Line('Your charges billed', r.billedServicePaise, indent: true),
            if (r.billedDiscountPaise > 0) _Line('Discounts given', r.billedDiscountPaise, indent: true, minus: true),
            _Line('Government fees billed', r.billedGovtFeePaise, indent: true),
            _Line(
              'Still unpaid on these bills',
              r.billedUnpaidPaise,
              indent: true,
              color: r.billedUnpaidPaise > 0 ? theme.colorScheme.error : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ModesCard extends StatelessWidget {
  const _ModesCard({required this.report});
  final ProfitAndLoss report;

  @override
  Widget build(BuildContext context) {
    final r = report.received;
    final theme = Theme.of(context);
    final total = r.total;
    return SectionCard(
      title: 'Payment-wise earnings',
      subtitle: 'Money received by mode',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            for (final m in PaymentMethod.values)
              if (r.of(m) > 0 || m == PaymentMethod.cash || m == PaymentMethod.upi || m == PaymentMethod.bank)
                _Bar(
                  label: m.label,
                  value: r.of(m),
                  fraction: total == 0 ? 0 : r.of(m) / total,
                  color: theme.colorScheme.primary,
                ),
          ],
        ),
      ),
    );
  }
}

class _ExpensesCard extends StatelessWidget {
  const _ExpensesCard({required this.report});
  final ProfitAndLoss report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = report.expensesByCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final max = entries.isEmpty ? 1 : entries.first.value;
    return SectionCard(
      title: 'Expenses',
      subtitle: 'Business costs reduce profit; the rest is shown for the cash',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: entries.isEmpty
            ? const Text('No money paid out in this period.')
            : Column(
                children: [
                  for (final e in entries)
                    _Bar(
                      label: e.key.label,
                      value: e.value,
                      fraction: e.value / max,
                      color: e.key.nature == ExpenseNature.business
                          ? theme.colorScheme.error
                          : theme.colorScheme.outline,
                    ),
                ],
              ),
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.report, required this.monthly});
  final ProfitAndLoss report;
  final bool monthly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final c = context.appColors;
    final buckets = report.buckets;
    final max = buckets.fold(0, (m, b) => b.receiptsPaise > m ? b.receiptsPaise : m);
    return SectionCard(
      title: monthly ? 'Month by month' : 'Day by day',
      subtitle: 'Receipts (bar) and service revenue (filled)',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: buckets.length <= 1
            ? Text(
                buckets.isEmpty
                    ? 'No data.'
                    : 'Receipts ${formatInr(buckets.single.receiptsPaise)} · profit ${formatInr(buckets.single.profitPaise)}',
              )
            : SizedBox(
                height: 170,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final b in buckets)
                      Expanded(
                        child: Tooltip(
                          message:
                              '${monthly ? loc.formatMonthYear(b.start) : loc.formatMediumDate(b.start)}\n'
                              'Receipts ${formatInr(b.receiptsPaise)} · revenue ${formatInr(b.serviceRevenuePaise)} · '
                              'expenses ${formatInr(b.expensesPaise)} · profit ${formatInr(b.profitPaise)}',
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1.5),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    Container(
                                      height: max == 0 ? 2 : 2 + 140 * b.receiptsPaise / max,
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary.withValues(alpha: 0.18),
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                                      ),
                                    ),
                                    Container(
                                      height: max == 0 ? 0 : 140 * b.serviceRevenuePaise.clamp(0, max) / max,
                                      decoration: BoxDecoration(
                                        color: c.success,
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  monthly ? loc.formatMonthYear(b.start).substring(0, 3) : '${b.start.day}',
                                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                                  maxLines: 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ServicesCard extends ConsumerWidget {
  const _ServicesCard({required this.report});
  final ProfitAndLoss report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final names = {for (final c in ref.watch(catalogProvider).value ?? const <CatalogService>[]) c.id: c.name};
    final rows = report.services;
    final head = theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return SectionCard(
      title: 'Service-wise earnings',
      subtitle: 'Billed in the period, before discounts (${formatInr(report.billedDiscountPaise)} in discounts)',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: rows.isEmpty
            ? const Text('No bills in this period.')
            : Column(
                children: [
                  Row(
                    children: [
                      Expanded(flex: 4, child: Text('Service', style: head)),
                      Expanded(
                        child: Text('Qty', style: head, textAlign: TextAlign.right),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('Your charges', style: head, textAlign: TextAlign.right),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text('Government fees', style: head, textAlign: TextAlign.right),
                      ),
                      Expanded(
                        child: Text('Bills', style: head, textAlign: TextAlign.right),
                      ),
                    ],
                  ),
                  const Divider(),
                  for (final s in rows)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text(
                              s.serviceId == null ? 'Typed-in items' : (names[s.serviceId] ?? 'Deleted service'),
                            ),
                          ),
                          Expanded(child: Text('${s.quantity}', textAlign: TextAlign.right)),
                          Expanded(
                            flex: 2,
                            child: Text(formatInr(s.servicePaise, forceDecimals: true), textAlign: TextAlign.right),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(formatInr(s.govtFeePaise, forceDecimals: true), textAlign: TextAlign.right),
                          ),
                          Expanded(child: Text('${s.bills}', textAlign: TextAlign.right)),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.value, required this.fraction, required this.color});
  final String label;
  final int value;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(width: 150, child: Text(label, overflow: TextOverflow.ellipsis)),
          Expanded(
            child: ClipRRect(
              borderRadius: AppRadius.smAll,
              child: LinearProgressIndicator(
                value: fraction.clamp(0, 1).toDouble(),
                minHeight: 10,
                color: color,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
          SizedBox(width: 120, child: Text(formatInr(value, forceDecimals: true), textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}
