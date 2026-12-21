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
import '../../billing/data/accounts_repository.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/wallet_repository.dart';
import '../domain/wallet_models.dart';
import 'wallet_dialogs.dart';

/// The account shown in the Accounts tab.
class _SelectedAccount extends Notifier<String?> {
  @override
  String? build() => null;
  void select(String? id) => state = id;
}

final _selectedAccountProvider = NotifierProvider<_SelectedAccount, String?>(_SelectedAccount.new);

final _statementProvider = StreamProvider.family<WalletStatement, (String, DateTime, DateTime)>((ref, key) {
  final prefix = ref.watch(settingsControllerProvider.select((s) => s.receiptPrefix));
  return ref.watch(walletRepositoryProvider).watchStatement(key.$1, key.$2, key.$3, receiptPrefix: prefix);
});

final _checksProvider = StreamProvider.family<List<WalletCheck>, String>(
  (ref, id) => ref.watch(walletRepositoryProvider).watchChecks(id),
);

final _entriesProvider = StreamProvider.family<List<WalletEntry>, (DateTime, DateTime)>(
  (ref, key) => ref.watch(walletRepositoryProvider).watchEntries(key.$1, key.$2),
);

enum _Span {
  day('Day'),
  week('Week'),
  month('Month');

  const _Span(this.label);
  final String label;

  (DateTime, DateTime) range(DateTime anchor) {
    final d = dayStart(anchor);
    return switch (this) {
      _Span.day => (d, DateTime(d.year, d.month, d.day + 1)),
      _Span.week => (
        DateTime(d.year, d.month, d.day - (d.weekday - 1)),
        DateTime(d.year, d.month, d.day - (d.weekday - 1) + 7),
      ),
      _Span.month => (DateTime(d.year, d.month), DateTime(d.year, d.month + 1)),
    };
  }

  DateTime move(DateTime anchor, int step) => switch (this) {
    _Span.day => DateTime(anchor.year, anchor.month, anchor.day + step),
    _Span.week => DateTime(anchor.year, anchor.month, anchor.day + 7 * step),
    _Span.month => DateTime(anchor.year, anchor.month + step),
  };
}

