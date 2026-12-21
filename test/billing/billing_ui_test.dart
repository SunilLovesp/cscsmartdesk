import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/core/router/app_router.dart';
import 'package:cscsmartdesk/features/billing/data/accounts_repository.dart';
import 'package:cscsmartdesk/features/crm/domain/crm_models.dart';
import 'package:cscsmartdesk/features/crm/presentation/crm_providers.dart';
import 'package:cscsmartdesk/features/customers/data/customer_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../crm/crm_ui_test.dart' show containerOf, write;
import '../id_cards/id_cards_flow_test.dart' show until;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

const _win = TargetPlatformVariant({TargetPlatform.windows});

void main() {
  testWidgets(
    'price list → walk-in bill with quantity, discount and part UPI payment → settled from the khata',
    variant: _win,
    (t) async {
      await pumpApp(t, size: const Size(1700, 1200));
      await openSection(t, AppSections.billing);
      final c = containerOf(t);
      await t.tap(find.text('Open customer data'));
      await settle(t);

      // Price list: Photocopy ₹2 per page.
      await t.tap(find.text('Price list'));
      await until(t, () => find.text('Photocopy').evaluate().isNotEmpty);
      await t.tap(find.text('Photocopy'));
      await settle(t);
      await t.enterText(find.widgetWithText(TextField, 'Your price (₹)'), '2');
      await t.enterText(find.widgetWithText(TextField, 'Per (optional)'), 'page');
      await t.tap(find.text('Save'));
      await until(
        t,
        () => c.read(catalogProvider).value!.firstWhere((x) => x.id == 'counter-photocopy').serviceChargePaise == 200,
      );

      // New walk-in bill.
      await t.tap(find.widgetWithText(FilledButton, 'New bill').first);
      await settle(t);
      await t.enterText(find.widgetWithText(TextField, 'Name on receipt (optional)'), 'Mohan');
      for (var i = 0; i < 3; i++) {
        await t.tap(find.text('Photocopy · ₹2'));
        await settle(t);
      }
      await t.tap(find.text('Add line'));
      await settle(t);
      final descs = find.widgetWithText(TextField, 'Service or item');
      await t.enterText(descs.last, 'Lamination');
      // Quantity and price fields of the last line.
      final lineFields = find.descendant(of: find.byKey(ObjectKey(_lastLine(t))), matching: find.byType(TextField));
      await t.enterText(lineFields.at(1), '2');
      await t.enterText(lineFields.at(2), '15');
      await settle(t);
      await t.tap(find.text('%'));
      await t.enterText(find.widgetWithText(TextField, 'Discount'), '10');
      await settle(t);
      expect(find.text('₹32.40'), findsWidgets, reason: '₹6 + ₹30 − 10%');
      await t.tap(find.text('Part payment'));
      await settle(t);
      await t.enterText(find.widgetWithText(TextField, 'Received (₹)'), '20');
      await t.tap(find.widgetWithText(ChoiceChip, 'UPI'));
      await settle(t);
      await t.tap(find.widgetWithText(OutlinedButton, 'Save'));
      await settle(t);
      // Back on the Bills tab (an off-screen tab's providers are paused).
      await t.tap(find.text('Bills'));
      await until(t, () => (c.read(billingProvider).value?.length ?? 0) == 1);

      final entry = c.read(billingProvider).value!.single;
      expect(entry.bill.customerId, isNull);
      expect(entry.bill.walkInName, 'Mohan');
      expect(entry.bill.items.map((i) => (i.description, i.quantity, i.unit)), [
        ('Photocopy', 3, 200),
        ('Lamination', 2, 1500),
      ]);
      expect((entry.bill.discountPaise, entry.bill.totalPaise, entry.paidPaise), (360, 3240, 2000));
      await settle(t);
      expect(find.text('R-000001'), findsOneWidget);
      expect(find.text('₹12.40 due'), findsOneWidget);

      // Daily Khata: the walk-in due, received in cash.
      c.read(routerProvider).go(AppSections.khata.path);
      await settle(t);
      expect(find.textContaining('R-000001 · Mohan'), findsOneWidget);
      await t.tap(find.widgetWithText(FilledButton, 'Receive'));
      await settle(t);
      await t.tap(find.widgetWithText(FilledButton, 'Record payment').last);
      await until(t, () => c.read(crmStatsProvider).value?.pendingPaise == 0);
      await settle(t);
      expect(find.text('Nothing outstanding'), findsOneWidget);
      await disposeApp(t);
    },
  );

  testWidgets(
    'cashbook: opening, money in by mode, expense, count and close; reports separate fees and profit',
    variant: _win,
    (t) async {
      await pumpApp(t, size: const Size(1700, 1300));
      await openSection(t, AppSections.cashbook);
      final c = containerOf(t);
      final crm = c.read(crmRepositoryProvider);
      final store = c.read(sealedStoreProvider);
      Future<void> billPaid(List<BillItem> items, int paid, PaymentMethod m) => write(
        t,
        () => crm.addBill(
          CustomerBill(id: store.newId(), number: 0, items: items, billedOn: DateTime.now(), createdAt: DateTime.now()),
          paidNow: CustomerPayment(
            id: store.newId(),
            billId: '',
            amountPaise: paid,
            method: m,
            receivedAt: DateTime.now(),
          ),
        ),
      );
      await billPaid([BillItem.of(description: 'Printing', quantity: 10, unit: 500)], 5000, PaymentMethod.cash);
      await billPaid(
        [
          BillItem.of(description: 'PAN assistance', quantity: 1, unit: 5000),
          BillItem.of(description: 'PAN fee', quantity: 1, unit: 10700, kind: BillLineKind.govtFee),
        ],
        15700,
        PaymentMethod.upi,
      );
      await settle(t);

      // Opening cash.
      await t.tap(find.text('Opening balance'));
      await settle(t);
      await t.enterText(find.byType(TextField).last, '1000');
      await t.tap(find.text('Save'));
      await until(t, () => find.text('₹1,050').evaluate().isNotEmpty);
      expect(find.text('₹50'), findsWidgets, reason: 'cash received');
      expect(find.text('₹157'), findsWidgets, reason: 'UPI received');

      // An expense paid in cash.
      await t.tap(find.widgetWithText(FilledButton, 'Add expense'));
      await settle(t);
      await t.enterText(find.widgetWithText(TextField, 'Amount (₹)'), '30');
      await t.tap(find.text('Save'));
      await until(t, () => find.text('₹1,020').evaluate().isNotEmpty);
      expect(find.text('Paper, toner & consumables'), findsOneWidget);

      // Count the cash: ₹5 short.
      await t.tap(find.text('Count cash & close the day'));
      await settle(t);
      await t.enterText(find.widgetWithText(TextField, 'Cash counted (₹)'), '1015');
      await settle(t);
      expect(find.text('Short by ₹5.00'), findsOneWidget);
      await t.tap(find.widgetWithText(FilledButton, 'Close the day'));
      await until(t, () => find.textContaining('short ₹5').evaluate().isNotEmpty);
      final day = await t.runAsync(() => c.read(accountsRepositoryProvider).cashbookDay(DateTime.now()));
      expect(day!.differencePaise, -500);

      // Reports: today.
      c.read(routerProvider).go(AppSections.reports.path);
      await settle(t);
      await t.tap(find.text('Daily'));
      await until(t, () => find.text('Profit and loss').evaluate().isNotEmpty);
      expect(find.text('₹207.00'), findsWidgets, reason: 'gross receipts');
      expect(find.text('− ₹107.00'), findsOneWidget, reason: 'government fees collected, taken out');
      expect(find.text('₹100.00'), findsWidgets, reason: 'service revenue');
      expect(find.text('₹70.00'), findsWidgets, reason: 'net profit = 100 − 30');
      await disposeApp(t);
    },
  );
}

/// The ObjectKey of the composer's last line (its _Line object).
Object _lastLine(WidgetTester t) {
  final rows = t.widgetList<Padding>(find.byWidgetPredicate((w) => w is Padding && w.key is ObjectKey)).toList();
  return (rows.last.key! as ObjectKey).value!;
}
