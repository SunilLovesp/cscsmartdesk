import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/page_scaffold.dart';
import 'calibration/calibration_tab.dart';
import 'cards/cards_tab.dart';
import 'id_cards_controller.dart';
import 'pvc/pvc_tab.dart';
import 'sheet/sheet_tab.dart';

/// ID Card & PVC Print Formatter.
class IdCardsScreen extends ConsumerStatefulWidget {
  const IdCardsScreen({super.key});

  @override
  ConsumerState<IdCardsScreen> createState() => _IdCardsScreenState();
}

class _IdCardsScreenState extends ConsumerState<IdCardsScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: IdCardsTab.values.length,
    vsync: this,
    initialIndex: ref.read(idCardsProvider).tab.index,
  );

  @override
  void initState() {
    super.initState();
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) ref.read(idCardsProvider.notifier).showTab(IdCardsTab.values[_tabs.index]);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(idCardsProvider.select((s) => s.tab), (_, tab) {
      if (_tabs.index != tab.index) _tabs.animateTo(tab.index);
    });
    final ready = ref.watch(idCardsProvider.select(readyCards));
    return PageScaffold(
      title: AppSections.idCardFormatter.label,
      subtitle: AppSections.idCardFormatter.description,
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
                for (final t in IdCardsTab.values)
                  Tab(
                    height: 44,
                    child: Row(
                      children: [
                        Icon(t.icon, size: 18),
                        const SizedBox(width: AppSpacing.sm),
                        Text(t.label),
                        if (t == IdCardsTab.cards && ready > 0) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Badge(label: Text('$ready')),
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
              children: const [CardsTab(), SheetTab(), PvcTab(), CalibrationTab()],
            ),
          ),
        ],
      ),
    );
  }
}
