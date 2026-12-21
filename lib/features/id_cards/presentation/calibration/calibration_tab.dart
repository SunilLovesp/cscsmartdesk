import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../services/printing/print_service.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../photo_tools/presentation/widgets/photo_widgets.dart';
import '../../data/card_pdf.dart';
import '../../data/id_card_repositories.dart';
import '../../domain/card_sheet_plan.dart';
import '../../domain/print_calibration.dart';
import '../id_cards_controller.dart';
import '../widgets/output_widgets.dart';

/// Measure a printed test page and save corrections for a printer.
class CalibrationTab extends ConsumerStatefulWidget {
  const CalibrationTab({super.key});

  @override
  ConsumerState<CalibrationTab> createState() => _CalibrationTabState();
}

class _CalibrationTabState extends ConsumerState<CalibrationTab> {
  double? _h, _v, _left, _top, _backLeft, _backTop;
  bool _withBack = true;
  Uint8List? _pdf;
  int _version = 0;
  (CalibrationMedia, bool, double, double)? _pdfFor;

  CalibrationMedia get _media => ref.read(calibrationTargetProvider).$1;
  String? get _printer => ref.read(calibrationTargetProvider).$2;

  Future<void> _ensurePdf() async {
    final s = ref.read(idCardsProvider);
    final key = (_media, _withBack, s.cardWidthMm, s.cardHeightMm);
    if (_pdfFor == key) return;
    final bytes = await buildCalibrationPdf(_media, withBack: _withBack, cardW: s.cardWidthMm, cardH: s.cardHeightMm);
    if (!mounted) return;
    setState(() {
      _pdf = bytes;
      _pdfFor = key;
      _version++;
    });
  }

  PdfPageFormat get _format {
    final s = ref.read(idCardsProvider);
    return _media == CalibrationMedia.a4
        ? const PdfPageFormat(a4WidthMm * PdfPageFormat.mm, a4HeightMm * PdfPageFormat.mm, marginAll: 0)
        : PdfPageFormat(s.cardWidthMm * PdfPageFormat.mm, s.cardHeightMm * PdfPageFormat.mm, marginAll: 0);
  }

  PrintCalibration? _computed() {
    final t = CalibrationTarget.of(_media);
    if ([_h, _v, _left, _top].any((v) => v == null || v <= 0)) return null;
    return calibrationFrom(
      CalibrationMeasurement(
        expectedLength: t.rulerLength,
        measuredHorizontal: _h!,
        measuredVertical: _v!,
        expectedLeft: t.crossLeft,
        expectedTop: t.crossTop,
        measuredLeft: _left!,
        measuredTop: _top!,
        measuredBackLeft: _withBack ? _backLeft : null,
        measuredBackTop: _withBack ? _backTop : null,
      ),
      printerName: _printer,
      media: _media,
    );
  }

  void _reset() => setState(() => _h = _v = _left = _top = _backLeft = _backTop = null);

  @override
  Widget build(BuildContext context) {
    final target = ref.watch(calibrationTargetProvider);
    ref.watch(idCardsProvider.select((s) => (s.cardWidthMm, s.cardHeightMm)));
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensurePdf());
    final theme = Theme.of(context);
    final media = target.$1, printer = target.$2;
    final t = CalibrationTarget.of(media);
    final printers = ref.watch(printersProvider).value ?? const [];
    final saved = ref.watch(calibrationsProvider).value ?? const <PrintCalibration>[];
    final current = calibrationFor(saved, printer, media);
    final computed = _computed();
    final len = t.rulerLength.toStringAsFixed(0);

