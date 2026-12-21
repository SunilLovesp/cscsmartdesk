import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/empty_state.dart';
import '../../../photo_tools/presentation/widgets/photo_widgets.dart';
import '../../data/card_pdf.dart';
import '../../data/id_card_repositories.dart';
import '../../domain/card_layout.dart';
import '../../domain/card_sheet_plan.dart';
import '../../domain/print_calibration.dart';
import '../id_cards_controller.dart';
import '../widgets/output_widgets.dart';

/// CR80 PVC printing: card printers (one page per side) or inkjet PVC trays.
class PvcTab extends ConsumerStatefulWidget {
  const PvcTab({super.key});

  @override
  ConsumerState<PvcTab> createState() => _PvcTabState();
}

class _PvcTabState extends ConsumerState<PvcTab> {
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

  PdfPageFormat _format(IdCardsState s) => s.pvc.media == PvcMedia.trayA4
      ? const PdfPageFormat(a4WidthMm * PdfPageFormat.mm, a4HeightMm * PdfPageFormat.mm, marginAll: 0)
      : PdfPageFormat(s.cardWidthMm * PdfPageFormat.mm, s.cardHeightMm * PdfPageFormat.mm, marginAll: 0);

  void _rebuild() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      final s = ref.read(idCardsProvider);
      if (s.printable.isEmpty) {
        if (mounted) setState(() => _pdf = null);
        return;
      }
      final cal = calibrationFor(ref.read(calibrationsProvider).value ?? const [], s.pvcPrinter, CalibrationMedia.pvc);
      final bytes = await buildPvcPdf(
        cards: s.printable,
        cardW: s.cardWidthMm,
        cardH: s.cardHeightMm,
        pvc: s.pvc,
        calibration: cal,
      );
      if (mounted) {
        setState(() {
          _pdf = bytes;
          _version++;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(idCardsProvider, (a, b) {
      if (a?.pvc != b.pvc || a?.cards != b.cards || a?.pvcPrinter != b.pvcPrinter) _rebuild();
    });
    ref.listen(calibrationsProvider, (_, _) => _rebuild());
    final s = ref.watch(idCardsProvider);
    final c = ref.read(idCardsProvider.notifier);
    final theme = Theme.of(context);
    final pvc = s.pvc;
    void set(PvcSettings v) => c.setPvc(v);
    final cards = s.printable;
    final pages = cards.fold<int>(0, (n, card) => n + 1 + (pvc.doubleSided && card.back != null ? 1 : 0));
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
                const LayoutPicker(target: LayoutTarget.pvc),
                label('Sides'),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: false, label: Text('Single-sided')),
                    ButtonSegment(value: true, label: Text('Double-sided')),
                  ],
                  selected: {pvc.doubleSided},
                  onSelectionChanged: (v) => set(pvc.copyWith(doubleSided: v.first)),
                ),
                label('Printer type'),
                RadioGroup<PvcMedia>(
                  groupValue: pvc.media,
                  onChanged: (v) => set(pvc.copyWith(media: v!)),
                  child: Column(
                    children: [
                      for (final m in PvcMedia.values)
                        RadioListTile<PvcMedia>(
                          contentPadding: EdgeInsets.zero,
                          value: m,
                          title: Text(m.label),
                          subtitle: Text(
                            m == PvcMedia.cardPage
                                ? 'Each side is a ${s.cardWidthMm} × ${s.cardHeightMm} mm page. Select the CR80 card size in the printer driver.'
                                : 'The card is placed on an A4 page at the tray position below.',
                          ),
                        ),
                    ],
                  ),
                ),
                if (pvc.media == PvcMedia.trayA4)
                  Row(
                    children: [
                      Expanded(
                        child: NumberField(
                          label: 'Card left',
                          suffix: 'mm',
                          value: pvc.trayXMm,
                          onChanged: (v) => v == null ? null : set(pvc.copyWith(trayXMm: v)),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: NumberField(
                          label: 'Card top',
                          suffix: 'mm',
                          value: pvc.trayYMm,
                          onChanged: (v) => v == null ? null : set(pvc.copyWith(trayYMm: v)),
                        ),
                      ),
                    ],
                  ),
                label('Front / back alignment'),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Rotate back 180°'),
                  subtitle: const Text('Turn on if the back prints upside down (printer flips end-over-end).'),
                  value: pvc.rotateBack180,
                  onChanged: pvc.doubleSided ? (v) => set(pvc.copyWith(rotateBack180: v)) : null,
                ),
                NumberField(
                  label: 'Bleed',
                  suffix: 'mm',
                  hint: '0',
                  value: pvc.bleedMm,
                  onChanged: (v) => set(pvc.copyWith(bleedMm: (v ?? 0).clamp(0, 3))),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Bleed extends the image past the card edge so edge-to-edge printers leave no white rim. '
                  'Use 0.5–1 mm if your printer prints edge to edge.',
                  style: theme.textTheme.bodySmall,
                ),
                const Divider(height: AppSpacing.xxl),
                PrinterCalibrationPanel(media: CalibrationMedia.pvc, printer: s.pvcPrinter, onPrinter: c.setPvcPrinter),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('PVC print preview', style: theme.textTheme.titleSmall),
                            if (cards.isNotEmpty)
                              Text(
                                '${cards.length} card${cards.length == 1 ? '' : 's'} · $pages page${pages == 1 ? '' : 's'}'
                                '${pvc.doubleSided ? ' (front, then back)' : ''}',
                                style: theme.textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      PdfOutputActions(pdf: _pdf, format: _format(s), fileName: 'pvc_cards.pdf', printer: s.pvcPrinter),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Text(
                    'Direct printing is used when a printer is chosen and the system supports it; otherwise the print '
                    'dialog opens. In the dialog, keep the scale at 100%.',
                    style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.warning),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Divider(),
                Expanded(
                  child: PdfPreviewPanel(
                    pdf: _pdf,
                    version: _version,
                    format: _format(s),
                    empty: const EmptyState(
                      icon: Icons.credit_card,
                      title: 'No cards ready',
                      message: 'Prepare cards in the Cards tab first.',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
