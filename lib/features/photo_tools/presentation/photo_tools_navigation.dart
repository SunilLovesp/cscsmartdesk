import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PhotoToolsTab {
  editor('Photo editor', Icons.tune),
  signature('Signature', Icons.draw_outlined),
  compressor('Target KB', Icons.compress),
  batch('Batch resize', Icons.photo_library_outlined),
  sheet('Photo sheet', Icons.grid_view),
  presets('Presets', Icons.rule_folder_outlined);

  const PhotoToolsTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// The visible Photo tools tab. Tabs switch each other by setting this,
/// e.g. "Send to Target KB" from the editor.
class PhotoToolsTabController extends Notifier<PhotoToolsTab> {
  @override
  PhotoToolsTab build() => PhotoToolsTab.editor;

  void show(PhotoToolsTab tab) => state = tab;
}

final photoToolsTabProvider = NotifierProvider<PhotoToolsTabController, PhotoToolsTab>(PhotoToolsTabController.new);
