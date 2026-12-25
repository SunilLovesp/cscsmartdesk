import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../services/files/file_service.dart';
import '../../../../services/imaging/subject_segmenter.dart';
import '../../../../services/imaging/target_size_encoder.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../../widgets/empty_state.dart';
import '../../../../widgets/ui_bits.dart';
import '../../../documents/domain/document_item.dart';
import '../../../documents/presentation/documents_controller.dart';
import '../../../documents/presentation/widgets/file_drop_zone.dart';
import '../widgets/photo_widgets.dart';
import '../widgets/use_edited_photo_button.dart';
import 'batch_controller.dart';

/// Applies one preset (or custom settings) to many photos. Each photo is
/// cropped automatically to the preset's aspect ratio and crop position.
class BatchTab extends ConsumerWidget {
  const BatchTab({super.key});

  static void _add(WidgetRef ref, Iterable<String> paths) {
    final skipped = ref.read(batchProvider.notifier).addPaths(paths);
    if (skipped > 0) showAppMessage('Skipped $skipped non-image file${skipped == 1 ? '' : 's'}');
  }

  static Future<void> _saveToFolder(BatchState s) async {
    final uri = await FilePicker.pickDirectory(dialogTitle: 'Choose a folder for the resized photos');
    if (uri == null) return;
    final dir = uri.toFilePath();
    var saved = 0;
    for (final i in s.finished) {
      final name = s.outputName(i);
      var target = File(p.join(dir, name));
      for (var n = 2; await target.exists(); n++) {
        target = File(p.join(dir, '${p.basenameWithoutExtension(name)} ($n).${s.settings.format.extension}'));
      }
      await target.writeAsBytes(i.result!.encoded.bytes);
      saved++;
    }
    showAppMessage('Saved $saved file${saved == 1 ? '' : 's'} to $dir');
  }

  static Future<void> _addToStudio(WidgetRef ref, BatchState s) async {
    final actions = ref.read(documentsActionsProvider);
    for (final i in s.finished) {
      await actions.importBytes(i.result!.encoded.bytes, s.outputName(i), DocumentSource.photoTools);
    }
    showAppMessage('Added ${s.finished.length} files to Document Studio');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(batchProvider);
    final c = ref.read(batchProvider.notifier);
    final done = s.count(BatchItemState.done);
    final failed = s.count(BatchItemState.failed);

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
                Text('Batch resize', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Every photo gets the same settings and is cropped automatically. '
                  'For careful framing, edit a photo first and add it with "Add photo from editor".',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                PresetPicker(value: s.preset, onChanged: c.setPreset),
                if (s.preset != null) ...[const SizedBox(height: AppSpacing.sm), PresetProvenance(s.preset!)],
                const SizedBox(height: AppSpacing.lg),
                OutputSettingsForm(value: s.settings, onChanged: c.setSettings),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Replace backgrounds'),
                  subtitle: Text(
                    ref.watch(subjectSegmenterProvider).isAvailable
                        ? 'Smart (AI) finds each person; plain walls work best'
                        : 'Works best with a plain wall or sheet behind the person',
                  ),
                  value: s.replaceBackground,
                  onChanged: c.setReplaceBackground,
                ),
                ColorSwatchPicker(value: s.background, onChanged: c.setBackground),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: AppCard(
            padding: EdgeInsets.zero,
            child: FileDropZone(
              dropId: 'batch',
              label: 'Drop photos to add them',
              onFiles: (paths) => _add(ref, paths),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 220,
                          child: Text(
                            s.items.isEmpty
                                ? 'No photos added'
                                : '${s.items.length} photos · $done done${failed > 0 ? ' · $failed need attention' : ''}',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        UseEditedPhotoButton(
                          label: 'Add photo from editor',
                          onPhoto: (photo) {
                            c.addBytes(photo.bytes, photo.name);
                            showAppMessage('Added ${photo.name} to the batch');
                          },
                        ),
                        OutlinedButton.icon(
                          onPressed: s.running
                              ? null
                              : () async => _add(ref, await ref.read(fileServiceProvider).pickImportableFiles()),
                          icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                          label: const Text('Add photos'),
                        ),
                        FilledButton.icon(
                          onPressed: s.running || s.items.isEmpty
                              ? null
                              : () {
                                  if (s.settings.validationError != null) {
                                    showAppMessage(s.settings.validationError!, error: true);
                                  } else {
                                    c.processAll();
                                  }
                                },
                          icon: s.running
                              ? const SizedBox.square(
                                  dimension: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.play_arrow, size: 18),
                          label: Text(s.running ? 'Processing…' : 'Process all'),
                        ),
                      ],
                    ),
                  ),
                  if (s.running) LinearProgressIndicator(value: s.items.isEmpty ? 0 : (done + failed) / s.items.length),
                  const Divider(),
                  Expanded(
                    child: s.items.isEmpty
                        ? const EmptyState(
                            icon: Icons.photo_library_outlined,
                            title: 'Drop photos here',
                            message: 'Add several photos to resize them all to the same specification.',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            itemCount: s.items.length,
                            itemBuilder: (context, i) =>
                                _ItemTile(item: s.items[i], onRemove: s.running ? null : () => c.remove(s.items[i].id)),
                          ),
                  ),
                  if (s.finished.isNotEmpty && !s.running) ...[
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              failed > 0 ? 'Files that missed a limit are saved too; check them before uploading.' : '',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _addToStudio(ref, s),
                            icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
                            label: const Text('Add to Document Studio'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          FilledButton.icon(
                            onPressed: () => _saveToFolder(s),
                            icon: const Icon(Icons.drive_folder_upload_outlined, size: 18),
                            label: const Text('Save all to folder…'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.onRemove});
  final BatchItem item;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final r = item.result?.encoded;
    final c = context.appColors;
    final (Widget leading, Widget status) = switch (item.state) {
      BatchItemState.waiting => (const Icon(Icons.schedule), const StatusPill('Waiting')),
      BatchItemState.working => (
        const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
        const StatusPill('Working', tone: PillTone.info),
      ),
      BatchItemState.done => (
        Icon(Icons.check_circle, color: c.success),
        const StatusPill('Done', tone: PillTone.success),
      ),
      BatchItemState.failed => (
        Icon(Icons.error_outline, color: c.danger),
        const StatusPill('Check', tone: PillTone.danger),
      ),
    };
    return ListTile(
      leading: r == null
          ? leading
          : ClipRRect(
              borderRadius: AppRadius.smAll,
              child: Image.memory(r.bytes, width: 40, height: 40, fit: BoxFit.cover),
            ),
      title: Row(
        children: [
          Flexible(child: Text(item.name, overflow: TextOverflow.ellipsis)),
          if (item.isEdited) ...[
            const SizedBox(width: AppSpacing.sm),
            const StatusPill('Edited', tone: PillTone.info, compact: true),
          ],
        ],
      ),
      subtitle: Text(
        item.error ?? (r == null ? '' : '${formatKb(r.bytes.length)} · ${r.width}×${r.height} px'),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          status,
          if (onRemove != null)
            IconButton(tooltip: 'Remove', onPressed: onRemove, icon: const Icon(Icons.close, size: 18)),
        ],
      ),
    );
  }
}
