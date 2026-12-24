import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;

import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../services/files/file_service.dart';
import '../../../services/imaging/crop_math.dart';
import '../../../services/imaging/photo_pipeline.dart';
import '../../../services/printing/print_service.dart';
import '../../../services/scanner/scanner_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/pdf_password_dialog.dart';
import '../../../widgets/reorderable_thumb_grid.dart';
import '../../../widgets/ui_bits.dart';
import '../../documents/domain/document_item.dart';
import '../../documents/presentation/documents_controller.dart';
import '../../documents/presentation/widgets/file_drop_zone.dart';
import '../../photo_tools/domain/image_preset.dart' show OutputFormat;
import '../../photo_tools/presentation/widgets/crop_canvas.dart';
import 'scan_session_controller.dart';

/// Multi-page scanning: scan (or import) pages, fix them, reorder, save.
class ScannerScreen extends ConsumerWidget {
  const ScannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const PageScaffoldWithBusy(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 320, child: _ScanPanel()),
          SizedBox(width: AppSpacing.lg),
          Expanded(child: _PagesPanel()),
          SizedBox(width: AppSpacing.lg),
          SizedBox(width: 340, child: _PageEditor()),
        ],
      ),
    );
  }
}

/// Page frame with the section header and a busy banner.
class PageScaffoldWithBusy extends ConsumerWidget {
  const PageScaffoldWithBusy({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final busy = ref.watch(scanSessionProvider.select((s) => s.busy));
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xl, AppSpacing.page, AppSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppSections.scanner.label, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppSections.scanner.description,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            AnimatedSize(
              duration: AppDurations.fast,
              child: busy == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Row(
                        children: [
                          const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                          const SizedBox(width: AppSpacing.sm),
                          Text(busy, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

Future<void> _import(BuildContext context, WidgetRef ref, List<String> paths) async {
  try {
    final n = await ref
        .read(scanSessionProvider.notifier)
        .importFiles(paths, askPassword: (name, {required wrong}) => askPdfPassword(context, name, wrong: wrong));
    if (n > 0) showAppMessage('Added $n page${n == 1 ? '' : 's'}');
  } catch (e) {
    showAppMessage('$e', error: true);
  }
}

class _ScanPanel extends ConsumerWidget {
  const _ScanPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(scanSessionProvider);
    final c = ref.read(scanSessionProvider.notifier);
    final scanner = ref.watch(scannerServiceProvider);
    final platform = ref.watch(appPlatformProvider);
    final devices = s.devices.value ?? const <ScannerDevice>[];
    final direct = scanner.capability == ScanCapability.directAcquire;
    final canScan = direct && s.busy == null && (devices.isNotEmpty || platform.isWindows);
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Text(t, style: theme.textTheme.bodySmall),
    );

    return AppCard(
      padding: EdgeInsets.zero,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Row(
            children: [
              Expanded(child: Text('Scanner', style: theme.textTheme.titleMedium)),
              IconButton(
                tooltip: 'Look for scanners again',
                onPressed: s.devices.isLoading ? null : c.refreshDevices,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (s.devices.isLoading)
            const LinearProgressIndicator(minHeight: 2)
          else
            DropdownButtonFormField<String>(
              initialValue: devices.any((d) => d.id == s.deviceId) ? s.deviceId : '',
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Device'),
              items: [
                if (platform.isWindows) const DropdownMenuItem(value: '', child: Text('Windows scan dialog')),
                if (devices.isEmpty && !platform.isWindows)
                  const DropdownMenuItem(value: '', child: Text('No scanner found')),
                for (final d in devices)
                  DropdownMenuItem(
                    value: d.id,
                    child: Text(d.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => c.setDevice(v == null || v.isEmpty ? null : v),
            ),
          label('Source'),
          SegmentedButton<ScanSource>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ScanSource.flatbed, label: Text('Flatbed')),
              ButtonSegment(value: ScanSource.feeder, label: Text('Feeder (ADF)')),
            ],
            selected: {s.source},
            onSelectionChanged: (v) => c.setSource(v.first),
          ),
          label('Colour'),
          SegmentedButton<ScanColorMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ScanColorMode.color, label: Text('Colour')),
              ButtonSegment(value: ScanColorMode.grayscale, label: Text('Grey')),
              ButtonSegment(value: ScanColorMode.text, label: Text('Text')),
            ],
            selected: {s.mode},
            onSelectionChanged: (v) => c.setMode(v.first),
          ),
          label('Resolution'),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final dpi in [150, 200, 300, 600])
                ChoiceChip(label: Text('$dpi DPI'), selected: s.dpi == dpi, onSelected: (_) => c.setDpi(dpi)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: !canScan
                ? null
                : () async {
                    try {
                      final n = await c.scan();
                      showAppMessage(n == 0 ? 'Scan cancelled' : 'Scanned $n page${n == 1 ? '' : 's'}');
                    } catch (e) {
                      showAppMessage('$e', error: true);
                    }
                  },
            icon: const Icon(Icons.document_scanner_outlined, size: 18),
            label: Text(
              s.source == ScanSource.feeder
                  ? 'Scan all pages in feeder'
                  : (s.pages.isEmpty ? 'Scan page' : 'Scan next page'),
            ),
          ),
          if (direct && devices.isEmpty && !s.devices.isLoading && !platform.isWindows)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                'No scanner found. Connect and switch it on, then refresh. You can also use ${scanner.systemAppName} '
                'and import the files below.',
                style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.warning),
              ),
            ),
          label('Automatic fixes'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Straighten tilted pages'),
            value: s.autoStraighten,
            onChanged: c.setAutoStraighten,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Turn sideways pages upright'),
            subtitle: const Text('Pages turned the wrong way up can be flipped with the rotate buttons'),
            value: s.autoPortrait,
            onChanged: c.setAutoPortrait,
          ),
          const Divider(height: AppSpacing.xxl),
          Text('No scanner here?', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: s.busy != null
                ? null
                : () async {
                    final paths = await ref.read(fileServiceProvider).pickImportableFiles();
                    if (paths.isNotEmpty && context.mounted) await _import(context, ref, paths);
                  },
            icon: const Icon(Icons.upload_file, size: 18),
            label: const Text('Import scanned images or PDF'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            onPressed: () async {
              try {
                await scanner.openSystemScanApp();
              } catch (e) {
                showAppMessage('$e', error: true);
              }
            },
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text('Open ${scanner.systemAppName}'),
          ),
        ],
      ),
    );
  }
}

