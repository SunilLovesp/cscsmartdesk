import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/photo_tools/data/presets_repository.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/batch/batch_controller.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/compressor/compressor_controller.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/editor/photo_editor_controller.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/photo_tools_navigation.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/photo_tools_screen.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/sheet/photo_sheet_controller.dart';
import 'package:cscsmartdesk/services/imaging/crop_math.dart';
import 'package:cscsmartdesk/services/imaging/photo_pipeline.dart';
import 'package:cscsmartdesk/widgets/shell/app_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;

const _win = TargetPlatformVariant({TargetPlatform.windows});

/// Runs real isolate work to completion inside a widget test.
Future<void> until(WidgetTester t, bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 50));
  }
  await settle(t);
}

void main() {
  test('renderEdited keeps edits at full resolution, losslessly', () async {
    final src = img.Image(width: 1000, height: 800)..clear(img.ColorRgb8(10, 120, 200));
    final r = await renderEdited(
      img.encodePng(src),
      const PhotoEdits(
        crop: NormRect(0, 0, 0.5, 0.5),
        targetWidth: 100, // ignored: other tools decide the size
        orientation: PhotoOrientation(quarterTurns: 1),
      ),
    );
    expect((r.encoded.width, r.encoded.height), (400, 500));
    final px = img.decodePng(r.encoded.bytes)!.getPixel(10, 10);
    expect((px.r, px.g, px.b), (10, 120, 200), reason: 'PNG keeps exact colours');
  });

  Future<ProviderContainer> editPhoto(WidgetTester t) async {
    await pumpApp(t, size: const Size(1600, 1200));
    await t.tap(find.descendant(of: find.byType(AppSidebar), matching: find.text(AppSections.photoResizer.label)));
    await settle(t);
    final c = ProviderScope.containerOf(t.element(find.byType(PhotoToolsScreen)));
    final presets = (await t.runAsync(() => c.read(presetsProvider.future)))!;
    final photo = img.Image(width: 900, height: 1200)..clear(img.ColorRgb8(200, 180, 160));
    await t.runAsync(() => c.read(photoEditorProvider.notifier).loadBytes(img.encodePng(photo), 'ramesh.png'));
    c.read(photoEditorProvider.notifier).applyPreset(presets.firstWhere((p) => p.id == 'passport-photo-print'));
    await t.pump(PhotoEditorController.debounce + const Duration(milliseconds: 50));
    await until(t, () => c.read(photoEditorProvider).result?.hasValue ?? false);
    return c;
  }

  Future<void> sendTo(WidgetTester t, String menuItem) async {
    await t.ensureVisible(find.text('Use in…'));
    await t.tap(find.text('Use in…'));
    await settle(t);
    await t.tap(find.widgetWithText(MenuItemButton, menuItem));
    await settle(t);
  }

  testWidgets('editor → Target KB: photo arrives, tab switches, and it survives switching tabs', variant: _win, (
    t,
  ) async {
    final c = await editPhoto(t);
    await sendTo(t, 'Target KB compressor');
    await until(t, () => c.read(compressorProvider).result?.hasValue ?? false);

    expect(c.read(photoToolsTabProvider), PhotoToolsTab.compressor);
    expect(c.read(compressorProvider).name, 'ramesh_edited.png');
    expect(find.text('ramesh_edited.png'), findsOneWidget);

    // Leave and come back: the photo is still there.
    c.read(photoToolsTabProvider.notifier).show(PhotoToolsTab.editor);
    await settle(t);
    c.read(photoToolsTabProvider.notifier).show(PhotoToolsTab.compressor);
    await settle(t);
    expect(find.text('ramesh_edited.png'), findsOneWidget);
    await disposeApp(t);
  });

  testWidgets('editor → batch and → photo sheet', variant: _win, (t) async {
    final c = await editPhoto(t);
    await sendTo(t, 'Batch resize');
    await until(t, () => c.read(batchProvider).items.isNotEmpty);
    expect(c.read(photoToolsTabProvider), PhotoToolsTab.batch);
    expect(find.text('Edited'), findsOneWidget);

    c.read(photoToolsTabProvider.notifier).show(PhotoToolsTab.editor);
    await settle(t);
    await sendTo(t, 'Photo sheet');
    await until(t, () => c.read(photoSheetProvider).entries.isNotEmpty);
    final sheet = c.read(photoSheetProvider);
    expect(c.read(photoToolsTabProvider), PhotoToolsTab.sheet);
    expect((sheet.photoWidthMm.round(), sheet.photoHeightMm.round()), (35, 45), reason: 'size from the preset');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
    await settle(t);
    await disposeApp(t);
  });

  testWidgets('"Use photo from editor" buttons pull the edited photo in', variant: _win, (t) async {
    final c = await editPhoto(t);
    c.read(photoToolsTabProvider.notifier).show(PhotoToolsTab.batch);
    await settle(t);
    await t.tap(find.text('Add photo from editor'));
    await until(t, () => c.read(batchProvider).items.isNotEmpty);
    expect(c.read(batchProvider).items.single.isEdited, isTrue);
    await disposeApp(t);
  });
}
