import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sidebar has the 26 specified sections in order', () {
    expect(AppSections.all.map((s) => s.label), [
      'Dashboard',
      'Smart Document Studio',
      'Photo & Signature Resizer',
      'ID Card Print Formatter',
      'PDF Tools',
      'Scanner',
      'Customer Management',
      'Auto-Fill Assistant',
      'Application Tracker',
      'Portal Dashboard',
      'Smart Browser',
      'WhatsApp Web',
      'Service & Fee Guide',
      'Billing & Receipts',
      'Daily Khata',
      'Cashbook',
      'Wallet Reconciliation',
      'Reports & Analytics',
      'Clipboard & Snippets',
      'Age & Date Calculator',
      'Hindi Typing',
      'Office Tools',
      'Backup & Restore',
      'Security & Privacy',
      'License & Subscription',
      'Settings',
    ]);
  });

  test('ids and paths are unique; groups keep sidebar order contiguous', () {
    expect(AppSections.all.map((s) => s.id).toSet(), hasLength(26));
    expect(AppSections.all.map((s) => s.path).toSet(), hasLength(26));
    final flattened = AppSections.grouped.values.expand((g) => g).toList();
    expect(flattened, AppSections.all);
  });

  test('planned sections describe what is coming', () {
    for (final s in AppSections.all.where((s) => !s.available)) {
      expect(s.planned, isNotEmpty, reason: s.label);
    }
  });

  test('location lookup handles nested routes', () {
    expect(AppSections.forLocation('/document-studio/abc'), AppSections.documentStudio);
    expect(AppSections.forLocation('/settings'), AppSections.settings);
    expect(AppSections.forLocation('/nope'), isNull);
  });

  test('search matches labels and keywords', () {
    expect(AppSections.khata.matches('udhaar'), isTrue);
    expect(AppSections.photoResizer.matches('SIGNATURE'), isTrue);
    expect(AppSections.cashbook.matches('aadhaar'), isFalse);
  });
}
