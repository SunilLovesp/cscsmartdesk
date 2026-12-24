import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart' show PdfPageFormat;

import '../../../core/theme/app_tokens.dart';
import '../../../services/files/file_service.dart';
import '../../../services/imaging/crop_math.dart';
import '../../../services/pdf/pdf_engine.dart';
import '../../../services/printing/print_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/pdf_password_dialog.dart';
import '../../../widgets/reorderable_thumb_grid.dart';
import '../../documents/domain/document_item.dart';
import '../../documents/presentation/documents_controller.dart';
import '../../documents/presentation/widgets/file_drop_zone.dart';
import '../../photo_tools/presentation/widgets/crop_canvas.dart';
import 'pdf_tools_navigation.dart';
import 'pdf_workspace_controller.dart';

/// Merge, split, reorder, rotate, crop, extract, export, preview and print.
class OrganizeTab extends ConsumerWidget {
  const OrganizeTab({super.key});

  static Future<void> addFiles(BuildContext context, WidgetRef ref, List<String> paths) async {
    try {
      final n = await ref
          .read(pdfWorkspaceProvider.notifier)
          .addFiles(paths, askPassword: (name, {required wrong}) => askPdfPassword(context, name, wrong: wrong));
      if (n > 0) showAppMessage('Added $n page${n == 1 ? '' : 's'}');
    } catch (e) {
      showAppMessage('$e', error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(pdfWorkspaceProvider);
    final c = ref.read(pdfWorkspaceProvider.notifier);
    final sel = s.selected.length;
    final busy = s.busy != null;

    return AppCard(
      padding: EdgeInsets.zero,
      child: FileDropZone(
        dropId: 'pdf-organize',
        label: 'Drop PDFs or images to add their pages',
        onFiles: (paths) => addFiles(context, ref, paths),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: busy
                        ? null
                        : () async {
                            final paths = await ref.read(fileServiceProvider).pickImportableFiles();
                            if (paths.isNotEmpty && context.mounted) await addFiles(context, ref, paths);
                          },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add PDFs or images'),
                  ),
                  if (s.pages.isNotEmpty) ...[
                    Text(
                      sel == 0 ? '${s.pages.length} pages' : '$sel of ${s.pages.length} selected',
                      style: theme.textTheme.labelMedium,
                    ),
                    TextButton(
                      onPressed: sel == s.pages.length ? c.selectNone : c.selectAll,
                      child: Text(sel == s.pages.length ? 'Select none' : 'Select all'),
                    ),
                    IconButton(
                      tooltip: 'Rotate selected left',
                      onPressed: sel == 0 ? null : () => c.rotate(-1),
                      icon: const Icon(Icons.rotate_left),
                    ),
                    IconButton(
                      tooltip: 'Rotate selected right',
                      onPressed: sel == 0 ? null : () => c.rotate(1),
                      icon: const Icon(Icons.rotate_right),
                    ),
                    IconButton(
                      tooltip: 'Crop selected page',
                      onPressed: sel != 1 ? null : () => _crop(context, ref, s.selectedPages.single),
                      icon: const Icon(Icons.crop),
                    ),
                    IconButton(
                      tooltip: 'Delete selected',
                      onPressed: sel == 0 ? null : c.delete,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                  if (busy) ...[
                    const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    Text(s.busy!, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: s.pages.isEmpty
                  ? const EmptyState(
                      icon: Icons.picture_as_pdf_outlined,
                      title: 'Add PDFs or images',
                      message:
                          'Drop several files to merge them. Click pages to select; drag to reorder. '
                          'Password-protected PDFs ask for the password.',
                    )
                  : ReorderableThumbGrid(
                      itemCount: s.pages.length,
                      onMove: c.move,
                      tileWidth: 150,
                      tileHeight: 224,
                      itemBuilder: (context, i) => _PageTile(
                        number: i + 1,
                        page: s.pages[i],
                        selected: s.selected.contains(s.pages[i].id),
                        onTap: () => c.toggle(s.pages[i].id, additive: true),
                        onOpen: () => _preview(context, ref, i),
                      ),
                    ),
            ),
            if (s.pages.isNotEmpty) ...[const Divider(), _OutputBar(busy: busy)],
          ],
        ),
      ),
    );
  }

  static Future<void> _crop(BuildContext context, WidgetRef ref, WorkPage page) async {
    final c = ref.read(pdfWorkspaceProvider.notifier);
    final png = await c.renderDisplayed(page, dpi: 90);
    if (!context.mounted) return;
    final result = await showDialog<NormRect>(
      context: context,
      builder: (_) => _CropDialog(png: png, initial: page.crop),
    );
    if (result != null) c.setCrop(page.id, result);
  }

  static Future<void> _preview(BuildContext context, WidgetRef ref, int index) => showDialog<void>(
    context: context,
    builder: (_) => _PreviewDialog(start: index),
  );
}

class _PageTile extends StatelessWidget {
  const _PageTile({
    required this.number,
    required this.page,
    required this.selected,
    required this.onTap,
    required this.onOpen,
  });
  final int number;
  final WorkPage page;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget thumb = page.thumbnail == null
        ? const Center(child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)))
        : RotatedBox(quarterTurns: page.extraTurns, child: Image.memory(page.thumbnail!, gaplessPlayback: true));
    if (page.crop != null && page.thumbnail != null) {
      thumb = Stack(
        alignment: Alignment.center,
        children: [
          thumb,
          Positioned.fill(child: CustomPaint(painter: _CropOverlay(page.crop!))),
        ],
      );
    }
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.08) : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Center(child: thumb),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.xs),
              child: Row(
                children: [
                  Icon(
                    selected ? Icons.check_box : Icons.check_box_outline_blank,
                    size: 16,
                    color: selected ? scheme.primary : scheme.outline,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text('$number', style: theme.textTheme.labelMedium),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(page.sourceName, style: theme.textTheme.labelSmall, overflow: TextOverflow.ellipsis),
                  ),
                  if (page.crop != null) const Tooltip(message: 'Cropped', child: Icon(Icons.crop, size: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dims everything outside the crop on a thumbnail.
class _CropOverlay extends CustomPainter {
  _CropOverlay(this.crop);
  final NormRect crop;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(
      crop.left * size.width,
      crop.top * size.height,
      crop.width * size.width,
      crop.height * size.height,
    );
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(Offset.zero & size), Path()..addRect(r)),
      Paint()..color = Colors.black.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(_CropOverlay old) => old.crop != crop;
}

class _CropDialog extends StatefulWidget {
  const _CropDialog({required this.png, this.initial});
  final Uint8List png;
  final NormRect? initial;

  @override
  State<_CropDialog> createState() => _CropDialogState();
}

class _CropDialogState extends State<_CropDialog> {
  late NormRect _crop = widget.initial ?? const NormRect(0.05, 0.05, 0.9, 0.9);
  (int, int)? _size;

  @override
  void initState() {
    super.initState();
    decodeImageFromList(widget.png).then((i) {
      if (mounted) setState(() => _size = (i.width, i.height));
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Crop page'),
      content: SizedBox(
        width: 560,
        height: 620,
        child: Column(
          children: [
            Text(
              'Drag the frame or its corners. Cropping hides the rest of the page; text inside stays selectable.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: _size == null
                  ? const Center(child: CircularProgressIndicator())
                  : CropCanvas(
                      image: widget.png,
                      imageWidth: _size!.$1,
                      imageHeight: _size!.$2,
                      crop: _crop,
                      onCropChanged: (r) => setState(() => _crop = r),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, NormRect.full), child: const Text('Remove crop')),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _crop), child: const Text('Apply crop')),
      ],
    );
  }
}

class _PreviewDialog extends ConsumerStatefulWidget {
  const _PreviewDialog({required this.start});
  final int start;

  @override
  ConsumerState<_PreviewDialog> createState() => _PreviewDialogState();
}

class _PreviewDialogState extends ConsumerState<_PreviewDialog> {
  late int _index = widget.start;
  Uint8List? _png;
  int _loading = -1;

  Future<void> _load() async {
    final pages = ref.read(pdfWorkspaceProvider).pages;
    if (_index >= pages.length || _loading == _index) return;
    _loading = _index;
    final png = await ref.read(pdfWorkspaceProvider.notifier).renderDisplayed(pages[_index], dpi: 110);
    if (mounted && _loading == _index) setState(() => _png = png);
  }

  void _go(int delta) {
    final n = ref.read(pdfWorkspaceProvider).pages.length;
    setState(() {
      _index = (_index + delta).clamp(0, n - 1);
      _png = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = ref.watch(pdfWorkspaceProvider).pages;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    final page = _index < pages.length ? pages[_index] : null;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(1),
      },
      child: Focus(
        autofocus: true,
        child: Dialog(
          child: SizedBox(
            width: 760,
            height: 900,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Previous (←)',
                        onPressed: _index > 0 ? () => _go(-1) : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text('Page ${_index + 1} of ${pages.length}'),
                      IconButton(
                        tooltip: 'Next (→)',
                        onPressed: _index < pages.length - 1 ? () => _go(1) : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: Text(page?.sourceName ?? '', overflow: TextOverflow.ellipsis)),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: Container(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: _png == null
                        ? const Center(child: CircularProgressIndicator())
                        : InteractiveViewer(
                            maxScale: 5,
                            child: Center(
                              child: DecoratedBox(
                                decoration: const BoxDecoration(
                                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
                                ),
                                child: Image.memory(_png!),
                              ),
                            ),
                          ),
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

class _OutputBar extends ConsumerWidget {
  const _OutputBar({required this.busy});
  final bool busy;

  static String _stamp() => DateTime.now().toIso8601String().substring(0, 16).replaceAll(RegExp(r'[:T]'), '-');

  String _baseName(PdfWorkspaceState s) {
    final names = s.sources.values.toSet();
    return names.length == 1 ? p.basenameWithoutExtension(names.first) : 'merged_${_stamp()}';
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      showAppMessage('$e', error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(pdfWorkspaceProvider);
    final c = ref.read(pdfWorkspaceProvider.notifier);
    final files = ref.read(fileServiceProvider);
    final base = _baseName(s);
    final sel = s.selectedPages;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          FilledButton.icon(
            onPressed: busy
                ? null
                : () => _run(() async {
                    final pdf = await c.buildPdf();
                    if (await files.saveCopy(suggestedName: '$base.pdf', bytes: pdf, mimeType: 'application/pdf')) {
                      showAppMessage('Saved ${s.pages.length} pages');
                    }
                  }),
            icon: const Icon(Icons.save_alt, size: 18),
            label: Text(s.sources.length > 1 ? 'Save merged PDF' : 'Save PDF'),
          ),
          OutlinedButton.icon(
            onPressed: busy || sel.isEmpty
                ? null
                : () => _run(() async {
                    final pdf = await c.buildPdf(only: sel);
                    if (await files.saveCopy(
                      suggestedName: '${base}_extract.pdf',
                      bytes: pdf,
                      mimeType: 'application/pdf',
                    )) {
                      showAppMessage('Extracted ${sel.length} pages');
                    }
                  }),
            icon: const Icon(Icons.call_split, size: 18),
            label: Text(sel.isEmpty ? 'Extract selected' : 'Extract ${sel.length}'),
          ),
          OutlinedButton.icon(
            onPressed: busy ? null : () => _split(context, ref, base),
            icon: const Icon(Icons.vertical_split_outlined, size: 18),
            label: const Text('Split…'),
          ),
          OutlinedButton.icon(
            onPressed: busy ? null : () => _export(context, ref, base),
            icon: const Icon(Icons.image_outlined, size: 18),
            label: const Text('To JPG / PNG…'),
          ),
          OutlinedButton.icon(
            onPressed: busy
                ? null
                : () => _run(() async {
                    final pdf = await c.buildPdf();
                    await ref.read(documentsActionsProvider).importBytes(pdf, '$base.pdf', DocumentSource.photoTools);
                    showAppMessage('Added to Document Studio');
                  }),
            icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
            label: const Text('Add to Studio'),
          ),
          IconButton(
            tooltip: 'Print',
            onPressed: busy
                ? null
                : () => _run(() async {
                    final pdf = await c.buildPdf();
                    await ref.read(printServiceProvider).printWithDialog(pdf, jobName: base, format: PdfPageFormat.a4);
                  }),
            icon: const Icon(Icons.print_outlined),
          ),
          IconButton(
            tooltip: 'Compress this PDF',
            onPressed: busy
                ? null
                : () => _run(() async {
                    final pdf = await c.buildPdf();
                    ref.read(pdfToolsNavProvider.notifier).compress(pdf, '$base.pdf');
                  }),
            icon: const Icon(Icons.compress),
          ),
          TextButton.icon(
            onPressed: busy ? null : c.clear,
            icon: const Icon(Icons.clear_all, size: 18),
            label: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  Future<void> _split(BuildContext context, WidgetRef ref, String base) async {
    final choice = await showDialog<(int?, String?)>(context: context, builder: (_) => const _SplitDialog());
    if (choice == null) return;
    await _run(() async {
      final parts = await ref.read(pdfWorkspaceProvider.notifier).split(n: choice.$1, ranges: choice.$2);
      final dir = await ref.read(fileServiceProvider).saveAllToFolder([
        for (final (label, bytes) in parts) ('${base}_$label.pdf', bytes),
      ], title: 'Folder for the split PDFs');
      if (dir != null) showAppMessage('Saved ${parts.length} PDFs to $dir');
    });
  }

  Future<void> _export(BuildContext context, WidgetRef ref, String base) async {
    final s = ref.read(pdfWorkspaceProvider);
    final choice = await showDialog<(ImageFormat, double, bool)>(
      context: context,
      builder: (_) => _ExportDialog(hasSelection: s.selected.isNotEmpty),
    );
    if (choice == null) return;
    final (format, dpi, selectedOnly) = choice;
    await _run(() async {
      final pages = selectedOnly ? s.selectedPages : null;
      final images = await ref.read(pdfWorkspaceProvider.notifier).exportImages(format: format, dpi: dpi, only: pages);
      final ext = format == ImageFormat.jpeg ? 'jpg' : 'png';
      final dir = await ref.read(fileServiceProvider).saveAllToFolder([
        for (final (i, b) in images.indexed) ('${base}_p${i + 1}.$ext', b),
      ], title: 'Folder for the images');
      if (dir != null) showAppMessage('Saved ${images.length} images to $dir');
    });
  }
}

class _SplitDialog extends StatefulWidget {
  const _SplitDialog();

  @override
  State<_SplitDialog> createState() => _SplitDialogState();
}

class _SplitDialogState extends State<_SplitDialog> {
  var _mode = 0; // 0 each page, 1 every n, 2 ranges
  final _n = TextEditingController(text: '2');
  final _ranges = TextEditingController(text: '1-2, 3');

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Split PDF'),
      content: SizedBox(
        width: 400,
        child: RadioGroup<int>(
          groupValue: _mode,
          onChanged: (v) => setState(() => _mode = v!),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const RadioListTile(value: 0, title: Text('Every page as its own PDF')),
              RadioListTile(
                value: 1,
                title: Row(
                  children: [
                    const Text('Every '),
                    SizedBox(
                      width: 56,
                      child: TextField(controller: _n, keyboardType: TextInputType.number),
                    ),
                    const Text(' pages'),
                  ],
                ),
              ),
              RadioListTile(
                value: 2,
                title: TextField(
                  controller: _ranges,
                  decoration: const InputDecoration(
                    labelText: 'Page ranges',
                    helperText: 'e.g. 1-3, 4, 7-9 — one PDF per range',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.pop(context, switch (_mode) {
            0 => (1, null),
            1 => ((int.tryParse(_n.text) ?? 1).clamp(1, 1000), null),
            _ => (null, _ranges.text),
          }),
          child: const Text('Split and save…'),
        ),
      ],
    );
  }
}

class _ExportDialog extends StatefulWidget {
  const _ExportDialog({required this.hasSelection});
  final bool hasSelection;

  @override
  State<_ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<_ExportDialog> {
  var _format = ImageFormat.jpeg;
  double _dpi = 150;
  late bool _selected = widget.hasSelection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Export pages as images'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<ImageFormat>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ImageFormat.jpeg, label: Text('JPG')),
                ButtonSegment(value: ImageFormat.png, label: Text('PNG')),
              ],
              selected: {_format},
              onSelectionChanged: (v) => setState(() => _format = v.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Resolution', style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final d in [100.0, 150.0, 200.0, 300.0])
                  ChoiceChip(
                    label: Text('${d.round()} DPI'),
                    selected: _dpi == d,
                    onSelected: (_) => setState(() => _dpi = d),
                  ),
              ],
            ),
            if (widget.hasSelection)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Only the selected pages'),
                value: _selected,
                onChanged: (v) => setState(() => _selected = v ?? false),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, (_format, _dpi, _selected)), child: const Text('Export…')),
      ],
    );
  }
}