class _PagesPanel extends ConsumerWidget {
  const _PagesPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(scanSessionProvider);
    final c = ref.read(scanSessionProvider.notifier);

    return AppCard(
      padding: EdgeInsets.zero,
      child: FileDropZone(
        dropId: 'scanner',
        label: 'Drop scanned images or PDFs',
        onFiles: (paths) => _import(context, ref, paths),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.md, AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.pages.isEmpty
                          ? 'Pages'
                          : '${s.pages.length} page${s.pages.length == 1 ? '' : 's'} · drag to reorder',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  if (s.pages.isNotEmpty) ...[
                    TextButton.icon(
                      onPressed: s.busy != null ? null : c.autoFixAll,
                      icon: const Icon(Icons.auto_fix_high_outlined, size: 18),
                      label: const Text('Straighten all'),
                    ),
                    TextButton.icon(
                      onPressed: s.busy != null ? null : c.clear,
                      icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                      label: const Text('Clear'),
                    ),
                  ],
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: s.pages.isEmpty
                  ? const EmptyState(
                      icon: Icons.document_scanner_outlined,
                      title: 'No pages yet',
                      message: 'Scan a page, or drop scanned images or PDFs here.',
                    )
                  : ReorderableThumbGrid(
                      itemCount: s.pages.length,
                      onMove: c.move,
                      itemBuilder: (context, i) {
                        final page = s.pages[i];
                        return _PageTile(
                          number: i + 1,
                          page: page,
                          selected: page.id == s.selectedId,
                          onTap: () => c.select(page.id),
                          onDelete: () => c.remove(page.id),
                        );
                      },
                    ),
            ),
            if (s.pages.isNotEmpty) ...[const Divider(), const _OutputBar()],
          ],
        ),
      ),
    );
  }
}