/// Wallet Reconciliation: the centre's accounts (portal wallets, AEPS, bank,
/// cash, UPI) with balances kept from its own records, statements, and
/// manual checks against the balance seen on the portal or statement.
class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(_selectedAccountProvider);
    return PageScaffold(
      title: AppSections.wallet.label,
      subtitle: AppSections.wallet.description,
      actions: [
        OutlinedButton.icon(
          onPressed: () async {
            final id = await showAccountEditor(context);
            if (id != null) {
              ref.read(_selectedAccountProvider.notifier).select(id);
              _tabs.animateTo(0);
            }
          },
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add account'),
        ),
        OutlinedButton.icon(
          onPressed: () => _tabs.animateTo(2),
          icon: const Icon(Icons.fact_check_outlined, size: 18),
          label: const Text('Reconcile all'),
        ),
        FilledButton.icon(
          onPressed: () => showEntryEditor(context, accountId: selected),
          icon: const Icon(Icons.swap_vert, size: 18),
          label: const Text('New entry'),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _NoLiveBalances(),
          const SizedBox(height: AppSpacing.md),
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
                    tabs: const [
                      Tab(height: 46, text: 'Accounts'),
                      Tab(height: 46, text: 'Transactions'),
                      Tab(height: 46, text: 'Reconcile'),
                    ],
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: TabBarView(
                      controller: _tabs,
                      physics: const NeverScrollableScrollPhysics(),
                      children: const [_AccountsTab(), _TransactionsTab(), _ReconcileTab()],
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

class _NoLiveBalances extends StatelessWidget {
  const _NoLiveBalances();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(Icons.info_outline, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            'Balances here come from your own entries, bills and Cashbook. SmartDesk does not fetch live balances '
            'from Digital Seva, DigiPay, AEPS providers or banks; check them there and reconcile by hand.',
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- shared

String _signed(int paise) =>
    paise > 0 ? '+${formatInr(paise, forceDecimals: true)}' : formatInr(paise, forceDecimals: true);

class _CheckPill extends StatelessWidget {
  const _CheckPill(this.check);
  final WalletCheck? check;

  @override
  Widget build(BuildContext context) {
    final c = check;
    final loc = MaterialLocalizations.of(context);
    if (c == null) return const StatusPill('Not checked', compact: true);
    final when = loc.formatShortMonthDay(c.at);
    if (c.matched) return StatusPill('Matched · $when', tone: PillTone.success, compact: true, icon: Icons.check);
    if (c.adjusted) {
      return StatusPill('Adjusted ${formatInr(c.differencePaise.abs())} · $when', tone: PillTone.info, compact: true);
    }
    return StatusPill(
      '${c.differencePaise < 0 ? 'Short' : 'Excess'} ${formatInr(c.differencePaise.abs())} · $when',
      tone: c.differencePaise < 0 ? PillTone.danger : PillTone.warning,
      compact: true,
    );
  }
}

class _PeriodBar extends StatelessWidget {
  const _PeriodBar({required this.span, required this.anchor, required this.onSpan, required this.onAnchor});
  final _Span span;
  final DateTime anchor;
  final ValueChanged<_Span> onSpan;
  final ValueChanged<DateTime> onAnchor;

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    final (from, to) = span.range(anchor);
    final last = to.subtract(const Duration(days: 1));
    final label = switch (span) {
      _Span.day =>
        DateUtils.isSameDay(from, DateTime.now()) ? 'Today · ${loc.formatMediumDate(from)}' : loc.formatFullDate(from),
      _Span.week => '${loc.formatShortMonthDay(from)} – ${loc.formatShortMonthDay(last)} ${last.year}',
      _Span.month => loc.formatMonthYear(from),
    };
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<_Span>(
          showSelectedIcon: false,
          segments: [for (final s in _Span.values) ButtonSegment(value: s, label: Text(s.label))],
          selected: {span},
          onSelectionChanged: (s) => onSpan(s.first),
        ),
        IconButton(
          tooltip: 'Previous',
          onPressed: () => onAnchor(span.move(anchor, -1)),
          icon: const Icon(Icons.chevron_left),
        ),
        OutlinedButton.icon(
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: anchor,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
            );
            if (d != null) onAnchor(d);
          },
          icon: const Icon(Icons.event, size: 18),
          label: Text(label),
        ),
        IconButton(
          tooltip: 'Next',
          onPressed: to.isAfter(DateTime.now()) ? null : () => onAnchor(span.move(anchor, 1)),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- accounts

class _AccountsTab extends ConsumerWidget {
  const _AccountsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(walletBalancesProvider);
    final all = async.value;
    if (all == null) {
      return async.hasError
          ? Center(child: Text('Could not load the accounts: ${async.error}'))
          : const Center(child: CircularProgressIndicator());
    }
    final active = [
      for (final b in all)
        if (!b.account.archived) b,
    ];
    final archived = [
      for (final b in all)
        if (b.account.archived) b,
    ];
    final selectedId = ref.watch(_selectedAccountProvider);
    final selected = all.where((b) => b.account.id == selectedId).firstOrNull ?? (active.isEmpty ? null : active.first);

    final list = ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      children: [
        for (final b in active) _AccountTile(b, selected: b.account.id == selected?.account.id),
        if (active.isNotEmpty) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(child: Text('Total in all accounts', style: Theme.of(context).textTheme.bodyMedium)),
                Text(
                  formatInr(active.fold(0, (s, b) => s + b.balancePaise)),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ],
        if (archived.isNotEmpty)
          ExpansionTile(
            title: Text('Archived (${archived.length})'),
            children: [for (final b in archived) _AccountTile(b, selected: b.account.id == selected?.account.id)],
          ),
      ],
    );

    if (selected == null) {
      return EmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: 'No accounts',
        message: 'Add the wallets and accounts whose balances you want to keep track of.',
        action: FilledButton(onPressed: () => showAccountEditor(context), child: const Text('Add account')),
      );
    }
    return LayoutBuilder(
      builder: (context, cons) {
        final pane = _AccountPane(key: ValueKey(selected.account.id), balance: selected);
        if (cons.maxWidth < 860) {
          return Column(
            children: [
              SizedBox(height: 220, child: list),
              const Divider(height: 1),
              Expanded(child: pane),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 330, child: list),
            const VerticalDivider(width: 1),
            Expanded(child: pane),
          ],
        );
      },
    );
  }
}

class _AccountTile extends ConsumerWidget {
  const _AccountTile(this.balance, {required this.selected});
  final AccountBalance balance;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = balance.account;
    final theme = Theme.of(context);
    return ListTile(
      selected: selected,
      selectedTileColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      leading: Icon(a.kind.icon),
      title: Text(a.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Align(alignment: Alignment.centerLeft, child: _CheckPill(balance.lastCheck)),
      ),
      trailing: Text(
        formatInr(balance.balancePaise),
        style: theme.textTheme.titleSmall?.copyWith(
          color: balance.balancePaise < 0 ? theme.colorScheme.error : null,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      onTap: () => ref.read(_selectedAccountProvider.notifier).select(a.id),
    );
  }
}

class _AccountPane extends ConsumerStatefulWidget {
  const _AccountPane({super.key, required this.balance});
  final AccountBalance balance;

  @override
  ConsumerState<_AccountPane> createState() => _AccountPaneState();
}

class _AccountPaneState extends ConsumerState<_AccountPane> {
  var _span = _Span.day;
  var _anchor = DateTime.now();

  Future<void> _menu(String action) async {
    final a = widget.balance.account;
    final repo = ref.read(walletRepositoryProvider);
    switch (action) {
      case 'edit':
        await showAccountEditor(context, original: a);
      case 'archive':
        await repo.setArchived(a.id, !a.archived);
        showAppMessage(a.archived ? '${a.name} restored' : '${a.name} archived; its history is kept');
      case 'delete':
        final n = await repo.usage(a.id);
        if (!mounted) return;
        final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Delete ${a.name}?'),
            content: Text(
              n == 0
                  ? 'The account has no entries or checks.'
                  : 'This also deletes $n entr${n == 1 ? 'y' : 'ies'} and check${n == 1 ? '' : 's'} made for it. '
                        'Bills and Cashbook expenses are not affected. To keep the history, archive it instead.',
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (ok == true) {
          await repo.deleteAccount(a.id);
          ref.read(_selectedAccountProvider.notifier).select(null);
          showAppMessage('${a.name} deleted');
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.balance;
    final a = b.account;
    final theme = Theme.of(context);
    final (from, to) = _span.range(_anchor);
    final statement = ref.watch(_statementProvider((a.id, from, to)));
    final checks = ref.watch(_checksProvider(a.id)).value ?? const [];
    final loc = MaterialLocalizations.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(a.kind.icon),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.name, style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      StatusPill(a.kind.label, compact: true),
                      if (a.followsCashbook)
                        const StatusPill('Follows the Cashbook', tone: PillTone.info, compact: true)
                      else if (a.linkedMethods.isNotEmpty)
                        StatusPill('Gets ${a.linkedLabel} payments', tone: PillTone.info, compact: true),
                      if (a.archived) const StatusPill('Archived', tone: PillTone.warning, compact: true),
                      if (!a.followsCashbook)
                        StatusPill(
                          'Since ${loc.formatMediumDate(a.openedOn)} · opening ${formatInr(a.openingPaise)}',
                          compact: true,
                        ),
                    ],
                  ),
                  if (a.notes.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(a.notes, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Balance now', style: theme.textTheme.bodySmall),
                Text(
                  formatInr(b.balancePaise, forceDecimals: true),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: b.balancePaise < 0 ? theme.colorScheme.error : null,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                _CheckPill(b.lastCheck),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () => showReconcileDialog(context, a),
              icon: const Icon(Icons.fact_check_outlined, size: 18),
              label: const Text('Reconcile'),
            ),
            OutlinedButton.icon(
              onPressed: () => showEntryEditor(context, accountId: a.id),
              icon: const Icon(Icons.south_west, size: 18),
              label: const Text('Deposit'),
            ),
            OutlinedButton.icon(
              onPressed: () => showEntryEditor(context, kind: WalletEntryKind.withdrawal, accountId: a.id),
              icon: const Icon(Icons.north_east, size: 18),
              label: const Text('Withdrawal'),
            ),
            OutlinedButton.icon(
              onPressed: () => showEntryEditor(context, kind: WalletEntryKind.transfer, accountId: a.id),
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: const Text('Transfer'),
            ),
            if (a.portalId != null)
              TextButton.icon(
                onPressed: () => openAccountPortal(ref, a),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Check on the portal'),
              ),
            if (a.followsCashbook)
              TextButton.icon(
                onPressed: () => context.go(AppSections.cashbook.path),
                icon: const Icon(Icons.payments_outlined, size: 16),
                label: const Text('Open the Cashbook'),
              ),
            PopupMenuButton<String>(
              tooltip: 'More',
              onSelected: _menu,
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit account')),
                PopupMenuItem(value: 'archive', child: Text(a.archived ? 'Restore from archive' : 'Archive')),
                const PopupMenuItem(value: 'delete', child: Text('Delete…')),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        _PeriodBar(
          span: _span,
          anchor: _anchor,
          onSpan: (s) => setState(() => _span = s),
          onAnchor: (d) => setState(() => _anchor = d),
        ),
        const SizedBox(height: AppSpacing.md),
        switch (statement) {
          AsyncValue(:final value?) => _StatementView(statement: value, multiDay: _span != _Span.day),
          AsyncValue(:final error?) => Text(error is AppException ? error.message : 'Could not load: $error'),
          _ => const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Center(child: CircularProgressIndicator()),
          ),
        },
        const SizedBox(height: AppSpacing.xl),
        SectionCard(
          title: 'Reconciliations',
          subtitle: checks.isEmpty ? 'None yet' : '${checks.length} check${checks.length == 1 ? '' : 's'}',
          child: checks.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Text('Use Reconcile to compare the balance on the portal or statement with these records.'),
                )
              : Column(
                  children: [
                    for (final c in checks.take(20))
                      ListTile(
                        dense: true,
                        leading: Icon(
                          c.matched ? Icons.check_circle_outline : Icons.error_outline,
                          color: c.matched
                              ? context.appColors.success
                              : (c.differencePaise < 0 ? theme.colorScheme.error : context.appColors.warning),
                        ),
                        title: Text(
                          '${loc.formatMediumDate(c.at)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(c.at))} · '
                          'records ${formatInr(c.bookPaise)} · actual ${formatInr(c.actualPaise)}',
                        ),
                        subtitle: Text(
                          [
                            c.matched
                                ? 'Matched'
                                : '${c.differencePaise < 0 ? 'Short' : 'Excess'} '
                                      '${formatInr(c.differencePaise.abs(), forceDecimals: true)}',
                            if (c.adjusted) 'adjustment posted',
                            if (c.note.isNotEmpty) c.note,
                          ].join(' · '),
                        ),
                        trailing: IconButton(
                          tooltip: 'Delete this check',
                          icon: const Icon(Icons.delete_outline, size: 18),
                          onPressed: () => ref.read(walletRepositoryProvider).deleteCheck(c.id),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.paise, {this.bold = false, this.color});
  final String label;
  final int paise;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        color: bold ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(
            formatInr(paise, forceDecimals: true),
            style: (bold ? theme.textTheme.titleMedium : theme.textTheme.bodyLarge)?.copyWith(
              color: color,
              fontWeight: bold ? FontWeight.w700 : null,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatementView extends StatelessWidget {
  const _StatementView({required this.statement, required this.multiDay});
  final WalletStatement statement;
  final bool multiDay;

  @override
  Widget build(BuildContext context) {
    final s = statement;
    final theme = Theme.of(context);
    final c = context.appColors;
    final loc = MaterialLocalizations.of(context);
    final balances = s.runningBalances;
    final adjustments = s.total(MovementBucket.adjustment);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _Figure('Opening balance', s.openingPaise, bold: true),
            _Figure('Deposits', s.total(MovementBucket.deposit), color: c.success),
            _Figure('Withdrawals', s.total(MovementBucket.withdrawal).abs(), color: theme.colorScheme.error),
            _Figure('Transfers in', s.total(MovementBucket.transferIn), color: c.success),
            _Figure('Transfers out', s.total(MovementBucket.transferOut).abs(), color: theme.colorScheme.error),
            if (adjustments != 0) _Figure('Adjustments', adjustments, color: c.warning),
            _Figure('Closing balance', s.closingPaise, bold: true),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SectionCard(
          title: 'Transactions',
          subtitle: '${s.movements.length} in this period',
          child: s.movements.isEmpty
              ? const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Text('Nothing moved in this period.'))
              : Column(
                  children: [
                    for (final (i, m) in s.movements.indexed)
                      ListTile(
                        dense: true,
                        leading: Icon(switch (m.bucket) {
                          MovementBucket.deposit => Icons.south_west,
                          MovementBucket.withdrawal => Icons.north_east,
                          MovementBucket.transferIn || MovementBucket.transferOut => Icons.swap_horiz,
                          MovementBucket.adjustment => Icons.tune,
                        }, size: 18),
                        title: Text(m.title),
                        subtitle: Text(
                          [
                            multiDay
                                ? '${loc.formatShortMonthDay(m.at)}, ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(m.at))}'
                                : loc.formatTimeOfDay(TimeOfDay.fromDateTime(m.at)),
                            switch (m.source) {
                              MovementSource.payment => 'Billing',
                              MovementSource.expense => 'Cashbook',
                              MovementSource.cashbook => 'Cashbook',
                              MovementSource.entry => 'Wallet',
                            },
                            if (m.detail.isNotEmpty) m.detail,
                          ].join(' · '),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _signed(m.amountPaise),
                              style: TextStyle(
                                color: m.amountPaise < 0 ? theme.colorScheme.error : c.success,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            SizedBox(
                              width: 110,
                              child: Text(
                                formatInr(balances[i], forceDecimals: true),
                                textAlign: TextAlign.end,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ],
                        ),
                        onTap: m.entry != null
                            ? () => showEntryEditor(context, original: m.entry)
                            : (m.source == MovementSource.expense ? () => context.go(AppSections.cashbook.path) : null),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------- transactions

class _TransactionsTab extends ConsumerStatefulWidget {
  const _TransactionsTab();

  @override
  ConsumerState<_TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends ConsumerState<_TransactionsTab> {
  var _span = _Span.month;
  var _anchor = DateTime.now();
  String? _account;
  WalletEntryKind? _kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final (from, to) = _span.range(_anchor);
    final balances = ref.watch(walletBalancesProvider).value ?? const [];
    final names = {for (final b in balances) b.account.id: b.account.name};
    final all = ref.watch(_entriesProvider((from, to))).value;
    final list = [
      for (final e in all ?? const <WalletEntry>[])
        if ((_account == null || e.accountId == _account || e.toAccountId == _account) &&
            (_kind == null || e.kind == _kind))
          e,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.sm),
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _PeriodBar(
                span: _span,
                anchor: _anchor,
                onSpan: (s) => setState(() => _span = s),
                onAnchor: (d) => setState(() => _anchor = d),
              ),
              SizedBox(
                width: 240,
                child: DropdownButtonFormField<String?>(
                  initialValue: _account,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Account', isDense: true),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All accounts')),
                    for (final b in balances) DropdownMenuItem(value: b.account.id, child: Text(b.account.name)),
                  ],
                  onChanged: (v) => setState(() => _account = v),
                ),
              ),
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  for (final k in WalletEntryKind.values)
                    FilterChip(
                      label: Text(k.label),
                      selected: _kind == k,
                      onSelected: (on) => setState(() => _kind = on ? k : null),
                    ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Text(
            'Entries made here. Bill payments and Cashbook expenses show in each account\'s statement.',
            style: theme.textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        const Divider(height: 1),
        Expanded(
          child: all == null
              ? const Center(child: CircularProgressIndicator())
              : list.isEmpty
              ? const EmptyState(icon: Icons.swap_vert, title: 'No entries in this period')
              : ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final e = list[i];
                    final where = e.kind == WalletEntryKind.transfer
                        ? '${names[e.accountId] ?? '?'} → ${names[e.toAccountId] ?? '?'}'
                        : names[e.accountId] ?? '?';
                    final amount = e.kind == WalletEntryKind.withdrawal ? -e.amountPaise : e.amountPaise;
                    return ListTile(
                      leading: Icon(switch (e.kind) {
                        WalletEntryKind.deposit => Icons.south_west,
                        WalletEntryKind.withdrawal => Icons.north_east,
                        WalletEntryKind.transfer => Icons.swap_horiz,
                        WalletEntryKind.adjustment => Icons.tune,
                      }),
                      title: Text(
                        '$where · ${e.kind == WalletEntryKind.transfer || e.purpose == WalletPurpose.other ? e.kind.label : e.purpose.label}',
                      ),
                      subtitle: Text(
                        [
                          '${loc.formatMediumDate(e.at)}, ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(e.at))}',
                          if (e.reference.isNotEmpty) 'Ref ${e.reference}',
                          if (e.note.isNotEmpty) e.note,
                        ].join(' · '),
                      ),
                      trailing: Text(
                        e.kind == WalletEntryKind.transfer ? formatInr(amount, forceDecimals: true) : _signed(amount),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: e.kind == WalletEntryKind.transfer
                              ? null
                              : (amount < 0 ? theme.colorScheme.error : context.appColors.success),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      onTap: () => showEntryEditor(context, original: e),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ reconcile

class _ReconcileTab extends ConsumerStatefulWidget {
  const _ReconcileTab();

  @override
  ConsumerState<_ReconcileTab> createState() => _ReconcileTabState();
}

class _ReconcileTabState extends ConsumerState<_ReconcileTab> {
  final _actual = <String, TextEditingController>{};
  final _note = TextEditingController();
  var _adjust = false;
  var _saving = false;

  @override
  void dispose() {
    for (final c in _actual.values) {
      c.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  TextEditingController _field(String id) => _actual.putIfAbsent(id, TextEditingController.new);

  Future<void> _save(List<AccountBalance> rows) async {
    final repo = ref.read(walletRepositoryProvider);
    final at = DateTime.now();
    var saved = 0, differ = 0;
    setState(() => _saving = true);
    try {
      for (final b in rows) {
        final actual = parseInr(_field(b.account.id).text);
        if (actual == null) continue;
        final check = await repo.reconcile(
          b.account.id,
          at: at,
          actualPaise: actual,
          note: _note.text,
          adjust: _adjust,
        );
        saved++;
        if (!check.matched) differ++;
        _field(b.account.id).clear();
      }
      _note.clear();
      showAppMessage(
        saved == 0
            ? 'Enter at least one actual balance'
            : 'Saved $saved check${saved == 1 ? '' : 's'}'
                  '${differ == 0 ? ': everything matches' : '; $differ with a difference${_adjust ? ' (adjusted)' : ''}'}',
        error: saved == 0,
      );
    } on AppException catch (e) {
      showAppMessage(e.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.appColors;
    final rows = [
      for (final b in ref.watch(walletBalancesProvider).value ?? const <AccountBalance>[])
        if (!b.account.archived) b,
    ];
    var totalBook = 0, totalActual = 0, entered = 0;
    for (final b in rows) {
      final actual = parseInr(_field(b.account.id).text);
      if (actual == null) continue;
      entered++;
      totalBook += b.balancePaise;
      totalActual += actual;
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        Text(
          'Look up each balance on the portal, app, statement or in the drawer, type it in, and compare it with your '
          'records as of now. Leave a row empty to skip it.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(2.2),
            1: FlexColumnWidth(1.3),
            2: FlexColumnWidth(1.5),
            3: FlexColumnWidth(1.6),
            4: FlexColumnWidth(1.4),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant)),
              ),
              children: [
                for (final h in ['Account', 'In your records', 'Actual balance', 'Difference', 'Last checked'])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
                    child: Text(h, style: theme.textTheme.labelLarge),
                  ),
              ],
            ),
            for (final b in rows)
              () {
                final actual = parseInr(_field(b.account.id).text);
                final diff = actual == null ? null : actual - b.balancePaise;
                return TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
                      child: Row(
                        children: [
                          Icon(b.account.kind.icon, size: 18),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(child: Text(b.account.name, overflow: TextOverflow.ellipsis)),
                          if (b.account.portalId != null)
                            IconButton(
                              tooltip: 'Open the portal',
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.open_in_new, size: 16),
                              onPressed: () => openAccountPortal(ref, b.account),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Text(
                        formatInr(b.balancePaise, forceDecimals: true),
                        style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Tooltip(
                        message: balanceHint(b.account.kind),
                        child: AmountField(
                          key: ValueKey('actual-${b.account.id}'),
                          controller: _field(b.account.id),
                          label: 'Actual (₹)',
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: diff == null
                          ? const Text('–')
                          : Text(
                              diff == 0
                                  ? 'Matches'
                                  : '${diff < 0 ? 'Short' : 'Excess'} ${formatInr(diff.abs(), forceDecimals: true)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: diff == 0 ? c.success : (diff < 0 ? theme.colorScheme.error : c.warning),
                              ),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Align(alignment: Alignment.centerLeft, child: _CheckPill(b.lastCheck)),
                    ),
                  ],
                );
              }(),
          ],
        ),
        if (entered > 0) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            'Entered accounts: records ${formatInr(totalBook, forceDecimals: true)}, actual '
            '${formatInr(totalActual, forceDecimals: true)}, difference ${_signed(totalActual - totalBook)}',
            style: theme.textTheme.titleSmall,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _note,
          decoration: const InputDecoration(labelText: 'Note for these checks (optional)'),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _adjust,
          onChanged: (v) => setState(() => _adjust = v ?? false),
          title: const Text('Post adjustments so the records match the actual balances'),
          subtitle: const Text('Leave this off while you look for missing entries; the differences are still saved.'),
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: _saving || entered == 0 ? null : () => _save(rows),
            icon: const Icon(Icons.fact_check_outlined, size: 18),
            label: Text(entered == 0 ? 'Save checks' : 'Save $entered check${entered == 1 ? '' : 's'}'),
          ),
        ),
      ],
    );
  }
}
