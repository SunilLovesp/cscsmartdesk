import 'package:freezed_annotation/freezed_annotation.dart';

import '../../photo_tools/domain/photo_sheet.dart' show CutGuides;
import 'card_type.dart';

part 'card_layout.freezed.dart';
part 'card_layout.g.dart';

/// How a card's two sides are placed on paper.
enum CardArrangement {
  /// Front and back next to each other (cut out, fold or laminate together).
  sideBySide('Front | Back'),

  /// Front above back.
  stacked('Front over Back'),

  /// Only fronts.
  frontsOnly('Fronts only'),

  /// Fronts on one page, backs on the next, mirrored so they line up when
  /// printed double-sided (long-edge flip).
  duplex('Double-sided');

  const CardArrangement(this.label);
  final String label;
}

enum SheetAlign { top, center }

/// A4 multi-card sheet settings.
@freezed
abstract class CardSheetSettings with _$CardSheetSettings {
  const CardSheetSettings._();

  const factory CardSheetSettings({
    /// 1, 2, 4, 5…; 0 means a custom grid ([customColumns] × [customRows]).
    @Default(1) int cardsPerSheet,
    @Default(2) int customColumns,
    @Default(3) int customRows,
    @Default(CardArrangement.sideBySide) CardArrangement arrangement,
    @Default(12) double marginMm,
    @Default(6) double gapMm,

    /// Space between a card's front and back.
    @Default(4) double pairGapMm,
    @Default(SheetAlign.top) SheetAlign align,
    @Default(CutGuides.lines) CutGuides guides,
    @Default(true) bool roundCorners,
  }) = _CardSheetSettings;

  factory CardSheetSettings.fromJson(Map<String, dynamic> json) => _$CardSheetSettingsFromJson(json);

  /// Picks [n] cards per sheet with spacing that lets them fit.
  CardSheetSettings withCardsPerSheet(int n) {
    final s = spacingFor(n);
    return copyWith(cardsPerSheet: n, marginMm: s.marginMm, gapMm: s.gapMm, pairGapMm: s.pairGapMm);
  }
}

/// Spacing that fits [cardsPerSheet] CR80 cards (front | back) on A4.
/// Five rows of 54 mm need margins and gaps tighter than the roomy default.
({double marginMm, double gapMm, double pairGapMm}) spacingFor(int cardsPerSheet) =>
    cardsPerSheet >= 5 ? (marginMm: 5, gapMm: 3, pairGapMm: 3) : (marginMm: 12, gapMm: 6, pairGapMm: 4);

enum PvcMedia {
  /// The page is the card (CR80), for dedicated card printers.
  cardPage('Card printer (CR80 page)'),

  /// The card is placed on an A4 page, for inkjet PVC trays or PVC sheets.
  trayA4('Inkjet tray / sheet (A4 page)');

  const PvcMedia(this.label);
  final String label;
}

@freezed
abstract class PvcSettings with _$PvcSettings {
  const factory PvcSettings({
    @Default(true) bool doubleSided,
    @Default(PvcMedia.cardPage) PvcMedia media,

    /// Card position on the A4 page for [PvcMedia.trayA4].
    @Default(20) double trayXMm,
    @Default(20) double trayYMm,

    /// Some card printers flip the card end-over-end for the back.
    @Default(false) bool rotateBack180,

    /// Extends the image past the card edge so edge-to-edge printing leaves
    /// no white border.
    @Default(0) double bleedMm,
  }) = _PvcSettings;

  factory PvcSettings.fromJson(Map<String, dynamic> json) => _$PvcSettingsFromJson(json);
}

enum LayoutTarget { a4, pvc }

/// A saved, reusable layout.
@freezed
abstract class CardLayout with _$CardLayout {
  const factory CardLayout({
    required String id,
    required String name,
    @Default(LayoutTarget.a4) LayoutTarget target,
    @Default(cr80WidthMm) double cardWidthMm,
    @Default(cr80HeightMm) double cardHeightMm,
    @Default(CardSheetSettings()) CardSheetSettings sheet,
    @Default(PvcSettings()) PvcSettings pvc,
  }) = _CardLayout;

  factory CardLayout.fromJson(Map<String, dynamic> json) => _$CardLayoutFromJson(json);
}