class _PageTile extends StatelessWidget {
  const _PageTile({
    required this.number,
    required this.page,
    required this.selected,
    required this.onTap,
    required this.onDelete,
  });

  final int number;
  final ScanPage page;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: page.thumbnail == null
                    ? const Center(
                        child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : Image.memory(page.thumbnail!, fit: BoxFit.contain, gaplessPlayback: true),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.xs, AppSpacing.xs),
              child: Row(
                children: [
                  Text('$number', style: theme.textTheme.labelMedium),
                  if (page.detectedSkew != null && page.detectedSkew!.abs() >= 0.3) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Tooltip(
                      message: 'Straightened by ${(-page.detectedSkew!).toStringAsFixed(1)}°',
                      child: const StatusPill('auto', tone: PillTone.info, compact: true),
                    ),
                  ],
                  const Spacer(),
                  IconButton(
                    tooltip: 'Delete page',
                    constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                    padding: EdgeInsets.zero,
                    iconSize: 16,
                    onPressed: onDelete,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutputBar extends ConsumerStatefulWidget {
  const _OutputBar();

  @override
  ConsumerState<_OutputBar> createState() => _OutputBarState();
}

class _OutputBarState extends ConsumerState<_OutputBar> {
  bool _fitA4 = false;

  ScanSessionController get _c => ref.read(scanSessionProvider.notifier);

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      showAppMessage('$e', error: true);
    }
  }

  Future<void> _savePdf() => _run(() async {
    final pdf = await _c.buildPdf(fitA4: _fitA4);
    final saved = await ref
        .read(fileServiceProvider)
        .saveCopy(suggestedName: 'scan_${_stamp()}.pdf', bytes: pdf, mimeType: 'application/pdf');
    if (saved) showAppMessage('Saved PDF (${(pdf.length / 1024).round()} KB)');
  });

  Future<void> _saveImages(OutputFormat format) => _run(() async {
    final pages = await _c.renderPages(format: format, quality: 92);
    final files = ref.read(fileServiceProvider);
    for (final (i, bytes) in pages.indexed) {
      final ok = await files.saveCopy(
        suggestedName: 'scan_${_stamp()}_p${i + 1}.${format.extension}',
        bytes: bytes,
        mimeType: format.mimeType,
      );
      if (!ok) break;
    }
  });

  Future<void> _toStudio() => _run(() async {
    final pdf = await _c.buildPdf(fitA4: _fitA4);
    await ref.read(documentsActionsProvider).importBytes(pdf, 'scan_${_stamp()}.pdf', DocumentSource.scanner);
    showAppMessage('Added to Document Studio');
  });

  Future<void> _print() => _run(() async {
    final pdf = await _c.buildPdf(fitA4: true);
    await ref.read(printServiceProvider).printWithDialog(pdf, jobName: 'Scan', format: PdfPageFormat.a4);
  });

  static String _stamp() => DateTime.now().toIso8601String().substring(0, 16).replaceAll(RegExp(r'[:T]'), '-');

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(scanSessionProvider.select((s) => s.busy)) != null;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          FilterChip(
            label: const Text('Fit pages to A4'),
            selected: _fitA4,
            onSelected: (v) => setState(() => _fitA4 = v),
          ),
          FilledButton.icon(
            onPressed: busy ? null : _savePdf,
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
            label: const Text('Save PDF'),
          ),
          OutlinedButton(onPressed: busy ? null : () => _saveImages(OutputFormat.jpeg), child: const Text('Save JPG')),
          OutlinedButton(onPressed: busy ? null : () => _saveImages(OutputFormat.png), child: const Text('Save PNG')),
          OutlinedButton.icon(
            onPressed: busy ? null : _toStudio,
            icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
            label: const Text('Add to Studio'),
          ),
          IconButton(tooltip: 'Print', onPressed: busy ? null : _print, icon: const Icon(Icons.print_outlined)),
          IconButton(
            tooltip: 'Compress in PDF Tools',
            onPressed: busy ? null : () => context.go(AppSections.pdfTools.path),
            icon: const Icon(Icons.compress),
          ),
        ],
      ),
    );
  }
}

