import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/navigation/app_sections.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../services/browser_service.dart';
import '../providers/browser_provider.dart';
import '../widgets/browser_toolbar.dart';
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
        AsyncData(value: final e) when e.status == BrowserEngineStatus.ready => _BrowserKeys(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _TitleStrip(),
              const BrowserToolbar(),
              const _ProgressLine(),
              Expanded(child: BrowserWebView(environment: e.environment)),
            ],
          ),
        ),
        AsyncData(value: final e) => _Unavailable(status: e.status),
        AsyncError(:final error) => _Unavailable(status: BrowserEngineStatus.unsupported, detail: '$error'),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Keys that work while SmartDesk (not the web page) has focus. The
/// ⌘/Ctrl shortcuts are app commands (Browser menu); these add the usual
/// Windows browser keys. While a page has focus on Windows, WebView2
/// handles F5, Ctrl+R and Alt+Left/Right itself.
class _BrowserKeys extends ConsumerWidget {
  const _BrowserKeys({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.read(browserProvider.notifier);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f5): page.reload,
        const SingleActivator(LogicalKeyboardKey.f6): page.focusAddressBar,
        const SingleActivator(LogicalKeyboardKey.keyD, alt: true): page.focusAddressBar,
        const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): page.goBack,
        const SingleActivator(LogicalKeyboardKey.arrowRight, alt: true): page.goForward,
        const SingleActivator(LogicalKeyboardKey.home, alt: true): page.goHome,
        const SingleActivator(LogicalKeyboardKey.escape): page.stopLoading,
      },
      child: Focus(child: child),
    );
  }
}

/// The open page's icon and title (the tab strip in a later phase).
class _TitleStrip extends ConsumerWidget {
  const _TitleStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(browserProvider);
    final theme = Theme.of(context);
    final fallback = Icon(Icons.public_rounded, size: 16, color: theme.colorScheme.onSurfaceVariant);
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      color: theme.colorScheme.surfaceContainerLow,
      child: Row(
        children: [
          SizedBox.square(
            dimension: 16,
            child: tab.loading
                ? const CircularProgressIndicator(strokeWidth: 2)
                : tab.favicon == null
                ? fallback
                : Image.network(
                    tab.favicon.toString(),
                    width: 16,
                    height: 16,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => fallback,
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
        ],
      ),
    );
  }
}

class _ProgressLine extends ConsumerWidget {
  const _ProgressLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(browserProvider.select((t) => t.loading));
    final progress = ref.watch(browserProvider.select((t) => t.progress));
    return SizedBox(
      height: 2,
      child: loading
          ? LinearProgressIndicator(value: progress > 0 && progress < 100 ? progress / 100 : null)
          : Divider(height: 2, thickness: 1, color: Theme.of(context).dividerColor),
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
