import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../services/files/file_service.dart';
import '../../../../services/imaging/target_size_encoder.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../../widgets/empty_state.dart';
import '../../../documents/domain/document_item.dart';
import '../../../documents/presentation/documents_controller.dart';
import '../../../documents/presentation/widgets/file_drop_zone.dart';
import '../widgets/photo_widgets.dart';
import '../widgets/use_edited_photo_button.dart';
import 'compressor_controller.dart';

/// Squeezes an image under a size limit: quality first, then (if allowed)
/// dimensions. Reports what was achieved, never promising an exact size.
class CompressorTab extends ConsumerWidget {
  const CompressorTab({super.key});

  Future<void> _pick(WidgetRef ref) async {
    final paths = await ref.read(fileServiceProvider).pickImportableFiles();
    if (paths.isEmpty) return;
    try {
      await ref.read(compressorProvider.notifier).loadPath(paths.first);
    } catch (e) {
      showAppMessage('$e', error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(compressorProvider);
    final c = ref.read(compressorProvider.notifier);
    final bytes = s.result?.value?.encoded.bytes;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 372,
          child: AppCard(
            padding: EdgeInsets.zero,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text('Target KB compressor', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Set a target or a maximum. Quality is lowered first; dimensions only if you allow it. '
                  'An exact size is usually impossible, so the closest result under the target is used.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: () => _pick(ref),
                  icon: const Icon(Icons.folder_open, size: 18),
                  label: Text(s.name == null ? 'Choose image' : 'Change image'),
                ),
                const SizedBox(height: AppSpacing.sm),
                UseEditedPhotoButton(onPhoto: (photo) => c.loadBytes(photo.bytes, photo.name)),
                if (s.name != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(s.name!, style: theme.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final kb in [10, 20, 50, 100, 200, 500])
                      ChoiceChip(
                        label: Text('$kb KB'),
                        selected: s.settings.targetKb == kb,
                        onSelected: (_) => c.update(s.settings.copyWith(targetKb: () => kb.toDouble())),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                OutputSettingsForm(value: s.settings, onChanged: c.update),
                Text(
                  'Leave width and height empty to keep the original size. With only one, the other follows the aspect ratio.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: AppCard(
            padding: EdgeInsets.zero,
            child: FileDropZone(
              dropId: 'compressor',
              label: 'Drop an image to compress',
              onFiles: (paths) async {
                try {
                  await c.loadPath(paths.first);
                } catch (e) {
                  showAppMessage('$e', error: true);
                }
              },
              child: s.source == null
                  ? const EmptyState(
                      icon: Icons.compress,
                      title: 'Drop an image here',
                      message: 'You will see the original and final size, dimensions and a preview.',
                    )
                  : SingleChildScrollView(
                      child: ResultPanel(
                        result: s.result,
                        previewHeight: 380,
                        actions: [
                          if (bytes != null) ...[
                            FilledButton.icon(
                              onPressed: () async {
                                final saved = await ref
                                    .read(fileServiceProvider)
                                    .saveCopy(
                                      suggestedName: s.outputName,
                                      bytes: bytes,
                                      mimeType: s.settings.format.mimeType,
                                    );
                                if (saved) showAppMessage('Saved ${s.outputName} (${formatKb(bytes.length)})');
                              },
                              icon: const Icon(Icons.save_alt, size: 18),
                              label: const Text('Save as…'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                await ref
                                    .read(documentsActionsProvider)
                                    .importBytes(bytes, s.outputName, DocumentSource.photoTools);
                                showAppMessage('Added to Document Studio');
                              },
                              icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
                              label: const Text('Add to Document Studio'),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
