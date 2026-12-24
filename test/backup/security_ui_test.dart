import 'dart:io';

import 'package:cscsmartdesk/app/storage_startup.dart';
import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/core/providers/core_providers.dart';
import 'package:cscsmartdesk/features/backup/data/backup_service.dart';
import 'package:cscsmartdesk/features/security_privacy/data/cleanup_service.dart';
import 'package:cscsmartdesk/features/settings/presentation/settings_controller.dart';
import 'package:cscsmartdesk/security/app_lock_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../crm/crm_ui_test.dart' show containerOf, write;
import '../id_cards/id_cards_flow_test.dart' show until;
import '../pdf_tools/pdf_scan_ui_test.dart' show openSection;

const _win = TargetPlatformVariant({TargetPlatform.windows});

void main() {
  testWidgets('end-of-day cleanup removes temporary files and old documents, then reports', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1500, 1100));
    final c = containerOf(t);
    final dirs = c.read(appDirectoriesProvider);
    final db = c.read(appDatabaseProvider);
    await t.runAsync(() async {
      await Directory(p.join(dirs.scanStaging.path, 'job1')).create();
      await File(p.join(dirs.scanStaging.path, 'job1', 'page1.jpg')).writeAsBytes(List.filled(1000, 1));
      await File(p.join(dirs.scanStaging.path, 'job1', 'scan.pdf')).writeAsBytes(List.filled(500, 1));
      await File(p.join(dirs.managedFiles.path, 'orphan.png')).writeAsBytes(List.filled(200, 1));
      await File(p.join(dirs.managedFiles.path, 'old.pdf')).writeAsBytes(List.filled(300, 1));
      await File(p.join(dirs.managedFiles.path, 'today.pdf')).writeAsBytes(List.filled(300, 1));
      await File(p.join(dirs.managedFiles.path, 'today-v1.pdf')).writeAsBytes(List.filled(100, 1));
    });
    final yesterday = DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch ~/ 1000;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await write(
      t,
      () => db.customStatement(
        'INSERT INTO documents (id, display_name, stored_path, mime_type, size_bytes, source, created_at) VALUES '
        "('old', 'Old.pdf', 'old.pdf', 'application/pdf', 300, 'picker', $yesterday), "
        "('new', 'Today.pdf', 'today.pdf', 'application/pdf', 300, 'picker', $now)",
      ),
    );
    // An earlier version of today's document is in use, not an orphan.
    await write(
      t,
      () => db.customStatement(
        'INSERT INTO document_versions (document_id, version, stored_path, display_name, size_bytes, created_at) '
        "VALUES ('new', 1, 'today-v1.pdf', 'Today.pdf', 100, $now)",
      ),
    );

    await openSection(t, AppSections.security);
    await t.ensureVisible(find.text('Run cleanup…'));
    await settle(t);
    await t.tap(find.text('Run cleanup…'));
    await until(
      t,
      () => find.text('Clean up now').evaluate().isNotEmpty && find.textContaining('2 files').evaluate().isNotEmpty,
    );
    expect(find.textContaining('1 image · 1 PDF'), findsWidgets, reason: 'staging preview');
    expect(find.textContaining('not a secure erase'), findsOneWidget);
    // Also Document Studio documents imported before today.
    await t.tap(find.text('Document Studio documents'));
    await settle(t);
    await t.tap(find.text('Clean up now'));
    // No PIN set: the plain confirmation.
    await until(t, () => find.text('Clean up').evaluate().isNotEmpty);
    await t.tap(find.text('Clean up').last);
    await until(t, () => find.text('Cleanup report').evaluate().isNotEmpty);
    expect(find.textContaining('Removed 4 files (2 images, 2 PDFs)'), findsOneWidget);

    expect(Directory(p.join(dirs.scanStaging.path, 'job1')).existsSync(), isFalse);
    expect(File(p.join(dirs.managedFiles.path, 'orphan.png')).existsSync(), isFalse);
    expect(File(p.join(dirs.managedFiles.path, 'old.pdf')).existsSync(), isFalse);
    expect(File(p.join(dirs.managedFiles.path, 'today.pdf')).existsSync(), isTrue);
    expect(File(p.join(dirs.managedFiles.path, 'today-v1.pdf')).existsSync(), isTrue, reason: 'version kept');
    final left = await t.runAsync(() => db.select(db.documents).get());
    expect(left!.map((d) => d.id), ['new']);
    await t.tap(find.text('Done'));
    await settle(t);
    await disposeApp(t);
  });

  testWidgets('the app locks itself after the idle time when a PIN is set', variant: _win, (t) async {
    await pumpApp(t, pinConfigured: true);
    final c = containerOf(t);
    expect(c.read(settingsControllerProvider).autoLockMinutes, 10);
    await t.pump(const Duration(minutes: 5));
    expect(c.read(appLockProvider).locked, isFalse);
    // Activity resets the clock.
    await t.tap(find.text('Dashboard').first);
    await t.pump(const Duration(minutes: 6));
    expect(c.read(appLockProvider).locked, isFalse);
    await t.pump(const Duration(minutes: 5));
    expect(c.read(appLockProvider).locked, isTrue);
    await settle(t);
    expect(find.textContaining('PIN'), findsWidgets);
    await disposeApp(t);
  });

  testWidgets('backup to this computer from the Backup screen, with history', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1500, 1100));
    final c = containerOf(t);
    await openSection(t, AppSections.backup);
    expect(find.text('Back up every day'), findsOneWidget);
    await t.tap(find.text('Back up here'));
    await settle(t);
    await t.enterText(find.widgetWithText(TextField, 'Password (at least 8 characters)'), 'short');
    await t.enterText(find.widgetWithText(TextField, 'Type it again'), 'short');
    await t.tap(find.text('Continue'));
    await settle(t);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextField, 'Password (at least 8 characters)'), 'counter-2026');
    await t.enterText(find.widgetWithText(TextField, 'Type it again'), 'counter-2026');
    await t.tap(find.text('Continue'));
    await until(t, () => (c.read(backupHistoryProvider).value?.isNotEmpty ?? false));
    await until(t, () => find.textContaining('.sdbackup').evaluate().isNotEmpty);
    final files = c.read(backupServiceProvider).localBackups();
    expect(files, hasLength(1));
    expect(files.single.parent.path, c.read(appDirectoriesProvider).backups.path);
    final h = c.read(backupHistoryProvider).value!.single;
    expect((h.action, h.ok, h.destination), ('backup', true, BackupDestination.thisComputer.name));
    expect(find.textContaining('Backup · This computer'), findsOneWidget);
    await disposeApp(t);
  });

  test('cleanup items marked as default are the temporary ones only', () {
    expect(CleanupItem.defaults.contains(CleanupItem.documents), isFalse);
    expect(CleanupItem.defaults.contains(CleanupItem.browserPairings), isFalse);
  });
}
