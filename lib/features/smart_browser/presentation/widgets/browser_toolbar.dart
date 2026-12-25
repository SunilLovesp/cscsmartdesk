import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../data/repositories/browser_settings_repository.dart';
import '../../domain/ad_block_list.dart';
import '../providers/browser_tabs_provider.dart';
import 'address_bar.dart';
import 'browser_menu.dart';
import 'downloads_button.dart';
import 'portals_menu.dart';
import 'studio_attach.dart';

/// Back, forward, reload / stop, home and the address bar.
class BrowserToolbar extends ConsumerWidget {
  const BrowserToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.read(browserTabsProvider.notifier);
    final canGoBack = ref.watch(browserProvider.select((t) => t.canGoBack));
    final canGoForward = ref.watch(browserProvider.select((t) => t.canGoForward));
    final loading = ref.watch(browserProvider.select((t) => t.loading));
    final mac = ref.watch(appPlatformProvider).isMacOS;
    String keys(String macKeys, String winKeys) => mac ? macKeys : winKeys;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs + 2),
      color: Theme.of(context).colorScheme.surface,
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back (${keys('⌘[', 'Alt+Left')})',
            onPressed: canGoBack ? page.goBack : null,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          IconButton(
            tooltip: 'Forward (${keys('⌘]', 'Alt+Right')})',
            onPressed: canGoForward ? page.goForward : null,
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
          AnimatedSwitcher(
            duration: AppDurations.fast,
            child: loading
                ? IconButton(
                    key: const ValueKey('stop'),
                    tooltip: 'Stop loading (${keys('⌘.', 'Esc')})',
                    onPressed: page.stopLoading,
                    icon: const Icon(Icons.close_rounded),
                  )
                : IconButton(
                    key: const ValueKey('reload'),
                    tooltip: 'Reload (${keys('⌘R', 'Ctrl+R / F5')})',
                    onPressed: page.reload,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
          ),
          IconButton(
            tooltip: 'Home page (${keys('⇧⌘H', 'Alt+Home')})',
            onPressed: page.goHome,
            icon: const Icon(Icons.home_outlined),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Expanded(child: AddressBar()),
          const _ZoomChip(),
          const _AdShield(),
          const SizedBox(width: AppSpacing.xs),
          const PortalsMenuButton(),
          IconButton(
            tooltip: 'Upload a file from Document Studio to this page',
            onPressed: () => attachFromStudio(context, ref),
            icon: const Icon(Icons.attach_file_rounded),
          ),
          const SaveShownFileButton(),
          const DownloadsButton(),
          const BrowserMenu(),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
    );
  }
}

/// The page zoom when it is not 100 % (macOS); click for 100 %.
class _ZoomChip extends ConsumerWidget {
  const _ZoomChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zoom = ref.watch(browserProvider.select((t) => t.zoom));
    if ((zoom - 1.0).abs() < 0.001) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: ActionChip(
        visualDensity: VisualDensity.compact,
        tooltip: 'Zoom: click for 100 % (⌘0)',
        label: Text('${(zoom * 100).round()} %'),
        onPressed: ref.read(browserTabsProvider.notifier).resetZoom,
      ),
    );
  }
}

/// Ad blocking for the site in front: on, paused (click to switch), or not
/// used (government sites, ad blocking off).
class _AdShield extends ConsumerWidget {
  const _AdShield();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = ref.watch(browserProvider.select((t) => t.url.host));
    final settings = ref.watch(browserSettingsProvider);
    if (!settings.blockAds || host.isEmpty || isProtectedHost(host)) return const SizedBox.shrink();
    final paused = settings.adBlockPaused.contains(host);
    return IconButton(
      tooltip: paused
          ? 'Ad blocking is paused on $host. Click to block ads again.'
          : 'Ads are blocked on $host. Click to pause here.',
      onPressed: () async {
        await ref.read(browserSettingsProvider.notifier).setAdBlockPaused(host, paused: !paused);
        ref.read(browserTabsProvider.notifier).applyAdBlocking();
      },
      icon: Icon(
        paused ? Icons.remove_moderator_outlined : Icons.verified_user_outlined,
        color: paused ? Theme.of(context).colorScheme.onSurfaceVariant : context.appColors.success,
      ),
    );
  }
}
