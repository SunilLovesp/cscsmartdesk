// Runs on a real macOS/Windows build, where image decoding and the printing
// plugin work (they are unavailable in plain widget tests).
import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/editor/photo_editor_controller.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/photo_tools_screen.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/sheet/photo_sheet_controller.dart';
import 'package:cscsmartdesk/features/photo_tools/presentation/widgets/photo_widgets.dart';
import 'package:cscsmartdesk/widgets/shell/app_sidebar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:printing/printing.dart';

import '../test/app_smoke_test.dart' show pumpApp, disposeApp;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester t, bool Function() done, {int seconds = 20}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (!done() && DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  bool decodedIn(Finder scope) => find
      .descendant(of: scope, matching: find.byType(RawImage))
      .evaluate()
      .any((e) => (e.widget as RawImage).image != null);

  testWidgets('editor result thumbnail and photo-sheet PDF preview render', (t) async {
    await pumpApp(t, fakePrinting: false);
    await t.tap(find.descendant(of: find.byType(AppSidebar), matching: find.text(AppSections.photoResizer.label)));
    await t.pumpAndSettle();
    final c = ProviderScope.containerOf(t.element(find.byType(PhotoToolsScreen)));

    final photo = img.Image(width: 800, height: 1000)..clear(img.ColorRgb8(200, 170, 150));
    img.fillCircle(photo, x: 400, y: 400, radius: 200, color: img.ColorRgb8(90, 60, 40));
    await c.read(photoEditorProvider.notifier).loadBytes(img.encodeJpg(photo), 'test.jpg');
    await waitFor(t, () => c.read(photoEditorProvider).result?.hasValue ?? false);
    await waitFor(t, () => decodedIn(find.byType(ResultPanel)), seconds: 10);
    expect(decodedIn(find.byType(ResultPanel)), isTrue, reason: 'result thumbnail should decode');

    final result = c.read(photoEditorProvider).result!.value!;
    c.read(photoSheetProvider.notifier).addPhoto(result.encoded.bytes, 'test.jpg');
    await t.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Photo sheet')));
    await waitFor(t, () => decodedIn(find.byType(PdfPreview)), seconds: 20);
    expect(decodedIn(find.byType(PdfPreview)), isTrue, reason: 'PDF page should rasterise');
    await disposeApp(t);
  });
}
