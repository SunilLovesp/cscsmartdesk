import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../settings/presentation/settings_controller.dart';
import '../../wallet/domain/wallet_models.dart';
import '../../wallet/presentation/wallet_dialogs.dart';
import '../data/accounts_repository.dart';

final _cashbookDayProvider = StreamProvider.family<CashbookDay, String>(
  (ref, key) => ref.watch(accountsRepositoryProvider).watchCashbookDay(DateTime.parse(key)),
);

final _paymentsOnProvider = FutureProvider.family<List<(DateTime, int, PaymentMethod, int)>, String>((ref, key) {
  ref.watch(_cashbookDayProvider(key)); // refresh with the day
  return ref.watch(accountsRepositoryProvider).paymentsOn(DateTime.parse(key));
});

/// Daily cashbook: opening cash, money in by mode, money out, closing cash
/// and the count at the end of the day. Uses amounts only (no customer
/// details), so it works while customer data is locked.
class CashbookScreen extends ConsumerStatefulWidget {
  const CashbookScreen({super.key});

  @override
  ConsumerState<CashbookScreen> createState() => _CashbookScreenState();
}

class _CashbookScreenState extends ConsumerState<CashbookScreen> {
  DateTime _day = dayStart(DateTime.now());

  void _move(int days) => setState(() => _day = dayStart(_day.add(Duration(days: days))));

