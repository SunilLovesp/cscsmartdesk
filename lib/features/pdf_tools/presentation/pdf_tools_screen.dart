import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/page_scaffold.dart';
import 'compress_tab.dart';
import 'convert_tab.dart';
import 'organize_tab.dart';
import 'pdf_tools_navigation.dart';
import 'unlock_tab.dart';

class PdfToolsScreen extends ConsumerStatefulWidget {
  const PdfToolsScreen({super.key});

  @override
  ConsumerState<PdfToolsScreen> createState() => _PdfToolsScreenState();
}

class _PdfToolsScreenState extends ConsumerState<PdfToolsScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: PdfToolsTab.values.length,
    vsync: this,
    initialIndex: ref.read(pdfToolsNavProvider).tab.index,
  );

  @override
  void initState() {
    super.initState();
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) ref.read(pdfToolsNavProvider.notifier).show(PdfToolsTab.values[_tabs.index]);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(pdfToolsNavProvider.select((s) => s.tab), (_, tab) {
      if (_tabs.index != tab.index) _tabs.animateTo(tab.index);
    });
    return PageScaffold(
      title: AppSections.pdfTools.label,
      subtitle: AppSections.pdfTools.description,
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
                for (final t in PdfToolsTab.values)
                  Tab(
                    height: 44,
                    child: Row(
                      children: [
                        Icon(t.icon, size: 18),
                        const SizedBox(width: AppSpacing.sm),
                        Text(t.label),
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
              children: const [OrganizeTab(), CompressTab(), ConvertTab(), UnlockTab()],
            ),
          ),
        ],
      ),
    );
  }
}
