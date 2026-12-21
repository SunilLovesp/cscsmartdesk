import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/photo_tools/data/presets_repository.dart';
import 'package:cscsmartdesk/features/photo_tools/domain/image_preset.dart';
import 'package:cscsmartdesk/features/photo_tools/domain/output_settings.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/editor/photo_editor_controller.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/photo_tools_screen.dart';
import 'package:cscsmartdesk/widgets/shell/app_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../app_smoke_test.dart' show disposeApp, pumpApp, settle;

const _win = TargetPlatformVariant({TargetPlatform.windows});

void main() {
  group('withOutput', () {
    final verified = ImagePreset(
      id: 'x',
      portal: 'P',
      name: 'Photo',
      width: 3.5,
      height: 4.5,
      unit: SizeUnit.cm,
      maxKb: 50,
      lastVerified: DateTime(2026, 12, 1),
      verifiedBy: 'Admin',
    );

    test('unchanged values keep the verification', () {
      final same = verified.withOutput(OutputSettings.fromPreset(verified));
      expect(same.isVerified, isTrue);
      expect(verified.differsFrom(OutputSettings.fromPreset(verified)), isFalse);
    });

    test('changed values are saved and the old verification is cleared', () {
      final edited = verified.withOutput(OutputSettings.fromPreset(verified).copyWith(maxKb: () => 40, dpi: 200));
      expect(edited.maxKb, 40);
      expect(edited.dpi, 200);
      expect(edited.isVerified, isFalse);
      expect(edited.verifiedBy, isNull);
    });

    test('filling in a placeholder makes it a real preset', () {
      const placeholder = ImagePreset(id: 'p', portal: 'E-Shram', name: 'Photo', placeholder: true);
      final filled = placeholder.withOutput(const OutputSettings(width: 200, height: 230, maxKb: 50));
      expect(filled.placeholder, isFalse);
      expect(filled.widthPx, 200);
    });
  });

  Future<ProviderContainer> openResizer(WidgetTester tester) async {
    await pumpApp(tester, size: const Size(1600, 1400));
    await tester.tap(find.descendant(of: find.byType(AppSidebar), matching: find.text(AppSections.photoResizer.label)));
    await settle(tester);
    final c = ProviderScope.containerOf(tester.element(find.byType(PhotoToolsScreen)));
    await tester.runAsync(() => c.read(presetsProvider.future));
    await settle(tester);
    return c;
  }

  testWidgets('values adjusted in the editor can be saved back to the preset', variant: _win, (tester) async {
    final c = await openResizer(tester);
    final ssc = c.read(presetsProvider).value!.firstWhere((p) => p.id == 'ssc-photo');
    c.read(photoEditorProvider.notifier).applyPreset(ssc);
    await settle(tester);
    expect(find.text('Save to preset'), findsNothing, reason: 'nothing changed yet');

    c.read(photoEditorProvider.notifier).updateOutput(c.read(photoEditorProvider).output.copyWith(maxKb: () => 45));
    await settle(tester);
    await tester.ensureVisible(find.text('Save to preset'));
    await tester.tap(find.text('Save to preset'));
    await settle(tester);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await settle(tester);

    final saved = (await tester.runAsync(() => c.read(presetsRepositoryProvider).watchAll().first))!
        .firstWhere((p) => p.id == 'ssc-photo');
    expect(saved.maxKb, 45);
    expect(find.text('Save to preset'), findsNothing, reason: 'editor now matches the saved preset');
    await disposeApp(tester);
  });

  testWidgets('clicking a preset in the list opens its editor', variant: _win, (tester) async {
    await openResizer(tester);
    await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Presets')));
    await settle(tester);
    await tester.tap(find.text('Edit').first);
    await settle(tester);
    expect(find.text('Edit preset'), findsOneWidget);
    expect(find.text('I checked these values on the official portal today'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    await disposeApp(tester);
  });
}
