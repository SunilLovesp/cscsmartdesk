import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../services/files/file_service.dart';
import '../../../../services/imaging/background_remover.dart';
import '../../../../services/imaging/face_finder.dart';
import '../../../../services/imaging/face_geometry.dart';
import '../../../../services/imaging/subject_segmenter.dart';
import '../../../../utils/file_utils.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../../widgets/empty_state.dart';
import '../../../documents/domain/document_item.dart';
import '../../../documents/presentation/documents_controller.dart';
import '../../../documents/presentation/widgets/file_drop_zone.dart';
import '../../domain/image_preset.dart';
import '../batch/batch_controller.dart';
import '../compressor/compressor_controller.dart';
import '../photo_tools_navigation.dart';
import '../presets/save_preset_actions.dart';
import '../sheet/photo_sheet_controller.dart';
import '../widgets/crop_canvas.dart';
import '../widgets/photo_widgets.dart';
import 'photo_editor_controller.dart';

/// Single-photo editor: crop, rotate, adjust, background, resize, compress.
class PhotoEditorTab extends ConsumerWidget {
  const PhotoEditorTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _CanvasArea()),
        SizedBox(width: AppSpacing.lg),
        SizedBox(width: 372, child: _SettingsPanel()),
      ],
    );
  }
}

Future<void> pickPhotoInto(WidgetRef ref) async {
  try {
    final paths = await ref.read(fileServiceProvider).pickImportableFiles();
    final image = paths.where(FileUtils.isImage).firstOrNull;
    if (image != null) {
      await ref.read(photoEditorProvider.notifier).loadPath(image);
    } else if (paths.isNotEmpty) {
      showAppMessage('Choose an image file (JPG, PNG…). PDFs are handled in PDF Tools.', error: true);
    }
  } catch (e) {
    showAppMessage('$e', error: true);
  }
}

class _CanvasArea extends ConsumerWidget {
  const _CanvasArea();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(photoEditorProvider);
    final c = ref.read(photoEditorProvider.notifier);
    final theme = Theme.of(context);
    final preview = s.preview;

    Future<void> drop(List<String> paths) async {
      final image = paths.where(FileUtils.isImage).firstOrNull;
      if (image == null) return showAppMessage('Drop an image file (JPG, PNG…)', error: true);
      await c.loadPath(image);
    }

