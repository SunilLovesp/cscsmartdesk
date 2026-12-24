import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../services/files/file_service.dart';
import '../../../services/pdf/pdf_engine.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/pdf_password_dialog.dart';
import '../../documents/domain/document_item.dart';
import '../../documents/presentation/documents_controller.dart';
import '../../documents/presentation/widgets/file_drop_zone.dart';

/// Opens a password-protected PDF and saves an unprotected copy.
class UnlockTab extends ConsumerStatefulWidget {
  const UnlockTab({super.key});

  @override
  ConsumerState<UnlockTab> createState() => _UnlockTabState();
}

class _UnlockTabState extends ConsumerState<UnlockTab> {
  bool _busy = false;

  Future<void> _unlock(String path, {required bool toStudio}) async {
    final engine = ref.read(pdfEngineProvider);
    final bytes = await File(path).readAsBytes();
    final name = p.basename(path);
    setState(() => _busy = true);
    try {
      String? password;
      var neededPassword = false;
      while (true) {
        try {
          final doc = await engine.open(bytes, name: name, password: password);
          final unlocked = await doc.encodePdf(removeSecurity: true);
          await doc.dispose();
          final outName = '${p.basenameWithoutExtension(name)}_unlocked.pdf';
          if (toStudio) {
            await ref.read(documentsActionsProvider).importBytes(unlocked, outName, DocumentSource.photoTools);
            showAppMessage('Unlocked copy added to Document Studio');
          } else if (await ref
              .read(fileServiceProvider)
              .saveCopy(suggestedName: outName, bytes: unlocked, mimeType: 'application/pdf')) {
            showAppMessage(
              neededPassword
                  ? 'Saved an unlocked copy'
                  : 'This PDF had no open password; saved a copy without restrictions',
            );
          }
          return;
        } on PdfPasswordRequired catch (e) {
          neededPassword = true;
          if (!mounted) return;
          password = await askPdfPassword(context, name, wrong: e.wrongPassword);
          if (password == null) return;
        }
      }
    } catch (e) {
      showAppMessage('$e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _pick() async =>
      (await ref.read(fileServiceProvider).pickImportableFiles()).where(FileUtils.isPdf).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: AppCard(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: FileDropZone(
            dropId: 'pdf-unlock',
            label: 'Drop a protected PDF',
            onFiles: (paths) async {
              final pdf = paths.where(FileUtils.isPdf).firstOrNull;
              if (pdf != null) await _unlock(pdf, toStudio: false);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Remove a PDF password', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Opens a password-protected PDF (such as e-Aadhaar) with its password and saves a copy that opens '
                  'without one, ready for printing or uploading. Use only on documents you are entitled to open.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: _busy
                          ? null
                          : () async {
                              final path = await _pick();
                              if (path != null) await _unlock(path, toStudio: false);
                            },
                      icon: const Icon(Icons.lock_open, size: 18),
                      label: const Text('Choose PDF and save unlocked copy'),
                    ),
                    OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () async {
                              final path = await _pick();
                              if (path != null) await _unlock(path, toStudio: true);
                            },
                      child: const Text('Unlock into Document Studio'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: context.appColors.infoContainer, borderRadius: AppRadius.mdAll),
                  child: Text(
                    'The password is used only on this computer and is not saved. Adding a password to a PDF is not '
                    'supported yet. Every PDF tool here also accepts protected PDFs directly and asks for the password.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
