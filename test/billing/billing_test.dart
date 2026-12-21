import 'dart:io';

import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/applications/data/catalog_seeds.dart';
import 'package:cscsmartdesk/features/billing/data/accounts_repository.dart';
import 'package:cscsmartdesk/features/billing/receipt/receipt_pdf.dart';
import 'package:cscsmartdesk/features/crm/data/crm_repository.dart';
import 'package:cscsmartdesk/features/crm/data/sealed_store.dart';
import 'package:cscsmartdesk/features/crm/domain/crm_models.dart';
import 'package:cscsmartdesk/features/customers/data/customer_repository.dart';
import 'package:cscsmartdesk/features/customers/domain/customer_profile.dart';
import 'package:cscsmartdesk/features/portals/data/portal_seeds.dart';
import 'package:cscsmartdesk/features/settings/domain/app_settings.dart';
import 'package:cscsmartdesk/security/data_cipher.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';

import '../helpers/fakes.dart';

class Books {
  Books([AppDatabase? database]) {
    db = database ?? AppDatabase(NativeDatabase.memory(), const [], const [], catalogSeedRows(), portalSeedRows());
    store = SealedStore(db, DataCipher(InMemorySecureStorage()));
    crm = CrmRepository(store, Directory.systemTemp);
    customers = CustomerRepository(db, store.cipher, store: store, filesDir: Directory.systemTemp);
    accounts = AccountsRepository(db);
  }

  late final AppDatabase db;
  late final SealedStore store;
  late final CrmRepository crm;
  late final CustomerRepository customers;
  late final AccountsRepository accounts;

  Future<CustomerBill> bill(
    List<BillItem> items, {
    String? customerId,
    int discount = 0,
    PaymentNow? paid,
    DateTime? on,
  }) => crm.addBill(
    CustomerBill(
      id: store.newId(),
      customerId: customerId,
      number: 0,
      items: items,
      billedOn: on ?? DateTime.now(),
      discountPaise: discount,
      createdAt: DateTime.now(),
    ),
    paidNow: paid == null
        ? null
        : CustomerPayment(
            id: store.newId(),
            billId: '',
            amountPaise: paid.amountPaise,
            method: paid.method,
            receivedAt: DateTime.now(),
          ),
  );

  Future<void> pay(String billId, int paise, PaymentMethod m) => crm.addPayment(
    CustomerPayment(id: store.newId(), billId: billId, amountPaise: paise, method: m, receivedAt: DateTime.now()),
  );
}

BillItem svc(String d, int qty, int unit, {String? id}) =>
    BillItem.of(description: d, quantity: qty, unit: unit, serviceId: id);
