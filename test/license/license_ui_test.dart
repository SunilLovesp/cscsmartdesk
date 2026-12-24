import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/license/data/license_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

void main() {
  testWidgets('sections outside the plan show a lock; customer data and backups never do', (t) async {
    final config = LicenseConfig(serverUrl: Uri.parse('http://127.0.0.1:9/'), publicKey: List.filled(32, 1));
    await pumpApp(t, size: const Size(1500, 1100), overrides: [licenseConfigProvider.overrideWithValue(config)]);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await settle(t);
    await openSection(t, AppSections.reports);
    expect(find.text('Reports & Analytics needs the Pro plan'), findsOneWidget);
    await openSection(t, AppSections.backup);
    expect(find.text('Back up every day'), findsOneWidget);
    await openSection(t, AppSections.license);
    expect(find.text('Start free trial'), findsOneWidget);
    expect(find.text('Not activated'), findsOneWidget);
    await disposeApp(t);
  });
}
