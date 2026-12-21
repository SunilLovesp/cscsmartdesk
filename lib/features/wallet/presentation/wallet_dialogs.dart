import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_messenger.dart';
import '../../billing/data/accounts_repository.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../portals/data/portal_repository.dart';
import '../../portals/domain/portal.dart';
import '../data/wallet_repository.dart';
import '../domain/wallet_models.dart';

/// Accounts with their balances now (archived ones included, last).
final walletBalancesProvider = StreamProvider<List<AccountBalance>>(
  (ref) => ref.watch(walletRepositoryProvider).watchBalances(),
);

List<WalletAccount> activeAccounts(List<AccountBalance> all) => [
  for (final b in all)
    if (!b.account.archived) b.account,
];

/// When a date is picked for an entry: now if it is today, otherwise noon,
/// keeping the original time if the date did not change.
DateTime entryTime(DateTime day, {DateTime? original}) {
  if (original != null && DateUtils.isSameDay(original, day)) return original;
  final now = DateTime.now();
  return DateUtils.isSameDay(day, now) ? now : DateTime(day.year, day.month, day.day, 12);
}

/// Opens the account's portal in the browser to look at the balance.
Future<void> openAccountPortal(WidgetRef ref, WalletAccount a) async {
  final portal = (ref.read(portalsProvider).value ?? const <Portal>[]).where((p) => p.id == a.portalId).firstOrNull;
  if (portal == null) return;
  final ok = await openPortal(ref, portal);
  if (!ok) showAppMessage('Could not open ${portal.name}', error: true);
}

String balanceHint(WalletKind k) => switch (k) {
  WalletKind.serviceWallet || WalletKind.aeps => 'The balance shown on the portal or app',
  WalletKind.bank => 'The balance on the bank statement, passbook or net banking',
  WalletKind.upi => 'The balance shown in the UPI or bank app',
  WalletKind.cash => 'The cash counted in the drawer',
  WalletKind.other => 'The actual balance',
};

// ------------------------------------------------------------------ entry

/// Deposit, withdrawal or transfer; edits an existing entry when [original]
/// is given.
Future<void> showEntryEditor(
  BuildContext context, {
  WalletEntryKind kind = WalletEntryKind.deposit,
  String? accountId,
  String? toAccountId,
  WalletEntry? original,
}) => showDialog<void>(
  context: context,
  builder: (_) => _EntryEditor(
    kind: original?.kind ?? kind,
    accountId: original?.accountId ?? accountId,
    toAccountId: original?.toAccountId ?? toAccountId,
    original: original,
  ),
);

class _EntryEditor extends ConsumerStatefulWidget {
  const _EntryEditor({required this.kind, this.accountId, this.toAccountId, this.original});
  final WalletEntryKind kind;
  final String? accountId;
  final String? toAccountId;
  final WalletEntry? original;

  @override
  ConsumerState<_EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends ConsumerState<_EntryEditor> {
  late var _kind = widget.kind;
  late String? _account = widget.accountId;
  late String? _to = widget.toAccountId;
  late var _purpose = widget.original?.purpose ?? WalletPurpose.other;
  late var _day = widget.original?.at ?? DateTime.now();
  late final _amount = TextEditingController(
    text: widget.original == null ? '' : rupeesText(widget.original!.amountPaise.abs()),
  );
  late final _reference = TextEditingController(text: widget.original?.reference ?? '');
  late final _note = TextEditingController(text: widget.original?.note ?? '');
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final paise = parseInr(_amount.text);
    if (paise == null || paise <= 0) return setState(() => _error = 'Enter the amount.');
    if (_account == null) return setState(() => _error = 'Choose the account.');
    final adjustment = _kind == WalletEntryKind.adjustment;
    setState(() => _saving = true);
    try {
      await ref
          .read(walletRepositoryProvider)
          .saveEntry(
            WalletEntry(
              id: widget.original?.id ?? '',
              accountId: _account!,
              toAccountId: _kind == WalletEntryKind.transfer ? _to : null,
              kind: _kind,
              purpose: WalletPurpose.forKind(_kind).contains(_purpose) ? _purpose : WalletPurpose.other,
              amountPaise: adjustment && widget.original!.amountPaise < 0 ? -paise : paise,
              at: entryTime(_day, original: widget.original?.at),
              reference: _reference.text,
              note: _note.text,
            ),
          );
      if (mounted) Navigator.pop(context);
    } on AppException catch (e) {
      setState(() {
        _error = e.message;
        _saving = false;
      });
    }
  }

