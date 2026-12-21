import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/applications/presentation/application_tracker_screen.dart';
import 'package:cscsmartdesk/features/crm/domain/crm_models.dart';
import 'package:cscsmartdesk/features/crm/presentation/crm_providers.dart';
import 'package:cscsmartdesk/features/customers/data/customer_repository.dart';
import 'package:cscsmartdesk/features/customers/domain/customer_profile.dart';
import 'package:cscsmartdesk/features/notifications/presentation/notifications_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../crm/crm_ui_test.dart' show containerOf, sunita, write;
import '../id_cards/id_cards_flow_test.dart' show until;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

const _win = TargetPlatformVariant({TargetPlatform.windows});

ServiceApplication app(
  String id,
  String customerId,
  String service, {
  ApplicationStatus status = ApplicationStatus.submitted,
  DateTime? submittedOn,
  DateTime? expectedOn,
  String number = '',
}) => ServiceApplication(
  id: id,
  customerId: customerId,
  service: service,
  referenceNumber: number,
  status: status,
  submittedOn: submittedOn,
  expectedOn: expectedOn,
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
);

void main() {
  testWidgets('new application: customer and service selection, charges, part payment, reminder', variant: _win, (
    t,
  ) async {
    await pumpApp(t, size: const Size(1700, 1200));
    await openSection(t, AppSections.applicationTracker);
    final c = containerOf(t);
    await write(t, () => c.read(customerRepositoryProvider).save(sunita()));
    await until(t, () => c.read(crmStatsProvider).value?.totalCustomers == 1);
    expect(find.text('Customer data is locked'), findsOneWidget);

    await t.tap(find.text('Open customer data'));
    await settle(t);
    await t.tap(find.widgetWithText(FilledButton, 'New application').first);
    await settle(t);

    // Customer: type part of the name, pick from the list.
    await t.enterText(find.widgetWithText(TextField, 'Customer'), 'sun');
    await settle(t);
    await t.tap(find.text('Sunita Devi').last);
    await settle(t);

    // Service from the catalogue fills in the portal.
    await t.enterText(find.widgetWithText(TextField, 'Service'), 'income');
    await settle(t);
    await t.tap(find.text('Income certificate').last);
    await settle(t);
    expect(
      find.widgetWithText(TextField, 'e-Disha Haryana (e-District)'),
      findsOneWidget,
      reason: 'portal from the catalogue',
    );

    await t.enterText(find.widgetWithText(TextField, 'Application number'), 'EDIST-2026-77');
    await t.enterText(find.widgetWithText(TextField, 'Service charge (₹)'), '50');
    await t.enterText(find.widgetWithText(TextField, 'Government fee (₹)'), '20');
    await settle(t);
    expect(find.text('₹70.00'), findsOneWidget, reason: 'total');
    await t.tap(find.text('Part payment'));
    await settle(t);
    await t.enterText(find.widgetWithText(TextField, 'Received (₹)'), '30');
    await t.tap(find.text('Remind me to follow up with the customer'));
    await settle(t);
    await t.enterText(find.widgetWithText(TextField, 'What to follow up'), 'Check verification');
    await t.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await t.tap(find.widgetWithText(FilledButton, 'Save'));
    await until(t, () => (c.read(remindersProvider).value?.length ?? 0) == 1);

    final saved = c.read(applicationsProvider).value!.single;
    expect(saved.portal, 'e-Disha Haryana (e-District)');
    expect((saved.serviceChargePaise, saved.governmentFeePaise), (5000, 2000));
    expect(find.text('Part paid · ₹40 due'), findsOneWidget);
    expect(find.text('EDIST-2026-77'), findsOneWidget);
    final stats = c.read(crmStatsProvider).value!;
    expect((stats.submittedToday, stats.pendingApplications, stats.pendingPaise), (1, 1, 4000));

    await t.tap(find.text('Follow-ups'));
    await settle(t);
    expect(find.textContaining('Check verification'), findsOneWidget);
    expect(find.text('Upcoming · 1'), findsOneWidget);
    await disposeApp(t);
  });

  testWidgets('dashboard tiles, filters and search', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1700, 1200));
    await openSection(t, AppSections.applicationTracker);
    final c = containerOf(t);
    final repo = c.read(crmRepositoryProvider);
    final now = DateTime.now();
    await write(t, () => c.read(customerRepositoryProvider).save(sunita()));
    await write(
      t,
      () => c
          .read(customerRepositoryProvider)
          .save(CustomerProfile(id: 'c2', fullName: 'Mohan Lal', mobile: '9000011111', createdAt: now, updatedAt: now)),
    );
    for (final a in [
      app('a1', 'c1', 'PAN card – new', submittedOn: now, number: 'PAN-555'),
      app('a2', 'c1', 'Ration card', expectedOn: now.subtract(const Duration(days: 3))),
      app('a3', 'c2', 'Voter ID', status: ApplicationStatus.rejected),
      app('a4', 'c2', 'Income certificate', status: ApplicationStatus.delivered),
      app('a5', 'c2', 'Caste certificate', status: ApplicationStatus.approved),
    ]) {
      await write(t, () => repo.saveApplication(a));
    }
    await until(t, () => c.read(crmStatsProvider).value?.rejectedApplications == 1);
    final s = c.read(crmStatsProvider).value!;
    expect(
      (s.pendingApplications, s.completedApplications, s.rejectedApplications, s.submittedToday, s.overdueApplications),
      (2, 2, 1, 1, 1),
    );

    await t.tap(find.text('Open customer data'));
    await until(t, () => find.text('Voter ID').evaluate().isNotEmpty);
    expect(find.text('5 of 5 applications'), findsOneWidget);

    // Tapping the Overdue tile filters the list.
    await t.tap(find.text('Past due date'));
    await settle(t);
    expect(find.text('1 of 5 applications'), findsOneWidget);
    expect(find.text('Ration card'), findsOneWidget);
    expect(find.text('Overdue'), findsWidgets);

    await t.tap(find.text('Clear filters').first);
    await settle(t);
    await t.tap(find.widgetWithText(ChoiceChip, 'Completed'));
    await settle(t);
    expect(find.text('2 of 5 applications'), findsOneWidget);

    await t.tap(find.widgetWithText(ChoiceChip, 'All'));
    await settle(t);
    await t.enterText(find.byType(TextField).first, 'pan-5');
    await settle(t);
    expect(find.text('1 of 5 applications'), findsOneWidget);
    expect(find.text('PAN card – new'), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'mohan');
    await settle(t);
    expect(find.text('3 of 5 applications'), findsOneWidget, reason: 'search by customer name');

    // Status changed from the list.
    await t.enterText(find.byType(TextField).first, 'caste');
    await settle(t);
    await t.tap(find.byTooltip('Change status'));
    await settle(t);
    await t.tap(find.text('Delivered').last);
    await until(t, () => c.read(crmStatsProvider).value?.completedApplications == 2);
    expect(c.read(applicationsProvider).value!.firstWhere((a) => a.id == 'a5').status, ApplicationStatus.delivered);
    await disposeApp(t);
  });

  testWidgets('a due reminder raises a notification without naming the customer', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1600, 1000));
    await openSection(t, AppSections.applicationTracker);
    final c = containerOf(t);
    await write(t, () => c.read(customerRepositoryProvider).save(sunita()));
    await write(
      t,
      () => c
          .read(crmRepositoryProvider)
          .saveReminder(
            CustomerReminder(
              id: 'r1',
              customerId: 'c1',
              dueAt: DateTime.now().subtract(const Duration(minutes: 1)),
              createdAt: DateTime.now(),
            ),
          ),
    );
    // The check runs every minute.
    await t.pump(const Duration(minutes: 1, seconds: 1));
    await until(t, () => c.read(notificationsProvider).any((n) => n.title == 'Follow-up due'));
    final n = c.read(notificationsProvider).firstWhere((n) => n.title == 'Follow-up due');
    expect(n.message, 'A customer follow-up is due.');
    expect(n.message.contains('Sunita'), isFalse);
    expect(n.route, '/applications?tab=follow-ups');
    expect(TrackerTab.parse('follow-ups'), TrackerTab.followUps);
    await disposeApp(t);
  });
}
