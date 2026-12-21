import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/applications/data/catalog_seeds.dart';
import 'package:cscsmartdesk/features/billing/data/accounts_repository.dart';
import 'package:cscsmartdesk/features/crm/data/crm_repository.dart';
import 'package:cscsmartdesk/features/crm/domain/crm_models.dart';
import 'package:cscsmartdesk/features/portals/data/portal_seeds.dart';
import 'package:cscsmartdesk/features/wallet/data/wallet_repository.dart';
import 'package:cscsmartdesk/features/wallet/data/wallet_seeds.dart';
import 'package:cscsmartdesk/features/wallet/domain/wallet_models.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../billing/billing_test.dart' show Books, svc;

/// [Books] with the starter wallet accounts, opened at the start of [openedOn].
class Wallets extends Books {
  Wallets({DateTime? openedOn})
    : super(
        AppDatabase(
          NativeDatabase.memory(),
          const [],
          const [],
          catalogSeedRows(),
          portalSeedRows(),
          const [],
          walletSeedRows(now: openedOn),
        ),
      ) {
    wallets = WalletRepository(db, AccountsRepository(db));
  }

  late final WalletRepository wallets;

  Future<WalletAccount> acc(String id) async => (await wallets.account(id))!;

  Future<int> balance(String id) async => wallets.balanceAt(await acc(id), DateTime.now());

  Future<void> entry(
    String account,
    WalletEntryKind kind,
    int paise, {
    String? to,
    WalletPurpose purpose = WalletPurpose.other,
    DateTime? at,
    String note = '',
  }) => wallets.saveEntry(
    WalletEntry(
      id: '',
      accountId: account,
      toAccountId: to,
      kind: kind,
      purpose: purpose,
      amountPaise: paise,
      at: at ?? DateTime.now(),
      note: note,
    ),
  );

  Future<void> opening(String id, int paise) async =>
      wallets.saveAccount((await acc(id)).copyWith(openingPaise: paise));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Wallets w;
  final today = dayStart(DateTime.now());
  final yesterday = today.subtract(const Duration(days: 1));
  setUp(() => w = Wallets(openedOn: yesterday));
  tearDown(() => w.db.close());

  test('starter accounts: the six from the spec, billing modes and portals linked', () async {
    final all = await w.wallets.accounts();
    expect(all.map((a) => a.name), [
      'Digital Seva wallet',
      'DigiPay wallet',
      'AEPS wallet',
      'Bank account',
      'Cash in hand',
      'UPI balance',
    ]);
    expect((await w.acc('wallet-digitalseva')).portalId, 'p-digitalseva');
    expect((await w.acc('wallet-digipay')).portalId, 'p-digipay');
    expect((await w.acc('wallet-cash')).followsCashbook, isTrue);
    expect((await w.acc('wallet-bank')).linkedMethods, [PaymentMethod.bank, PaymentMethod.upi]);
    expect((await w.acc('wallet-upi')).linkedMethods, isEmpty);
    expect(all.every((a) => a.openingPaise == 0 && a.openedOn == yesterday), isTrue);
  });

