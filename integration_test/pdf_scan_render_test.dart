// Real-app checks: the bundled PDFium (pdfrx) and the macOS scanner bridge.
import 'package:cscsmartdesk/core/navigation/app_sections.dart';
import 'package:cscsmartdesk/features/pdf_tools/presentation/pdf_tools_screen.dart';
import 'package:cscsmartdesk/features/pdf_tools/presentation/pdf_workspace_controller.dart';
import 'package:cscsmartdesk/services/pdf/pdf_compressor.dart';
import 'package:cscsmartdesk/services/pdf/pdf_engine.dart';
import 'package:cscsmartdesk/services/scanner/scanner_service.dart';
import 'package:cscsmartdesk/widgets/shell/app_sidebar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import '../test/app_smoke_test.dart' show pumpApp, disposeApp;

Future<Uint8List> textPdf(String prefix, int pages) {
  final doc = pw.Document();
  for (var i = 0; i < pages; i++) {
    doc.addPage(pw.Page(build: (_) => pw.Text('$prefix${i + 1}')));
  }
  return doc.save();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('bundled PDFium: merge, thumbnails, compress; scanner bridge answers', (t) async {
    await pdfrxFlutterInitialize();
    await pumpApp(t, fakePrinting: false);
    await t.tap(find.descendant(of: find.byType(AppSidebar), matching: find.text(AppSections.pdfTools.label)));
    await t.pumpAndSettle();
    final c = ProviderScope.containerOf(t.element(find.byType(PdfToolsScreen)));
    final ws = c.read(pdfWorkspaceProvider.notifier);
    await ws.addPdf(await textPdf('A', 2), 'a.pdf');
    await ws.addPdf(await textPdf('B', 1), 'b.pdf');
    final end = DateTime.now().add(const Duration(seconds: 20));
    while (c.read(pdfWorkspaceProvider).pages.any((p) => p.thumbnail == null) && DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(c.read(pdfWorkspaceProvider).pages.every((p) => p.thumbnail != null), isTrue);

    ws.move(2, 0);
    final merged = await PdfEngine().open(await ws.buildPdf());
    final texts = [for (final p in merged.pages) ((await p.loadText())?.fullText ?? '').trim()];
    expect(texts, ['B1', 'A1', 'A2']);
    await merged.dispose();

    final compressed = await PdfCompressor(PdfEngine())
        .compress(await ws.buildPdf(), const PdfCompressOptions(dpi: 72, quality: 50));
    expect(compressed.pageCount, 3);

    // The Swift ImageCaptureCore bridge responds (an empty list without a scanner).
    final devices = await c.read(scannerServiceProvider).devices();
    // ignore: avoid_print
    print('SCANNERS FOUND: ${devices.length}');
    expect(
      () => const MethodChannel('cscsmartdesk/scanner').invokeMethod('unknown'),
      throwsA(isA<MissingPluginException>()),
    );

    ws.clear();
    await disposeApp(t);
  });
}