  Future<void> _setOpening(CashbookDay d) async {
    final c = TextEditingController(text: rupeesText(d.openingPaise));
    final paise = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Opening cash'),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Cash in the drawer when the day started.'),
              const SizedBox(height: AppSpacing.md),
              AmountField(controller: c, autofocus: true),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, parseInr(c.text)), child: const Text('Save')),
        ],
      ),
    );
    if (paise != null) await ref.read(accountsRepositoryProvider).setOpening(_day, paise);
  }

  Future<void> _closeDay(CashbookDay d) async {
    final c = TextEditingController(text: rupeesText(d.countedClosingPaise ?? d.closingPaise));
    final note = TextEditingController();
    final paise = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) {
          final counted = parseInr(c.text);
          final diff = counted == null ? null : counted - d.closingPaise;
          return AlertDialog(
            title: const Text('Close the day'),
            content: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Expected cash in the drawer: ${formatInr(d.closingPaise, forceDecimals: true)}'),
                  const SizedBox(height: AppSpacing.md),
                  AmountField(
                    controller: c,
                    label: 'Cash counted (₹)',
                    autofocus: true,
                    onChanged: (_) => setLocal(() {}),
                  ),
                  if (diff != null && diff != 0) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      diff < 0
                          ? 'Short by ${formatInr(-diff, forceDecimals: true)}'
                          : 'Excess of ${formatInr(diff, forceDecimals: true)}',
                      style: TextStyle(
                        color: diff < 0 ? Theme.of(context).colorScheme.error : context.appColors.warning,
                      ),
                    ),
                    TextField(
                      controller: note,
                      decoration: const InputDecoration(labelText: 'Reason (optional)'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Text('Tomorrow opens with the counted cash.', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              FilledButton(
                onPressed: () => Navigator.pop(context, parseInr(c.text)),
                child: const Text('Close the day'),
              ),
            ],
          );
        },
      ),
    );
    final why = note.text;
    if (paise != null) {
      await ref.read(accountsRepositoryProvider).closeDay(_day, countedPaise: paise, note: why);
      showAppMessage('Day closed');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final key = dayKey(_day);
    final day = ref.watch(_cashbookDayProvider(key)).value;
    final today = dayStart(DateTime.now());
    final c = context.appColors;
    final theme = Theme.of(context);
    return PageScaffold(
      title: AppSections.cashbook.label,
      subtitle: AppSections.cashbook.description,
      padBody: false,
      actions: [
        IconButton(tooltip: 'Previous day', onPressed: () => _move(-1), icon: const Icon(Icons.chevron_left)),
        OutlinedButton.icon(
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _day,
              firstDate: DateTime(2020),
              lastDate: today,
            );
            if (d != null) setState(() => _day = dayStart(d));
          },
          icon: const Icon(Icons.event, size: 18),
          label: Text(_day == today ? 'Today · ${loc.formatMediumDate(_day)}' : loc.formatFullDate(_day)),
        ),
        IconButton(
          tooltip: 'Next day',
          onPressed: _day == today ? null : () => _move(1),
          icon: const Icon(Icons.chevron_right),
        ),
        FilledButton.icon(
          onPressed: () => showExpenseEditor(context, day: _day),
          icon: const Icon(Icons.remove_circle_outline, size: 18),
          label: const Text('Add expense'),
        ),
      ],
      body: day == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: pageScrollPadding,
              children: [
                ResponsiveGrid(
                  minItemWidth: 200,
                  maxColumns: 4,
                  children: [
                    _Tile(
                      'Opening balance',
                      day.openingPaise,
                      Icons.lock_open,
                      caption: day.openingSet ? 'Entered for this day' : 'Carried forward · tap to set',
                      onTap: () => _setOpening(day),
                    ),
                    _Tile(
                      'Cash received',
                      day.cashInPaise,
                      Icons.payments_outlined,
                      color: c.success,
                      caption: 'Into the drawer',
                    ),
                    _Tile(
                      'UPI received',
                      day.received.of(PaymentMethod.upi),
                      Icons.qr_code_2,
                      color: Colors.indigo,
                      caption: 'To your UPI account',
                    ),
                    _Tile(
                      'Bank received',
                      day.received.of(PaymentMethod.bank),
                      Icons.account_balance_outlined,
                      color: Colors.teal,
                      caption: day.received.otherModes > 0
                          ? '+ ${formatInr(day.received.otherModes)} card / wallet / other'
                          : 'Bank transfers',
                    ),
                    _Tile(
                      'Cash expenses',
                      day.cashOutPaise,
                      Icons.remove_circle_outline,
                      color: theme.colorScheme.error,
                      caption: 'Cash paid out',
                    ),
                    _Tile(
                      'Closing balance',
                      day.closingPaise,
                      Icons.lock_outline,
                      color: theme.colorScheme.primary,
                      caption: day.countedClosingPaise == null
                          ? 'Expected in the drawer'
                          : (day.differencePaise == 0
                                ? 'Counted: matches'
                                : 'Counted ${formatInr(day.countedClosingPaise!)} · '
                                      '${day.differencePaise! < 0 ? 'short' : 'excess'} ${formatInr(day.differencePaise!.abs())}'),
                      onTap: () => _closeDay(day),
                    ),
                    _Tile(
                      'Service charges received',
                      day.serviceRevenuePaise,
                      Icons.storefront_outlined,
                      color: c.success,
                      caption: 'Your income in today\'s receipts',
                    ),
                    _Tile(
                      'Pending payments',
                      day.pendingTotalPaise,
                      Icons.hourglass_bottom,
                      color: c.warning,
                      caption: 'All unpaid bills, as of now',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Government fees in today\'s receipts: ${formatInr(day.govtFeesPaise)} (collected for the departments, '
                  'not income). Bills raised today: ${formatInr(day.billedPaise)}.'
                  '${day.transfers.isEmpty ? '' : ' Wallet and bank transfers: +${formatInr(day.transfersInPaise)} in, '
                            '−${formatInr(day.transfersOutPaise)} out of the drawer.'}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                LayoutBuilder(
                  builder: (context, cons) {
                    final money = _MoneyIn(
                      dayKey: key,
                      transfers: [
                        for (final t in day.transfers)
                          if (t.amountPaise > 0) t,
                      ],
                    );
                    final out = _MoneyOut(day: day);
                    if (cons.maxWidth < 900) {
                      return Column(
                        children: [
                          money,
                          const SizedBox(height: AppSpacing.lg),
                          out,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: money),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: out),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    if (day.closedAt != null) ...[
                      Icon(Icons.check_circle, color: c.success, size: 18),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Closed ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(day.closedAt!))} with '
                        '${formatInr(day.countedClosingPaise ?? 0, forceDecimals: true)} counted',
                      ),
                      TextButton(
                        onPressed: () => ref.read(accountsRepositoryProvider).reopenDay(_day),
                        child: const Text('Reopen'),
                      ),
                    ],
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () => _closeDay(day),
                      icon: const Icon(Icons.nightlight_outlined, size: 18),
                      label: Text(day.closedAt == null ? 'Count cash & close the day' : 'Count again'),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.paise, this.icon, {this.color, this.caption, this.onTap});
  final String label;
  final int paise;
  final IconData icon;
  final Color? color;
  final String? caption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tile = StatTile(label: label, value: formatInr(paise), icon: icon, color: color, caption: caption);
    return onTap == null ? tile : InkWell(borderRadius: AppRadius.lgAll, onTap: onTap, child: tile);
  }
}

class _MoneyIn extends ConsumerWidget {
  const _MoneyIn({required this.dayKey, this.transfers = const []});
  final String dayKey;

