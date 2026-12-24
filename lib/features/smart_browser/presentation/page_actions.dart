import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_messenger.dart';
import '../../documents/domain/document_item.dart';
import '../../documents/presentation/documents_controller.dart';
import '../../notifications/presentation/notifications_controller.dart';
import '../domain/internal_pages.dart';
import 'providers/browser_tabs_provider.dart';

final _log = Logger('SmartBrowserPage');

/// The page in front, if it is a web page with its view ready.
PageCommands? _webPage(WidgetRef ref) {
  final tab = ref.read(browserProvider);
  if (internalPageOf(tab.url) != null) return null;
  return ref.read(browserTabsProvider.notifier).pageFor(tab.id);
}

/// Saves the page in front as a PDF in Smart Document Studio (an
/// acknowledgement, a filled form, a status page).
Future<void> savePageAsPdf(WidgetRef ref) async {
  final page = _webPage(ref);
  if (page == null) {
    showAppMessage('Open a web page first.');
    return;
  }
  final tab = ref.read(browserProvider);
  try {
    final bytes = await page.createPdf();
    if (bytes == null || bytes.isEmpty) {
      showAppMessage('This page could not be saved as a PDF.', error: true);
      return;
    }
    final name = '${FileUtils.sanitizeFileName(tab.displayTitle)}.pdf';
    final doc = await ref.read(documentsActionsProvider).importBytes(bytes, name, DocumentSource.browser);
    ref
        .read(notificationsProvider.notifier)
        .push(
          title: 'Saved $name',
          message: 'The page is now a PDF in Smart Document Studio.',
          route: '${AppSections.documentStudio.path}/${doc.id}',
        );
    showAppMessage('Saved "$name" in Smart Document Studio');
  } catch (e, st) {
    _log.warning('Saving the page as PDF failed', e, st);
    showAppMessage('The page could not be saved as a PDF.', error: true);
  }
}

/// Opens the system print dialog for the page in front.
Future<void> printPage(WidgetRef ref) async {
  final page = _webPage(ref);
  if (page == null) {
    showAppMessage('Open a web page first.');
    return;
  }
  try {
    await page.printPage();
  } catch (e, st) {
    _log.warning('Printing the page failed', e, st);
    showAppMessage('The page could not be printed.', error: true);
  }
}
