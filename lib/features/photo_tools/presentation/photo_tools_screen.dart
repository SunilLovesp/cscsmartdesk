import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/page_scaffold.dart';
import 'batch/batch_tab.dart';
import 'compressor/compressor_tab.dart';
import 'editor/photo_editor_controller.dart';
import 'editor/photo_editor_tab.dart';
import 'photo_tools_navigation.dart';
import 'presets/presets_tab.dart';
import 'sheet/photo_sheet_controller.dart';
import 'sheet/photo_sheet_tab.dart';
import 'signature/signature_tab.dart';

export 'photo_tools_navigation.dart' show PhotoToolsTab;

/// Photo & Signature Resizer: portal presets, target-size compression,
/// editing (crop, rotate, adjust, background), batch and photo sheets.
class PhotoToolsScreen extends ConsumerStatefulWidget {
  const PhotoToolsScreen({super.key, this.documentId});

  /// Opens this Document Studio image in the editor.
  final String? documentId;

  @override
  ConsumerState<PhotoToolsScreen> createState() => _PhotoToolsScreenState();
}

class _PhotoToolsScreenState extends ConsumerState<PhotoToolsScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: PhotoToolsTab.values.length,
    vsync: this,
    initialIndex: ref.read(photoToolsTabProvider).index,
  );

  @override
  void initState() {
    super.initState();
    // Clicking a tab updates the provider; other tabs set the provider to
    // switch (see the listener in build).
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) {
        ref.read(photoToolsTabProvider.notifier).show(PhotoToolsTab.values[_tabs.index]);
      }
    });
    final id = widget.documentId;
    if (id != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(photoEditorProvider.notifier).loadDocument(id));
    }
  }

  @override
  void didUpdateWidget(PhotoToolsScreen old) {
    super.didUpdateWidget(old);
    final id = widget.documentId;
    if (id != null && id != old.documentId) {
      ref.read(photoToolsTabProvider.notifier).show(PhotoToolsTab.editor);
      ref.read(photoEditorProvider.notifier).loadDocument(id);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(photoToolsTabProvider, (_, tab) {
      if (_tabs.index != tab.index) _tabs.animateTo(tab.index);
    });
    final sheetCount = ref.watch(photoSheetProvider.select((s) => s.totalCopies));
    return PageScaffold(
      title: AppSections.photoResizer.label,
      subtitle: AppSections.photoResizer.description,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tabs,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              dividerColor: Colors.transparent,
              tabs: [
                for (final t in PhotoToolsTab.values)
                  Tab(
                    height: 44,
                    child: Row(
                      children: [
                        Icon(t.icon, size: 18),
                        const SizedBox(width: AppSpacing.sm),
                        Text(t.label),
                        if (t == PhotoToolsTab.sheet && sheetCount > 0) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Badge(label: Text('$sheetCount')),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                const PhotoEditorTab(),
                const SignatureTab(),
                const CompressorTab(),
                const BatchTab(),
                const PhotoSheetTab(),
                PresetsTab(onUse: () => ref.read(photoToolsTabProvider.notifier).show(PhotoToolsTab.editor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