  Future<void> _delete() async {
    await ref.read(walletRepositoryProvider).deleteEntry(widget.original!.id);
    if (mounted) Navigator.pop(context);
    showAppMessage('Entry deleted');
  }

  String? _hint(Map<String, WalletAccount> byId) {
    if (_kind != WalletEntryKind.transfer) return null;
    final from = byId[_account]?.kind, to = byId[_to]?.kind;
    if (from == WalletKind.cash && to == WalletKind.aeps) {
      return 'AEPS cash withdrawal: you paid the customer in cash and your AEPS wallet was credited.';
    }
    if (from == WalletKind.aeps && to == WalletKind.cash) {
      return 'AEPS cash deposit: the customer gave you cash and your AEPS wallet was debited.';
    }
    if (to == WalletKind.serviceWallet) return 'Wallet top-up: shown as government fees paid out in Reports.';
    if (from == WalletKind.cash && to == WalletKind.bank) return 'Cash deposited in the bank.';
    if (from == WalletKind.bank && to == WalletKind.cash) return 'Cash withdrawn from the bank.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final balances = ref.watch(walletBalancesProvider).value ?? const [];
    final accounts = activeAccounts(balances);
    final byId = {for (final b in balances) b.account.id: b.account};
    final balanceOf = {for (final b in balances) b.account.id: b.balancePaise};
    final editing = widget.original != null;
    final paise = parseInr(_amount.text) ?? 0;

    String? after(String? id, int sign) {
      if (id == null || paise == 0 || editing) return null;
      final now = balanceOf[id];
      if (now == null) return null;
      final next = now + sign * paise;
      return '${byId[id]?.name}: ${formatInr(now)} → ${formatInr(next)}${next < 0 ? '  (below zero)' : ''}';
    }

    DropdownButtonFormField<String> picker(String label, String? value, ValueChanged<String?> onChanged) =>
        DropdownButtonFormField<String>(
          initialValue: accounts.any((a) => a.id == value) ? value : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            for (final a in accounts)
              DropdownMenuItem(
                value: a.id,
                child: Row(
                  children: [
                    Icon(a.kind.icon, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(a.name, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ),
          ],
          onChanged: onChanged,
        );

    final previews = switch (_kind) {
      WalletEntryKind.deposit => [after(_account, 1)],
      WalletEntryKind.withdrawal => [after(_account, -1)],
      WalletEntryKind.transfer => [after(_account, -1), after(_to, 1)],
      WalletEntryKind.adjustment => const <String?>[],
    }.whereType<String>().toList();
    final hint = _hint(byId);

    return AlertDialog(
      title: Text(editing ? 'Edit ${_kind.label.toLowerCase()}' : 'New entry'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!editing)
                SegmentedButton<WalletEntryKind>(
                  segments: const [
                    ButtonSegment(
                      value: WalletEntryKind.deposit,
                      label: Text('Deposit'),
                      icon: Icon(Icons.south_west, size: 18),
                    ),
                    ButtonSegment(
                      value: WalletEntryKind.withdrawal,
                      label: Text('Withdrawal'),
                      icon: Icon(Icons.north_east, size: 18),
                    ),
                    ButtonSegment(
                      value: WalletEntryKind.transfer,
                      label: Text('Transfer'),
                      icon: Icon(Icons.swap_horiz, size: 18),
                    ),
                  ],
                  selected: {_kind},
                  onSelectionChanged: (s) => setState(() {
                    _kind = s.first;
                    _error = null;
                  }),
                ),
              const SizedBox(height: AppSpacing.md),
              if (_kind == WalletEntryKind.transfer) ...[
                picker('From', _account, (v) => setState(() => _account = v)),
                const SizedBox(height: AppSpacing.sm),
                picker('To', _to, (v) => setState(() => _to = v)),
              ] else
                picker('Account', _account, (v) => setState(() => _account = v)),
              const SizedBox(height: AppSpacing.md),
              AmountField(controller: _amount, autofocus: true, onChanged: (_) => setState(() {})),
              if (previews.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                for (final p in previews)
                  Text(
                    p,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: p.endsWith('(below zero)') ? context.appColors.warning : null,
                    ),
                  ),
              ],
              if (_kind == WalletEntryKind.deposit || _kind == WalletEntryKind.withdrawal) ...[
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final p in WalletPurpose.forKind(_kind))
                      ChoiceChip(
                        label: Text(p.label),
                        selected: _purpose == p,
                        onSelected: (_) => setState(() => _purpose = p),
                      ),
                  ],
                ),
              ],
              if (hint != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(hint, style: theme.textTheme.bodySmall),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: DateField(
                      label: 'Date',
                      value: _day,
                      allowClear: false,
                      onChanged: (d) => setState(() => _day = d ?? _day),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextField(
                      controller: _reference,
                      decoration: const InputDecoration(labelText: 'Transaction ID / UTR', hintText: 'Optional'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _note,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
                onSubmitted: (_) => _save(),
              ),
              if (_error != null) ...[const SizedBox(height: AppSpacing.md), ErrorBox(_error!)],
            ],
          ),
        ),
      ),
      actions: [
        if (editing)
          TextButton(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
            child: const Text('Delete'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _saving ? null : _save, child: const Text('Save')),
      ],
    );
  }
}

