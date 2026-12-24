import 'package:cscsmartdesk/features/portals/data/portal_seeds.dart';
import 'package:cscsmartdesk/features/portals/domain/portal.dart';
import 'package:cscsmartdesk/features/portals/presentation/portal_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final portals = [
  for (final (id, name, url, category, icon, _) in starterPortals)
    Portal(id: id, name: name, url: url, category: category, icon: icon),
];

String? match(String url) => portalForUrl(portals, Uri.parse(url))?.id;

void main() {
  test('a page on a portal is recognised, with or without www. and on its sub-sites', () {
    expect(match('https://saralharyana.gov.in/Home'), 'p-saral');
    expect(match('https://www.saralharyana.gov.in/'), 'p-saral');
    expect(match('https://passportindia.gov.in/AppOnlineProject/welcomeLink'), 'p-passport');
    expect(match('https://register.eshram.gov.in/#/user/self'), 'p-eshram');
  });

  test('the most specific portal wins', () {
    expect(match('https://edisha.gov.in/eForms/Status.aspx?id=1'), 'p-edisha-status');
    expect(match('https://edisha.gov.in/eForms/Apply.aspx'), 'p-edisha');
    // A site and its own portal outrank a parent site.
    expect(match('https://myaadhaar.uidai.gov.in/genricDownloadAadhaar'), 'p-myaadhaar');
    expect(match('https://uidai.gov.in/en/'), 'p-uidai');
    expect(match('https://sarathi.parivahan.gov.in/sarathiservice/'), 'p-sarathi');
  });

  test('a file the site made counts as the site', () {
    expect(match('blob:https://myaadhaar.uidai.gov.in/de922c87-eaef'), 'p-myaadhaar');
  });

  test('look-alike and other sites are not portals', () {
    expect(match('https://saralharyana.gov.in.example.com/'), isNull);
    expect(match('https://fakesaralharyana.gov.in/'), isNull);
    expect(match('https://www.google.com/search?q=saral'), isNull);
    expect(match('about:blank'), isNull);
  });

  testWidgets('adding a portal from a page starts with its name and address', (t) async {
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPortalEditor(context, name: 'Some Portal', url: 'https://some.gov.in/home'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Some Portal'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'https://some.gov.in/home'), findsOneWidget);
  });
}
