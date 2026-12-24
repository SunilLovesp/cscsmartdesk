import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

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
import '../../photo_tools/presentation/widgets/photo_widgets.dart' show NumberField;
import 'pdf_workspace_controller.dart' show parseRanges;

/// PDF → JPG/PNG and images → multi-page PDF.
class ConvertTab extends StatelessWidget {
  const ConvertTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _PdfToImages()),
        SizedBox(width: AppSpacing.lg),
        Expanded(child: _ImagesToPdf()),
      ],
    );
  }
}

class _PdfToImages extends ConsumerStatefulWidget {
  const _PdfToImages();

  @override
  ConsumerState<_PdfToImages> createState() => _PdfToImagesState();
}

class _PdfToImagesState extends ConsumerState<_PdfToImages> {
  String? _path;
  var _format = ImageFormat.jpeg;
  double _dpi = 150;
  final _range = TextEditingController();
  bool _busy = false;

  Future<void> _convert() async {
    final path = _path;
    if (path == null) return;
    final engine = ref.read(pdfEngineProvider);
    final bytes = await File(path).readAsBytes();
    final name = p.basename(path);
    String? password;
    setState(() => _busy = true);
    try {
      while (true) {
        try {
          final doc = await engine.open(bytes, name: name, password: password);
          try {
            final groups = _range.text.trim().isEmpty ? null : parseRanges(_range.text, doc.pages.length);
            final indexes = groups == null
                ? List.generate(doc.pages.length, (i) => i)
                : groups.expand((g) => g).toList();
            final ext = _format == ImageFormat.jpeg ? 'jpg' : 'png';
            final files = <(String, Uint8List)>[];
            for (final i in indexes) {
              files.add((
                '${p.basenameWithoutExtension(name)}_p${i + 1}.$ext',
                await engine.renderPage(doc.pages[i], dpi: _dpi, format: _format, quality: 92),
              ));
            }
            final dir = await ref.read(fileServiceProvider).saveAllToFolder(files, title: 'Folder for the images');
            if (dir != null) showAppMessage('Saved ${files.length} images to $dir');
            return;
          } finally {
            await doc.dispose();
          }
        } on PdfPasswordRequired catch (e) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: FileDropZone(
        dropId: 'pdf-to-images',
        label: 'Drop a PDF',
        onFiles: (paths) => setState(() => _path = paths.where(FileUtils.isPdf).firstOrNull ?? _path),
        child: ListView(
          children: [
            Text('PDF to JPG / PNG', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text('Each page becomes an image file.', style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              onPressed: () async {
                final pdf = (await ref.read(fileServiceProvider).pickImportableFiles())
                    .where(FileUtils.isPdf)
                    .firstOrNull;
                if (pdf != null) setState(() => _path = pdf);
              },
              icon: const Icon(Icons.folder_open, size: 18),
              label: Text(_path == null ? 'Choose PDF' : p.basename(_path!), overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(height: AppSpacing.lg),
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
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _range,
              decoration: const InputDecoration(labelText: 'Pages (optional)', hintText: 'All pages — or e.g. 1-3, 5'),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _path == null || _busy ? null : _convert,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.image_outlined, size: 18),
              label: const Text('Convert and save…'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagesToPdf extends ConsumerStatefulWidget {
  const _ImagesToPdf();

  @override
  ConsumerState<_ImagesToPdf> createState() => _ImagesToPdfState();
}

class _ImagesToPdfState extends ConsumerState<_ImagesToPdf> {
  final _images = <String>[];
  bool _fitA4 = true;
  double _margin = 8;
  double _dpi = 200;
  bool _busy = false;

  void _add(Iterable<String> paths) => setState(() => _images.addAll(paths.where(FileUtils.isImage)));

  Future<Uint8List> _build() async {
    final engine = ref.read(pdfEngineProvider);
    return engine.imagesToPdf(
      [for (final i in _images) await File(i).readAsBytes()],
      fitA4: _fitA4,
      marginMm: _fitA4 ? _margin : 0,
      dpi: _dpi,
    );
  }

  Future<void> _run(Future<void> Function(Uint8List pdf) then) async {
    setState(() => _busy = true);
    try {
      await then(await _build());
    } catch (e) {
      showAppMessage('$e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = 'images_${DateTime.now().toIso8601String().substring(0, 10)}.pdf';
    return AppCard(
      child: FileDropZone(
        dropId: 'images-to-pdf',
        label: 'Drop images',
        onFiles: _add,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Images to PDF', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text('One page per image, in this order. Drag to reorder.', style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () async => _add(await ref.read(fileServiceProvider).pickImportableFiles()),
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: const Text('Add images'),
                ),
                const Spacer(),
                if (_images.isNotEmpty)
                  TextButton(onPressed: () => setState(_images.clear), child: const Text('Clear')),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: _images.isEmpty
                  ? Center(child: Text('No images yet', style: theme.textTheme.bodySmall))
                  : ReorderableListView.builder(
                      buildDefaultDragHandles: true,
                      itemCount: _images.length,
                      onReorderItem: (from, to) => setState(() => _images.insert(to, _images.removeAt(from))),
                      itemBuilder: (context, i) => ListTile(
                        key: ValueKey('${_images[i]}#$i'),
                        dense: true,
                        leading: ClipRRect(
                          borderRadius: AppRadius.smAll,
                          child: Image.file(File(_images[i]), width: 36, height: 36, fit: BoxFit.cover, cacheWidth: 72),
                        ),
                        title: Text('${i + 1}. ${p.basename(_images[i])}', overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          tooltip: 'Remove',
                          onPressed: () => setState(() => _images.removeAt(i)),
                          icon: const Icon(Icons.close, size: 16),
                        ),
                      ),
                    ),
            ),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Fit each image on an A4 page'),
              subtitle: Text(
                _fitA4 ? 'Portrait or landscape to match the image' : 'Page size follows the image at the DPI below',
              ),
              value: _fitA4,
              onChanged: (v) => setState(() => _fitA4 = v),
            ),
            Row(
              children: [
                Expanded(
                  child: _fitA4
                      ? NumberField(
                          label: 'Margin',
                          suffix: 'mm',
                          value: _margin,
                          onChanged: (v) => setState(() => _margin = (v ?? 0).clamp(0, 40)),
                        )
                      : NumberField(
                          label: 'Image DPI',
                          decimals: false,
                          value: _dpi,
                          onChanged: (v) => setState(() => _dpi = (v ?? 200).clamp(50, 1200)),
                        ),
                ),
                const SizedBox(width: AppSpacing.md),
                OutlinedButton(
                  onPressed: _images.isEmpty || _busy
                      ? null
                      : () => _run((pdf) async {
                          await ref.read(documentsActionsProvider).importBytes(pdf, name, DocumentSource.photoTools);
                          showAppMessage('Added to Document Studio');
                        }),
                  child: const Text('Add to Studio'),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton.icon(
                  onPressed: _images.isEmpty || _busy
                      ? null
                      : () => _run((pdf) async {
                          if (await ref
                              .read(fileServiceProvider)
                              .saveCopy(suggestedName: name, bytes: pdf, mimeType: 'application/pdf')) {
                            showAppMessage('Saved PDF with ${_images.length} pages');
                          }
                        }),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('Save PDF'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
