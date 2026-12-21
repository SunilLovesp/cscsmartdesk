import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../domain/photo_sheet.dart';

@immutable
class SheetEntry {
  const SheetEntry({required this.id, required this.name, required this.bytes, required this.copies});
  final String id;
  final String name;
  final Uint8List bytes;
  final int copies;

  SheetEntry withCopies(int c) => SheetEntry(id: id, name: name, bytes: bytes, copies: c);
}

@immutable
class PhotoSheetState {
  const PhotoSheetState({
    this.entries = const [],
    this.paper = SheetPaper.a4,
    this.photoWidthMm = 35,
    this.photoHeightMm = 45,
    this.marginMm = 5,
    this.gapMm = 2,
    this.guides = CutGuides.lines,
  });

  final List<SheetEntry> entries;
  final SheetPaper paper;
  final double photoWidthMm;
  final double photoHeightMm;
  final double marginMm;
  final double gapMm;
  final CutGuides guides;

  int get totalCopies => entries.fold(0, (s, e) => s + e.copies);

  SheetLayout get layout => layoutSheet(
    paper: paper,
    photoW: photoWidthMm,
    photoH: photoHeightMm,
    count: totalCopies,
    marginMm: marginMm,
    gapMm: gapMm,
  );

  PhotoSheetState copyWith({
    List<SheetEntry>? entries,
    SheetPaper? paper,
    double? photoWidthMm,
    double? photoHeightMm,
    double? marginMm,
    double? gapMm,
    CutGuides? guides,
  }) => PhotoSheetState(
    entries: entries ?? this.entries,
    paper: paper ?? this.paper,
    photoWidthMm: photoWidthMm ?? this.photoWidthMm,
    photoHeightMm: photoHeightMm ?? this.photoHeightMm,
    marginMm: marginMm ?? this.marginMm,
    gapMm: gapMm ?? this.gapMm,
    guides: guides ?? this.guides,
  );
}

class PhotoSheetController extends Notifier<PhotoSheetState> {
  @override
  PhotoSheetState build() => const PhotoSheetState();

  void addPhoto(Uint8List bytes, String name, {int copies = 8, (double, double)? sizeMm}) {
    state = state.copyWith(
      entries: [
        ...state.entries,
        SheetEntry(id: const Uuid().v4(), name: name, bytes: bytes, copies: copies),
      ],
      photoWidthMm: sizeMm?.$1,
      photoHeightMm: sizeMm?.$2,
    );
  }

  void remove(String id) => state = state.copyWith(entries: state.entries.where((e) => e.id != id).toList());

  void setCopies(String id, int copies) => state = state.copyWith(
    entries: [for (final e in state.entries) e.id == id ? e.withCopies(copies.clamp(1, 200)) : e],
  );

  /// Quick quantity buttons: with one photo, sets its copies; with several,
  /// shares the quantity out evenly (earlier photos get any remainder;
  /// every photo keeps at least one copy).
  void setQuantity(int total) {
    final n = state.entries.length;
    if (n == 0) return;
    state = state.copyWith(
      entries: [
        for (final (i, e) in state.entries.indexed) e.withCopies((total ~/ n + (i < total % n ? 1 : 0)).clamp(1, 200)),
      ],
    );
  }

  void setPaper(SheetPaper paper) => state = state.copyWith(paper: paper, marginMm: paper.defaultMarginMm);
  void setPhotoSize(double w, double h) => state = state.copyWith(photoWidthMm: w, photoHeightMm: h);
  void setMargin(double mm) => state = state.copyWith(marginMm: mm.clamp(0, 30));
  void setGap(double mm) => state = state.copyWith(gapMm: mm.clamp(0, 20));
  void setGuides(CutGuides g) => state = state.copyWith(guides: g);
}

final photoSheetProvider = NotifierProvider<PhotoSheetController, PhotoSheetState>(PhotoSheetController.new);
