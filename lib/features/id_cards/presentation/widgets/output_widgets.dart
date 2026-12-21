import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../services/files/file_service.dart';
import '../../../../services/printing/print_service.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../documents/domain/document_item.dart';
import '../../../documents/presentation/documents_controller.dart';
import '../../../photo_tools/presentation/widgets/photo_widgets.dart';
import '../../data/id_card_repositories.dart';
import '../../domain/card_layout.dart';
import '../../domain/print_calibration.dart';
import '../id_cards_controller.dart';

/// Which calibration the Calibration tab opens with.
class CalibrationTargetController extends Notifier<(CalibrationMedia, String?)> {
  @override
  (CalibrationMedia, String?) build() => (CalibrationMedia.a4, null);
  void set(CalibrationMedia media, String? printer) => state = (media, printer);
}

final calibrationTargetProvider = NotifierProvider<CalibrationTargetController, (CalibrationMedia, String?)>(
  CalibrationTargetController.new,
);

/// Printer choice, calibration status and print-scale adjustment.
class PrinterCalibrationPanel extends ConsumerWidget {
  const PrinterCalibrationPanel({super.key, required this.media, required this.printer, required this.onPrinter});

  final CalibrationMedia media;
  final String? printer;
  final ValueChanged<String?> onPrinter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final printers = ref.watch(printersProvider).value ?? const [];
    final cal = calibrationFor(ref.watch(calibrationsProvider).value ?? const [], printer, media);
    final repo = ref.read(calibrationRepositoryProvider);
    final names = {for (final p in printers) p.name};

    Future<void> saveScale({double? x, double? y}) => repo.save(
      cal.copyWith(
        printerName: printer,
        scaleXPercent: x ?? cal.scaleXPercent,
        scaleYPercent: y ?? cal.scaleYPercent,
        updatedAt: DateTime.now(),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          initialValue: names.contains(printer) ? printer : '',
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Printer'),
          items: [
            const DropdownMenuItem(value: '', child: Text('Choose in the print dialog')),
            for (final p in printers)
              DropdownMenuItem(
                value: p.name,
                child: Text(p.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => onPrinter(v == null || v.isEmpty ? null : v),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: cal.isIdentity ? context.appColors.warningContainer : context.appColors.successContainer,
            borderRadius: AppRadius.mdAll,
          ),
          child: Text(
            cal.isIdentity
                ? 'Not calibrated${printer == null ? '' : ' for $printer'}. Cards print at nominal size; '
                      'calibrate if they come out shifted or the wrong size.'
                : 'Calibrated${cal.printerName == null ? ' (any printer)' : ''}'
                      '${cal.updatedAt == null ? '' : ' on ${MaterialLocalizations.of(context).formatShortDate(cal.updatedAt!)}'}'
                      ': scale ${cal.scaleXPercent.toStringAsFixed(1)}% × ${cal.scaleYPercent.toStringAsFixed(1)}%, '
                      'offset ${cal.offsetXMm.toStringAsFixed(1)} / ${cal.offsetYMm.toStringAsFixed(1)} mm.',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Print scale adjustment', style: theme.textTheme.bodySmall),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: NumberField(
                label: 'Horizontal',
                suffix: '%',
                value: double.parse(cal.scaleXPercent.toStringAsFixed(2)),
                onChanged: (v) => v != null && v >= 80 && v <= 120 ? saveScale(x: v) : null,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: NumberField(
                label: 'Vertical',
                suffix: '%',
                value: double.parse(cal.scaleYPercent.toStringAsFixed(2)),
                onChanged: (v) => v != null && v >= 80 && v <= 120 ? saveScale(y: v) : null,
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              ref.read(calibrationTargetProvider.notifier).set(media, printer);
              ref.read(idCardsProvider.notifier).showTab(IdCardsTab.calibration);
            },
            icon: const Icon(Icons.straighten, size: 18),
            label: const Text('Calibrate this printer…'),
          ),
        ),
      ],
    );
  }
}

