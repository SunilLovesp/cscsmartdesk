import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';

/// Shown for sections that are planned but not yet built. States clearly
/// that the section is coming, shows no placeholder data, and points to
/// related tools that already work.
class PlannedSectionScreen extends StatelessWidget {
  const PlannedSectionScreen({super.key, required this.section});

  final AppSection section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final related = AppSections.all.where((s) => s.available && s.group == section.group && s != section).toList();
    final fallback = related.isEmpty ? [AppSections.dashboard, AppSections.documentStudio] : related;

    return PageScaffold(
      title: section.label,
      subtitle: section.description,
      actions: const [StatusPill('Coming soon', tone: PillTone.info, icon: Icons.schedule_rounded)],
      padBody: false,
      body: SingleChildScrollView(
        padding: pageScrollPadding,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconBadge(section.icon, size: 64),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('This section is on the way', style: theme.textTheme.titleLarge),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${section.label} will be available in an upcoming update. Here is what it will include:',
                              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            for (final item in section.planned)
                              Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.check_circle_rounded, size: 18, color: context.appColors.info),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(child: Text(item, style: theme.textTheme.bodyMedium)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Available now', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.md),
                ResponsiveGrid(
                  minItemWidth: 260,
                  maxColumns: 3,
                  children: [
                    for (final s in fallback)
                      AppCard(
                        onTap: () => context.go(s.path),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Row(
                          children: [
                            IconBadge(s.icon, size: 36),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: Text(s.label, style: theme.textTheme.titleSmall)),
                            Icon(Icons.arrow_forward_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
