import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../../crm/data/crm_repository.dart';
import '../../crm/domain/crm_models.dart';
import '../../wallet/data/wallet_flow.dart';
import '../../wallet/domain/wallet_models.dart';

/// yyyy-mm-dd for a local day.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

/// Money in a period, by payment mode.
class ModeTotals {
  const ModeTotals(this.byMode);
  final Map<PaymentMethod, int> byMode;

  int of(PaymentMethod m) => byMode[m] ?? 0;
  int get total => byMode.values.fold(0, (s, v) => s + v);

  /// Card, wallet and other.
  int get otherModes => total - of(PaymentMethod.cash) - of(PaymentMethod.upi) - of(PaymentMethod.bank);
}

/// One cashbook day.
class CashbookDay {
  const CashbookDay({
    required this.day,
    required this.openingPaise,
    required this.openingSet,
    required this.received,
    required this.cashOutPaise,
    required this.expenses,
    required this.serviceRevenuePaise,
    required this.govtFeesPaise,
    required this.billedPaise,
    required this.pendingTotalPaise,
    this.transfers = const [],
    this.countedClosingPaise,
    this.closedAt,
  });

  final DateTime day;

  /// Cash in the drawer at the start of the day.
  final int openingPaise;

  /// Whether the opening was entered for this day (otherwise carried from
  /// the last counted or entered day).
  final bool openingSet;
  final ModeTotals received;

  /// Cash that left the drawer (expenses, deposits, withdrawals paid in cash).
  final int cashOutPaise;
  final List<Expense> expenses;

  /// Of the money received today: the centre's own charges…
  final int serviceRevenuePaise;

  /// …and government fees collected on the department's behalf.
  final int govtFeesPaise;

  /// Bills raised today.
  final int billedPaise;

  /// Everything still unpaid, as of now.
  final int pendingTotalPaise;

  /// Cash moved in the wallet module (deposits, withdrawals, transfers to
  /// and from portal wallets or the bank, adjustments), and money paid into
  /// the drawer from another mode.
  final List<WalletMovement> transfers;
  final int? countedClosingPaise;
  final DateTime? closedAt;

  int get cashInPaise => received.of(PaymentMethod.cash);

  int get transfersInPaise => transfers.where((m) => m.amountPaise > 0).fold(0, (s, m) => s + m.amountPaise);
  int get transfersOutPaise => transfers.where((m) => m.amountPaise < 0).fold(0, (s, m) => s - m.amountPaise);

  /// Expected cash in the drawer at the end of the day.
  int get closingPaise => openingPaise + cashInPaise + transfersInPaise - cashOutPaise - transfersOutPaise;

  /// Counted minus expected: negative = cash short.
  int? get differencePaise => countedClosingPaise == null ? null : countedClosingPaise! - closingPaise;

  int expensesOf(ExpenseNature nature) =>
      expenses.where((e) => e.category.nature == nature).fold(0, (s, e) => s + e.amountPaise);
}

/// Profit and loss for a period, on money actually received (cash basis).
class ProfitAndLoss {
  const ProfitAndLoss({
    required this.from,
    required this.to,
    required this.received,
    required this.govtFeesCollectedPaise,
    required this.expensesByCategory,
    required this.billedServicePaise,
    required this.billedDiscountPaise,
    required this.billedGovtFeePaise,
    required this.billedUnpaidPaise,
    required this.billCount,
    required this.services,
    required this.buckets,
    this.walletTopUpsPaise = 0,
  });

  final DateTime from;

  /// Exclusive.
  final DateTime to;

  /// Gross receipts by mode.
  final ModeTotals received;

  /// The government-fee share of the money received: passed on to the
  /// department, not revenue.
  final int govtFeesCollectedPaise;
  final Map<ExpenseCategory, int> expensesByCategory;

  /// Transfers into portal wallets entered in the wallet module.
  final int walletTopUpsPaise;

  // Bills raised in the period (accrual view).
  final int billedServicePaise;
  final int billedDiscountPaise;
  final int billedGovtFeePaise;

  /// Still unpaid on the bills raised in the period.
  final int billedUnpaidPaise;
  final int billCount;
  final List<ServiceEarning> services;

  /// Receipts and profit per day (or per month for a year).
  final List<PeriodBucket> buckets;

