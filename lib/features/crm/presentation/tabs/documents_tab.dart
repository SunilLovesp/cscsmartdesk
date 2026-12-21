import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../services/files/file_service.dart';
import '../../../../utils/file_utils.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../../widgets/empty_state.dart';
import '../../../../widgets/ui_bits.dart';
import '../../../customers/data/customer_repository.dart';
import '../../../customers/presentation/customer_privacy.dart';
import '../../../documents/presentation/widgets/file_drop_zone.dart';
import '../../domain/crm_models.dart';
import '../crm_dialogs.dart';
import '../crm_providers.dart';

/// Documents kept for the customer, encrypted inside the app.
class DocumentsTab extends ConsumerWidget {
  const DocumentsTab({super.key, required this.customerId});
  final String customerId;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final paths = await ref.read(fileServiceProvider).pickImportableFiles();
    if (paths.isEmpty || !context.mounted) return;
    await showAttachFiles(context, customerId: customerId, paths: paths);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final files = ref.watch(customerFilesProvider(customerId));
    return FileDropZone(
      label: 'Drop to keep for this customer (encrypted)',
      onFiles: (paths) => showAttachFiles(context, customerId: customerId, paths: paths),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Icon(Icons.lock_outline, size: 16, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Encrypted on this computer. Drag PDFs or images here, or add them.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _pick(context, ref),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add documents'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: files.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (list) => list.isEmpty
                  ? const EmptyState(
                      icon: Icons.folder_open_outlined,
                      title: 'No documents kept',
                      message:
                          'Keep the copies a customer\'s applications need, so they do not have to bring them again.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 2),
                      itemBuilder: (context, i) => _FileTile(file: list[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FileTile extends ConsumerWidget {
  const _FileTile({required this.file});
  final CustomerFile file;

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final ok = await ref
        .read(customerPrivacyProvider.notifier)
        .confirmSensitive(
          context,
          title: 'Save a copy outside the app?',
          message:
              'The copy will not be encrypted. Save it only where the customer\'s data will be safe, and delete it '
              'when done. This is recorded in the access log.',
          action: 'Choose where to save',
          destructive: false,
        );
    if (!ok) return;
    try {
      final bytes = await ref.read(crmRepositoryProvider).readFile(file);
      final saved = await ref.read(fileServiceProvider).saveCopy(suggestedName: file.fileName, bytes: bytes);
      if (saved) {
        await ref.read(crmRepositoryProvider).recordExport(file);
        showAppMessage('Saved a copy of ${file.fileName}');
      }
    } on AppException catch (e) {
      showAppMessage(e.message);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await ref
        .read(customerPrivacyProvider.notifier)
        .confirmSensitive(
          context,
          title: 'Delete ${file.title.isEmpty ? file.fileName : file.title}?',
          message: 'The encrypted copy is deleted from this computer.',
          action: 'Delete',
        );
    if (!ok) return;
    await ref.read(crmRepositoryProvider).deleteFile(file);
    showAppMessage('Document deleted');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = MaterialLocalizations.of(context);
    return ListTile(
      leading: IconBadge(switch (file.kind) {
        CustomerFileKind.pdf => Icons.picture_as_pdf_outlined,
        CustomerFileKind.image => Icons.image_outlined,
        CustomerFileKind.other => Icons.insert_drive_file_outlined,
      }, size: 36),
      title: Text(file.title.isEmpty ? file.fileName : file.title),
      subtitle: Text(
        [
          if (file.title.isNotEmpty) file.fileName,
          FileUtils.formatBytes(file.sizeBytes),
          'added ${loc.formatMediumDate(file.addedAt)}',
          if (file.expiresAt != null) 'kept until ${loc.formatMediumDate(file.expiresAt!)}',
        ].join(' · '),
      ),
      onTap: () => showCustomerFilePreview(context, file),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'View',
            onPressed: () => showCustomerFilePreview(context, file),
            icon: const Icon(Icons.visibility_outlined, size: 20),
          ),
          IconButton(
            tooltip: 'Save a copy…',
            onPressed: () => _export(context, ref),
            icon: const Icon(Icons.download_outlined, size: 20),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () => _delete(context, ref),
            icon: const Icon(Icons.delete_outline, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Decrypts and shows a document in the app (never written to disk).
Future<void> showCustomerFilePreview(BuildContext context, CustomerFile file) =>
    showDialog<void>(context: context, builder: (_) => _PreviewDialog(file));

class _PreviewDialog extends ConsumerStatefulWidget {
  const _PreviewDialog(this.file);
  final CustomerFile file;

  @override
  ConsumerState<_PreviewDialog> createState() => _PreviewDialogState();
}

class _PreviewDialogState extends ConsumerState<_PreviewDialog> {
  late final Future<Uint8List> _bytes = ref.read(crmRepositoryProvider).readFile(widget.file);

  CustomerFile get file => widget.file;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      child: SizedBox(
        width: size.width * 0.8,
        height: size.height * 0.85,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(file.title.isEmpty ? file.fileName : file.title),
              subtitle: Text(file.fileName),
              trailing: IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<Uint8List>(
                future: _bytes,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(
                      child: Text(snap.error is AppException ? (snap.error! as AppException).message : '${snap.error}'),
                    );
                  }
                  final bytes = snap.data;
                  if (bytes == null) return const Center(child: CircularProgressIndicator());
                  return switch (file.kind) {
                    CustomerFileKind.pdf => PdfViewer.data(bytes, sourceName: 'customer-file-${file.id}'),
                    CustomerFileKind.image => InteractiveViewer(
                      maxScale: 6,
                      child: Center(
                        child: Image.memory(
                          bytes,
                          errorBuilder: (_, _, _) => const Text('This image format cannot be shown here.'),
                        ),
                      ),
                    ),
                    CustomerFileKind.other => const Center(child: Text('No preview for this file type.')),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
