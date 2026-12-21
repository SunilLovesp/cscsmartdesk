import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../../billing/data/accounts_repository.dart';
import '../../crm/data/crm_repository.dart';
import '../../crm/domain/crm_models.dart';
import '../../customers/domain/data_guards.dart';
import '../domain/wallet_models.dart';
import 'wallet_flow.dart';

/// Balances, entries and reconciliations of the centre's accounts.
///
/// Every balance here is computed from the centre's own records. Nothing is
/// read from Digital Seva, DigiPay, AEPS providers or banks: there is no
/// authorised integration, so the operator checks the real balance on the
/// portal or statement and enters it to reconcile.
class WalletRepository {
  WalletRepository(this._db, this._accounts);
  final AppDatabase _db;
  final AccountsRepository _accounts;

  Set<TableInfo<Table, Object?>> get _tables => {
    _db.walletAccounts,
    _db.walletEntries,
    _db.walletChecks,
    _db.customerPayments,
    _db.customerBills,
    _db.expenses,
    _db.cashbookDays,
  };

  /// Point-in-time balances include everything stored in the same second
  /// (rows keep whole seconds).
  static DateTime _through(DateTime t) => t.add(const Duration(seconds: 1));

  // ------------------------------------------------------------- accounts

  static WalletAccount _account(WalletAccountRow r) => WalletAccount(
    id: r.id,
    name: r.name,
    kind: WalletKind.parse(r.kind),
    linkedMethods: [
      for (final m in r.linkedMethods.split(','))
        if (m.trim().isNotEmpty) PaymentMethod.parse(m.trim()),
    ],
    portalId: r.portalId,
    openingPaise: r.openingPaise,
    openedOn: r.openedOn,
    notes: r.notes,
    archived: r.archived,
    sortOrder: r.sortOrder,
    builtIn: r.builtIn,
  );