/// Saved layout dropdown with save/delete.
class LayoutPicker extends ConsumerWidget {
  const LayoutPicker({super.key, required this.target});
  final LayoutTarget target;

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save layout'),
        content: SizedBox(
          width: 340,
          child: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Name',
              hintText: target == LayoutTarget.a4 ? 'e.g. Aadhaar – 5 per A4' : 'e.g. Evolis double-sided',
            ),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    final layout = ref.read(idCardsProvider.notifier).layoutFromCurrent(name.trim(), target);
    await ref.read(cardLayoutsRepositoryProvider).save(layout);
    showAppMessage('Saved layout "${layout.name}"');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layouts = (ref.watch(cardLayoutsProvider).value ?? const []).where((l) => l.target == target).toList();
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            initialValue: null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Saved layouts'),
            hint: Text(layouts.isEmpty ? 'None saved yet' : 'Apply a saved layout'),
            items: [
              for (final l in layouts)
                DropdownMenuItem(
                  value: l.id,
                  child: Text(l.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (id) {
              final l = layouts.firstWhere((x) => x.id == id);
              ref.read(idCardsProvider.notifier).applyLayout(l);
              showAppMessage('Applied "${l.name}"');
            },
          ),
        ),
        IconButton(
          tooltip: 'Save current settings as a layout',
          onPressed: () => _save(context, ref),
          icon: const Icon(Icons.bookmark_add_outlined),
        ),
        if (layouts.isNotEmpty)
          PopupMenuButton<String>(
            tooltip: 'Delete a layout',
            icon: const Icon(Icons.delete_outline),
            itemBuilder: (_) => [
              for (final l in layouts) PopupMenuItem(value: l.id, child: Text('Delete "${l.name}"')),
            ],
            onSelected: (id) => ref.read(cardLayoutsRepositoryProvider).delete(id),
          ),
      ],
    );
  }
}

/// Print / Save PDF / Add to Document Studio for a generated PDF.
class PdfOutputActions extends ConsumerWidget {
  const PdfOutputActions({
    super.key,
    required this.pdf,
    required this.format,
    required this.fileName,
    required this.printer,
  });

  final Uint8List? pdf;
  final PdfPageFormat format;
  final String fileName;
  final String? printer;

  Future<void> _print(WidgetRef ref) async {
    final bytes = pdf!;
    final service = ref.read(printServiceProvider);
    try {
      if (printer != null) {
        final match = (await service.listPrinters()).where((p) => p.name == printer).firstOrNull;
        if (match != null) {
          final ok = await service.printDirect(bytes, printerUrl: match.url, jobName: fileName, format: format);
          if (ok) showAppMessage('Sent to $printer');
          return;
        }
      }
      await service.printWithDialog(bytes, jobName: fileName, format: format);
    } catch (e) {
      showAppMessage('$e', error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = pdf != null;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.end,
      children: [
        OutlinedButton.icon(
          onPressed: !ready
              ? null
              : () async {
                  await ref.read(documentsActionsProvider).importBytes(pdf!, fileName, DocumentSource.photoTools);
                  showAppMessage('Added to Document Studio');
                },
          icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
          label: const Text('Add to Studio'),
        ),
        OutlinedButton.icon(
          onPressed: !ready
              ? null
              : () async {
                  final saved = await ref
                      .read(fileServiceProvider)
                      .saveCopy(suggestedName: fileName, bytes: pdf!, mimeType: 'application/pdf');
                  if (saved) showAppMessage('Saved $fileName');
                },
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
          label: const Text('Export PDF'),
        ),
        FilledButton.icon(
          onPressed: !ready ? null : () => _print(ref),
          icon: const Icon(Icons.print, size: 18),
          label: Text(printer == null ? 'Print…' : 'Print to $printer'),
        ),
      ],
    );
  }
}

/// Live PDF preview with an "actual size" reminder.
class PdfPreviewPanel extends StatelessWidget {
  const PdfPreviewPanel({super.key, required this.pdf, required this.version, required this.format, this.empty});
  final Uint8List? pdf;
  final int version;
  final PdfPageFormat format;
  final Widget? empty;

  @override
  Widget build(BuildContext context) {
    if (pdf == null) return empty ?? const SizedBox.shrink();
    return PdfPreview(
      key: ValueKey(version),
      build: (_) async => pdf!,
      useActions: false,
      canDebug: false,
      canChangeOrientation: false,
      canChangePageFormat: false,
      initialPageFormat: format,
      pdfPreviewPageDecoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
      ),
    );
  }
}