  int get grossReceiptsPaise => received.total;

  /// The centre's own income received: gross receipts minus government fees.
  int get serviceRevenuePaise => grossReceiptsPaise - govtFeesCollectedPaise;

  int expensesOf(ExpenseNature n) =>
      expensesByCategory.entries.where((e) => e.key.nature == n).fold(0, (s, e) => s + e.value);

  int get businessExpensesPaise => expensesOf(ExpenseNature.business);
  int get netProfitPaise => serviceRevenuePaise - businessExpensesPaise;

  /// Government fees paid out: Cashbook top-ups plus transfers into portal
  /// wallets.
  int get govtFeesPaidOutPaise => expensesOf(ExpenseNature.passThrough) + walletTopUpsPaise;

  /// Government fees collected but not yet paid out (wallet top-ups).
  int get govtFeesHeldPaise => govtFeesCollectedPaise - govtFeesPaidOutPaise;
}

class ServiceEarning {
  const ServiceEarning({
    required this.serviceId,
    required this.quantity,
    required this.servicePaise,
    required this.govtFeePaise,
    required this.bills,
  });

  /// Null for lines typed in by hand.
  final String? serviceId;
  final int quantity;
  final int servicePaise;
  final int govtFeePaise;
  final int bills;
}

class PeriodBucket {
  const PeriodBucket(this.start, this.receiptsPaise, this.serviceRevenuePaise, this.expensesPaise);
  final DateTime start;
  final int receiptsPaise;
  final int serviceRevenuePaise;

  /// Business expenses only.
  final int expensesPaise;

  int get profitPaise => serviceRevenuePaise - expensesPaise;
}

/// Expenses, the daily cashbook and reports. Reads plain columns only
/// (amounts, modes, dates, service ids), so it works while customer data is
/// locked and needs no decryption.
class AccountsRepository {
  AccountsRepository(this._db);
  final AppDatabase _db;

  Set<TableInfo<Table, Object?>> get _money => {
    _db.customerBills,
    _db.customerPayments,
    _db.expenses,
    _db.cashbookDays,
    _db.billLines,
    _db.walletAccounts,
    _db.walletEntries,
  };

  // ------------------------------------------------------------- expenses

  Future<void> saveExpense(Expense e) async {
    if (e.amountPaise <= 0) throw const LedgerRejected('Enter an amount above zero.');
    await _db
        .into(_db.expenses)
        .insertOnConflictUpdate(
          ExpensesCompanion.insert(
            id: e.id.isEmpty ? const Uuid().v4() : e.id,
            spentOn: e.spentOn,
            amountPaise: e.amountPaise,
            method: e.method.name,
            category: e.category.name,
            note: Value(e.note.trim()),
            createdAt: DateTime.now(),
            toAccountId: Value(e.category.nature == ExpenseNature.business ? null : e.toAccountId),
          ),
        );
  }

  Future<void> deleteExpense(String id) => (_db.delete(_db.expenses)..where((t) => t.id.equals(id))).go();

  Future<List<Expense>> _expenses(DateTime from, DateTime to) async {
    final rows =
        await (_db.select(_db.expenses)
              ..where((t) => t.spentOn.isBiggerOrEqualValue(from) & t.spentOn.isSmallerThanValue(to))
              ..orderBy([(t) => OrderingTerm.asc(t.spentOn)]))
            .get();
    return [
      for (final r in rows)
        Expense(
          id: r.id,
          spentOn: r.spentOn,
          amountPaise: r.amountPaise,
          method: PaymentMethod.parse(r.method),
          category: ExpenseCategory.parse(r.category),
          note: r.note,
          toAccountId: r.toAccountId,
        ),
    ];
  }

  // ------------------------------------------------------------- cashbook

  Future<void> setOpening(DateTime day, int paise) => _db.customUpdate(
    'INSERT INTO cashbook_days (day, opening_paise) VALUES (?1, ?2) '
    'ON CONFLICT(day) DO UPDATE SET opening_paise = excluded.opening_paise',
    variables: [Variable.withString(dayKey(day)), Variable.withInt(paise)],
    updates: {_db.cashbookDays},
    updateKind: UpdateKind.insert,
  );

