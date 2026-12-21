import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/page_scaffold.dart';
import 'autofill_navigation.dart';
import 'browser_tab.dart';
import 'fill_tab.dart';
import 'templates_tab.dart';

class AutofillScreen extends ConsumerStatefulWidget {
  const AutofillScreen({super.key});

  @override
  ConsumerState<AutofillScreen> createState() => _AutofillScreenState();
}

class _AutofillScreenState extends ConsumerState<AutofillScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: AutofillTab.values.length,
    vsync: this,
    initialIndex: ref.read(autofillNavProvider).tab.index,
  );

  @override
  void initState() {
    super.initState();
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) ref.read(autofillNavProvider.notifier).show(AutofillTab.values[_tabs.index]);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(autofillNavProvider.select((s) => s.tab), (_, tab) {
      if (_tabs.index != tab.index) _tabs.animateTo(tab.index);
    });
    return PageScaffold(
      title: AppSections.autoFill.label,
      subtitle: AppSections.autoFill.description,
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
                for (final t in AutofillTab.values)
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
              children: const [FillTab(), TemplatesTab(), BrowserTab()],
            ),
          ),
        ],
      ),
    );
  }
}
