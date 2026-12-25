import 'package:cscsmartdesk/core/theme/app_theme.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_download.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/downloads_provider.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/widgets/downloads_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the downloads menu opens with downloads in it', (t) async {
    final at = DateTime(2026, 12, 24, 10);
    final list = [
      for (var i = 0; i < 10; i++)
        BrowserDownload(
          id: 'd$i',
          fileName: 'certificate $i.pdf',
          url: Uri.parse('https://x.gov.in/c$i'),
          startedAt: at,
          status: DownloadStatus.done,
          received: 2048,
          savedPath: '/nowhere/certificate $i.pdf',
          studio: StudioResult.added,
          documentId: 'doc$i',
        ),
    ];
    await t.pumpWidget(
      ProviderScope(
        overrides: [allDownloadsProvider.overrideWithValue(list)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: Align(alignment: Alignment.topRight, child: DownloadsButton()),
          ),
        ),
      ),
    );
    await t.tap(find.byTooltip('Downloads'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('certificate 0.pdf'), findsOneWidget);
    expect(find.text('Show all'), findsOneWidget);
    // Only the newest eight are listed; the list scrolls.
    expect(find.text('certificate 8.pdf'), findsNothing);
    await t.drag(find.text('certificate 3.pdf'), const Offset(0, -300));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
