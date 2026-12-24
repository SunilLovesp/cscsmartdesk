import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../services/files/file_service.dart';
import '../../../services/imaging/crop_math.dart';
import '../../../services/imaging/target_size_encoder.dart' show formatKb;
import '../../../services/pdf/pdf_compressor.dart';
import '../../../services/pdf/pdf_engine.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/pdf_password_dialog.dart';
import '../../../widgets/ui_bits.dart';
import '../../documents/domain/document_item.dart';
import '../../documents/presentation/documents_controller.dart';
import '../../documents/presentation/widgets/file_drop_zone.dart';
import '../../photo_tools/presentation/widgets/photo_widgets.dart' show NumberField;
import 'pdf_tools_navigation.dart';

/// Compress a PDF to a target size, or with chosen resolution and quality.
class CompressTab extends ConsumerStatefulWidget {
  const CompressTab({super.key});

  @override
  ConsumerState<CompressTab> createState() => _CompressTabState();
}

class _CompressTabState extends ConsumerState<CompressTab> {
  Uint8List? _source;
  String? _name;
  String? _password;
  int _pages = 0;

  bool _auto = true;
  int? _targetKb = 500;
  double _dpi = 150;
  int _quality = 70;
  bool _gray = false;

  bool _running = false;
  String? _progress;
  PdfCompressResult? _result;
  (Uint8List, Uint8List)? _closeUp;