BillItem fee(String d, int unit) => BillItem.of(description: d, quantity: 1, unit: unit, kind: BillLineKind.govtFee);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Books b;
  setUp(() => b = Books());
  tearDown(() => b.db.close());

  group('bills', () {
    test('walk-in bill: quantity × unit price, discount on service lines only, lines stored as numbers', () async {
      final bill = await b.bill(
        [
          svc('Photocopy', 10, 200, id: 'counter-photocopy'),
          svc('Lamination', 2, 1500),
          fee('PAN government fee', 10700),
        ],
        discount: 1000,
        paid: const PaymentNow(10000),
      );
      expect((bill.servicePaise, bill.govtFeePaise, bill.totalPaise), (5000, 10700, 14700));
      final row = await (b.db.select(b.db.customerBills)..where((t) => t.id.equals(bill.id))).getSingle();
      expect(
        (row.customerId, row.servicePaise, row.discountPaise, row.govtFeePaise, row.splitKnown),
        (null, 5000, 1000, 10700, true),
      );
      final lines = await (b.db.select(b.db.billLines)..where((t) => t.billId.equals(bill.id))).get();
      expect(lines.map((l) => (l.serviceId, l.kind, l.quantity, l.unitPaise, l.amountPaise)), [
        ('counter-photocopy', 'service', 10, 200, 2000),
        (null, 'service', 2, 1500, 3000),
        (null, 'govtFee', 1, 10700, 10700),
      ]);

      await expectLater(
        b.bill([svc('Print', 1, 500), fee('Fee', 1000)], discount: 600),
        throwsA(isA<LedgerRejected>()),
        reason: 'government fees cannot be discounted',
      );
      await expectLater(b.bill([svc('Print', 0, 500)]), throwsA(isA<LedgerRejected>()));
      await expectLater(
        b.bill([svc('Print', 1, 500)], discount: 500),
        throwsA(isA<LedgerRejected>()),
        reason: 'zero total',
      );
    });

    test('deleting a customer keeps their bills and payments in the accounts, without the link', () async {
      await b.customers.save(
        CustomerProfile(id: 'c1', fullName: 'Asha', createdAt: DateTime.now(), updatedAt: DateTime.now()),
      );
      final bill = await b.bill([svc('Print', 1, 1000)], customerId: 'c1', paid: const PaymentNow(400));
      expect((await b.customers.footprint('c1')).describe(), '', reason: 'bills are not listed as deleted');
      await b.customers.delete('c1');
      final row = await (b.db.select(b.db.customerBills)..where((t) => t.id.equals(bill.id))).getSingle();
      expect(row.customerId, isNull);
      expect(await b.db.select(b.db.customerPayments).get(), hasLength(1));
      final watched = (await b.crm.watchBills().first).single;
      expect(watched.customerId, isNull, reason: 'row is authoritative over the sealed copy');
      final log = await b.crm.watchAccessLog().first;
      expect(log.first.detail, '1 bill kept without the name');
    });

    test('khata: one payment settles the oldest bills first and cannot exceed the dues', () async {
      await b.customers.save(
        CustomerProfile(id: 'c1', fullName: 'Ravi', createdAt: DateTime.now(), updatedAt: DateTime.now()),
      );
      final older = await b.bill(
        [svc('A', 1, 3000)],
        customerId: 'c1',
        on: DateTime.now().subtract(const Duration(days: 3)),
      );
      final newer = await b.bill([svc('B', 1, 5000)], customerId: 'c1');
      await expectLater(b.crm.receiveAgainstDues('c1', const PaymentNow(8001)), throwsA(isA<LedgerRejected>()));
      expect(await b.crm.receiveAgainstDues('c1', const PaymentNow(4000, method: PaymentMethod.upi)), 2);
      final payments = await b.crm.watchPayments().first;
      final byBill = {for (final p in payments) p.billId: p.amountPaise};
      expect(byBill, {older.id: 3000, newer.id: 1000});
    });

    test('bills saved before v8 are split into revenue and government fees once readable', () async {
      final legacy = CustomerBill(
        id: 'old',
        number: 7,
        items: const [
          BillItem(description: 'Service charge · PAN card – new', amountPaise: 5000),
          BillItem(description: 'Government fee · PAN card – new', amountPaise: 10700),
        ],
        billedOn: DateTime.now(),
        createdAt: DateTime.now(),
      );
      // As v8 migration leaves it: everything counted as service.
      // A v7 payload: no discount, walk-in name or per-line kind/quantity.
      final json = legacy.toJson()
        ..remove('discountPaise')
        ..remove('walkInName');
      json['items'] = [
        for (final i in legacy.items) {'description': i.description, 'amountPaise': i.amountPaise},
      ];
      final sealed = await b.store.seal(Scopes.bills, 'old', json);
      await b.db
          .into(b.db.customerBills)
          .insert(
            CustomerBillsCompanion.insert(
              id: 'old',
              nonce: sealed.nonce,
              cipherText: sealed.cipherText,
              number: 7,
              totalPaise: 15700,
              servicePaise: const Value(15700),
              billedOn: DateTime.now(),
              createdAt: DateTime.now(),
            ),
          );
      expect(await b.crm.backfillBillSplits(), 1);
      final row = await (b.db.select(b.db.customerBills)..where((t) => t.id.equals('old'))).getSingle();
      expect((row.servicePaise, row.govtFeePaise, row.splitKnown), (5000, 10700, true));
      expect(await b.db.select(b.db.billLines).get(), hasLength(2));
      expect(await b.crm.backfillBillSplits(), 0);
    });
  });

  group('accounts', () {
    test('profit and loss keeps government fees, transfers and drawings out of profit', () async {
      final today = DateTime.now();
      // Bill 1: ₹100 service + ₹100 govt fee, fully paid half cash half UPI.
      final b1 = await b.bill([svc('PAN assistance', 1, 10000, id: 'counter-pan-assist'), fee('PAN fee', 10000)]);
      await b.pay(b1.id, 10000, PaymentMethod.cash);
      await b.pay(b1.id, 10000, PaymentMethod.upi);
      // Bill 2: photocopy ₹50, ₹20 discount… paid ₹10 by bank; ₹20 pending.
      final b2 = await b.bill([svc('Photocopy', 25, 200, id: 'counter-photocopy')], discount: 2000);
      await b.pay(b2.id, 1000, PaymentMethod.bank);
      for (final (cat, amount, method) in [
        (ExpenseCategory.rent, 3000, PaymentMethod.cash),
        (ExpenseCategory.walletTopUp, 10000, PaymentMethod.upi),
        (ExpenseCategory.bankDeposit, 5000, PaymentMethod.cash),
        (ExpenseCategory.ownerWithdrawal, 1000, PaymentMethod.cash),
      ]) {
        await b.accounts.saveExpense(
          Expense(id: '', spentOn: today, amountPaise: amount, method: method, category: cat),
        );
      }

      final from = dayStart(today);
      final pl = await b.accounts.profitAndLoss(from, from.add(const Duration(days: 1)), monthlyBuckets: false);
      expect(pl.grossReceiptsPaise, 21000);
      expect(
        (pl.received.of(PaymentMethod.cash), pl.received.of(PaymentMethod.upi), pl.received.of(PaymentMethod.bank)),
        (10000, 10000, 1000),
      );
      expect(pl.govtFeesCollectedPaise, 10000, reason: 'half of bill 1 is government fee');
      expect(pl.serviceRevenuePaise, 11000);
      expect(pl.businessExpensesPaise, 3000, reason: 'only rent is a business expense');
      expect(pl.netProfitPaise, 8000);
      expect(pl.govtFeesHeldPaise, 0, reason: 'fees collected were paid out by wallet top-up');
      expect(pl.expensesOf(ExpenseNature.transfer), 5000);
      expect(pl.expensesOf(ExpenseNature.drawing), 1000);
      expect(
        (pl.billedServicePaise, pl.billedDiscountPaise, pl.billedGovtFeePaise, pl.billedUnpaidPaise),
        (15000, 2000, 10000, 2000),
      );
      final photocopy = pl.services.firstWhere((s) => s.serviceId == 'counter-photocopy');
      expect((photocopy.quantity, photocopy.servicePaise), (25, 5000));
      expect(pl.buckets.single.receiptsPaise, 21000);
      expect(pl.buckets.single.profitPaise, 8000);
    });

    test('cashbook: opening, cash in and out, counted closing carries to the next day', () async {
      final yesterday = dayStart(DateTime.now()).subtract(const Duration(days: 1));
      final today = dayStart(DateTime.now());
      await b.accounts.setOpening(today, 50000);
      final bill = await b.bill([svc('Print', 1, 2000)], paid: const PaymentNow(2000));
      expect(bill.totalPaise, 2000);
      await b.pay((await b.bill([svc('Scan', 1, 1000)])).id, 1000, PaymentMethod.upi);
      await b.accounts.saveExpense(
        Expense(id: '', spentOn: DateTime.now(), amountPaise: 700, category: ExpenseCategory.consumables),
      );
      var day = await b.accounts.cashbookDay(today);
      expect(
        (day.openingPaise, day.openingSet, day.cashInPaise, day.received.of(PaymentMethod.upi), day.cashOutPaise),
        (50000, true, 2000, 1000, 700),
      );
      expect(day.closingPaise, 51300);
      expect(day.serviceRevenuePaise, 3000);
      expect(day.pendingTotalPaise, 0);

      await b.accounts.closeDay(today, countedPaise: 51000);
      day = await b.accounts.cashbookDay(today);
      expect(day.differencePaise, -300, reason: '₹3 short');
      final tomorrow = await b.accounts.cashbookDay(today.add(const Duration(days: 1)));
      expect((tomorrow.openingPaise, tomorrow.openingSet), (51000, false), reason: 'opens with the counted cash');

      final before = await b.accounts.cashbookDay(yesterday);
      expect(before.openingPaise, 0, reason: 'nothing recorded before');
    });
  });

  group('receipts', () {
    setUpAll(pdfrxInitialize);

    test('58 mm, 80 mm, A4 and custom receipts have the right page width and content', () async {
      const settings = AppSettings(
        centreName: 'Sharma CSC',
        centreAddress: 'Main Bazar, Rohtak',
        operatorName: 'Vikas',
        cscId: '123456789012',
        upiId: 'sharmacsc@upi',
        receiptQr: ReceiptQr.upiBalance,
      );
      final bill = CustomerBill(
        id: 'x',
        number: 42,
        items: [svc('Photocopy', 10, 200), fee('PAN fee', 10700)],
        billedOn: DateTime(2026, 12, 21, 15, 5),
        createdAt: DateTime(2026, 12, 21, 15, 5),
      );
      final payments = [
        CustomerPayment(
          id: 'p',
          billId: 'x',
          amountPaise: 5000,
          method: PaymentMethod.upi,
          reference: 'UTR1',
          receivedAt: DateTime(2026, 12, 21),
        ),
      ];
      final data = receiptFor(settings: settings, bill: bill, payments: payments);
      expect(data.receiptNo, 'R-000042');
      expect(data.customerName, 'Walk-in customer');
      expect(data.duePaise, 7700);
      expect(data.qrData, startsWith('upi://pay?pa=sharmacsc%40upi'));
      expect(data.qrData, contains('am=77.00'));
      expect(rupees(12345678), 'Rs. 1,23,456.78');

      for (final (format, widthMm) in [
        (ReceiptFormat.thermal58, 58.0),
        (ReceiptFormat.thermal80, 80.0),
        (ReceiptFormat.a4, 210.0),
        (ReceiptFormat.custom, 72.0),
      ]) {
        final bytes = await buildReceiptPdf(data, ReceiptLayout.of(format, customWidthMm: 72));
        final doc = await PdfDocument.openData(bytes);
        final page = doc.pages.single;
        expect(page.width / 72 * 25.4, closeTo(widthMm, 0.5), reason: format.name);
        final text = (await page.loadText())?.fullText ?? '';
        for (final s in [
          'Sharma CSC',
          'R-000042',
          'Walk-in customer',
          'Photocopy',
          'Rs. 127.00',
          'UPI',
          'Vikas',
          '21/12/2026 03:05 PM',
          'BALANCE DUE',
        ]) {
          expect(text.contains(s), isTrue, reason: '$s on ${format.name}');
        }
        if (format != ReceiptFormat.a4) {
          expect(page.height, lessThan(page.width * 4), reason: 'roll is as long as the content');
        }
        await doc.dispose();
      }
    });
  });
}