  test('balances: opening + deposits − withdrawals ± transfers, billing payments by the linked mode', () async {
    await w.opening('wallet-digitalseva', 100000);
    await w.opening('wallet-bank', 1000000);
    await w.entry('wallet-bank', WalletEntryKind.transfer, 500000, to: 'wallet-digitalseva');
    await w.entry('wallet-digitalseva', WalletEntryKind.withdrawal, 30000, purpose: WalletPurpose.servicePayment);
    await w.entry('wallet-digitalseva', WalletEntryKind.deposit, 1250, purpose: WalletPurpose.commission);
    // Bills paid by bank transfer and by UPI both land in the bank account.
    await w.bill([svc('Printing', 2, 1000)], paid: const PaymentNow(2000, method: PaymentMethod.bank));
    await w.bill([svc('Scan', 1, 500)], paid: const PaymentNow(500, method: PaymentMethod.upi));

    expect(await w.balance('wallet-digitalseva'), 100000 + 500000 - 30000 + 1250);
    expect(await w.balance('wallet-bank'), 1000000 - 500000 + 2000 + 500);
    expect(await w.balance('wallet-upi'), 0, reason: 'UPI payments go to the bank account');
    expect(await w.balance('wallet-aeps'), 0);

    final s = await w.wallets.statement(await w.acc('wallet-digitalseva'), today, today.add(const Duration(days: 1)));
    expect(s.openingPaise, 100000);
    expect(s.total(MovementBucket.transferIn), 500000);
    expect(s.total(MovementBucket.withdrawal), -30000);
    expect(s.total(MovementBucket.deposit), 1250);
    expect(s.closingPaise, await w.balance('wallet-digitalseva'));
    expect(s.movements.first.title, 'Transfer from Bank account');
    final bank = await w.wallets.statement(await w.acc('wallet-bank'), today, today.add(const Duration(days: 1)));
    expect(bank.movements.where((m) => m.source == MovementSource.payment).map((m) => m.title), [
      'Payment received by Bank transfer',
      'Payment received by UPI',
    ]);
    expect(s.runningBalances.last, s.closingPaise);

    // Movements before an account's opening date do not count, and cannot be entered.
    await expectLater(
      w.entry('wallet-aeps', WalletEntryKind.deposit, 100, at: yesterday.subtract(const Duration(hours: 1))),
      throwsA(isA<LedgerRejected>()),
    );
  });

  test('cash in hand follows the Cashbook, both ways', () async {
    await w.accounts.setOpening(today, 50000);
    await w.bill([svc('Photocopy', 10, 200)], paid: const PaymentNow(2000));
    await w.entry('wallet-cash', WalletEntryKind.transfer, 10000, to: 'wallet-digitalseva');
    // A wallet top-up entered in the Cashbook, paid in cash into Digital Seva.
    await w.accounts.saveExpense(
      Expense(
        id: '',
        spentOn: DateTime.now(),
        amountPaise: 20000,
        method: PaymentMethod.cash,
        category: ExpenseCategory.walletTopUp,
        toAccountId: 'wallet-digitalseva',
      ),
    );

    final day = await w.accounts.cashbookDay(today);
    expect(day.cashInPaise, 2000);
    expect(day.cashOutPaise, 20000);
    expect(day.transfersOutPaise, 10000);
    expect(day.transfers.single.title, 'Transfer to Digital Seva wallet');
    expect(day.closingPaise, 50000 + 2000 - 20000 - 10000);
    expect(await w.balance('wallet-cash'), day.closingPaise);
    expect(await w.balance('wallet-digitalseva'), 30000);

    // Government fees paid out: the Cashbook top-up plus the wallet transfer.
    final pl = await w.accounts.profitAndLoss(today, today.add(const Duration(days: 1)), monthlyBuckets: false);
    expect(pl.walletTopUpsPaise, 10000);
    expect(pl.govtFeesPaidOutPaise, 30000);
    // …and neither is a business expense.
    expect(pl.businessExpensesPaise, 0);
  });

  test('cash statement over days shows the Cashbook count as a difference line', () async {
    await w.accounts.setOpening(yesterday, 100000);
    await w.accounts.saveExpense(
      Expense(
        id: '',
        spentOn: yesterday.add(const Duration(hours: 11)),
        amountPaise: 10000,
        category: ExpenseCategory.consumables,
      ),
    );
    await w.accounts.closeDay(yesterday, countedPaise: 85000); // expected 90000: short by 50
    await w.bill([svc('Print', 1, 1500)], paid: const PaymentNow(1500));

    final s = await w.wallets.statement(await w.acc('wallet-cash'), yesterday, today.add(const Duration(days: 1)));
    expect(s.openingPaise, 100000);
    expect([for (final m in s.movements) m.amountPaise], [-10000, -5000, 1500]);
    expect(s.movements[1].title, 'Cash count in the Cashbook');
    expect(s.closingPaise, 86500);
    expect(await w.balance('wallet-cash'), 86500);
  });

