import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/billing/data/accounts_repository.dart';
import 'package:cscsmartdesk/features/crm/domain/crm_models.dart';
import 'package:cscsmartdesk/features/wallet/data/wallet_repository.dart';
import 'package:cscsmartdesk/features/wallet/domain/wallet_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../crm/crm_ui_test.dart' show containerOf, write;
import '../id_cards/id_cards_flow_test.dart' show until;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

const _win = TargetPlatformVariant({TargetPlatform.windows});

void main() {
  testWidgets(
    'wallet: transfer from the bank to Digital Seva, statement, reconcile all with a difference',
    variant: _win,
    (t) async {
      await pumpApp(t, size: const Size(1700, 1200));
      final c = containerOf(t);
      final wallets = c.read(walletRepositoryProvider);
      await write(t, () async {
        final bank = (await wallets.account('wallet-bank'))!;
        return wallets.saveAccount(bank.copyWith(openingPaise: 1000000));
      });
      await openSection(t, AppSections.wallet);
      expect(find.textContaining('does not fetch live balances'), findsOneWidget);
      for (final name in [
        'Digital Seva wallet',
        'DigiPay wallet',
        'AEPS wallet',
        'Bank account',
        'Cash in hand',
        'UPI balance',
      ]) {
        expect(find.text(name), findsWidgets, reason: name);
      }
      expect(find.text('Not checked'), findsWidgets);

      // Bank account → Transfer → Digital Seva wallet, ₹5,000.
      await t.tap(find.text('Bank account').first);
      await settle(t);
      expect(find.text('₹10,000.00'), findsWidgets);
      await t.tap(find.widgetWithText(OutlinedButton, 'Transfer'));
      await settle(t);
      await t.tap(find.widgetWithText(DropdownButtonFormField<String>, 'To'));
      await settle(t);
      await t.tap(find.text('Digital Seva wallet').last);
      await settle(t);
      await t.enterText(find.widgetWithText(TextField, 'Amount (₹)'), '5000');
      await settle(t);
      expect(find.textContaining('Digital Seva wallet: ₹0 → ₹5,000'), findsOneWidget);
      expect(find.textContaining('Wallet top-up'), findsOneWidget);
      await t.tap(find.widgetWithText(FilledButton, 'Save'));
      await until(t, () => find.text('Transfer to Digital Seva wallet').evaluate().isNotEmpty);
      expect(find.text('₹5,000.00'), findsWidgets, reason: 'bank balance after the transfer');

      // A service paid from the wallet, entered directly.
      await write(
        t,
        () => wallets.saveEntry(
          WalletEntry(
            id: '',
            accountId: 'wallet-digitalseva',
            kind: WalletEntryKind.withdrawal,
            purpose: WalletPurpose.servicePayment,
            amountPaise: 10700,
            at: DateTime.now(),
            reference: 'TXN123',
          ),
        ),
      );

      // Reconcile all: the portal shows ₹4,883; records say ₹4,893.
      await t.tap(find.text('Reconcile all'));
      await settle(t);
      expect(find.text('₹4,893.00'), findsOneWidget);
      await t.enterText(find.byKey(const ValueKey('actual-wallet-digitalseva')), '4883');
      await t.enterText(find.byKey(const ValueKey('actual-wallet-bank')), '5000');
      await settle(t);
      expect(find.text('Short ₹10.00'), findsOneWidget);
      expect(find.text('Matches'), findsOneWidget);
      await t.tap(find.text('Save 2 checks'));
      await until(t, () => find.textContaining('Short ₹10 ·').evaluate().isNotEmpty);
      final checks = await t.runAsync(() => wallets.checks('wallet-digitalseva'));
      expect(checks!.single.differencePaise, -1000);
      expect(checks.single.adjusted, isFalse);
      await disposeApp(t);
    },
  );

  testWidgets('cashbook: a wallet top-up paid in cash goes into the chosen wallet', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1700, 1200));
    final c = containerOf(t);
    await openSection(t, AppSections.cashbook);
    await t.tap(find.text('Add expense'));
    await settle(t);
    await t.tap(find.widgetWithText(DropdownButtonFormField<ExpenseCategory>, 'What for'));
    await settle(t);
    await t.tap(find.text(ExpenseCategory.walletTopUp.label).last);
    await settle(t);
    expect(find.text('Into account'), findsOneWidget);
    expect(find.text('Digital Seva wallet'), findsOneWidget, reason: 'chosen by default');
    await t.enterText(find.widgetWithText(TextField, 'Amount (₹)'), '2000');
    await t.tap(find.text('Save'));
    await settle(t);
    final wallets = c.read(walletRepositoryProvider);
    int? balance;
    CashbookDay? day;
    for (var i = 0; i < 20 && balance != 200000; i++) {
      await write(t, () async {
        balance = await wallets.balanceAt((await wallets.account('wallet-digitalseva'))!, DateTime.now());
        day = await c.read(accountsRepositoryProvider).cashbookDay(DateTime.now());
        return null;
      });
    }
    expect(balance, 200000);
    expect(day!.expenses.single.toAccountId, 'wallet-digitalseva');
    await disposeApp(t);
  });
}
