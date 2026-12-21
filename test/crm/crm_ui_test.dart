import 'dart:async';

import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/crm/data/crm_repository.dart';
import 'package:cscsmartdesk/features/crm/domain/crm_models.dart';
import 'package:cscsmartdesk/features/crm/presentation/crm_providers.dart';
import 'package:cscsmartdesk/features/crm/presentation/customer_detail_screen.dart';
import 'package:cscsmartdesk/features/customers/data/customer_repository.dart';
import 'package:cscsmartdesk/features/customers/domain/customer_profile.dart';
import 'package:cscsmartdesk/features/customers/presentation/customer_privacy.dart';
import 'package:cscsmartdesk/features/customers/presentation/customers_screen.dart';
import 'package:cscsmartdesk/security/app_lock_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../id_cards/id_cards_flow_test.dart' show until;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

const _win = TargetPlatformVariant({TargetPlatform.windows});

CustomerProfile sunita() => CustomerProfile(
  id: 'c1',
  fullName: 'Sunita Devi',
  mobile: '9812345678',
  address: const PostalAddress(district: 'Hisar', state: 'Haryana'),
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
);

/// Runs a database write from the test. Drift's stream queries cannot
/// complete inside one runAsync under the fake clock, so the write runs in
/// the test zone while until() lets both clocks move.
Future<void> write(WidgetTester t, Future<Object?> Function() action) async {
  var done = false;
  Object? error;
  unawaited(
    action().then(
      (_) => done = true,
      onError: (Object e) {
        error = e;
        done = true;
      },
    ),
  );
  await until(t, () => done);
  if (error != null) throw error!;
}

ProviderContainer containerOf(WidgetTester t) => ProviderScope.containerOf(t.element(find.byType(Scaffold).first));

