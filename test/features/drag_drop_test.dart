import 'dart:io';

import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/core/router/app_router.dart';
import 'package:cscsmartdesk/features/documents/presentation/widgets/file_drop_zone.dart';
import 'package:cscsmartdesk/features/drop/global_drop.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/sheet/photo_sheet_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;
import '../crm/crm_ui_test.dart' show containerOf;
import '../id_cards/id_cards_flow_test.dart' show until;

const _win = TargetPlatformVariant({TargetPlatform.windows});

void main() {
  late Directory dir;
  setUpAll(() async => dir = await Directory.systemTemp.createTemp('drop'));
  tearDownAll(() => dir.delete(recursive: true));

  String file(String name, [List<int> bytes = const [1]]) {
    final f = File(p.join(dir.path, name))..writeAsBytesSync(bytes);
    return f.path;
  }

  List<String> titles(List<String> paths) => [for (final d in destinationsFor(DroppedFiles(paths))) d.title];

  test('the chooser offers what fits the dropped files', () {
    final photo = titles([file('photo.jpg')]);
    expect(
      photo,
      containsAll([
        'Add to the Document Studio',
        'Attach to a customer\'s record',
        'Edit the photo',
        'Resize to a size in KB',
        'Batch resize',
        'Passport photo sheet',
        'Format an ID card',
        'Images to PDF',
        'Convert image format',
      ]),
    );
    expect(photo, isNot(contains('Compress the PDF')));

    final pdf = titles([file('aadhaar.pdf')]);
    expect(pdf, containsAll(['Compress the PDF', 'Unlock the PDF', 'PDF to images', 'Format an ID card']));
    expect(pdf, isNot(contains('Edit the photo')));

    expect(titles([file('a.pdf'), file('b.pdf')]), contains('Merge or arrange pages'));
    expect(titles([file('a.jpg'), file('b.jpg')]), isNot(contains('Edit the photo')), reason: 'one photo at a time');

    final folder = Directory(p.join(dir.path, 'Downloads'))..createSync();
    expect(titles([folder.path]), containsAll(['Add to the Document Studio', 'Rename files', 'Organise the folder']));
    expect(titles([folder.path]), isNot(contains('Batch resize')));

    expect(titles([file('backup.sdbackup')]).first, 'Restore this backup');
    expect(DroppedFiles([file('x.jpg'), file('y.pdf'), folder.path]).describe(), '1 photo, 1 PDF, 1 folder');
  });

  testWidgets('a photo dropped on the dashboard goes to the passport photo sheet', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1500, 1000));
    final c = containerOf(t);
    final png = file('passport.png', img.encodePng(img.Image(width: 35, height: 45)));
    t.widget<FileDropZone>(find.byType(FileDropZone).first).onFiles([png]);
    await settle(t);
    expect(find.text('Use 1 photo for…'), findsOneWidget);
    await t.tap(find.text('Passport photo sheet'));
    await until(t, () => c.read(photoSheetProvider).totalCopies > 0);
    expect(c.read(photoSheetProvider).totalCopies, greaterThan(0));
    expect(c.read(routerProvider).routeInformationProvider.value.uri.path, AppSections.photoResizer.path);
    await disposeApp(t);
  });

  testWidgets('a backup file routed to Backup & Restore asks for its password', variant: _win, (t) async {
    await pumpApp(t, size: const Size(1500, 1000));
    final c = containerOf(t);
    c.read(pendingDropProvider.notifier).deliver('backup-restore', [file('old.sdbackup')]);
    c.read(routerProvider).go(AppSections.backup.path);
    await settle(t);
    expect(find.text('Backup password'), findsOneWidget);
    expect(c.read(pendingDropProvider), isNull, reason: 'taken once');
    await t.tap(find.text('Cancel'));
    await settle(t);
    await disposeApp(t);
  });

  testWidgets('drop areas know where they are; the innermost one takes a drop', (t) async {
    final outer = GlobalKey(), inner = GlobalKey();
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: FileDropZone(
              key: outer,
              onFiles: (_) {},
              child: SizedBox(
                width: 400,
                height: 400,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: FileDropZone(key: inner, onFiles: (_) {}, child: const SizedBox(width: 100, height: 100)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(DropZoneRegistry.covers(const Offset(50, 50)), isTrue);
    expect(DropZoneRegistry.covers(const Offset(300, 300)), isTrue);
    expect(DropZoneRegistry.covers(const Offset(700, 500)), isFalse);
    final small = DropZoneRegistry.innermostAt(const Offset(50, 50));
    final big = DropZoneRegistry.innermostAt(const Offset(300, 300));
    expect(small, isNot(big));
    await t.pumpWidget(const SizedBox());
    expect(DropZoneRegistry.covers(const Offset(50, 50)), isFalse, reason: 'unregistered when removed');
  });
}