  /// Cash put into the drawer from wallets or the bank.
  final List<WalletMovement> transfers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = MaterialLocalizations.of(context);
    final prefix = ref.watch(settingsControllerProvider.select((s) => s.receiptPrefix));
    final list = ref.watch(_paymentsOnProvider(dayKey)).value ?? const [];
    return SectionCard(
      title: 'Money in',
      subtitle: '${list.length} payment${list.length == 1 ? '' : 's'}',
      child: list.isEmpty && transfers.isEmpty
          ? const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Text('No payments on this day.'))
          : Column(
              children: [
                for (final t in transfers) _TransferTile(t),
                for (final (at, number, method, amount) in list)
                  ListTile(
                    dense: true,
                    leading: Icon(_modeIcon(method), size: 18),
                    title: Text(
                      '${prefix.isEmpty ? '' : '$prefix-'}${number.toString().padLeft(6, '0')} · ${method.label}',
                    ),
                    subtitle: Text(loc.formatTimeOfDay(TimeOfDay.fromDateTime(at))),
                    trailing: Text(formatInr(amount, forceDecimals: true)),
                  ),
              ],
            ),
    );
  }
}

IconData _modeIcon(PaymentMethod m) => switch (m) {
  PaymentMethod.cash => Icons.payments_outlined,
  PaymentMethod.upi => Icons.qr_code_2,
  PaymentMethod.bank => Icons.account_balance_outlined,
  PaymentMethod.card => Icons.credit_card,
  PaymentMethod.wallet => Icons.account_balance_wallet_outlined,
  PaymentMethod.other => Icons.more_horiz,
};

