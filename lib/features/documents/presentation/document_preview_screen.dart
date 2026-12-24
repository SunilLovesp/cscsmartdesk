import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';

import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../services/files/file_service.dart';
import '../../../services/pdf/pdf_service.dart';
import '../../../services/printing/print_service.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/page_scaffold.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/drift_documents_repository.dart';
import '../domain/document_item.dart';
import 'documents_controller.dart';

/// Print-ready PDF bytes for a document (images are wrapped in a page).
final documentPdfProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, id) async {
  final items = await ref.read(documentsListProvider.future);
  final item = items.firstWhere((d) => d.id == id);
  // Opening counts as use ("Recently used").
  await ref.read(documentsRepositoryProvider).markOpened(id);
  final file = ref.read(documentsRepositoryProvider).fileFor(item);
  return ref.read(pdfServiceProvider).pdfForFile(file);
});

class DocumentPreviewScreen extends ConsumerWidget {
  const DocumentPreviewScreen({super.key, required this.documentId});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(documentsListProvider).value?.where((d) => d.id == documentId).firstOrNull;
    final pdf = ref.watch(documentPdfProvider(documentId));
    final settings = ref.watch(settingsControllerProvider);
    final platform = ref.watch(appPlatformProvider);
    final back = IconButton(
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back),
      onPressed: () => context.go(AppRoutes.documents),
    );

    if (item == null && !ref.watch(documentsListProvider).isLoading) {
      return PageScaffold(
        title: 'Document',
        leading: back,
        body: const EmptyState(icon: Icons.search_off, title: 'Document not found'),
      );
    }

    final bytes = pdf.value;
    Future<void> printDialog() async {
      if (bytes == null || item == null) return;
      await ref.read(printServiceProvider).printWithDialog(bytes, jobName: item.displayName);
    }

    return CallbackShortcuts(
      bindings: {
        SingleActivator(LogicalKeyboardKey.keyP, meta: platform.usesMetaModifier, control: !platform.usesMetaModifier):
            printDialog,
        const SingleActivator(LogicalKeyboardKey.escape): () => context.go(AppRoutes.documents),
      },
      child: Focus(
        autofocus: true,
        child: PageScaffold(
          title: item?.displayName ?? 'Document',
          leading: back,
          actions: [
            if (settings.preferredPrinterUrl != null)
              TextButton.icon(
                onPressed: bytes == null || item == null
                    ? null
                    : () => _quickPrint(ref, bytes, item, settings.preferredPrinterUrl!),
                icon: const Icon(Icons.bolt),
                label: Text('Quick print to ${settings.preferredPrinterName ?? 'printer'}'),
              ),
            TextButton.icon(
              onPressed: bytes == null ? null : printDialog,
              icon: const Icon(Icons.print),
              label: Text('Print (${platform.primaryModifierLabel}P)'),
            ),
            TextButton.icon(
              onPressed: bytes == null || item == null ? null : () => _saveCopy(ref, bytes, item),
              icon: const Icon(Icons.save_alt),
              label: const Text('Save as PDF'),
            ),
          ],
          body: pdf.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => EmptyState(icon: Icons.error_outline, title: 'Cannot preview', message: '$e'),
            data: (bytes) => PdfPreview(
              build: (_) async => bytes,
              useActions: false,
              canDebug: false,
              pdfFileName: item?.displayName,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _quickPrint(WidgetRef ref, Uint8List bytes, DocumentItem item, String printerUrl) async {
    try {
      final ok = await ref
          .read(printServiceProvider)
          .printDirect(bytes, printerUrl: printerUrl, jobName: item.displayName);
      if (ok) showAppMessage('Sent to printer');
    } catch (e) {
      showAppMessage('$e', error: true);
    }
  }

  Future<void> _saveCopy(WidgetRef ref, Uint8List bytes, DocumentItem item) async {
    final base = item.displayName.replaceAll(RegExp(r'\.[^.]+$'), '');
    try {
      final saved = await ref
          .read(fileServiceProvider)
          .saveCopy(suggestedName: '$base.pdf', bytes: bytes, mimeType: 'application/pdf');
      if (saved) showAppMessage('Saved');
    } catch (e) {
      showAppMessage('Could not save: $e', error: true);
    }
  }
}