  static const _targets = [(200, '200 KB'), (500, '500 KB'), (1024, '1 MB'), (2048, '2 MB')];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _takePending());
  }

  void _takePending() {
    final pending = ref.read(pdfToolsNavProvider.notifier).takeCompress();
    if (pending != null) _load(pending.bytes, pending.name);
  }

  Future<void> _load(Uint8List bytes, String name) async {
    String? password;
    var wrong = false;
    while (true) {
      try {
        final doc = await ref.read(pdfEngineProvider).open(bytes, name: name, password: password);
        final pages = doc.pages.length;
        await doc.dispose();
        setState(() {
          _source = bytes;
          _name = name;
          _password = password;
          _pages = pages;
          _result = null;
          _closeUp = null;
        });
        return;
      } on PdfPasswordRequired catch (e) {
        wrong = e.wrongPassword;
        if (!mounted) return;
        password = await askPdfPassword(context, name, wrong: wrong);
        if (password == null) return;
      } catch (e) {
        showAppMessage('$e', error: true);
        return;
      }
    }
  }

  Future<void> _pick() async {
    final paths = (await ref.read(fileServiceProvider).pickImportableFiles()).where(FileUtils.isPdf).toList();
    if (paths.isEmpty) return;
    await _load(await File(paths.first).readAsBytes(), p.basename(paths.first));
  }

  Future<void> _compress() async {
    final src = _source;
    if (src == null) return;
    setState(() {
      _running = true;
      _result = null;
      _closeUp = null;
    });
    try {
      final r = await ref
          .read(pdfCompressorProvider)
          .compress(
            src,
            PdfCompressOptions(
              targetBytes: _auto && _targetKb != null ? _targetKb! * 1024 : null,
              dpi: _dpi,
              quality: _quality,
              grayscale: _gray,
            ),
            password: _password,
            onProgress: (m) => mounted ? setState(() => _progress = m) : null,
          );
      setState(() => _result = r);
      await _renderCloseUp(src, r.bytes);
    } catch (e) {
      showAppMessage('$e', error: true);
    } finally {
      if (mounted) {
        setState(() {
          _running = false;
          _progress = null;
        });
      }
    }
  }

  /// The top-left of page 1 from both versions, at the same scale, so the
  /// operator can judge whether small text is still readable.
  Future<void> _renderCloseUp(Uint8List original, Uint8List compressed) async {
    final engine = ref.read(pdfEngineProvider);
    const region = NormRect(0.04, 0.03, 0.5, 0.22);
    final a = await engine.open(original, password: _password, name: 'orig');
    final b = await engine.open(compressed, name: 'comp');
    try {
      final before = await engine.renderRegion(a.pages.first, region, dpi: 120);
      final after = await engine.renderRegion(b.pages.first, region, dpi: 120);
      if (mounted) setState(() => _closeUp = (before, after));
    } finally {
      await a.dispose();
      await b.dispose();
    }
  }

  String get _outName => '${p.basenameWithoutExtension(_name ?? 'document')}_compressed.pdf';

  @override
  Widget build(BuildContext context) {
    ref.listen(pdfToolsNavProvider, (_, next) {
      if (next.toCompress != null) _takePending();
    });
    final theme = Theme.of(context);
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Text(t, style: theme.textTheme.bodySmall),
    );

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
                OutlinedButton.icon(
                  onPressed: _running ? null : _pick,
                  icon: const Icon(Icons.folder_open, size: 18),
                  label: Text(_name == null ? 'Choose PDF' : 'Change PDF'),
                ),
                if (_name != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '$_name · $_pages page${_pages == 1 ? '' : 's'} · ${formatKb(_source!.length)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                label('Mode'),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: true, label: Text('Target size')),
                    ButtonSegment(value: false, label: Text('Manual')),
                  ],
                  selected: {_auto},
                  onSelectionChanged: (v) => setState(() => _auto = v.first),
                ),
                if (_auto) ...[
                  label('Target'),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final (kb, text) in _targets)
                        ChoiceChip(
                          label: Text(text),
                          selected: _targetKb == kb,
                          onSelected: (_) => setState(() => _targetKb = kb),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  NumberField(
                    label: 'Custom target',
                    suffix: 'KB',
                    decimals: false,
                    value: _targets.any((t) => t.$1 == _targetKb) ? null : _targetKb,
                    onChanged: (v) => setState(() => _targetKb = v?.round() ?? 500),
                  ),
                  label('Highest resolution'),
                ] else
                  label('Resolution'),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final d in [72.0, 100.0, 150.0, 200.0])
                      ChoiceChip(
                        label: Text('${d.round()} DPI'),
                        selected: _dpi == d,
                        onSelected: (_) => setState(() => _dpi = d),
                      ),
                  ],
                ),
                if (!_auto) ...[
                  label('Image quality'),
                  Row(
                    children: [
                      Expanded(
                        child: Slider(
                          value: _quality.toDouble(),
                          min: 20,
                          max: 95,
                          divisions: 15,
                          label: '$_quality',
                          onChanged: (v) => setState(() => _quality = v.round()),
                        ),
                      ),
                      SizedBox(width: 32, child: Text('$_quality', textAlign: TextAlign.end)),
                    ],
                  ),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Grayscale'),
                  subtitle: const Text('Much smaller for scanned documents; removes colour'),
                  value: _gray,
                  onChanged: (v) => setState(() => _gray = v),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: _source == null || _running ? null : _compress,
                  icon: _running
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.compress, size: 18),
                  label: Text(_running ? 'Compressing…' : 'Compress'),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: context.appColors.infoContainer, borderRadius: AppRadius.mdAll),
                  child: Text(
                    'How it works: pages are re-rendered as images at the chosen resolution, which shrinks scans a lot. '
                    'Text stays readable but can no longer be selected or searched. A PDF already under the target is '
                    'left unchanged. Exact sizes are not possible; you get the best result at or under the target.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                  ),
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
              dropId: 'pdf-compress',
              label: 'Drop a PDF to compress',
              onFiles: (paths) async {
                final pdf = paths.where(FileUtils.isPdf).firstOrNull;
                if (pdf != null) await _load(await File(pdf).readAsBytes(), p.basename(pdf));
              },
              child: _source == null
                  ? const EmptyState(
                      icon: Icons.compress,
                      title: 'Drop a PDF here',
                      message: 'Shrink scanned PDFs to 200 KB, 500 KB, 1 MB or 2 MB for portal uploads.',
                    )
                  : _ResultView(
                      running: _running,
                      progress: _progress,
                      result: _result,
                      closeUp: _closeUp,
                      onSave: () async {
                        final r = _result!;
                        if (await ref
                            .read(fileServiceProvider)
                            .saveCopy(suggestedName: _outName, bytes: r.bytes, mimeType: 'application/pdf')) {
                          showAppMessage('Saved $_outName (${formatKb(r.bytes.length)})');
                        }
                      },
                      onStudio: () async {
                        await ref
                            .read(documentsActionsProvider)
                            .importBytes(_result!.bytes, _outName, DocumentSource.photoTools);
                        showAppMessage('Added to Document Studio');
                      },
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.running,
    required this.progress,
    required this.result,
    required this.closeUp,
    required this.onSave,
    required this.onStudio,
  });

  final bool running;
  final String? progress;
  final PdfCompressResult? result;
  final (Uint8List, Uint8List)? closeUp;
  final VoidCallback onSave;
  final VoidCallback onStudio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (running) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            Text(progress ?? 'Working…', style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    }
    final r = result;
    if (r == null) {
      return const EmptyState(icon: Icons.tune, title: 'Choose settings and press Compress');
    }
    final (tone, label) = switch (r.status) {
      PdfCompressStatus.ok => (PillTone.success, 'Within target'),
      PdfCompressStatus.unchanged => (PillTone.info, 'Unchanged'),
      PdfCompressStatus.aboveTarget => (PillTone.danger, 'Above target'),
    };
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        Row(
          children: [
            StatusPill(label, tone: tone),
            const SizedBox(width: AppSpacing.md),
            Text(
              '${formatKb(r.originalBytes)}  →  ${formatKb(r.bytes.length)}',
              style: theme.textTheme.titleLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
            const SizedBox(width: AppSpacing.md),
            if (r.savedPercent > 0)
              Text('${r.savedPercent.toStringAsFixed(0)}% smaller', style: theme.textTheme.labelMedium),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: onStudio,
              icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
              label: const Text('Add to Studio'),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.save_alt, size: 18),
              label: const Text('Save PDF'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(r.message, style: theme.textTheme.bodySmall),
        if (r.rasterized) ...[
          const SizedBox(height: AppSpacing.xl),
          Text('Text readability preview', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Top of page 1 at the same zoom. Check that small print is still clear.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          if (closeUp == null)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _CloseUp(label: 'Original', png: closeUp!.$1),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: _CloseUp(label: 'Compressed', png: closeUp!.$2),
                ),
              ],
            ),
        ],
      ],
    );
  }
}

class _CloseUp extends StatelessWidget {
  const _CloseUp({required this.label, required this.png});
  final String label;
  final Uint8List png;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: AppSpacing.xs),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: AppRadius.smAll,
          ),
          clipBehavior: Clip.antiAlias,
          child: InteractiveViewer(
            maxScale: 4,
            child: Image.memory(png, fit: BoxFit.fitWidth, filterQuality: FilterQuality.none),
          ),
        ),
      ],
    );
  }
}