  test('reconciliation: difference, optional adjustment, last check per account', () async {
    await w.opening('wallet-digitalseva', 250000);
    await w.entry('wallet-digitalseva', WalletEntryKind.withdrawal, 10700, purpose: WalletPurpose.servicePayment);

    final look = await w.wallets.reconcile('wallet-digitalseva', at: DateTime.now(), actualPaise: 239000);
    expect(look.bookPaise, 239300);
    expect(look.differencePaise, -300);
    expect(look.adjusted, isFalse);
    expect(await w.balance('wallet-digitalseva'), 239300, reason: 'a check alone changes nothing');

    final fixed = await w.wallets.reconcile(
      'wallet-digitalseva',
      at: DateTime.now(),
      actualPaise: 239000,
      note: 'Portal charge not entered',
      adjust: true,
    );
    expect(fixed.adjusted, isTrue);
    expect(await w.balance('wallet-digitalseva'), 239000);
    final bal = (await w.wallets.balances()).firstWhere((b) => b.account.id == 'wallet-digitalseva');
    expect(bal.lastCheck?.id, fixed.id);
    expect((await w.wallets.checks('wallet-digitalseva')).length, 2);

    // A matching check needs no adjustment.
    final ok = await w.wallets.reconcile('wallet-digitalseva', at: DateTime.now(), actualPaise: 239000, adjust: true);
    expect(ok.matched, isTrue);
    expect(ok.adjustmentId, isNull);
  });

  test('rules: two accounts cannot share a billing mode; transfers need two accounts; no Aadhaar in notes', () async {
    final aeps = await w.acc('wallet-aeps');
    await expectLater(
      w.wallets.saveAccount(aeps.copyWith(linkedMethods: [PaymentMethod.cash])),
      throwsA(isA<LedgerRejected>().having((e) => e.message, 'message', contains('Cash in hand'))),
    );
    await expectLater(
      w.wallets.saveAccount(aeps.copyWith(linkedMethods: [PaymentMethod.upi])),
      throwsA(isA<LedgerRejected>().having((e) => e.message, 'message', contains('Bank account already receives UPI'))),
    );
    await expectLater(
      w.wallets.saveAccount(aeps.copyWith(linkedMethods: [PaymentMethod.cash, PaymentMethod.card])),
      throwsA(isA<LedgerRejected>()),
    );
    await expectLater(
      w.entry('wallet-bank', WalletEntryKind.transfer, 100, to: 'wallet-bank'),
      throwsA(isA<LedgerRejected>()),
    );
    await expectLater(
      w.entry('wallet-aeps', WalletEntryKind.deposit, 100, note: 'customer 2345 6789 0124'),
      throwsA(isA<LedgerRejected>()),
    );
    // Archiving frees the mode for another account.
    await w.wallets.setArchived('wallet-cash', true);
    await w.wallets.saveAccount(aeps.copyWith(linkedMethods: [PaymentMethod.cash]));
    expect((await w.acc('wallet-aeps')).followsCashbook, isTrue);
  });

  test('deleting an account removes its entries; Cashbook expenses paid into it stay', () async {
    await w.entry('wallet-aeps', WalletEntryKind.deposit, 500);
    await w.accounts.saveExpense(
      Expense(
        id: 'x1',
        spentOn: DateTime.now(),
        amountPaise: 700,
        category: ExpenseCategory.walletTopUp,
        toAccountId: 'wallet-aeps',
      ),
    );
    expect(await w.wallets.usage('wallet-aeps'), 1);
    await w.wallets.deleteAccount('wallet-aeps');
    expect(await w.wallets.account('wallet-aeps'), isNull);
    final rows = await w.db.select(w.db.expenses).get();
    expect(rows.single.toAccountId, isNull);
    expect(await w.db.select(w.db.walletEntries).get(), isEmpty);
  });
}
