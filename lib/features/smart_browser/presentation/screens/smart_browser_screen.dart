import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/navigation/app_sections.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../services/browser_service.dart';
import '../providers/browser_provider.dart';
import '../widgets/browser_web_view.dart';

/// CSC Smart Browser: websites and portals inside SmartDesk.
class SmartBrowserScreen extends ConsumerWidget {
  const SmartBrowserScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(browserEngineProvider);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: switch (engine) {
        AsyncData(value: final e) when e.status == BrowserEngineStatus.ready => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _PageStrip(),
            Expanded(child: BrowserWebView(environment: e.environment)),
          ],
        ),
        AsyncData(value: final e) => _Unavailable(status: e.status),
        AsyncError(:final error) => _Unavailable(status: BrowserEngineStatus.unsupported, detail: '$error'),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Security indicator, page title and site, with the loading bar beneath.
class _PageStrip extends ConsumerWidget {
  const _PageStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(browserProvider);
    final theme = Theme.of(context);
    final colors = context.appColors;
    final secure = tab.isSecure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          color: theme.colorScheme.surfaceContainerLow,
          child: Row(
            children: [
              Tooltip(
                message: secure
                    ? 'Secure connection (HTTPS)'
                    : 'Not secure: this page does not use HTTPS. Do not enter personal details.',
                child: Icon(
                  secure ? Icons.lock_rounded : Icons.lock_open_rounded,
                  size: 16,
                  color: secure ? colors.success : colors.warning,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  tab.displayTitle,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (tab.url.host.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.md),
                Text(tab.url.host, style: theme.textTheme.bodySmall?.copyWith(color: colors.muted)),
              ],
            ],
          ),
        ),
        SizedBox(
          height: 2,
          child: tab.loading
              ? LinearProgressIndicator(value: tab.progress > 0 && tab.progress < 100 ? tab.progress / 100 : null)
              : Divider(height: 2, thickness: 1, color: theme.dividerColor),
        ),
      ],
    );
  }
}

class _Unavailable extends ConsumerWidget {
  const _Unavailable({required this.status, this.detail = ''});

  final BrowserEngineStatus status;
  final String detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final missing = status == BrowserEngineStatus.runtimeMissing;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppSections.smartBrowser.icon, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: AppSpacing.lg),
              Text(AppSections.smartBrowser.label, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(AppSections.smartBrowser.description, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.lg),
              Text(
                missing
                    ? 'The browser needs the Microsoft Edge WebView2 Runtime, which is not installed on this computer. '
                          'Install it from Microsoft (free), then click Check again.'
                    : 'The browser is not available on this system.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (detail.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(detail, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              ],
              if (missing) ...[
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: () => launchUrl(webView2DownloadUrl, mode: LaunchMode.externalApplication),
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Get WebView2 Runtime'),
                    ),
                    OutlinedButton(
                      onPressed: () => ref.invalidate(browserEngineProvider),
                      child: const Text('Check again'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