    Widget step(String n, String title) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Row(
        children: [
          CircleAvatar(radius: 11, child: Text(n, style: theme.textTheme.labelSmall)),
          const SizedBox(width: AppSpacing.sm),
          Text(title, style: theme.textTheme.titleSmall),
        ],
      ),
    );
    Widget measure(String letter, String what, String expected, double? value, ValueChanged<double?> set) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: NumberField(label: '$letter. $what', hint: expected, suffix: 'mm', value: value, onChanged: set),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 400,
          child: AppCard(
            padding: EdgeInsets.zero,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text(
                  'Calibration makes cards print at their true size and position on your printer. '
                  'Do it once per printer, and again if prints start to drift.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                SegmentedButton<CalibrationMedia>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: CalibrationMedia.a4, label: Text('A4 sheets')),
                    ButtonSegment(value: CalibrationMedia.pvc, label: Text('PVC card')),
                  ],
                  selected: {media},
                  onSelectionChanged: (v) {
                    ref.read(calibrationTargetProvider.notifier).set(v.first, printer);
                    _reset();
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: printers.any((p) => p.name == printer) ? printer : '',
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Printer'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Any printer (default)')),
                    for (final p in printers) DropdownMenuItem(value: p.name, child: Text(p.name)),
                  ],
                  onChanged: (v) =>
                      ref.read(calibrationTargetProvider.notifier).set(media, v == null || v.isEmpty ? null : v),
                ),
                step('1', 'Print the test page'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include a back page'),
                  subtitle: const Text('Print double-sided to check how the back lines up'),
                  value: _withBack,
                  onChanged: (v) => setState(() => _withBack = v),
                ),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: _pdf == null
                          ? null
                          : () => ref
                                .read(printServiceProvider)
                                .printWithDialog(_pdf!, jobName: 'SmartDesk calibration', format: _format),
                      icon: const Icon(Icons.print, size: 18),
                      label: const Text('Print test page'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Print at 100% / "Actual size", with any "fit to page" option off.',
                  style: theme.textTheme.bodySmall,
                ),
                step('2', 'Measure with a ruler'),
                measure('A', 'Horizontal ruler 0–$len', 'should be $len', _h, (v) => setState(() => _h = v)),
                measure('B', 'Vertical ruler 0–$len', 'should be $len', _v, (v) => setState(() => _v = v)),
                measure(
                  'C',
                  'Left edge to vertical ruler',
                  'should be ${t.crossLeft.toStringAsFixed(0)}',
                  _left,
                  (v) => setState(() => _left = v),
                ),
                measure(
                  'D',
                  'Top edge to horizontal ruler',
                  'should be ${t.crossTop.toStringAsFixed(0)}',
                  _top,
                  (v) => setState(() => _top = v),
                ),
                if (_withBack) ...[
                  measure(
                    'E',
                    'Back: left edge to vertical ruler',
                    'optional',
                    _backLeft,
                    (v) => setState(() => _backLeft = v),
                  ),
                  measure(
                    'F',
                    'Back: top edge to horizontal ruler',
                    'optional',
                    _backTop,
                    (v) => setState(() => _backTop = v),
                  ),
                ],
                step('3', 'Save'),
                if (computed == null)
                  Text('Enter A–D to calculate the correction.', style: theme.textTheme.bodySmall)
                else ...[
                  _CorrectionSummary(c: computed),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: () async {
                      await ref.read(calibrationRepositoryProvider).save(computed);
                      showAppMessage('Calibration saved${printer == null ? '' : ' for $printer'}');
                      _reset();
                    },
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Save calibration'),
                  ),
                ],
                const Divider(height: AppSpacing.xxl),
                Text('Current correction', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                _ManualCorrection(calibration: current, printer: printer),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: PdfPreviewPanel(pdf: _pdf, version: _version, format: _format),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _SavedCalibrations(saved: saved),
            ],
          ),
        ),
      ],
    );
  }
}