// ---------------------------------------------------------- reconciliation

/// Compares the balance the operator sees with the records.
Future<void> showReconcileDialog(BuildContext context, WalletAccount account) => showDialog<void>(
  context: context,
  builder: (_) => _ReconcileDialog(account: account),
);

class _ReconcileDialog extends ConsumerStatefulWidget {
  const _ReconcileDialog({required this.account});
  final WalletAccount account;

  @override
  ConsumerState<_ReconcileDialog> createState() => _ReconcileDialogState();
}

class _ReconcileDialogState extends ConsumerState<_ReconcileDialog> {
  final _actual = TextEditingController();
  final _note = TextEditingController();
  var _asOf = DateTime.now();
  int? _book;
  var _adjust = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _actual.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final book = await ref.read(walletRepositoryProvider).balanceAt(widget.account, _asOf);
    if (mounted) setState(() => _book = book);
  }

  Future<void> _save() async {
    final actual = parseInr(_actual.text);
    if (actual == null) return setState(() => _error = 'Enter the actual balance.');
    try {
      final check = await ref
          .read(walletRepositoryProvider)
          .reconcile(widget.account.id, at: _asOf, actualPaise: actual, note: _note.text, adjust: _adjust);
      if (mounted) Navigator.pop(context);
      showAppMessage(
        check.matched
            ? '${widget.account.name}: matches the records'
            : '${widget.account.name}: ${check.differencePaise < 0 ? 'short' : 'excess'} '
                  '${formatInr(check.differencePaise.abs(), forceDecimals: true)}'
                  '${check.adjusted ? ' · adjustment posted' : ''}',
      );
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.account;
    final theme = Theme.of(context);
    final c = context.appColors;
    final loc = MaterialLocalizations.of(context);
    final actual = parseInr(_actual.text);
    final diff = actual == null || _book == null ? null : actual - _book!;
    final today = DateUtils.isSameDay(_asOf, DateTime.now());
    return AlertDialog(
      title: Text('Reconcile ${a.name}'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'SmartDesk does not read balances from portals or banks. Check the balance yourself and enter it '
              'here to compare it with your records.',
              style: theme.textTheme.bodySmall,
            ),
            if (a.portalId != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => openAccountPortal(ref, a),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('Open the portal to check'),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            DateField(
              label: 'Balance as of',
              value: _asOf,
              allowClear: false,
              onChanged: (d) {
                if (d == null) return;
                final now = DateTime.now();
                setState(() {
                  _asOf = DateUtils.isSameDay(d, now) ? now : DateTime(d.year, d.month, d.day, 23, 59, 59);
                  _book = null;
                });
                _load();
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: Text('In your records', style: theme.textTheme.bodyMedium)),
                Text(_book == null ? '…' : formatInr(_book!, forceDecimals: true), style: theme.textTheme.titleMedium),
              ],
            ),
            Text(
              today ? 'As of ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(_asOf))} today' : 'At the end of the day',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AmountField(
              controller: _actual,
              label: 'Actual balance (₹)',
              autofocus: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(balanceHint(a.kind), style: theme.textTheme.bodySmall),
            if (diff != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: diff == 0 ? c.successContainer : (diff < 0 ? c.dangerContainer : c.warningContainer),
                  borderRadius: AppRadius.mdAll,
                ),
                child: Text(
                  diff == 0
                      ? 'Matches your records.'
                      : diff < 0
                      ? 'Short by ${formatInr(-diff, forceDecimals: true)}: less money than recorded.'
                      : 'Excess of ${formatInr(diff, forceDecimals: true)}: more money than recorded.',
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. bank charges not entered',
              ),
            ),
            if (diff != null && diff != 0)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _adjust,
                onChanged: (v) => setState(() => _adjust = v ?? false),
                title: Text('Post an adjustment of ${formatInr(diff)} so the records match'),
                subtitle: const Text('Leave this off while you look for the missing entry.'),
              ),
            if (_error != null) ...[const SizedBox(height: AppSpacing.sm), ErrorBox(_error!)],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _book == null ? null : _save, child: const Text('Save check')),
      ],
    );
  }
}

