import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../services/files/file_service.dart';
import '../../../../services/imaging/signature_cleaner.dart';
import '../../../../services/imaging/target_size_encoder.dart';
import '../../../../utils/file_utils.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../../widgets/empty_state.dart';
import '../../../documents/data/drift_documents_repository.dart';
import '../../../documents/domain/document_item.dart';
import '../../../documents/presentation/documents_controller.dart';
import '../../../documents/presentation/widgets/file_drop_zone.dart';
import '../../domain/image_preset.dart';
import '../editor/photo_editor_tab.dart' show chooseStudioImage;
import '../widgets/photo_widgets.dart';
import 'signature_controller.dart';

/// Signature cleaner: photo of a signature on paper → clean ink, cropped
/// and sized for the portal.
class SignatureTab extends ConsumerWidget {
  const SignatureTab({super.key});

  static Future<void> _pick(WidgetRef ref) async {
    try {
      final paths = await ref.read(fileServiceProvider).pickImportableFiles();
      final image = paths.where(FileUtils.isImage).firstOrNull;
      if (image != null) {
        await ref.read(signatureProvider.notifier).loadPath(image);
      } else if (paths.isNotEmpty) {
        showAppMessage('Choose a photo of the signature (JPG, PNG…)', error: true);
      }
    } catch (e) {
      showAppMessage('$e', error: true);
    }
  }

  static Future<void> _fromStudio(BuildContext context, WidgetRef ref) async {
    final doc = await chooseStudioImage(context, ref);
    if (doc == null) return;
    final bytes = await ref.read(documentsRepositoryProvider).fileFor(doc).readAsBytes();
    ref.read(signatureProvider.notifier).loadBytes(bytes, doc.displayName);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(signatureProvider);
    final c = ref.read(signatureProvider.notifier);
    final bytes = s.result?.value?.encoded.bytes;

    final settingsPanel = AppCard(
      padding: EdgeInsets.zero,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Signature cleaner', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Photograph the signature on white paper, in good light. Shadows, paper colour and dust are '
            'removed and the signature is cropped close.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          PresetPicker(
            value: s.preset,
            onChanged: c.applyPreset,
            kinds: const {PresetKind.signature, PresetKind.thumbImpression},
          ),
          if (s.preset != null) ...[const SizedBox(height: AppSpacing.sm), PresetProvenance(s.preset!)],
          const SizedBox(height: AppSpacing.lg),
          Text('INK', style: theme.textTheme.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<InkColour>(
            segments: [for (final ink in InkColour.values) ButtonSegment(value: ink, label: Text(ink.label))],
            selected: {s.ink},
            onSelectionChanged: (v) => c.setInk(v.first),
            showSelectedIcon: false,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Icon(Icons.line_weight, size: 18),
              const SizedBox(width: AppSpacing.sm),
              const Text('Strength'),
              Expanded(
                child: Slider(value: s.strength, onChanged: c.setStrength, label: '${(s.strength * 100).round()}'),
              ),
            ],
          ),
          Text(
            'Raise it if thin strokes are missing; lower it if paper marks or shadow remain.',
            style: theme.textTheme.bodySmall,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Transparent background'),
            subtitle: const Text('Saves as PNG. Most portals want white (JPG).'),
            value: s.transparent,
            onChanged: c.setTransparent,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('OUTPUT', style: theme.textTheme.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          OutputSettingsForm(value: s.settings, onChanged: c.updateSettings, showAspectHint: false),
          Text(
            'With a width and height, the signature is fitted inside without stretching. '
            'Leave them empty to keep the cleaned size.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );

    final resultArea = AppCard(
      padding: EdgeInsets.zero,
      child: FileDropZone(
        dropId: 'signature',
        label: 'Drop a signature photo',
        onFiles: (paths) async {
          final image = paths.where(FileUtils.isImage).firstOrNull;
          if (image == null) return showAppMessage('Drop an image file (JPG, PNG…)', error: true);
          try {
            await c.loadPath(image);
          } catch (e) {
            showAppMessage('$e', error: true);
          }
        },
        child: s.source == null
            ? EmptyState(
                icon: Icons.draw_outlined,
                title: 'Open a photo of a signature',
                message: 'Drag it here, or choose one. Nothing leaves this computer.',
                action: Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _pick(ref),
                      icon: const Icon(Icons.folder_open, size: 18),
                      label: const Text('Choose photo'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _fromStudio(context, ref),
                      icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
                      label: const Text('From Document Studio'),
                    ),
                  ],
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(s.name ?? '', style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _pick(ref),
                        icon: const Icon(Icons.swap_horiz, size: 18),
                        label: const Text('Change photo'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('BEFORE', style: theme.textTheme.labelSmall),
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(height: 180, child: Image.memory(s.source!, fit: BoxFit.contain, gaplessPlayback: true)),
                  const SizedBox(height: AppSpacing.md),
                  Text('AFTER', style: theme.textTheme.labelSmall),
                  ResultPanel(
                    result: s.result,
                    previewHeight: 200,
                    actions: [
                      if (bytes != null) ...[
                        FilledButton.icon(
                          onPressed: () async {
                            final saved = await ref
                                .read(fileServiceProvider)
                                .saveCopy(
                                  suggestedName: s.outputName,
                                  bytes: bytes,
                                  mimeType: s.effectiveSettings.format.mimeType,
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
                ],
              ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: resultArea),
        const SizedBox(width: AppSpacing.lg),
        SizedBox(width: 372, child: settingsPanel),
      ],
    );
  }
}