class _CorrectionSummary extends StatelessWidget {
  const _CorrectionSummary({required this.c});
  final PrintCalibration c;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String mm(double v) => '${v >= 0 ? '+' : ''}${v.toStringAsFixed(2)} mm';
    final big = (c.scaleXPercent - 100).abs() > 5 || (c.scaleYPercent - 100).abs() > 5 || c.offsetXMm.abs() > 10;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: big ? context.appColors.warningContainer : context.appColors.infoContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Text(
        'Scale ${c.scaleXPercent.toStringAsFixed(2)}% × ${c.scaleYPercent.toStringAsFixed(2)}%\n'
        'Shift ${mm(c.offsetXMm)} horizontally, ${mm(c.offsetYMm)} vertically\n'
        'Back shift ${mm(c.backOffsetXMm)}, ${mm(c.backOffsetYMm)}'
        '${big ? '\nThis is a large correction. Check the print dialog was at 100% and re-measure.' : ''}',
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
      ),
    );
  }
}

/// Direct editing of the stored correction (fine-tuning after a test print).
class _ManualCorrection extends ConsumerWidget {
  const _ManualCorrection({required this.calibration, required this.printer});
  final PrintCalibration calibration;
  final String? printer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = calibration;
    Future<void> save(PrintCalibration next) =>
        ref.read(calibrationRepositoryProvider).save(next.copyWith(printerName: printer, updatedAt: DateTime.now()));
    Widget field(String label, String suffix, double value, PrintCalibration Function(double) apply) => Expanded(
      child: NumberField(
        signed: suffix == 'mm',
        label: label,
        suffix: suffix,
        value: double.parse(value.toStringAsFixed(2)),
        onChanged: (v) => v == null ? null : save(apply(v)),
      ),
    );
    const gap = SizedBox(width: AppSpacing.sm);
    return Column(
      children: [
        Row(
          children: [
            field('Scale X', '%', c.scaleXPercent, (v) => c.copyWith(scaleXPercent: v.clamp(80, 120))),
            gap,
            field('Scale Y', '%', c.scaleYPercent, (v) => c.copyWith(scaleYPercent: v.clamp(80, 120))),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            field('Shift X', 'mm', c.offsetXMm, (v) => c.copyWith(offsetXMm: v)),
            gap,
            field('Shift Y', 'mm', c.offsetYMm, (v) => c.copyWith(offsetYMm: v)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            field('Back shift X', 'mm', c.backOffsetXMm, (v) => c.copyWith(backOffsetXMm: v)),
            gap,
            field('Back shift Y', 'mm', c.backOffsetYMm, (v) => c.copyWith(backOffsetYMm: v)),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: c.isIdentity ? null : () => ref.read(calibrationRepositoryProvider).delete(c),
            child: const Text('Reset to no correction'),
          ),
        ),
        Text(
          'Positive shifts move output right/down; negative shifts move it left/up.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _SavedCalibrations extends ConsumerWidget {
  const _SavedCalibrations({required this.saved});
  final List<PrintCalibration> saved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    if (saved.isEmpty) {
      return AppCard(child: Text('No saved calibrations yet.', style: theme.textTheme.bodySmall));
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        children: [
          for (final c in saved)
            ListTile(
              dense: true,
              leading: Icon(c.media == CalibrationMedia.a4 ? Icons.description_outlined : Icons.credit_card),
              title: Text('${c.printerName ?? 'Any printer'} · ${c.media == CalibrationMedia.a4 ? 'A4' : 'PVC'}'),
              subtitle: Text(
                'Scale ${c.scaleXPercent.toStringAsFixed(1)}% × ${c.scaleYPercent.toStringAsFixed(1)}% · '
                'shift ${c.offsetXMm.toStringAsFixed(1)}, ${c.offsetYMm.toStringAsFixed(1)} mm',
              ),
              trailing: IconButton(
                tooltip: 'Delete',
                onPressed: () => ref.read(calibrationRepositoryProvider).delete(c),
                icon: const Icon(Icons.delete_outline, size: 18),
              ),
              onTap: () => ref.read(calibrationTargetProvider.notifier).set(c.media, c.printerName),
            ),
        ],
      ),
    );
  }
}
