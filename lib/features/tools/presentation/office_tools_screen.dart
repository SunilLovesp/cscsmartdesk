import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/page_scaffold.dart';
import 'calculator.dart';
import 'file_tools_tabs.dart';

enum OfficeTool {
  calculator('Calculator', Icons.calculate_outlined),
  renamer('File renamer', Icons.drive_file_rename_outline),
  organiser('Document organiser', Icons.folder_copy_outlined),
  converter('Image converter', Icons.transform),
  photo('Photo editor', Icons.tune);

  const OfficeTool(this.label, this.icon);
  final String label;
  final IconData icon;

  static OfficeTool parse(String? name) => values.firstWhere((t) => t.name == name, orElse: () => calculator);
}

/// Office Tools: calculator, batch file renamer, folder organiser, image
/// converter, and a way into the photo editor. The age and date calculators
/// have their own page.
class OfficeToolsScreen extends ConsumerStatefulWidget {
  const OfficeToolsScreen({super.key, this.initial = OfficeTool.calculator});
  final OfficeTool initial;

  @override
  ConsumerState<OfficeToolsScreen> createState() => _OfficeToolsScreenState();
}

class _OfficeToolsScreenState extends ConsumerState<OfficeToolsScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: OfficeTool.values.length, vsync: this, initialIndex: widget.initial.index);

  @override
  void didUpdateWidget(OfficeToolsScreen old) {
    super.didUpdateWidget(old);
    if (widget.initial != old.initial) _tabs.animateTo(widget.initial.index);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mac = ref.watch(appPlatformProvider).isMacOS;
    return PageScaffold(
      title: AppSections.officeTools.label,
      subtitle: AppSections.officeTools.description,
      actions: [
        OutlinedButton.icon(
          onPressed: () => context.go(AppSections.ageCalculator.path),
          icon: const Icon(Icons.cake_outlined, size: 18),
          label: const Text('Age & date calculator'),
        ),
      ],
      body: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TabBar(
                    controller: _tabs,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      for (final t in OfficeTool.values)
                        Tab(
                          height: 46,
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
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.lg),
                  child: Text(
                    'Calculator anywhere: ${mac ? '⇧⌘M' : 'Ctrl+Shift+M'}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const Divider(height: 1),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  CalculatorPanel(),
                  FileRenamerTab(),
                  FolderOrganiserTab(),
                  ImageConverterTab(),
                  PhotoEditorLinkTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
