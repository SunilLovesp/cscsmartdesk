import 'package:flutter/material.dart';

import '../core/theme/app_tokens.dart';

/// Standard page frame inside the shell: header (title, subtitle, actions)
/// above the body, with consistent page padding.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.actions = const [],
    this.leading,
    this.padBody = true,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget> actions;
  final Widget? leading;

  /// Set false when the body scrolls and applies its own padding, so the
  /// scrollbar sits at the window edge.
  final bool padBody;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.xl, AppSpacing.page, AppSpacing.xl),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: AppSpacing.sm)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          subtitle!,
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                for (final a in actions) ...[const SizedBox(width: AppSpacing.sm), a],
              ],
            ),
          ),
          Expanded(
            child: padBody
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.page),
                    child: body,
                  )
                : body,
          ),
        ],
      ),
    );
  }
}

/// Padding for scrollable page bodies when [PageScaffold.padBody] is false.
const pageScrollPadding = EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, AppSpacing.page);