  /// Records the cash counted at closing. The next day opens with it.
  Future<void> closeDay(DateTime day, {required int countedPaise, String note = ''}) async {
    final opening = (await cashbookDay(day)).openingPaise;
    await _db
        .into(_db.cashbookDays)
        .insert(
          CashbookDaysCompanion.insert(
            day: dayKey(day),
            openingPaise: opening,
            countedClosingPaise: Value(countedPaise),
            closedAt: Value(DateTime.now()),
            note: Value(note.trim()),
          ),
          onConflict: DoUpdate(
            (_) => CashbookDaysCompanion(
              countedClosingPaise: Value(countedPaise),
              closedAt: Value(DateTime.now()),
              note: Value(note.trim()),
            ),
          ),
        );
  }

  Future<void> reopenDay(DateTime day) => (_db.update(_db.cashbookDays)..where((t) => t.day.equals(dayKey(day)))).write(
    const CashbookDaysCompanion(countedClosingPaise: Value(null), closedAt: Value(null)),
  );

  /// Cash in minus cash out between two instants: cash payments and
  /// expenses, plus wallet-module movements of the cash account.
  Future<int> _cashFlow(DateTime from, DateTime to) async =>
      accountFlow(_db, accountId: await cashAccountId(_db), methods: const [PaymentMethod.cash], from: from, to: to);

  /// Expected cash in the drawer at [at]: the day's opening plus the cash
  /// that moved since the start of that day.
  Future<int> cashAt(DateTime at) async {
    final (opening, _) = await openingCash(at);
    return opening + await _cashFlow(dayStart(at), at);
  }

  /// Opening cash for [day]: the opening entered for it, or else carried
  /// forward from the latest earlier day (its counted closing, or its
  /// opening plus the cash that moved since), or else 0 plus all cash so far.
  Future<(int, bool)> openingCash(DateTime day) async {
    final key = dayKey(day);
    final own = await (_db.select(_db.cashbookDays)..where((t) => t.day.equals(key))).getSingleOrNull();
    if (own != null) return (own.openingPaise, true);
    final start = dayStart(day);
    final prev =
        await (_db.select(_db.cashbookDays)
              ..where((t) => t.day.isSmallerThanValue(key))
              ..orderBy([(t) => OrderingTerm.desc(t.day)])
              ..limit(1))
            .getSingleOrNull();
    if (prev == null) return (await _cashFlow(DateTime(2000), start), false);
    final p = DateTime.parse(prev.day);
    if (prev.countedClosingPaise != null) {
      return (prev.countedClosingPaise! + await _cashFlow(p.add(const Duration(days: 1)), start), false);
    }
    return (prev.openingPaise + await _cashFlow(p, start), false);
  }

  Future<ModeTotals> _received(DateTime from, DateTime to) async {
    final rows = await _db
        .customSelect(
          'SELECT method, COALESCE(SUM(amount_paise), 0) AS total FROM customer_payments '
          'WHERE received_at >= ?1 AND received_at < ?2 GROUP BY method',
          variables: [Variable.withDateTime(from), Variable.withDateTime(to)],
        )
        .get();
    return ModeTotals({for (final r in rows) PaymentMethod.parse(r.read<String>('method')): r.read<int>('total')});
  }

  /// The government-fee share of payments received in the period. Each
  /// payment is split in the proportion its bill was charged.
  Future<int> _govtShare(DateTime from, DateTime to) async {
    final r = await _db
        .customSelect(
          '''
SELECT COALESCE(SUM(CAST(ROUND(1.0 * p.amount_paise * b.govt_fee_paise / b.total_paise) AS INTEGER)), 0) AS govt
FROM customer_payments p JOIN customer_bills b ON b.id = p.bill_id
WHERE p.received_at >= ?1 AND p.received_at < ?2
''',
          variables: [Variable.withDateTime(from), Variable.withDateTime(to)],
        )
        .getSingle();
    return r.read<int>('govt');
  }

  Future<int> _pendingTotal() async =>
      (await _db
              .customSelect(
                'SELECT COALESCE(SUM(b.total_paise - (SELECT COALESCE(SUM(p.amount_paise), 0) FROM customer_payments p '
                'WHERE p.bill_id = b.id)), 0) AS due FROM customer_bills b',
              )
              .getSingle())
          .read<int>('due');