Future<void> seed(WidgetTester t, ProviderContainer c, {bool followUpOverdue = true}) async {
  final crm = c.read(crmRepositoryProvider);
  final store = c.read(sealedStoreProvider);
  await write(t, () => c.read(customerRepositoryProvider).save(sunita()));
  await write(
    t,
    () => crm.saveApplication(
      ServiceApplication(
        id: 'a1',
        customerId: 'c1',
        service: 'PAN card – new',
        referenceNumber: 'ACK7788123',
        status: ApplicationStatus.submitted,
        submittedOn: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ),
  );
  if (followUpOverdue) {
    await write(
      t,
      () => crm.saveReminder(
        CustomerReminder(
          id: 'r1',
          customerId: 'c1',
          applicationId: 'a1',
          dueAt: DateTime.now().subtract(const Duration(days: 2)),
          note: 'Ask about the photo',
          createdAt: DateTime.now(),
        ),
        isNew: true,
        about: 'PAN card – new',
      ),
    );
  }
  await write(
    t,
    () => crm.addBill(
      CustomerBill(
        id: 'b1',
        customerId: 'c1',
        applicationId: 'a1',
        number: 0,
        items: const [BillItem(description: 'PAN card – new', amountPaise: 15000)],
        billedOn: DateTime.now(),
        createdAt: DateTime.now(),
      ),
      paidNow: CustomerPayment(
        id: store.newId(),
        customerId: 'c1',
        billId: '',
        amountPaise: 5000,
        receivedAt: DateTime.now(),
      ),
    ),
  );
}

void main() {
  testWidgets('dashboard counts show while locked; pending payment is settled from the customer page', variant: _win, (
    t,
  ) async {
    await pumpApp(t, size: const Size(1700, 1150));
    await openSection(t, AppSections.customers);
    final c = containerOf(t);
    await seed(t, c);
    await until(t, () => c.read(crmStatsProvider).value?.pendingPaise == 10000);

    // Locked: counts only, no names.
    expect(find.text('Customer data is locked'), findsOneWidget);
    expect(find.text('₹100'), findsOneWidget, reason: 'pending payments tile');
    expect(find.text('1 follow-up due'), findsOneWidget);
    expect(find.text('Sunita Devi'), findsNothing);

    await t.tap(find.text('Open customer data'));
    await until(t, () => find.text('PAN card – new').evaluate().isNotEmpty);
    expect(find.text('Sunita Devi · follow-up due'), findsOneWidget, reason: 'active applications');
    expect(find.text('Sunita Devi'), findsWidgets, reason: 'pending payments and recently served');

    await t.tap(find.text('₹100.00'));
    await until(t, () => find.byType(CustomerDetailScreen).evaluate().isNotEmpty);
    await settle(t);
    expect(find.text('₹100.00 due'), findsOneWidget, reason: 'opened on the Billing tab');

    await t.tap(find.widgetWithText(FilledButton, 'Record payment'));
    await settle(t);
    expect(find.text('Payment for Bill #0001'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Amount (₹)'), findsOneWidget);
    await t.tap(find.widgetWithText(FilledButton, 'Record payment').last);
    await until(t, () => c.read(crmStatsProvider).value?.pendingPaise == 0);
    expect(find.text('Paid'), findsOneWidget);

    await t.tap(find.text('History'));
    await settle(t);
    expect(find.text('₹100 by Cash for Bill #0001 · settled'), findsOneWidget);
    expect(find.text('₹50 by Cash for Bill #0001 · ₹100 still due'), findsOneWidget);
    expect(find.text('PAN card – new · Submitted · no. ACK7788123'), findsOneWidget);
    await disposeApp(t);
  });

  testWidgets('applications, notes and search by acknowledgement number', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1700, 1150));
    await openSection(t, AppSections.customers);
    final c = containerOf(t);
    await t.tap(find.text('Open customer data'));
    await settle(t);
    await write(t, () => c.read(customerRepositoryProvider).save(sunita()));
    await t.tap(find.text('All customers'));
    await until(t, () => find.text('Sunita Devi').evaluate().isNotEmpty);
    await t.tap(find.text('Sunita Devi'));
    await until(t, () => find.byType(CustomerDetailScreen).evaluate().isNotEmpty);

    await t.tap(find.text('Applications'));
    await settle(t);
    await t.tap(find.text('New application'));
    await settle(t);
    await t.enterText(find.widgetWithText(TextField, 'Service'), 'Income certificate');
    await t.enterText(find.widgetWithText(TextField, 'Application number'), 'EDIST-55021');
    await t.tap(find.text('Save'));
    await until(t, () => (c.read(applicationsProvider).value?.length ?? 0) == 1);
    expect(find.text('Income certificate'), findsOneWidget);
    expect(find.text('EDIST-55021'), findsOneWidget);

    await t.tap(find.text('Status'));
    await settle(t);
    await t.tap(find.text('Approved').last);
    await until(t, () => c.read(applicationsProvider).value?.single.status == ApplicationStatus.approved);

    await t.pump(const Duration(seconds: 1)); // status menu closing
    await t.tap(find.text('Notes'));
    await settle(t);
    await t.enterText(find.byType(TextField).last, 'OTP 482913 for the portal');
    await t.tap(find.text('Add note'));
    await settle(t);
    expect(find.text('Passwords, PINs and OTPs must not be saved.'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, 'Prefers Hindi; comes after 4 pm');
    await t.tap(find.text('Add note'));
    await until(t, () => find.text('Prefers Hindi; comes after 4 pm').evaluate().isNotEmpty);

    await t.tap(find.text('History'));
    await settle(t);
    expect(find.text('Income certificate: Submitted → Approved'), findsOneWidget);
    expect(find.text('Prefers Hindi; comes after 4 pm'), findsOneWidget);

    // Search the list by the application's acknowledgement number.
    await t.tap(find.byTooltip('All customers'));
    await until(t, () => find.byType(CustomersScreen).evaluate().isNotEmpty);
    await t.tap(find.text('All customers'));
    await settle(t);
    await t.enterText(find.widgetWithText(TextField, 'Search name, mobile, document or application no.'), 'edist-55');
    await settle(t);
    expect(find.textContaining('Matched ref. EDIST-55021'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'Search name, mobile, document or application no.'), 'nobody');
    await settle(t);
    expect(find.text('No customers match'), findsOneWidget);
    await disposeApp(t);
  });

  testWidgets('with a PIN, deleting a customer asks for it again and is logged without names', variant: _win, (
    t,
  ) async {
    await pumpApp(t, size: const Size(1700, 1150));
    await openSection(t, AppSections.customers);
    final c = containerOf(t);
    // Nothing on screen watches the access log, so keep it alive here.
    final logSub = c.listen(accessLogProvider, (_, _) {});
    addTearDown(logSub.close);
    await write(t, () => c.read(appLockProvider.notifier).setPin('2468'));
    expect(c.read(appLockProvider).pinConfigured, isTrue);

    await t.tap(find.text('Unlock with PIN'));
    await settle(t);
    await t.enterText(find.widgetWithText(TextField, 'PIN'), '2468');
    await t.tap(find.text('Unlock'));
    await until(t, () => c.read(customerPrivacyProvider));
    await seed(t, c, followUpOverdue: false);

    await t.tap(find.text('All customers'));
    await until(t, () => find.text('Sunita Devi').evaluate().isNotEmpty);
    await t.tap(find.text('Sunita Devi'));
    await until(t, () => find.byType(CustomerDetailScreen).evaluate().isNotEmpty);

    await t.tap(find.byTooltip('More'));
    await settle(t);
    await t.tap(find.text('Delete customer…'));
    await until(t, () => find.text('Delete Sunita Devi?').evaluate().isNotEmpty);
    expect(find.textContaining('₹100 is still due from them.'), findsOneWidget);
    expect(find.textContaining('1 application is still open.'), findsOneWidget);

    await t.enterText(find.widgetWithText(TextField, 'PIN'), '0000');
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await until(t, () => find.text('Incorrect PIN').evaluate().isNotEmpty);
    expect(c.read(customersProvider).value!.profiles, hasLength(1), reason: 'wrong PIN deletes nothing');

    await t.enterText(find.widgetWithText(TextField, 'PIN'), '2468');
    await t.tap(find.widgetWithText(FilledButton, 'Delete'));
    await until(t, () => c.read(customersProvider).value!.profiles.isEmpty);
    expect(find.byType(CustomersScreen), findsOneWidget, reason: 'back on the customer list');

    await until(t, () => (c.read(accessLogProvider).value?.length ?? 0) >= 3);
    final log = c.read(accessLogProvider).value!;
    expect(log.map((e) => e.action), containsAll(['unlocked', 'unlockFailed', 'customerDeleted']));
    expect(log.firstWhere((e) => e.action == 'customerDeleted').detail, '1 application, 1 bill kept without the name');
    expect(log.any((e) => e.detail.contains('Sunita')), isFalse);
    final stats = c.read(crmStatsProvider).value!;
    expect((stats.totalCustomers, stats.pendingApplications), (0, 0));
    expect(stats.pendingPaise, 10000, reason: 'the bill and what is owed on it stay in the accounts');
    await disposeApp(t);
  });

  test('CrmStats default is empty', () => expect(const CrmStats().pendingPaise, 0));
}
