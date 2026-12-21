import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/customers/data/customer_repository.dart';
import 'package:cscsmartdesk/features/hindi/data/hindi_words_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../crm/crm_ui_test.dart' show containerOf, sunita, write;
import '../id_cards/id_cards_flow_test.dart' show until;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

const _win = TargetPlatformVariant({TargetPlatform.windows});

/// Captures what the app puts on the clipboard.
String? useFakeClipboard(WidgetTester t) {
  String? clip;
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') clip = (call.arguments as Map)['text'] as String?;
    if (call.method == 'Clipboard.getData') return {'text': clip};
    return null;
  });
  addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  _read = () => clip;
  return clip;
}

late String? Function() _read;
String? get clipboard => _read();

void main() {
  testWidgets('snippets: one-click copy, customer templates fill in and clear from the clipboard', variant: _win, (
    t,
  ) async {
    await pumpApp(t, size: const Size(1600, 1100));
    useFakeClipboard(t);
    final c = containerOf(t);
    await write(t, () => c.read(customerRepositoryProvider).save(sunita()));
    await openSection(t, AppSections.snippets);
    await until(t, () => find.text('Bring originals').evaluate().isNotEmpty);
    expect(find.textContaining('Add your centre details'), findsOneWidget);

    // A plain remark: copied as is.
    await t.enterText(find.widgetWithText(TextField, 'Search snippets · Enter copies the first one'), 'originals');
    await settle(t);
    await t.tap(find.widgetWithText(FilledButton, 'Copy'));
    await settle(t);
    expect(clipboard, 'Please bring the original documents for verification.');

    // A customer template: unlock (no PIN set), pick the customer, filled in.
    await t.enterText(
      find.widgetWithText(TextField, 'Search snippets · Enter copies the first one'),
      'Name and mobile',
    );
    await settle(t);
    await t.tap(find.widgetWithText(FilledButton, 'Copy'));
    await settle(t);
    expect(find.text('Fill "Name and mobile" for'), findsOneWidget);
    await until(t, () => find.text('Sunita Devi').evaluate().isNotEmpty);
    await t.tap(find.text('Sunita Devi'));
    await settle(t);
    expect(clipboard, 'Sunita Devi, Mobile 9812345678');
    // The mobile number is cleared from the clipboard after a minute.
    await t.pump(const Duration(seconds: 61));
    await settle(t);
    expect(clipboard, '');
    await disposeApp(t);
  });

  testWidgets('quick copy opens from the keyboard anywhere', variant: _win, (t) async {
    await pumpApp(t);
    useFakeClipboard(t);
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyC);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(t);
    expect(find.text('Find a snippet to copy'), findsOneWidget);
    await until(t, () => find.text('Portal not working').evaluate().isNotEmpty);
    await t.enterText(find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)), 'portal not');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await settle(t);
    expect(clipboard, startsWith('The portal is not working'));
    expect(find.text('Find a snippet to copy'), findsNothing);
    await disposeApp(t);
  });

  testWidgets(
    'hindi typing: words convert on space, number keys pick another spelling and it is remembered',
    variant: _win,
    (t) async {
      await pumpApp(t, size: const Size(1600, 1000));
      await openSection(t, AppSections.hindiTyping);
      final c = containerOf(t);
      final editor = find.byKey(const ValueKey('hindi-editor'));
      TextEditingController controller() => t.widget<TextField>(editor).controller!;
      Future<void> type(String s) async {
        for (final ch in s.split('')) {
          await t.enterText(editor, controller().text + ch);
          await t.pump();
        }
        await settle(t);
      }

      await type('mera naam ramesh hai.');
      expect(controller().text, 'मेरा नाम रमेश है।');

      await type(' bharat');
      expect(find.byKey(const ValueKey('cand-0')), findsOneWidget);
      expect(find.text('भारत'), findsOneWidget, reason: 'dictionary spelling first');
      await t.sendKeyEvent(LogicalKeyboardKey.digit2);
      await settle(t);
      expect(controller().text, 'मेरा नाम रमेश है। भरत');
      await until(t, () => c.read(learnedHindiProvider).value?['bharat'] == 'भरत');

      // Next time the remembered spelling comes first.
      await type(' bharat ');
      expect(controller().text, 'मेरा नाम रमेश है। भरत भरत ');

      // Esc keeps a word in English.
      await type('form');
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await type(' ');
      expect(controller().text, endsWith('form '));
      await write(t, () => c.read(hindiWordsRepositoryProvider).forgetAll());
      await disposeApp(t);
    },
  );

  testWidgets('age and eligibility from typed dates', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1600, 1200));
    await openSection(t, AppSections.ageCalculator);
    await t.enterText(find.widgetWithText(TextField, 'Date of birth'), '15/08/1990');
    await t.enterText(find.widgetWithText(TextField, 'Age on'), '21/12/2026');
    await settle(t);
    expect(find.text('36 years, 4 months, 6 days'), findsOneWidget);
    expect(find.textContaining('Born on a Wednesday'), findsOneWidget);

    await t.enterText(find.widgetWithText(TextField, 'Age as on (cut-off date)'), '01/01/2026');
    await t.enterText(find.widgetWithText(TextField, 'Minimum age'), '18');
    await t.enterText(find.widgetWithText(TextField, 'Maximum age'), '34');
    await settle(t);
    expect(find.textContaining('Not eligible: 35 years, 4 months, 17 days on 01/01/2026'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'Relaxation'), '3');
    await settle(t);
    expect(find.textContaining('Eligible: 35 years'), findsOneWidget);
    expect(find.textContaining('born from 02/01/1988 to 01/01/2008'), findsOneWidget);

    await t.enterText(find.widgetWithText(TextField, 'Date of birth'), '31/02/1990');
    await settle(t);
    expect(find.text('Not a valid date (DD/MM/YYYY)'), findsOneWidget);
    await disposeApp(t);
  });

  testWidgets(
    'office tools: calculator with percent and amount in words; ⌘/Ctrl+Shift+M opens it anywhere',
    variant: _win,
    (t) async {
      await pumpApp(t, size: const Size(1600, 1100));
      await openSection(t, AppSections.officeTools);
      await t.enterText(find.byType(TextField).first, '1200 + 18%');
      await settle(t);
      expect(find.text('= 1,416'), findsOneWidget);
      expect(find.text('Rupees one thousand four hundred sixteen only'), findsOneWidget);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await settle(t);
      expect(find.text('1200 + 18%'), findsOneWidget, reason: 'in the history');

      for (final tab in ['File renamer', 'Document organiser', 'Image converter', 'Photo editor']) {
        await t.tap(find.text(tab));
        await settle(t);
      }
      expect(find.text('Open a photo…'), findsOneWidget);

      await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.keyM);
      await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await settle(t);
      expect(find.text('Calculator'), findsWidgets);
      await disposeApp(t);
    },
  );
}