// ---------------------------------------------------------------- account

/// Adds or edits an account.
Future<String?> showAccountEditor(BuildContext context, {WalletAccount? original}) => showDialog<String>(
  context: context,
  builder: (_) => _AccountEditor(original: original),
);

class _AccountEditor extends ConsumerStatefulWidget {
  const _AccountEditor({this.original});
  final WalletAccount? original;

  @override
  ConsumerState<_AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends ConsumerState<_AccountEditor> {
  late final _name = TextEditingController(text: widget.original?.name ?? '');
  late final _opening = TextEditingController(
    text: widget.original == null ? '0' : rupeesText(widget.original!.openingPaise),
  );
  late final _notes = TextEditingController(text: widget.original?.notes ?? '');
  late var _kind = widget.original?.kind ?? WalletKind.serviceWallet;
  late final _methods = {...?widget.original?.linkedMethods};
  late String? _portal = widget.original?.portalId;
  late var _openedOn = widget.original?.openedOn ?? dayStart(DateTime.now());
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _opening.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final opening = parseInr(_opening.text);
    if (!_methods.contains(PaymentMethod.cash) && opening == null) {
      return setState(() => _error = 'Enter the opening balance.');
    }
    final base = widget.original ?? WalletAccount(id: '', name: '', kind: _kind, openedOn: _openedOn, sortOrder: 100);
    try {
      final id = await ref
          .read(walletRepositoryProvider)
          .saveAccount(
            base.copyWith(
              name: _name.text,
              kind: _kind,
              linkedMethods: [
                for (final m in PaymentMethod.values)
                  if (_methods.contains(m)) m,
              ],
              portalId: () => _portal,
              openingPaise: opening ?? base.openingPaise,
              openedOn: _openedOn,
              notes: _notes.text,
            ),
          );
      if (mounted) Navigator.pop(context, id);
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final portals = ref.watch(portalsProvider).value ?? const <Portal>[];
    final cash = _methods.contains(PaymentMethod.cash);
    final modes = [
      for (final m in PaymentMethod.values)
        if (_methods.contains(m)) m.label,
    ].join(' and ');
    return AlertDialog(
      title: Text(widget.original == null ? 'New account' : 'Edit account'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                autofocus: widget.original == null,
                decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. Spice Money wallet, SBI current'),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<WalletKind>(
                initialValue: _kind,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Type'),
                items: [
                  for (final k in WalletKind.values)
                    DropdownMenuItem(
                      value: k,
                      child: Row(
                        children: [
                          Icon(k.icon, size: 18),
                          const SizedBox(width: AppSpacing.sm),
                          Text(k.label),
                        ],
                      ),
                    ),
                ],
                onChanged: (k) => setState(() => _kind = k!),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Billing payments received by', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final m in PaymentMethod.values)
                    FilterChip(
                      label: Text(m.label),
                      selected: _methods.contains(m),
                      onSelected: (on) => setState(() {
                        // Cash follows the Cashbook and stands alone.
                        if (on && m == PaymentMethod.cash) _methods.clear();
                        if (on && m != PaymentMethod.cash) _methods.remove(PaymentMethod.cash);
                        on ? _methods.add(m) : _methods.remove(m);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _methods.isEmpty
                    ? 'None ticked: only entries made here change this balance.'
                    : cash
                    ? 'Follows the Cashbook: cash payments, cash expenses, the opening cash and the daily count.'
                    : 'Bill payments received by $modes, and expenses paid that way, count here automatically. '
                          'Tick UPI here if your UPI money lands in this account.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String?>(
                initialValue: portals.any((p) => p.id == _portal) ? _portal : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Portal to check the balance on'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('None')),
                  for (final p in portals)
                    DropdownMenuItem(
                      value: p.id,
                      child: Text(p.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => _portal = v),
              ),
              const SizedBox(height: AppSpacing.md),
              if (!cash)
                Row(
                  children: [
                    Expanded(
                      child: AmountField(controller: _opening, label: 'Opening balance (₹)'),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: DateField(
                        label: 'At the start of',
                        value: _openedOn,
                        allowClear: false,
                        onChanged: (d) => setState(() => _openedOn = dayStart(d ?? _openedOn)),
                      ),
                    ),
                  ],
                )
              else
                Text('Set the opening cash in the Cashbook.', style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _notes,
                decoration: const InputDecoration(labelText: 'Notes (optional)', hintText: 'e.g. account ends 4321'),
              ),
              if (_error != null) ...[const SizedBox(height: AppSpacing.md), ErrorBox(_error!)],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