class _MoneyOut extends ConsumerWidget {
  const _MoneyOut({required this.day});
  final CashbookDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accounts = {
      for (final b in ref.watch(walletBalancesProvider).value ?? const <AccountBalance>[]) b.account.id: b.account.name,
    };
    return SectionCard(
      title: 'Money out',
      subtitle: 'Expenses, wallet top-ups, deposits and withdrawals',
      trailing: TextButton.icon(
        onPressed: () => showExpenseEditor(context, day: day.day),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Add'),
      ),
      child: day.expenses.isEmpty && !day.transfers.any((t) => t.amountPaise < 0)
          ? const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Text('Nothing paid out on this day.'))
          : Column(
              children: [
                for (final t in day.transfers)
                  if (t.amountPaise < 0) _TransferTile(t),
                for (final e in day.expenses)
                  ListTile(
                    dense: true,
                    leading: Icon(_modeIcon(e.method), size: 18),
                    title: Text(e.category.label),
                    subtitle: Text(
                      [
                        e.method.label,
                        switch (e.category.nature) {
                          ExpenseNature.business => 'business expense',
                          ExpenseNature.passThrough => 'paid from government fees collected',
                          ExpenseNature.transfer => 'transfer, not an expense',
                          ExpenseNature.drawing => 'owner withdrawal, not an expense',
                        },
                        if (e.toAccountId != null && accounts[e.toAccountId] != null) 'into ${accounts[e.toAccountId]}',
                        if (e.note.isNotEmpty) e.note,
                      ].join(' · '),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatInr(e.amountPaise, forceDecimals: true),
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                        IconButton(
                          tooltip: 'Edit',
                          onPressed: () => showExpenseEditor(context, day: day.day, original: e),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          onPressed: () => ref.read(accountsRepositoryProvider).deleteExpense(e.id),
                          icon: const Icon(Icons.delete_outline, size: 18),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Cash moved in Wallet Reconciliation (transfers, deposits, withdrawals,
/// adjustments of the cash account). Edited there.
class _TransferTile extends StatelessWidget {
  const _TransferTile(this.move);
  final WalletMovement move;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    return ListTile(
      dense: true,
      leading: const Icon(Icons.swap_horiz, size: 18),
      title: Text(move.title),
      subtitle: Text(
        [
          loc.formatTimeOfDay(TimeOfDay.fromDateTime(move.at)),
          'Wallet Reconciliation',
          if (move.detail.isNotEmpty) move.detail,
        ].join(' · '),
      ),
      trailing: Text(
        formatInr(move.amountPaise.abs(), forceDecimals: true),
        style: TextStyle(color: move.amountPaise < 0 ? theme.colorScheme.error : context.appColors.success),
      ),
      onTap: move.entry == null ? null : () => showEntryEditor(context, original: move.entry),
    );
  }
}

/// Adds or edits money paid out.
Future<void> showExpenseEditor(BuildContext context, {required DateTime day, Expense? original}) => showDialog<void>(
  context: context,
  builder: (_) => _ExpenseEditor(day: day, original: original),
);

class _ExpenseEditor extends ConsumerStatefulWidget {
  const _ExpenseEditor({required this.day, this.original});
  final DateTime day;
  final Expense? original;

  @override
  ConsumerState<_ExpenseEditor> createState() => _ExpenseEditorState();
}

class _ExpenseEditorState extends ConsumerState<_ExpenseEditor> {
  late final _amount = TextEditingController(
    text: widget.original == null ? '' : rupeesText(widget.original!.amountPaise),
  );
  late final _note = TextEditingController(text: widget.original?.note ?? '');
  late var _category = widget.original?.category ?? ExpenseCategory.consumables;
  late var _method = widget.original?.method ?? PaymentMethod.cash;

  /// For wallet top-ups and bank deposits: the account credited. Empty
  /// string: chosen automatically the first time the list is available.
  late String? _into = widget.original == null ? '' : widget.original!.toAccountId;
  String? _error;

  bool get _moves => _category == ExpenseCategory.walletTopUp || _category == ExpenseCategory.bankDeposit;

  /// A sensible default account for the category.
  String? _defaultInto(List<WalletAccount> accounts) {
    final want = _category == ExpenseCategory.walletTopUp ? WalletKind.serviceWallet : WalletKind.bank;
    return accounts.where((a) => a.kind == want && !a.takes(_method)).firstOrNull?.id;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final paise = parseInr(_amount.text);
    if (paise == null || paise <= 0) return setState(() => _error = 'Enter the amount.');
    final accounts = activeAccounts(ref.read(walletBalancesProvider).value ?? const []);
    final now = DateTime.now();
    final at =
        widget.original?.spentOn ??
        (DateUtils.isSameDay(widget.day, now) ? now : DateTime(widget.day.year, widget.day.month, widget.day.day, 12));
    try {
      await ref
          .read(accountsRepositoryProvider)
          .saveExpense(
            Expense(
              id: widget.original?.id ?? '',
              spentOn: at,
              amountPaise: paise,
              method: _method,
              category: _category,
              note: _note.text,
              toAccountId: _moves && _into != '' && accounts.any((a) => a.id == _into && !a.takes(_method))
                  ? _into
                  : null,
            ),
          );
      if (mounted) Navigator.pop(context);
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.original == null ? 'Money out' : 'Edit'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<ExpenseCategory>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'What for'),
              items: [for (final c in ExpenseCategory.values) DropdownMenuItem(value: c, child: Text(c.label))],
              onChanged: (c) => setState(() {
                _category = c!;
                if (widget.original == null || _into == null) _into = '';
              }),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(switch (_category.nature) {
              ExpenseNature.business => 'Counted as a business expense: reduces profit.',
              ExpenseNature.passThrough =>
                'Paid from government fees you collected: not your expense, and not in profit and loss.',
              ExpenseNature.transfer => 'Cash moved to the bank: leaves the drawer, but is not an expense.',
              ExpenseNature.drawing => 'Taken by the owner: leaves the drawer, but is not an expense.',
            }, style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            AmountField(controller: _amount, autofocus: true),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final m in PaymentMethod.values)
                  ChoiceChip(
                    label: Text(m.label),
                    selected: _method == m,
                    onSelected: (_) => setState(() {
                      _method = m;
                      if (_moves) _into = '';
                    }),
                  ),
              ],
            ),
            if (_moves) ...[
              const SizedBox(height: AppSpacing.md),
              Builder(
                builder: (context) {
                  final accounts = activeAccounts(ref.watch(walletBalancesProvider).value ?? const []);
                  final choices = [
                    for (final a in accounts)
                      if (!a.takes(_method)) a,
                  ];
                  if (_into == '' && accounts.isNotEmpty) _into = _defaultInto(accounts);
                  return DropdownButtonFormField<String?>(
                    key: ValueKey('into-${_category.name}-${_method.name}'),
                    initialValue: choices.any((a) => a.id == _into) ? _into : null,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Into account',
                      helperText: 'Its balance in Wallet Reconciliation goes up by this amount.',
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Not tracked')),
                      for (final a in choices) DropdownMenuItem(value: a.id, child: Text(a.name)),
                    ],
                    onChanged: (v) => setState(() => _into = v),
                  );
                },
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            if (_error != null) ...[const SizedBox(height: AppSpacing.sm), ErrorBox(_error!)],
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