  Future<List<WalletAccount>> accounts() async => [
    for (final r
        in await (_db.select(_db.walletAccounts)..orderBy([
              (t) => OrderingTerm.asc(t.archived),
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.name),
            ]))
            .get())
      _account(r),
  ];

  Future<WalletAccount?> account(String id) async {
    final r = await (_db.select(_db.walletAccounts)..where((t) => t.id.equals(id))).getSingleOrNull();
    return r == null ? null : _account(r);
  }

  Future<String> saveAccount(WalletAccount a) async {
    final name = a.name.trim();
    if (name.isEmpty) throw const LedgerRejected('Give the account a name.');
    final problem = freeTextProblem('$name\n${a.notes}');
    if (problem != null) throw LedgerRejected(problem);
    final id = a.id.isEmpty ? const Uuid().v4() : a.id;
    final now = DateTime.now();
    final existing = await account(id);
    final methods = a.archived ? const <PaymentMethod>[] : {...a.linkedMethods}.toList();
    if (methods.contains(PaymentMethod.cash) && methods.length > 1) {
      // The cash account follows the Cashbook, which counts cash only.
      throw const LedgerRejected('Cash can only be linked on its own, to the account that follows the Cashbook.');
    }
    for (final other in await accounts()) {
      if (other.id == id || other.archived) continue;
      final shared = methods.where(other.takes).toList();
      if (shared.isNotEmpty) {
        throw LedgerRejected(
          '${other.name} already receives ${shared.map((m) => m.label).join(' and ')} payments. Unlink it there first.',
        );
      }
    }
    await _db
        .into(_db.walletAccounts)
        .insertOnConflictUpdate(
          WalletAccountsCompanion.insert(
            id: id,
            name: name,
            kind: a.kind.name,
            linkedMethods: Value(methods.map((m) => m.name).join(',')),
            portalId: Value(a.portalId),
            openingPaise: Value(a.openingPaise),
            openedOn: a.openedOn,
            notes: Value(a.notes.trim()),
            archived: Value(a.archived),
            sortOrder: Value(a.sortOrder),
            builtIn: Value(existing?.builtIn ?? false),
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  /// Archived accounts keep their history but leave the lists and drop
  /// their billing link.
  Future<void> setArchived(String id, bool archived) async {
    final a = await account(id);
    if (a == null) return;
    await (_db.update(_db.walletAccounts)..where((t) => t.id.equals(id))).write(
      WalletAccountsCompanion(
        archived: Value(archived),
        linkedMethods: archived ? const Value('') : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Entries and checks that deleting the account would remove.
  Future<int> usage(String id) async {
    final r = await _db
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM wallet_entries WHERE account_id = ?1 OR to_account_id = ?1) '
          '+ (SELECT COUNT(*) FROM wallet_checks WHERE account_id = ?1) AS n',
          variables: [Variable.withString(id)],
        )
        .getSingle();
    return r.read<int>('n');
  }

  /// Deletes the account with its entries and checks. Cashbook expenses
  /// paid into it stay in the Cashbook.
  Future<void> deleteAccount(String id) => (_db.delete(_db.walletAccounts)..where((t) => t.id.equals(id))).go();

  // -------------------------------------------------------------- entries

  Future<void> _checkEntry(WalletEntry e) async {
    final from = await account(e.accountId);
    if (from == null) throw const LedgerRejected('Choose an account.');
    if (e.kind == WalletEntryKind.adjustment ? e.amountPaise == 0 : e.amountPaise <= 0) {
      throw const LedgerRejected('Enter an amount above zero.');
    }
    final involved = [from];
    if (e.kind == WalletEntryKind.transfer) {
      final to = e.toAccountId == null ? null : await account(e.toAccountId!);
      if (to == null) throw const LedgerRejected('Choose the account the money goes to.');
      if (to.id == from.id) throw const LedgerRejected('Choose two different accounts.');
      involved.add(to);
    }
    for (final a in involved) {
      // The cash drawer follows the Cashbook, which has no start date.
      if (!a.followsCashbook && e.at.isBefore(a.openedOn)) {
        throw LedgerRejected(
          '${a.name} is tracked from ${dayKey(a.openedOn)}. Change its opening date to enter older transactions.',
        );
      }
    }
    final problem = freeTextProblem('${e.reference}\n${e.note}');
    if (problem != null) throw LedgerRejected(problem);
  }

  Future<String> saveEntry(WalletEntry e) async {
    await _checkEntry(e);
    final id = e.id.isEmpty ? const Uuid().v4() : e.id;
    await _db
        .into(_db.walletEntries)
        .insertOnConflictUpdate(
          WalletEntriesCompanion.insert(
            id: id,
            accountId: e.accountId,
            toAccountId: Value(e.kind == WalletEntryKind.transfer ? e.toAccountId : null),
            kind: e.kind.name,
            purpose: Value(e.purpose.name),
            amountPaise: e.amountPaise,
            at: e.at,
            reference: Value(e.reference.trim()),
            note: Value(e.note.trim()),
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Future<void> deleteEntry(String id) => (_db.delete(_db.walletEntries)..where((t) => t.id.equals(id))).go();

  /// Entries made in the wallet module in a period, newest first.
  Future<List<WalletEntry>> entries(DateTime from, DateTime to) async => [
    for (final r
        in await (_db.select(_db.walletEntries)
              ..where((t) => t.at.isBiggerOrEqualValue(from) & t.at.isSmallerThanValue(to))
              ..orderBy([(t) => OrderingTerm.desc(t.at)]))
            .get())
      entryFromRow(r),
  ];

  Stream<List<WalletEntry>> watchEntries(DateTime from, DateTime to) =>
      _db.customSelect('SELECT 1', readsFrom: {_db.walletEntries}).watch().asyncMap((_) => entries(from, to));

  // ------------------------------------------------------------- balances

  /// Balance of [a] just after [at].
  Future<int> balanceAt(WalletAccount a, DateTime at) async {
    if (a.followsCashbook) return _accounts.cashAt(_through(at));
    if (!at.isAfter(a.openedOn)) return a.openingPaise;
    return a.openingPaise +
        await accountFlow(_db, accountId: a.id, methods: a.linkedMethods, from: a.openedOn, to: _through(at));
  }

  Future<List<AccountBalance>> balances({DateTime? at, bool includeArchived = false}) async {
    final now = at ?? DateTime.now();
    final last = await _lastChecks();
    return [
      for (final a in await accounts())
        if (includeArchived || !a.archived) AccountBalance(a, await balanceAt(a, now), last[a.id]),
    ];
  }

  Stream<List<AccountBalance>> watchBalances() =>
      _db.customSelect('SELECT 1', readsFrom: _tables).watch().asyncMap((_) => balances(includeArchived: true));

  // ------------------------------------------------------------ statement

  /// Every movement of [a] in [from, to), oldest first, with the opening
  /// balance at [from]. [receiptPrefix] labels billing payments.
  Future<WalletStatement> statement(WalletAccount a, DateTime from, DateTime to, {String receiptPrefix = ''}) async {
    final start = a.followsCashbook || from.isAfter(a.openedOn) ? from : a.openedOn;
    final moves = await walletSideMovements(_db, a.id, start, to);
    final methods = a.linkedMethods;
    if (methods.isNotEmpty) {
      final names = [for (final m in methods) m.name];
      final payments = await _db
          .customSelect(
            'SELECT p.received_at AS at, p.amount_paise AS amount, p.method AS method, b.number AS number '
            'FROM customer_payments p JOIN customer_bills b ON b.id = p.bill_id '
            'WHERE p.method IN (${List.filled(names.length, '?').join(', ')}) '
            'AND p.received_at >= ? AND p.received_at < ?',
            variables: [
              for (final n in names) Variable.withString(n),
              Variable.withDateTime(start),
              Variable.withDateTime(to),
            ],
          )
          .get();
      for (final p in payments) {
        final n = p.read<int>('number').toString().padLeft(6, '0');
        final mode = PaymentMethod.parse(p.read<String>('method'));
        moves.add(
          WalletMovement(
            at: p.read<DateTime>('at'),
            amountPaise: p.read<int>('amount'),
            bucket: MovementBucket.deposit,
            source: MovementSource.payment,
            title: methods.length > 1 ? 'Payment received by ${mode.label}' : 'Payment received',
            detail: 'Receipt ${receiptPrefix.isEmpty ? '' : '$receiptPrefix-'}$n',
          ),
        );
      }
      final accountNames = {for (final x in await accounts()) x.id: x.name};
      final spent =
          await (_db.select(_db.expenses)..where(
                (t) => t.method.isIn(names) & t.spentOn.isBiggerOrEqualValue(start) & t.spentOn.isSmallerThanValue(to),
              ))
              .get();
      for (final x in spent) {
        final into = x.toAccountId == null ? null : accountNames[x.toAccountId];
        moves.add(
          WalletMovement(
            at: x.spentOn,
            amountPaise: -x.amountPaise,
            bucket: into == null ? MovementBucket.withdrawal : MovementBucket.transferOut,
            source: MovementSource.expense,
            title: into == null ? ExpenseCategory.parse(x.category).label : 'Transfer to $into',
            detail: [
              if (into != null) ExpenseCategory.parse(x.category).label,
              if (x.note.isNotEmpty) x.note,
            ].join(' · '),
            expenseId: x.id,
          ),
        );
      }
    }
    sortByTime(moves);

    if (!a.followsCashbook) {
      final opening = start == a.openedOn
          ? a.openingPaise
          : await balanceAt(a, start.subtract(const Duration(seconds: 1)));
      return WalletStatement(account: a, from: from, to: to, openingPaise: opening, movements: moves);
    }

    // The cash drawer: each day opens with the Cashbook's opening (an
    // entered opening, or the last count carried forward). Where that
    // differs from the running total, show the difference as a line.
    final (opening, _) = await _accounts.openingCash(from);
    final out = <WalletMovement>[];
    var running = opening;
    var i = 0;
    for (var d = dayStart(from); d.isBefore(to); d = DateTime(d.year, d.month, d.day + 1)) {
      if (d.isAfter(from)) {
        final (dayOpening, entered) = await _accounts.openingCash(d);
        if (dayOpening != running) {
          out.add(
            WalletMovement(
              at: d,
              amountPaise: dayOpening - running,
              bucket: MovementBucket.adjustment,
              source: MovementSource.cashbook,
              title: entered ? 'Opening cash entered in the Cashbook' : 'Cash count in the Cashbook',
              detail: 'Difference from the expected cash',
            ),
          );
          running = dayOpening;
        }
      }
      final next = DateTime(d.year, d.month, d.day + 1);
      for (; i < moves.length && moves[i].at.isBefore(next); i++) {
        out.add(moves[i]);
        running += moves[i].amountPaise;
      }
    }
    return WalletStatement(account: a, from: from, to: to, openingPaise: opening, movements: out);
  }

  Stream<WalletStatement> watchStatement(String accountId, DateTime from, DateTime to, {String receiptPrefix = ''}) =>
      _db.customSelect('SELECT 1', readsFrom: _tables).watch().asyncMap((_) async {
        final a = await account(accountId);
        if (a == null) throw const LedgerRejected('This account was deleted.');
        return statement(a, from, to, receiptPrefix: receiptPrefix);
      });

  // ------------------------------------------------------- reconciliation

  static WalletCheck _check(WalletCheckRow r) => WalletCheck(
    id: r.id,
    accountId: r.accountId,
    at: r.at,
    bookPaise: r.bookPaise,
    actualPaise: r.actualPaise,
    note: r.note,
    adjustmentId: r.adjustmentId,
  );

  Future<Map<String, WalletCheck>> _lastChecks() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM wallet_checks c WHERE c.at = (SELECT MAX(at) FROM wallet_checks WHERE account_id = c.account_id)',
          readsFrom: {_db.walletChecks},
        )
        .map((r) => _db.walletChecks.map(r.data))
        .get();
    return {for (final r in rows) r.accountId: _check(r)};
  }

  Future<List<WalletCheck>> checks(String accountId) async => [
    for (final r
        in await (_db.select(_db.walletChecks)
              ..where((t) => t.accountId.equals(accountId))
              ..orderBy([(t) => OrderingTerm.desc(t.at)]))
            .get())
      _check(r),
  ];

  Stream<List<WalletCheck>> watchChecks(String accountId) =>
      _db.customSelect('SELECT 1', readsFrom: {_db.walletChecks}).watch().asyncMap((_) => checks(accountId));

  /// Records the balance the operator saw ([actualPaise]) against the
  /// records at [at]. With [adjust], also posts the difference as an
  /// adjustment so the records match from then on.
  Future<WalletCheck> reconcile(
    String accountId, {
    required DateTime at,
    required int actualPaise,
    String note = '',
    bool adjust = false,
  }) async {
    final a = await account(accountId);
    if (a == null) throw const LedgerRejected('Choose an account.');
    final problem = freeTextProblem(note);
    if (problem != null) throw LedgerRejected(problem);
    return _db.transaction(() async {
      final book = await balanceAt(a, at);
      final diff = actualPaise - book;
      String? adjustmentId;
      if (adjust && diff != 0) {
        adjustmentId = await saveEntry(
          WalletEntry(
            id: '',
            accountId: a.id,
            kind: WalletEntryKind.adjustment,
            amountPaise: diff,
            at: at,
            note: note.trim().isEmpty ? 'Matched to the actual balance' : note.trim(),
          ),
        );
      }
      final check = WalletCheck(
        id: const Uuid().v4(),
        accountId: a.id,
        at: at,
        bookPaise: book,
        actualPaise: actualPaise,
        note: note.trim(),
        adjustmentId: adjustmentId,
      );
      await _db
          .into(_db.walletChecks)
          .insert(
            WalletChecksCompanion.insert(
              id: check.id,
              accountId: check.accountId,
              at: check.at,
              bookPaise: check.bookPaise,
              actualPaise: check.actualPaise,
              note: Value(check.note),
              adjustmentId: Value(adjustmentId),
              createdAt: DateTime.now(),
            ),
          );
      return check;
    });
  }

  Future<void> deleteCheck(String id) => (_db.delete(_db.walletChecks)..where((t) => t.id.equals(id))).go();
}

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => WalletRepository(ref.watch(appDatabaseProvider), ref.watch(accountsRepositoryProvider)),
);
