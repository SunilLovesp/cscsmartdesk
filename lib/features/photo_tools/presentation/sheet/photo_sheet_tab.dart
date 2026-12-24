import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../services/files/file_service.dart';
import '../../../../utils/file_utils.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../../widgets/empty_state.dart';
import '../../../documents/presentation/widgets/file_drop_zone.dart';
import '../../data/photo_sheet_pdf.dart';
import '../../data/presets_repository.dart';
import '../../domain/image_preset.dart';
import '../../domain/photo_sheet.dart';
import '../widgets/photo_widgets.dart';
import '../widgets/use_edited_photo_button.dart';
import 'photo_sheet_controller.dart';

/// Lays out passport photos on A4 or 4×6 paper for printing and cutting.
class PhotoSheetTab extends ConsumerStatefulWidget {
  const PhotoSheetTab({super.key});

  @override
  ConsumerState<PhotoSheetTab> createState() => _PhotoSheetTabState();
}

class _PhotoSheetTabState extends ConsumerState<PhotoSheetTab> {
  Uint8List? _pdf;
  int _version = 0;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _rebuild();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _rebuild() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      final s = ref.read(photoSheetProvider);
      if (s.entries.isEmpty) {
        if (mounted) setState(() => _pdf = null);
        return;
      }
      final bytes = await buildPhotoSheetPdf(
        photos: [for (final e in s.entries) SheetPhoto(e.bytes, e.copies)],
        paper: s.paper,
        photoWidthMm: s.photoWidthMm,
        photoHeightMm: s.photoHeightMm,
        marginMm: s.marginMm,
        gapMm: s.gapMm,
        guides: s.guides,
      );
      if (mounted) {
        setState(() {
          _pdf = bytes;
          _version++;
        });
      }
    });
  }

  Future<void> _addFromFile() async => _addPaths(await ref.read(fileServiceProvider).pickImportableFiles());

  Future<void> _addPaths(List<String> all) async {
    final paths = all.where(FileUtils.isImage);
    if (paths.isEmpty && all.isNotEmpty) {
      showAppMessage('Drop photos (JPG or PNG) to add them to the sheet', error: true);
    }
    for (final path in paths) {
      ref.read(photoSheetProvider.notifier).addPhoto(await File(path).readAsBytes(), p.basename(path));
    }
  }

  PdfPageFormat _format(PhotoSheetState s) {
    final l = s.layout;
    return PdfPageFormat(l.pageWidthMm * PdfPageFormat.mm, l.pageHeightMm * PdfPageFormat.mm, marginAll: 0);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(photoSheetProvider, (_, _) => _rebuild());
    final s = ref.watch(photoSheetProvider);
    final c = ref.read(photoSheetProvider.notifier);
    final theme = Theme.of(context);
    final layout = s.layout;

    return FileDropZone(
      dropId: 'photo-sheet',
      label: 'Drop photos to add them to the sheet',
      onFiles: _addPaths,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 372,
            child: AppCard(
              padding: EdgeInsets.zero,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Photos', style: theme.textTheme.titleMedium)),
                      TextButton.icon(
                        onPressed: _addFromFile,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add photo'),
                      ),
                    ],
                  ),
                  UseEditedPhotoButton(
                    label: 'Add photo from editor',
                    onPhoto: (photo) => c.addPhoto(photo.bytes, photo.name, sizeMm: photo.sizeMm),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (s.entries.isEmpty)
                    Text(
                      'Edit a photo in the Photo editor and add it here, or add an image file '
                      '(it will be centre-cropped to the photo size).',
                      style: theme.textTheme.bodySmall,
                    ),
                  for (final e in s.entries)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: ClipRRect(
                        borderRadius: AppRadius.smAll,
                        child: Image.memory(e.bytes, width: 36, height: 44, fit: BoxFit.cover),
                      ),
                      title: Text(e.name, overflow: TextOverflow.ellipsis),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Fewer',
                            onPressed: e.copies > 1 ? () => c.setCopies(e.id, e.copies - 1) : null,
                            icon: const Icon(Icons.remove, size: 18),
                          ),
                          SizedBox(width: 28, child: Text('${e.copies}', textAlign: TextAlign.center)),
                          IconButton(
                            tooltip: 'More',
                            onPressed: () => c.setCopies(e.id, e.copies + 1),
                            icon: const Icon(Icons.add, size: 18),
                          ),
                          IconButton(
                            tooltip: 'Remove',
                            onPressed: () => c.remove(e.id),
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Quantity', style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      for (final n in [6, 8, 12, 30])
                        ChoiceChip(
                          label: Text('$n'),
                          selected: s.totalCopies == n,
                          onSelected: s.entries.isEmpty ? null : (_) => c.setQuantity(n),
                        ),
                      ActionChip(
                        label: const Text('Custom…'),
                        onPressed: s.entries.isEmpty ? null : () => _customQuantity(context, s.totalCopies),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Paper', style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<SheetPaper>(
                    showSelectedIcon: false,
                    segments: [
                      for (final paper in SheetPaper.values) ButtonSegment(value: paper, label: Text(paper.label)),
                    ],
                    selected: {s.paper},
                    onSelectionChanged: (v) => c.setPaper(v.first),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Photo size', style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  _PhotoSizePresets(state: s),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: NumberField(
                          label: 'Width',
                          suffix: 'mm',
                          value: s.photoWidthMm,
                          onChanged: (v) => v != null && v > 5 ? c.setPhotoSize(v, s.photoHeightMm) : null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: NumberField(
                          label: 'Height',
                          suffix: 'mm',
                          value: s.photoHeightMm,
                          onChanged: (v) => v != null && v > 5 ? c.setPhotoSize(s.photoWidthMm, v) : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: NumberField(
                          label: 'Margin',
                          suffix: 'mm',
                          value: s.marginMm,
                          onChanged: (v) => v != null ? c.setMargin(v) : null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: NumberField(
                          label: 'Gap',
                          suffix: 'mm',
                          value: s.gapMm,
                          onChanged: (v) => v != null ? c.setGap(v) : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Cutting guides', style: theme.textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<CutGuides>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: CutGuides.none, label: Text('None')),
                      ButtonSegment(value: CutGuides.lines, label: Text('Outlines')),
                      ButtonSegment(value: CutGuides.cropMarks, label: Text('Crop marks')),
                    ],
                    selected: {s.guides},
                    onSelectionChanged: (v) => c.setGuides(v.first),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _CapacityNote(layout: layout, state: s),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Print preview · ${s.paper.label} ${layout.landscape ? 'landscape' : 'portrait'}',
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _pdf == null
                              ? null
                              : () async {
                                  final saved = await ref
                                      .read(fileServiceProvider)
                                      .saveCopy(
                                        suggestedName: 'photo_sheet_${s.paper.name}.pdf',
                                        bytes: _pdf!,
                                        mimeType: 'application/pdf',
                                      );
                                  if (saved) showAppMessage('Saved photo sheet');
                                },
                          icon: const Icon(Icons.save_alt, size: 18),
                          label: const Text('Save PDF'),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        FilledButton.icon(
                          onPressed: _pdf == null
                              ? null
                              : () => Printing.layoutPdf(
                                  name: 'Photo sheet',
                                  format: _format(s),
                                  onLayout: (_) async => _pdf!,
                                ),
                          icon: const Icon(Icons.print, size: 18),
                          label: const Text('Print'),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: Text(
                      'In the print dialog choose "Actual size" / 100% scale, or the photos will not be the right size.',
                      style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.warning),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Divider(),
                  Expanded(
                    child: _pdf == null
                        ? const EmptyState(icon: Icons.grid_view, title: 'Add a photo to see the sheet')
                        : PdfPreview(
                            key: ValueKey(_version),
                            build: (_) async => _pdf!,
                            useActions: false,
                            canDebug: false,
                            canChangeOrientation: false,
                            canChangePageFormat: false,
                            initialPageFormat: _format(s),
                            pdfPreviewPageDecoration: const BoxDecoration(
                              color: Colors.white,
                              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _customQuantity(BuildContext context, int current) async {
    final controller = TextEditingController(text: '$current');
    final n = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Number of photos'),
        content: SizedBox(
          width: 240,
          child: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Copies'),
            onSubmitted: (v) => Navigator.pop(context, int.tryParse(v)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, int.tryParse(controller.text)),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    if (n != null && n > 0) ref.read(photoSheetProvider.notifier).setQuantity(n.clamp(1, 200));
  }
}

/// Quick sizes from photo presets that define a physical size.
class _PhotoSizePresets extends ConsumerWidget {
  const _PhotoSizePresets({required this.state});
  final PhotoSheetState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sizes = <String, (double, double)>{'35 × 45 mm': (35, 45), '2 × 2 in': (50.8, 50.8), '25 × 35 mm': (25, 35)};
    for (final p in ref.watch(presetsProvider).value ?? const <ImagePreset>[]) {
      if (p.kind == PresetKind.photo && p.unit != SizeUnit.px && p.sizeMm != null) {
        final (w, h) = p.sizeMm!;
        sizes.putIfAbsent('${w.toStringAsFixed(0)} × ${h.toStringAsFixed(0)} mm', () => (w, h));
      }
    }
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final MapEntry(key: label, value: (w, h)) in sizes.entries)
          ChoiceChip(
            label: Text(label),
            selected: (state.photoWidthMm - w).abs() < 0.5 && (state.photoHeightMm - h).abs() < 0.5,
            onSelected: (_) => ref.read(photoSheetProvider.notifier).setPhotoSize(w, h),
          ),
      ],
    );
  }
}

class _CapacityNote extends StatelessWidget {
  const _CapacityNote({required this.layout, required this.state});
  final SheetLayout layout;
  final PhotoSheetState state;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final ok = layout.fits;
    final text = state.entries.isEmpty
        ? 'This paper holds up to ${layout.capacity} photos at this size.'
        : ok
        ? '${state.totalCopies} of ${layout.capacity} spaces used (${layout.columns} × ${layout.rows}).'
        : 'Only ${layout.capacity} photos fit at this size and margin — ${state.totalCopies - layout.capacity} '
              'will be left off. Reduce the quantity, margin or gap, or use A4.';
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: ok ? c.infoContainer : c.dangerContainer, borderRadius: AppRadius.mdAll),
      child: Row(
        children: [
          Icon(ok ? Icons.grid_on : Icons.warning_amber_rounded, size: 18, color: ok ? c.info : c.danger),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}