    final canvas = AppCard(
      padding: EdgeInsets.zero,
      child: FileDropZone(
        dropId: 'photo-editor',
        label: 'Drop a photo to edit',
        onFiles: drop,
        child: preview == null
            ? (s.loading
                  ? const Center(child: CircularProgressIndicator())
                  : EmptyState(
                      icon: Icons.add_photo_alternate_outlined,
                      title: 'Open a photo or signature',
                      message: s.loadError ?? 'Drag an image here, or choose one. Nothing leaves this computer.',
                      action: Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          FilledButton.icon(
                            onPressed: () => pickPhotoInto(ref),
                            icon: const Icon(Icons.folder_open, size: 18),
                            label: const Text('Choose image'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _pickFromStudio(context, ref),
                            icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
                            label: const Text('From Document Studio'),
                          ),
                        ],
                      ),
                    ))
            : Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: CropCanvas(
                  image: preview.png,
                  imageWidth: preview.fullWidth,
                  imageHeight: preview.fullHeight,
                  crop: s.crop,
                  aspect: s.output.aspect,
                  faceGuide: s.preset?.kind == PresetKind.photo,
                  brightness: s.brightness,
                  contrast: s.contrast,
                  onCropChanged: c.setCrop,
                ),
              ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.hasImage) ...[
          Row(
            children: [
              Expanded(
                child: Text(s.fileName ?? '', style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
              ),
              if (s.loading) const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
              IconButton(tooltip: 'Rotate left', onPressed: () => c.rotate(-1), icon: const Icon(Icons.rotate_left)),
              IconButton(tooltip: 'Rotate right', onPressed: () => c.rotate(1), icon: const Icon(Icons.rotate_right)),
              IconButton(tooltip: 'Flip horizontally', onPressed: c.flip, icon: const Icon(Icons.flip)),
              IconButton(tooltip: 'Reset crop', onPressed: c.resetCrop, icon: const Icon(Icons.crop_free)),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () => pickPhotoInto(ref),
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: const Text('Change photo'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Expanded(child: canvas),
        if (s.hasImage) ...[
          const SizedBox(height: AppSpacing.sm),
          _StraightenSlider(value: s.orientation.fineRotation, onChanged: c.setFineRotation),
          Text(
            s.preset?.kind == PresetKind.photo
                ? 'Drag the frame to position the face inside the oval. Corners resize it.'
                : 'Drag the frame to move it; drag corners to resize.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: EdgeInsets.zero,
            child: ResultPanel(
              result: s.result,
              horizontal: true,
              previewHeight: 150,
              actions: _resultActions(context, ref, s),
            ),
          ),
        ],
      ],
    );
  }

  static List<Widget> _resultActions(BuildContext context, WidgetRef ref, PhotoEditorState s) {
    final bytes = s.result?.value?.encoded.bytes;
    if (bytes == null) return const [];

    /// Hands the edited photo (full quality) to another tab and switches to it.
    Future<void> send(PhotoToolsTab tab, void Function(EditedPhoto photo) deliver, String done) async {
      try {
        final photo = await ref.read(photoEditorProvider.notifier).exportEdited();
        if (photo == null) return;
        deliver(photo);
        ref.read(photoToolsTabProvider.notifier).show(tab);
        showAppMessage(done);
      } catch (e) {
        showAppMessage('Could not prepare the edited photo: $e', error: true);
      }
    }

    final busy = s.exporting;
    return [
      FilledButton.icon(
        onPressed: () async {
          final saved = await ref
              .read(fileServiceProvider)
              .saveCopy(suggestedName: s.outputName, bytes: bytes, mimeType: s.output.format.mimeType);
          if (saved) showAppMessage('Saved ${s.outputName}');
        },
        icon: const Icon(Icons.save_alt, size: 18),
        label: const Text('Save as…'),
      ),
      OutlinedButton.icon(
        onPressed: () async {
          await ref.read(documentsActionsProvider).importBytes(bytes, s.outputName, DocumentSource.photoTools);
          showAppMessage('Added to Document Studio');
        },
        icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
        label: const Text('Add to Document Studio'),
      ),
      MenuAnchor(
        menuChildren: [
          MenuItemButton(
            leadingIcon: const Icon(Icons.compress, size: 18),
            onPressed: () => send(
              PhotoToolsTab.compressor,
              (photo) => ref.read(compressorProvider.notifier).loadBytes(photo.bytes, photo.name),
              'Edited photo sent to Target KB',
            ),
            child: const Text('Target KB compressor'),
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.photo_library_outlined, size: 18),
            onPressed: () => send(
              PhotoToolsTab.batch,
              (photo) => ref.read(batchProvider.notifier).addBytes(photo.bytes, photo.name),
              'Edited photo added to the batch',
            ),
            child: const Text('Batch resize'),
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.grid_view, size: 18),
            onPressed: () => send(
              PhotoToolsTab.sheet,
              (photo) => ref.read(photoSheetProvider.notifier).addPhoto(photo.bytes, photo.name, sizeMm: photo.sizeMm),
              'Edited photo added to the photo sheet',
            ),
            child: const Text('Photo sheet'),
          ),
        ],
        builder: (context, menu, _) => OutlinedButton.icon(
          onPressed: busy ? null : () => menu.isOpen ? menu.close() : menu.open(),
          icon: busy
              ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.send_outlined, size: 18),
          label: const Text('Use in…'),
        ),
      ),
    ];
  }

  static Future<void> _pickFromStudio(BuildContext context, WidgetRef ref) async {
    final picked = await chooseStudioImage(context, ref);
    if (picked != null) await ref.read(photoEditorProvider.notifier).loadDocument(picked.id);
  }
}