  Future<List<WalletMovement>> _cashTransfers(String cashAccount, DateTime from, DateTime to) async {
    final moves = await walletSideMovements(_db, cashAccount, from, to);
    sortByTime(moves);
    return moves;
  }

  Future<CashbookDay> cashbookDay(DateTime day) async {
    final from = dayStart(day), to = from.add(const Duration(days: 1));
    final (opening, set) = await openingCash(day);
    final cashAccount = await cashAccountId(_db);
    final received = await _received(from, to);
    final govt = await _govtShare(from, to);
    final expenses = await _expenses(from, to);
    final billed =
        (await _db
                .customSelect(
                  'SELECT COALESCE(SUM(total_paise), 0) AS t FROM customer_bills WHERE billed_on >= ?1 AND billed_on < ?2',
                  variables: [Variable.withDateTime(from), Variable.withDateTime(to)],
                )
                .getSingle())
            .read<int>('t');
    final row = await (_db.select(_db.cashbookDays)..where((t) => t.day.equals(dayKey(day)))).getSingleOrNull();
    return CashbookDay(
      day: from,
      openingPaise: opening,
      openingSet: set,
      received: received,
      cashOutPaise: expenses.where((e) => e.method == PaymentMethod.cash).fold(0, (s, e) => s + e.amountPaise),
      expenses: expenses,
      serviceRevenuePaise: received.total - govt,
      govtFeesPaise: govt,
      billedPaise: billed,
      pendingTotalPaise: await _pendingTotal(),
      transfers: cashAccount == null ? const [] : await _cashTransfers(cashAccount, from, to),
      countedClosingPaise: row?.countedClosingPaise,
      closedAt: row?.closedAt,
    );
  }

  /// Re-computes [cashbookDay] whenever money moves.
  Stream<CashbookDay> watchCashbookDay(DateTime day) =>
      _db.customSelect('SELECT 1', readsFrom: _money).watch().asyncMap((_) => cashbookDay(day));

  /// Payments received on a day with their bill numbers, for the day's list.
  Future<List<(DateTime at, int billNumber, PaymentMethod method, int amount)>> paymentsOn(DateTime day) async {
    final from = dayStart(day), to = from.add(const Duration(days: 1));
    final rows = await _db
        .customSelect(
          'SELECT p.received_at AS at, b.number AS number, p.method AS method, p.amount_paise AS amount '
          'FROM customer_payments p JOIN customer_bills b ON b.id = p.bill_id '
          'WHERE p.received_at >= ?1 AND p.received_at < ?2 ORDER BY p.received_at',
          variables: [Variable.withDateTime(from), Variable.withDateTime(to)],
          readsFrom: {_db.customerPayments, _db.customerBills},
        )
        .get();
    return [
      for (final r in rows)
        (
          r.read<DateTime>('at'),
          r.read<int>('number'),
          PaymentMethod.parse(r.read<String>('method')),
          r.read<int>('amount'),
        ),
    ];
  }

  // -------------------------------------------------------------- reports

