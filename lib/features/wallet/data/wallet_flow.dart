import 'package:drift/drift.dart';

import '../../../database/app_database.dart';
import '../../crm/domain/crm_models.dart';
import '../domain/wallet_models.dart';

// Money movements shared by the wallet module and the Cashbook, so both
// compute the cash drawer the same way.

/// Net money that moved into an account between [from] (inclusive) and [to]
/// (exclusive):
/// * through billing modes [methods]: payments received minus expenses paid;
/// * through wallet account [accountId]: deposits, withdrawals, transfers and
///   adjustments entered in the wallet module, plus Cashbook expenses (wallet
///   top-ups, bank deposits) paid into it.
Future<int> accountFlow(
  AppDatabase db, {
  required String? accountId,
  required List<PaymentMethod> methods,
  required DateTime from,
  required DateTime to,
}) async {
  final r = await db
      .customSelect(
        '''
SELECT
  (CASE WHEN ?4 = '' THEN 0 ELSE
     (SELECT COALESCE(SUM(amount_paise), 0) FROM customer_payments
        WHERE instr(?4, ',' || method || ',') > 0 AND received_at >= ?1 AND received_at < ?2)
     - (SELECT COALESCE(SUM(amount_paise), 0) FROM expenses
        WHERE instr(?4, ',' || method || ',') > 0 AND spent_on >= ?1 AND spent_on < ?2)
   END)
  + (CASE WHEN ?3 IS NULL THEN 0 ELSE
     (SELECT COALESCE(SUM(CASE WHEN kind IN ('withdrawal', 'transfer') THEN -amount_paise ELSE amount_paise END), 0)
        FROM wallet_entries WHERE account_id = ?3 AND at >= ?1 AND at < ?2)
     + (SELECT COALESCE(SUM(amount_paise), 0) FROM wallet_entries
        WHERE kind = 'transfer' AND to_account_id = ?3 AND at >= ?1 AND at < ?2)
     + (SELECT COALESCE(SUM(amount_paise), 0) FROM expenses
        WHERE to_account_id = ?3 AND spent_on >= ?1 AND spent_on < ?2)
   END) AS flow
''',
        variables: [
          Variable.withDateTime(from),
          Variable.withDateTime(to),
          Variable<String>(accountId),
          // ",bank,upi," so each mode matches as a whole word.
          Variable.withString(methods.isEmpty ? '' : ',${methods.map((m) => m.name).join(',')},'),
        ],
      )
      .getSingle();
  return r.read<int>('flow');
}

/// The active account linked to the cash drawer, if any.
Future<String?> cashAccountId(AppDatabase db) async {
  final row = await db
      .customSelect(
        "SELECT id FROM wallet_accounts WHERE instr(',' || linked_methods || ',', ',cash,') > 0 AND archived = 0 LIMIT 1",
        readsFrom: {db.walletAccounts},
      )
      .getSingleOrNull();
  return row?.read<String>('id');
}

WalletEntry entryFromRow(WalletEntryRow r) => WalletEntry(
  id: r.id,
  accountId: r.accountId,
  toAccountId: r.toAccountId,
  kind: WalletEntryKind.parse(r.kind),
  purpose: WalletPurpose.parse(r.purpose),
  amountPaise: r.amountPaise,
  at: r.at,
  reference: r.reference,
  note: r.note,
);

/// Movements recorded against wallet account [accountId] itself: entries
/// made in the wallet module and Cashbook expenses paid into it. (Billing
/// payments and expenses by its linked mode are added by the caller.)
Future<List<WalletMovement>> walletSideMovements(AppDatabase db, String accountId, DateTime from, DateTime to) async {
  final names = {for (final a in await db.select(db.walletAccounts).get()) a.id: a.name};
  final entries =
      await (db.select(db.walletEntries)
            ..where(
              (t) =>
                  (t.accountId.equals(accountId) | t.toAccountId.equals(accountId)) &
                  t.at.isBiggerOrEqualValue(from) &
                  t.at.isSmallerThanValue(to),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.at), (_) => OrderingTerm.asc(const CustomExpression<int>('rowid'))]))
          .get();
  final into =
      await (db.select(db.expenses)..where(
            (t) =>
                t.toAccountId.equals(accountId) &
                t.spentOn.isBiggerOrEqualValue(from) &
                t.spentOn.isSmallerThanValue(to),
          ))
          .get();
  return [
    for (final row in entries)
      () {
        final e = entryFromRow(row);
        final incoming = e.kind == WalletEntryKind.transfer && e.toAccountId == accountId;
        return WalletMovement(
          at: e.at,
          amountPaise: e.effectOn(accountId),
          bucket: switch (e.kind) {
            WalletEntryKind.deposit => MovementBucket.deposit,
            WalletEntryKind.withdrawal => MovementBucket.withdrawal,
            WalletEntryKind.adjustment => MovementBucket.adjustment,
            WalletEntryKind.transfer => incoming ? MovementBucket.transferIn : MovementBucket.transferOut,
          },
          source: MovementSource.entry,
          title: switch (e.kind) {
            WalletEntryKind.transfer =>
              incoming ? 'Transfer from ${names[e.accountId] ?? '?'}' : 'Transfer to ${names[e.toAccountId] ?? '?'}',
            WalletEntryKind.adjustment => 'Reconciliation adjustment',
            _ => e.purpose == WalletPurpose.other ? e.kind.label : e.purpose.label,
          },
          detail: [if (e.reference.isNotEmpty) 'Ref ${e.reference}', if (e.note.isNotEmpty) e.note].join(' · '),
          entry: e,
        );
      }(),
    for (final x in into)
      WalletMovement(
        at: x.spentOn,
        amountPaise: x.amountPaise,
        bucket: MovementBucket.transferIn,
        source: MovementSource.expense,
        title: '${ExpenseCategory.parse(x.category).label} · from ${PaymentMethod.parse(x.method).label}',
        detail: x.note.isEmpty ? 'Entered in the Cashbook' : x.note,
        expenseId: x.id,
      ),
  ];
}

/// Sorts by time, keeping the given order for equal times (rows keep whole
/// seconds, so several can share one).
void sortByTime(List<WalletMovement> moves) {
  final indexed = [for (final (i, m) in moves.indexed) (i, m)]
    ..sort((a, b) {
      final c = a.$2.at.compareTo(b.$2.at);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
  moves
    ..clear()
    ..addAll([for (final (_, m) in indexed) m]);
}
