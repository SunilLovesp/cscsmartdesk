import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/portals/data/portal_repository.dart';
import 'package:cscsmartdesk/features/portals/data/portal_seeds.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/screens/smart_browser_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../crm/crm_ui_test.dart' show containerOf;
import '../id_cards/id_cards_flow_test.dart' show until;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

void main() {
  testWidgets(
    'a portal opens inside SmartDesk in the Smart Browser',
    variant: const TargetPlatformVariant({TargetPlatform.windows, TargetPlatform.macOS}),
    (t) async {
      await pumpApp(t, size: const Size(1700, 1150));
      await openSection(t, AppSections.portals);
      final c = containerOf(t);
      await until(t, () => (c.read(portalsProvider).value?.length ?? 0) == starterPortals.length);

      await t.enterText(
        find.widgetWithText(TextField, 'Search portals — press Enter to open the first match'),
        'saral',
      );
      await settle(t);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await until(t, () => find.byType(SmartBrowserScreen).evaluate().isNotEmpty);

      expect(find.byType(SmartBrowserScreen), findsOneWidget);
      // In a new tab, in front of the home tab.
      final session = c.read(browserTabsProvider);
      expect([for (final t in session.tabs) t.url.host], ['www.google.com', 'saralharyana.gov.in']);
      expect(c.read(browserProvider).url.toString(), 'https://saralharyana.gov.in/');
      await until(t, () => c.read(portalsProvider).value!.firstWhere((p) => p.id == 'p-saral').openCount == 1);
      await disposeApp(t);
    },
  );
}