class _PageEditor extends ConsumerStatefulWidget {
  const _PageEditor();

  @override
  ConsumerState<_PageEditor> createState() => _PageEditorState();
}

class _PageEditorState extends ConsumerState<_PageEditor> {
  String? _forId;
  PhotoOrientation? _forOrientation;
  EditPreview? _preview;

  Future<void> _ensurePreview(ScanPage page) async {
    final o = PhotoOrientation(
      quarterTurns: page.orientation.quarterTurns,
      fineRotation: page.orientation.fineRotation,
    );
    if (_forId == page.id &&
        _forOrientation?.quarterTurns == o.quarterTurns &&
        _forOrientation?.fineRotation == o.fineRotation) {
      return;
    }
    _forId = page.id;
    _forOrientation = o;
    final preview = await buildEditPreview(page.source, o, maxSide: 1200);
    if (mounted && _forId == page.id) setState(() => _preview = preview);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final page = ref.watch(scanSessionProvider.select((s) => s.selected));
    final c = ref.read(scanSessionProvider.notifier);
    if (page == null) {
      return const AppCard(
        child: EmptyState(
          icon: Icons.crop_outlined,
          title: 'Select a page',
          message: 'Crop, rotate and adjust it here.',
        ),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensurePreview(page));
    final preview = _forId == page.id ? _preview : null;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.sm, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(page.name, style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                ),
                IconButton(
                  tooltip: 'Rotate left',
                  onPressed: () => c.rotate(page.id, -1),
                  icon: const Icon(Icons.rotate_left),
                ),
                IconButton(
                  tooltip: 'Rotate right',
                  onPressed: () => c.rotate(page.id, 1),
                  icon: const Icon(Icons.rotate_right),
                ),
                IconButton(
                  tooltip: 'Reset crop',
                  onPressed: () => c.setCrop(page.id, NormRect.full),
                  icon: const Icon(Icons.crop_free),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 360,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: preview == null
                  ? const Center(child: CircularProgressIndicator())
                  : CropCanvas(
                      image: preview.png,
                      imageWidth: preview.fullWidth,
                      imageHeight: preview.fullHeight,
                      crop: page.crop,
                      brightness: page.brightness,
                      contrast: page.contrast,
                      onCropChanged: (r) => c.setCrop(page.id, r),
                    ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
              children: [
                Text('Drag the frame to crop; corners resize it.', style: theme.textTheme.bodySmall),
                _Slider(
                  label: 'Straighten',
                  value: page.orientation.fineRotation,
                  min: -10,
                  max: 10,
                  format: (v) => '${v.toStringAsFixed(1)}°',
                  onChanged: (v) => c.straighten(page.id, v),
                ),
                _Slider(
                  label: 'Brightness',
                  value: page.brightness,
                  min: -0.5,
                  max: 0.5,
                  format: (v) => '${(v * 100).round()}',
                  onChanged: (v) => c.setAdjustments(page.id, brightness: v),
                ),
                _Slider(
                  label: 'Contrast',
                  value: page.contrast,
                  min: -0.5,
                  max: 0.5,
                  format: (v) => '${(v * 100).round()}',
                  onChanged: (v) => c.setAdjustments(page.id, contrast: v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Slider extends StatefulWidget {
  const _Slider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
  });

  final String label;
  final double value, min, max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;

  @override
  State<_Slider> createState() => _SliderState();
}

class _SliderState extends State<_Slider> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final v = _drag ?? widget.value;
    return Row(
      children: [
        SizedBox(width: 78, child: Text(widget.label, style: Theme.of(context).textTheme.bodySmall)),
        Expanded(
          child: Slider(
            value: v.clamp(widget.min, widget.max),
            min: widget.min,
            max: widget.max,
            divisions: 40,
            onChanged: (x) => setState(() => _drag = x),
            onChangeEnd: (x) {
              setState(() => _drag = null);
              widget.onChanged(x);
            },
          ),
        ),
        SizedBox(
          width: 44,
          child: InkWell(
            onTap: v == 0 ? null : () => widget.onChanged(0),
            child: Text(widget.format(v), textAlign: TextAlign.end),
          ),
        ),
      ],
    );
  }
}
