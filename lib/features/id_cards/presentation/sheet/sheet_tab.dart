import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_card.dart';
import '../../../../widgets/empty_state.dart';
import '../../../photo_tools/domain/photo_sheet.dart' show CutGuides;
import '../../../photo_tools/presentation/widgets/photo_widgets.dart';
import '../../data/card_pdf.dart';
import '../../data/id_card_repositories.dart';
import '../../domain/card_layout.dart';
import '../../domain/card_sheet_plan.dart';
import '../../domain/print_calibration.dart';
import '../id_cards_controller.dart';
import '../widgets/output_widgets.dart';

const _a4 = PdfPageFormat(a4WidthMm * PdfPageFormat.mm, a4HeightMm * PdfPageFormat.mm, marginAll: 0);

/// Multi-card A4 layout with calibration applied.
class SheetTab extends ConsumerStatefulWidget {
  const SheetTab({super.key});

  @override
  ConsumerState<SheetTab> createState() => _SheetTabState();
}

class _SheetTabState extends ConsumerState<SheetTab> {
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
      final s = ref.read(idCardsProvider);
      final cards = s.printable;
      if (cards.isEmpty) {
        if (mounted) setState(() => _pdf = null);
        return;
      }
      final cal = calibrationFor(ref.read(calibrationsProvider).value ?? const [], s.sheetPrinter, CalibrationMedia.a4);
      final bytes = await buildCardSheetPdf(
        cards: cards,
        cardW: s.cardWidthMm,
        cardH: s.cardHeightMm,
        settings: s.sheet,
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
      if (a?.sheet != b.sheet ||
          a?.printable.length != b.printable.length ||
          a?.cards != b.cards ||
          a?.sheetPrinter != b.sheetPrinter) {
        _rebuild();
      }
    });
    ref.listen(calibrationsProvider, (_, _) => _rebuild());
    final s = ref.watch(idCardsProvider);
    final c = ref.read(idCardsProvider.notifier);
    final theme = Theme.of(context);
    final sheet = s.sheet;
    final cards = s.printable;
    final plan = planCardSheet(
      cardW: s.cardWidthMm,
      cardH: s.cardHeightMm,
      settings: sheet,
      hasBack: [for (final card in cards) card.back != null],
    );
    void set(CardSheetSettings v) => c.setSheet(v);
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
                const LayoutPicker(target: LayoutTarget.a4),
                label('Cards per A4 sheet'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final n in [1, 2, 4, 5])
                      ChoiceChip(
                        label: Text('$n'),
                        selected: sheet.cardsPerSheet == n,
                        onSelected: (_) => set(sheet.withCardsPerSheet(n)),
                      ),
                    ChoiceChip(
                      label: const Text('Custom'),
                      selected: sheet.cardsPerSheet == 0,
                      onSelected: (_) => set(sheet.copyWith(cardsPerSheet: 0)),
                    ),
                  ],
                ),
                if (sheet.cardsPerSheet == 0) ...[
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: NumberField(
                          label: 'Columns',
                          decimals: false,
                          value: sheet.customColumns,
                          onChanged: (v) =>
                              v == null ? null : set(sheet.copyWith(customColumns: v.round().clamp(1, 6))),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: NumberField(
                          label: 'Rows',
                          decimals: false,
                          value: sheet.customRows,
                          onChanged: (v) => v == null ? null : set(sheet.copyWith(customRows: v.round().clamp(1, 10))),
                        ),
                      ),
                    ],
                  ),
                ],
                label('Front and back'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final a in CardArrangement.values)
                      ChoiceChip(
                        label: Text(a.label),
                        selected: sheet.arrangement == a,
                        onSelected: (_) => set(sheet.copyWith(arrangement: a)),
                      ),
                  ],
                ),
                if (sheet.arrangement == CardArrangement.duplex)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      'Prints fronts on page 1 and backs on page 2, mirrored for a long-edge flip. '
                      'Use the back offsets in Calibration if the sides do not line up.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                label('Spacing'),
                Row(
                  children: [
                    Expanded(
                      child: NumberField(
                        label: 'Margin',
                        suffix: 'mm',
                        value: sheet.marginMm,
                        onChanged: (v) => v == null ? null : set(sheet.copyWith(marginMm: v.clamp(0, 40))),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: NumberField(
                        label: 'Card gap',
                        suffix: 'mm',
                        value: sheet.gapMm,
                        onChanged: (v) => v == null ? null : set(sheet.copyWith(gapMm: v.clamp(0, 40))),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: NumberField(
                        label: 'Front–back',
                        suffix: 'mm',
                        value: sheet.pairGapMm,
                        onChanged: (v) => v == null ? null : set(sheet.copyWith(pairGapMm: v.clamp(0, 40))),
                      ),
                    ),
                  ],
                ),
                label('Alignment on the page'),
                SegmentedButton<SheetAlign>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: SheetAlign.top, label: Text('Top')),
                    ButtonSegment(value: SheetAlign.center, label: Text('Centre')),
                  ],
                  selected: {sheet.align},
                  onSelectionChanged: (v) => set(sheet.copyWith(align: v.first)),
                ),
                label('Cutting lines'),
                SegmentedButton<CutGuides>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: CutGuides.none, label: Text('None')),
                    ButtonSegment(value: CutGuides.lines, label: Text('Outlines')),
                    ButtonSegment(value: CutGuides.cropMarks, label: Text('Crop marks')),
                  ],
                  selected: {sheet.guides},
                  onSelectionChanged: (v) => set(sheet.copyWith(guides: v.first)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Rounded corners'),
                  subtitle: const Text('Like a real card (3.18 mm radius)'),
                  value: sheet.roundCorners,
                  onChanged: (v) => set(sheet.copyWith(roundCorners: v)),
                ),
                const Divider(height: AppSpacing.xxl),
                PrinterCalibrationPanel(
                  media: CalibrationMedia.a4,
                  printer: s.sheetPrinter,
                  onPrinter: c.setSheetPrinter,
                ),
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
                        child: _PlanSummary(plan: plan, sheet: sheet, cards: cards.length, notReady: s.notReady),
                      ),
                      PdfOutputActions(pdf: _pdf, format: _a4, fileName: 'id_cards_a4.pdf', printer: s.sheetPrinter),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  child: Text(
                    'Print at 100% / "Actual size". "Fit to page" changes the card size.',
                    style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.warning),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Divider(),
                Expanded(
                  child: PdfPreviewPanel(
                    pdf: _pdf,
                    version: _version,
                    format: _a4,
                    empty: const EmptyState(
                      icon: Icons.badge_outlined,
                      title: 'No cards ready',
                      message: 'Prepare cards in the Cards tab; they appear here laid out on A4.',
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

class _PlanSummary extends StatelessWidget {
  const _PlanSummary({required this.plan, required this.sheet, required this.cards, required this.notReady});
  final CardSheetPlan plan;
  final CardSheetSettings sheet;
  final int cards;
  final int notReady;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fits = plan.fitsRequested(sheet);
    final lines = [
      if (cards > 0)
        '$cards card${cards == 1 ? '' : 's'} · ${plan.perSheet} per sheet · ${plan.pageCount} page${plan.pageCount == 1 ? '' : 's'}',
      if (!fits) 'Only ${plan.capacity} fit with this spacing. Reduce margins or gaps, or choose fewer per sheet.',
      if (notReady > 0) '$notReady card${notReady == 1 ? ' is' : 's are'} not finished and may be missing a side.',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('A4 print preview', style: theme.textTheme.titleSmall),
        for (final (i, l) in lines.indexed)
          Text(
            l,
            style: theme.textTheme.bodySmall?.copyWith(
              color: i == 0 ? null : (fits || i > 1 ? context.appColors.warning : context.appColors.danger),
            ),
          ),
      ],
    );
  }
}