  Future<ProfitAndLoss> profitAndLoss(DateTime from, DateTime to, {required bool monthlyBuckets}) async {
    final received = await _received(from, to);
    final govt = await _govtShare(from, to);
    final expenses = await _expenses(from, to);
    final byCategory = <ExpenseCategory, int>{};
    for (final e in expenses) {
      byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amountPaise;
    }
    final vars = [Variable.withDateTime(from), Variable.withDateTime(to)];
    final billed = await _db.customSelect('''
SELECT COUNT(*) AS n,
  COALESCE(SUM(service_paise), 0) AS service,
  COALESCE(SUM(discount_paise), 0) AS discount,
  COALESCE(SUM(govt_fee_paise), 0) AS govt,
  COALESCE(SUM(total_paise - (SELECT COALESCE(SUM(p.amount_paise), 0) FROM customer_payments p WHERE p.bill_id = b.id)), 0) AS unpaid
FROM customer_bills b WHERE billed_on >= ?1 AND billed_on < ?2
''', variables: vars).getSingle();
    final serviceRows = await _db.customSelect('''
SELECT l.service_id AS service_id,
  SUM(CASE WHEN l.kind = 'service' THEN l.quantity ELSE 0 END) AS qty,
  SUM(CASE WHEN l.kind = 'service' THEN l.amount_paise ELSE 0 END) AS service,
  SUM(CASE WHEN l.kind = 'govtFee' THEN l.amount_paise ELSE 0 END) AS govt,
  COUNT(DISTINCT l.bill_id) AS bills
FROM bill_lines l JOIN customer_bills b ON b.id = l.bill_id
WHERE b.billed_on >= ?1 AND b.billed_on < ?2
GROUP BY l.service_id ORDER BY service DESC
''', variables: vars).get();

    // Buckets: per local day, or per month.
    final fmt = monthlyBuckets ? '%Y-%m' : '%Y-%m-%d';
    final receiptRows = await _db.customSelect('''
SELECT strftime('$fmt', p.received_at, 'unixepoch', 'localtime') AS k,
  SUM(p.amount_paise) AS total,
  SUM(CAST(ROUND(1.0 * p.amount_paise * b.govt_fee_paise / b.total_paise) AS INTEGER)) AS govt
FROM customer_payments p JOIN customer_bills b ON b.id = p.bill_id
WHERE p.received_at >= ?1 AND p.received_at < ?2 GROUP BY k
''', variables: vars).get();
    final expenseRows = await _db
        .customSelect(
          "SELECT strftime('$fmt', spent_on, 'unixepoch', 'localtime') AS k, category, SUM(amount_paise) AS total "
          'FROM expenses WHERE spent_on >= ?1 AND spent_on < ?2 GROUP BY k, category',
          variables: vars,
        )
        .get();
    final receipts = {for (final r in receiptRows) r.read<String>('k'): (r.read<int>('total'), r.read<int>('govt'))};
    final spent = <String, int>{};
    for (final r in expenseRows) {
      if (ExpenseCategory.parse(r.read<String>('category')).nature != ExpenseNature.business) continue;
      spent[r.read<String>('k')] = (spent[r.read<String>('k')] ?? 0) + r.read<int>('total');
    }
    final buckets = <PeriodBucket>[];
    for (
      var d = from;
      d.isBefore(to);
      d = monthlyBuckets ? DateTime(d.year, d.month + 1) : DateTime(d.year, d.month, d.day + 1)
    ) {
      final k = monthlyBuckets ? dayKey(d).substring(0, 7) : dayKey(d);
      final (total, g) = receipts[k] ?? (0, 0);
      buckets.add(PeriodBucket(d, total, total - g, spent[k] ?? 0));
    }

    final topUps = await _db.customSelect('''
SELECT COALESCE(SUM(e.amount_paise), 0) AS t FROM wallet_entries e
JOIN wallet_accounts dst ON dst.id = e.to_account_id
JOIN wallet_accounts src ON src.id = e.account_id
WHERE e.kind = 'transfer' AND dst.kind = 'serviceWallet' AND src.kind <> 'serviceWallet'
  AND e.at >= ?1 AND e.at < ?2
''', variables: vars).getSingle();

    return ProfitAndLoss(
      from: from,
      walletTopUpsPaise: topUps.read<int>('t'),
      to: to,
      received: received,
      govtFeesCollectedPaise: govt,
      expensesByCategory: byCategory,
      billedServicePaise: billed.read<int>('service'),
      billedDiscountPaise: billed.read<int>('discount'),
      billedGovtFeePaise: billed.read<int>('govt'),
      billedUnpaidPaise: billed.read<int>('unpaid'),
      billCount: billed.read<int>('n'),
      services: [
        for (final r in serviceRows)
          ServiceEarning(
            serviceId: r.read<String?>('service_id'),
            quantity: r.read<int>('qty'),
            servicePaise: r.read<int>('service'),
            govtFeePaise: r.read<int>('govt'),
            bills: r.read<int>('bills'),
          ),
      ],
      buckets: buckets,
    );
  }

  Stream<ProfitAndLoss> watchProfitAndLoss(DateTime from, DateTime to, {required bool monthlyBuckets}) => _db
      .customSelect('SELECT 1', readsFrom: _money)
      .watch()
      .asyncMap((_) => profitAndLoss(from, to, monthlyBuckets: monthlyBuckets));
}

final accountsRepositoryProvider = Provider<AccountsRepository>(
  (ref) => AccountsRepository(ref.watch(appDatabaseProvider)),
);
