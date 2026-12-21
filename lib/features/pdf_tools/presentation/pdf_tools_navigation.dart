import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PdfToolsTab {
  organize('Organise', Icons.dashboard_customize_outlined),
  compress('Compress', Icons.compress),
  convert('Convert', Icons.swap_horiz),
  unlock('Unlock', Icons.lock_open_outlined);

  const PdfToolsTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// A PDF handed from one tab to the compressor.
class PendingPdf {
  const PendingPdf(this.bytes, this.name);
  final Uint8List bytes;
  final String name;
}

@immutable
class PdfToolsNav {
  const PdfToolsNav({this.tab = PdfToolsTab.organize, this.toCompress});
  final PdfToolsTab tab;
  final PendingPdf? toCompress;
}

class PdfToolsNavController extends Notifier<PdfToolsNav> {
  @override
  PdfToolsNav build() => const PdfToolsNav();

  void show(PdfToolsTab tab) => state = PdfToolsNav(tab: tab, toCompress: state.toCompress);

  /// Opens the compressor with [bytes].
  void compress(Uint8List bytes, String name) =>
      state = PdfToolsNav(tab: PdfToolsTab.compress, toCompress: PendingPdf(bytes, name));

  PendingPdf? takeCompress() {
    final p = state.toCompress;
    if (p != null) state = PdfToolsNav(tab: state.tab);
    return p;
  }
}

final pdfToolsNavProvider = NotifierProvider<PdfToolsNavController, PdfToolsNav>(PdfToolsNavController.new);
