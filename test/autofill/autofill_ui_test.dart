import 'dart:async';

import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/autofill/data/template_repository.dart';
import 'package:cscsmartdesk/features/autofill/presentation/autofill_screen.dart';
import 'package:cscsmartdesk/features/autofill/presentation/fill_session_controller.dart';
import 'package:cscsmartdesk/features/customers/data/customer_repository.dart';
import 'package:cscsmartdesk/features/customers/domain/customer_profile.dart';
import 'package:cscsmartdesk/features/customers/presentation/customer_privacy.dart';
import 'package:cscsmartdesk/features/customers/presentation/customers_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../id_cards/id_cards_flow_test.dart' show until;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

const _win = TargetPlatformVariant({TargetPlatform.windows});

/// Records clipboard writes.
List<String> mockClipboard(WidgetTester t) {
  final writes = <String>[];
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') writes.add((call.arguments as Map)['text'] as String);
    if (call.method == 'Clipboard.getData') return {'text': writes.isEmpty ? '' : writes.last};
    return null;
  });
  return writes;
}

CustomerProfile ramesh() => CustomerProfile(
  id: 'c1',
  fullName: 'Ramesh Kumar Sharma',
  dateOfBirth: DateTime(1990, 3, 7),
  mobile: '9876543210',
  address: const PostalAddress(
    line1: '12 MG Road',
    cityOrVillage: 'Rohtak',
    district: 'Rohtak',
    state: 'Haryana',
    pincode: '124001',
  ),
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  testWidgets('customers: locked until opened; secrets refused; mobile masked; hand-over to Auto-Fill', variant: _win, (
    t,
  ) async {
    await pumpApp(t, size: const Size(1600, 1200));
    await openSection(t, AppSections.customers);
    expect(find.text('Customer data is locked'), findsOneWidget);
    expect(find.textContaining('No app PIN is set'), findsOneWidget);

    await t.tap(find.text('Open customer data'));
    await settle(t);
    await t.tap(find.text('New customer'));
    await settle(t);
    await t.enterText(find.widgetWithText(TextField, 'Full name *'), 'Ramesh Kumar Sharma');
    await t.enterText(find.widgetWithText(TextField, 'Mobile number'), '9876543210');
    await t.tap(find.text('Add field'));
    await settle(t);
    await t.enterText(find.widgetWithText(TextField, 'Label'), 'Portal password');
    await t.enterText(find.widgetWithText(TextField, 'Value'), 'hunter2');
    await t.tap(find.text('Save'));
    await until(t, () => find.textContaining('must not be saved').evaluate().isNotEmpty);
    expect(find.textContaining('must not be saved'), findsOneWidget, reason: 'secret refused');

    await t.enterText(find.widgetWithText(TextField, 'Label'), 'Occupation');
    await t.enterText(find.widgetWithText(TextField, 'Value'), 'Farmer');
    await t.tap(find.text('Save'));
    final c = ProviderScope.containerOf(t.element(find.byType(CustomersScreen)));
    await until(t, () => (c.read(customersProvider).value?.profiles.length ?? 0) == 1);
    expect(find.text('Ramesh Kumar Sharma'), findsOneWidget);
    expect(find.textContaining('••••••3210'), findsOneWidget, reason: 'mobile masked in the list');
    expect(find.textContaining('9876543210'), findsNothing);

    await t.tap(find.text('Fill a form'));
    await settle(t);
    expect(find.byType(AutofillScreen), findsOneWidget);
    expect(find.text('Start filling a form'), findsOneWidget);
    await disposeApp(t);
  });

  testWidgets('fill session: Alt+1, Enter and group copy; locking ends the session', variant: _win, (t) async {
    final clipboard = mockClipboard(t);
    await pumpApp(t, size: const Size(1600, 1200));
    await openSection(t, AppSections.autoFill);
    final c = ProviderScope.containerOf(t.element(find.byType(AutofillScreen)));
    await t.tap(find.text('Open customer data'));
    await settle(t);
    await t.runAsync(() => c.read(customerRepositoryProvider).save(ramesh()));
    await until(t, () => (c.read(customersProvider).value?.profiles.length ?? 0) == 1);

    final customer = c.read(customersProvider).value!.profiles.single;
    final template = (await t.runAsync(() => c.read(templatesProvider.future)))!
        .firstWhere((x) => x.id == 'starter-personal');
    // start() writes to the database (last served + history); drift's
    // stream queries cannot finish inside a single runAsync under the fake
    // clock, so let both zones progress with until().
    unawaited(c.read(fillSessionProvider.notifier).start(customer, template));
    await until(t, () => c.read(fillSessionProvider) != null);
    expect(find.text('Personal details'), findsWidgets);
    expect(find.text('••••••3210'), findsOneWidget, reason: 'sensitive values masked on screen');

    await t.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.digit1);
    await t.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
    await settle(t);
    expect(clipboard.last, 'Ramesh Kumar Sharma');

    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(t);
    expect(clipboard.length, 2, reason: 'Enter copies the next field');

    await t.tap(find.text('Copy Contact'));
    await settle(t);
    expect(clipboard.last, '9876543210');

    c.read(customerPrivacyProvider.notifier).lock();
    await settle(t);
    expect(c.read(fillSessionProvider), isNull, reason: 'locking ends the session');
    expect(find.text('Customer data is locked'), findsOneWidget);
    // Let the clipboard-clear timer fire.
    await t.pump(const Duration(seconds: 61));
    expect(clipboard.last, '', reason: 'sensitive value cleared from the clipboard');
    await disposeApp(t);
  });

  testWidgets('with an app PIN, customer data needs the PIN', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1600, 1200), pinConfigured: true);
    await openSection(t, AppSections.customers);
    await t.tap(find.text('Unlock with PIN'));
    await settle(t);
    expect(find.text('Unlock customer data'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await settle(t);
    expect(find.text('Customer data is locked'), findsOneWidget);
    await disposeApp(t);
  });
}