/// Lets the operator pick an image from the Document Studio.
Future<DocumentItem?> chooseStudioImage(BuildContext context, WidgetRef ref) async {
  final docs = (await ref.read(documentsListProvider.future)).where((d) => d.isImage).toList();
  if (!context.mounted) return null;
  if (docs.isEmpty) {
    showAppMessage('There are no images in the Document Studio yet.');
    return null;
  }
  return showDialog<DocumentItem>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Choose an image'),
      children: [
        SizedBox(
          width: 420,
          height: 360,
          child: ListView(
            children: [
              for (final d in docs)
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: Text(d.displayName, overflow: TextOverflow.ellipsis),
                  subtitle: Text(FileUtils.formatBytes(d.sizeBytes)),
                  onTap: () => Navigator.pop(context, d),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _StraightenSlider extends StatefulWidget {
  const _StraightenSlider({required this.value, required this.onChanged});
  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<_StraightenSlider> createState() => _StraightenSliderState();
}

class _StraightenSliderState extends State<_StraightenSlider> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final v = _dragging ?? widget.value;
    return Row(
      children: [
        const Icon(Icons.straighten, size: 18),
        const SizedBox(width: AppSpacing.sm),
        Text('Straighten', style: Theme.of(context).textTheme.bodySmall),
        Expanded(
          child: Slider(
            value: v,
            min: -15,
            max: 15,
            divisions: 60,
            label: '${v.toStringAsFixed(1)}°',
            onChanged: (x) => setState(() => _dragging = x),
            onChangeEnd: (x) {
              setState(() => _dragging = null);
              widget.onChanged(x);
            },
          ),
        ),
        SizedBox(width: 44, child: Text('${v.toStringAsFixed(1)}°', textAlign: TextAlign.end)),
      ],
    );
  }
}

/// "Make exam-ready" and the checklist for the photo as it is now.
class _ExamReadyCard extends ConsumerWidget {
  const _ExamReadyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(photoEditorProvider);
    final c = ref.read(photoEditorProvider.notifier);
    final available = ref.watch(faceFinderProvider).isAvailable;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final checks = s.examChecks;
    final rule = s.headRule;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Tooltip(
          message: available
              ? 'Finds the face, straightens it, makes the background plain and sizes the head '
                    '(${(rule.min * 100).round()}–${(rule.max * 100).round()}% of the height)'
              : 'Face finding is not available on this computer',
          child: FilledButton.tonalIcon(
            onPressed: available && !s.examBusy ? c.makeExamReady : null,
            icon: s.examBusy
                ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.auto_fix_high, size: 18),
            label: Text(s.examBusy ? 'Finding the face…' : 'Make exam-ready'),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          s.preset?.kind == PresetKind.photo
              ? 'Uses the ${s.preset!.name} preset: size, file size and head size.'
              : 'Choose the portal\'s photo preset first, so size and file size match.',
          style: theme.textTheme.bodySmall,
        ),
        if (s.examMessage != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(s.examMessage!, style: theme.textTheme.bodySmall?.copyWith(color: colors.danger)),
        ],
        if (checks != null) ...[
          const SizedBox(height: AppSpacing.sm),
          for (final check in checks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    switch (check.level) {
                      CheckLevel.ok => Icons.check_circle_rounded,
                      CheckLevel.warn => Icons.warning_amber_rounded,
                      CheckLevel.fail => Icons.cancel_rounded,
                    },
                    size: 16,
                    color: switch (check.level) {
                      CheckLevel.ok => colors.success,
                      CheckLevel.warn => colors.warning,
                      CheckLevel.fail => colors.danger,
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(check.text, style: theme.textTheme.bodySmall)),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _SettingsPanel extends ConsumerWidget {
  const _SettingsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(photoEditorProvider);
    final c = ref.read(photoEditorProvider.notifier);
    final segmenter = ref.watch(subjectSegmenterProvider);
    final smart = s.removerId == AiBackgroundRemover.kId;
    final theme = Theme.of(context);
    Widget header(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Text(text.toUpperCase(), style: theme.textTheme.labelSmall),
    );

    return AppCard(
      padding: EdgeInsets.zero,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
        children: [
          header('Preset'),
          PresetPicker(value: s.preset, onChanged: c.applyPreset),
          if (s.preset != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                VerificationBadge(s.preset!),
                const Spacer(),
                Text(s.preset!.kind.name, style: theme.textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            PresetProvenance(s.preset!),
          ],
          if (s.hasImage) ...[header('Exam-ready'), const _ExamReadyCard()],
          header('Output'),
          OutputSettingsForm(value: s.output, onChanged: c.updateOutput),
          const SavePresetActions(),
          header('Background'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Replace background'),
            subtitle: Text(
              segmenter.isAvailable
                  ? 'Smart (AI) finds the person on any background'
                  : 'Works best with a plain wall or sheet behind the person',
            ),
            value: s.replaceBackground,
            onChanged: (v) => c.setBackground(replace: v),
          ),
          if (s.replaceBackground) ...[
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final r in backgroundRemovers)
                  if (r is! AiBackgroundRemover || segmenter.isAvailable)
                    Tooltip(
                      message: r.description,
                      child: ChoiceChip(
                        label: Text(r.label),
                        selected: s.removerId == r.id,
                        onSelected: (_) => c.setBackground(removerId: r.id),
                      ),
                    ),
              ],
            ),
            if (smart)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  'Finds the person automatically, on this computer. If part of the person is cut off, '
                  'try "Plain background".',
                  style: theme.textTheme.bodySmall,
                ),
              )
            else ...[
              _AdjustSlider(
                label: 'Sensitivity',
                icon: Icons.tune,
                value: s.tolerance,
                min: 0.05,
                max: 0.4,
                onChanged: (v) => c.setBackground(tolerance: v),
              ),
              Text(
                'Raise sensitivity if background is left behind; lower it if hair or clothing is removed.',
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
          ],
          Text('Background colour', style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          ColorSwatchPicker(
            value: s.backgroundColor,
            onChanged: (v) => c.setBackground(color: v),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text('Also fills corners left by straightening.', style: theme.textTheme.bodySmall),
          header('Adjust'),
          _AdjustSlider(
            label: 'Brightness',
            icon: Icons.brightness_6_outlined,
            value: s.brightness,
            onChanged: (v) => c.setAdjustments(brightness: v),
          ),
          _AdjustSlider(
            label: 'Contrast',
            icon: Icons.contrast,
            value: s.contrast,
            onChanged: (v) => c.setAdjustments(contrast: v),
          ),
          if (s.hasImage) ...[
            const SizedBox(height: AppSpacing.md),
            TextButton.icon(
              onPressed: c.clear,
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Close photo'),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.lock_outline, size: 14),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Processed on this computer. Location and camera details are removed from saved files.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdjustSlider extends StatefulWidget {
  const _AdjustSlider({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
    this.min = -0.5,
    this.max = 0.5,
  });
  final String label;
  final IconData icon;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  /// Sliders centred on zero can be reset by clicking the value.
  bool get _resettable => min < 0;

  @override
  State<_AdjustSlider> createState() => _AdjustSliderState();
}

class _AdjustSliderState extends State<_AdjustSlider> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final v = _dragging ?? widget.value;
    return Row(
      children: [
        Icon(widget.icon, size: 18),
        const SizedBox(width: AppSpacing.sm),
        SizedBox(width: 72, child: Text(widget.label, style: Theme.of(context).textTheme.bodySmall)),
        Expanded(
          child: Slider(
            value: v,
            min: widget.min,
            max: widget.max,
            divisions: 40,
            label: '${(v * 100).round()}',
            onChanged: (x) => setState(() => _dragging = x),
            onChangeEnd: (x) {
              setState(() => _dragging = null);
              widget.onChanged(x);
            },
          ),
        ),
        SizedBox(
          width: 36,
          child: InkWell(
            onTap: !widget._resettable || v == 0 ? null : () => widget.onChanged(0),
            child: Text('${(v * 100).round()}', textAlign: TextAlign.end),
          ),
        ),
      ],
    );
  }
}
