import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/navigation/app_sections.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../documents/presentation/widgets/file_drop_zone.dart';
import '../../../license/data/license_controller.dart';
import '../../../license/domain/entitlements.dart';
import '../../domain/internal_pages.dart';
import '../../services/browser_service.dart';
import '../../services/native_web_views.dart';
import '../providers/browser_tabs_provider.dart';
import '../widgets/bookmark_bar.dart';
import '../widgets/browser_tab_bar.dart';
import '../widgets/browser_toolbar.dart';
import '../widgets/browser_web_view.dart';
import '../widgets/find_bar.dart';
import '../widgets/studio_attach.dart';
import 'bookmarks_screen.dart';
import 'browser_history_screen.dart';
import 'browser_settings_screen.dart';
import 'downloads_screen.dart';
import 'start_page_screen.dart';

/// The Smart Browser's route. The browser itself is [SmartBrowserHost],
/// kept in the app shell so tabs and their pages survive visits to other
/// modules; this page only reserves the space beneath it.
class SmartBrowserScreen extends StatelessWidget {
  const SmartBrowserScreen({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

/// Keeps the browser alive while SmartDesk runs: built the first time the
/// Smart Browser is opened, then hidden (not destroyed) while another module
/// is on screen. Hidden pages keep their history and what was typed in them.
class SmartBrowserHost extends ConsumerStatefulWidget {
  const SmartBrowserHost({super.key, required this.visible, this.whatsapp = false, required this.child});

  /// True while the Smart Browser (or WhatsApp Web) route is on screen.
  final bool visible;

  /// WhatsApp Web: the browser shows only WhatsApp's page, full size.
  final bool whatsapp;

  /// The routed page underneath.
  final Widget child;

  @override
  ConsumerState<SmartBrowserHost> createState() => _SmartBrowserHostState();
}

class _SmartBrowserHostState extends ConsumerState<SmartBrowserHost> {
  late bool _started = widget.visible;
  var _wasWhatsApp = false;

  @override
  void didUpdateWidget(SmartBrowserHost old) {
    super.didUpdateWidget(old);
    if (widget.visible) _started = true;
    // Leaving the browser: a hidden page must not keep the keyboard.
    if (old.visible && !widget.visible) ref.read(browserTabsProvider.notifier).releaseFocus();
  }

  /// Tells the rest of the browser whether it is on screen. The native web
  /// views (macOS) are shown or hidden at once, without waiting for the
  /// provider, which is updated right after this build (providers cannot
  /// change during it).
  void _report(bool show) {
    NativeWebViews.sync(show && internalPageOf(ref.read(browserProvider).url) == null);
    Future.microtask(() {
      if (mounted) ref.read(browserOnScreenProvider.notifier).set(show);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Same plan check as the route (LicenseGate shows the lock page there).
    final allowed = ref.watch(licenseProvider.select((s) => s.allows(tierFor(AppSections.smartBrowser))));
    final show = widget.visible && allowed;
    if (show != ref.read(browserOnScreenProvider)) _report(show);
    // Arriving at WhatsApp Web: its tab comes to front (opened if needed).
    final whatsapp = show && widget.whatsapp;
    if (whatsapp && !_wasWhatsApp) {
      Future.microtask(() {
        if (mounted) ref.read(browserTabsProvider.notifier).showWhatsApp();
      });
    }
    _wasWhatsApp = whatsapp;
    // macOS: hide the native web views whenever they are not drawn.
    ref.listen(webViewsVisibleProvider, (_, visible) => NativeWebViews.sync(visible));
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_started && allowed)
          Offstage(
            offstage: !show,
            child: TickerMode(
              enabled: show,
              child: SmartBrowserView(focused: widget.whatsapp),
            ),
          ),
      ],
    );
  }
}

/// CSC Smart Browser: tabs, toolbar and pages.
class SmartBrowserView extends ConsumerWidget {
  const SmartBrowserView({super.key, this.focused = false});

  /// WhatsApp Web: only the page, without tabs and toolbar.
  final bool focused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(browserEngineProvider);
    final section = focused ? AppSections.whatsapp : AppSections.smartBrowser;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: switch (engine) {
        AsyncData(value: final e) when e.status == BrowserEngineStatus.ready => _BrowserKeys(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (focused)
                const _WhatsAppHeader()
              else ...[
                const BrowserTabBar(),
                const BrowserToolbar(),
                const FindBar(),
                const BookmarkBar(),
              ],
              const _ProgressLine(),
              Expanded(
                child: _UploadDropHint(child: _Pages(environment: e.environment)),
              ),
            ],
          ),
        ),
        AsyncData(value: final e) => _Unavailable(status: e.status, section: section),
        AsyncError(:final error) => _Unavailable(
          status: BrowserEngineStatus.unsupported,
          section: section,
          detail: '$error',
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// WhatsApp Web's slim header: title, reload, and the way back to the
/// browser's tabs.
class _WhatsAppHeader extends ConsumerWidget {
  const _WhatsAppHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final unread = ref.watch(whatsappUnreadProvider);
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      color: theme.colorScheme.surfaceContainerLow,
      child: Row(
        children: [
          Icon(AppSections.whatsapp.selectedIcon, size: 18, color: const Color(0xFF25D366)),
          const SizedBox(width: AppSpacing.sm),
          Text(AppSections.whatsapp.label, style: theme.textTheme.titleSmall),
          if (unread > 0) ...[
            const SizedBox(width: AppSpacing.sm),
            Badge(label: Text('$unread'), backgroundColor: const Color(0xFF25D366)),
          ],
          const Spacer(),
          TextButton.icon(
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            onPressed: () => attachFromStudio(context, ref),
            icon: const Icon(Icons.attach_file_rounded, size: 18),
            label: const Text('Attach from Document Studio'),
          ),
          IconButton(
            tooltip: 'Reload WhatsApp',
            visualDensity: VisualDensity.compact,
            onPressed: ref.read(browserTabsProvider.notifier).reload,
            icon: const Icon(Icons.refresh_rounded, size: 20),
          ),
          TextButton.icon(
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            onPressed: () => GoRouter.of(context).go(AppSections.smartBrowser.path),
            icon: const Icon(Icons.tab_outlined, size: 18),
            label: const Text('Show browser tabs'),
          ),
        ],
      ),
    );
  }
}

/// Every tab's page, only the one in front shown. Created once the tabs
/// from last time are back.
class _Pages extends ConsumerWidget {
  const _Pages({this.environment});
  final WebViewEnvironment? environment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restored = ref.watch(browserTabsProvider.select((s) => s.restored));
    if (!restored) return const Center(child: CircularProgressIndicator());
    // Each tab: its web page, or a SmartDesk page (History, Bookmarks).
    final tabs = ref.watch(
      browserTabsProvider.select((s) => [for (final t in s.tabs) (id: t.id, page: internalPageOf(t.url))]),
    );
    final activeId = ref.watch(browserTabsProvider.select((s) => s.activeId));
    // Web pages are drawn exactly when their native views are shown (see
    // NativeWebViews): all of them, stacked with the one in front on top, so
    // no native web view is ever left on screen without being drawn.
    final webVisible = ref.watch(webViewsVisibleProvider);
    final ordered = [...tabs.where((t) => t.id != activeId), ...tabs.where((t) => t.id == activeId)];
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final t in ordered)
          switch (t.page) {
            null => Offstage(
              key: ValueKey(t.id),
              offstage: !webVisible,
              child: BrowserWebView(tabId: t.id, environment: environment),
            ),
            final page => Offstage(
              key: ValueKey(t.id),
              offstage: t.id != activeId,
              child: switch (page) {
                InternalPage.start => const StartPageScreen(),
                InternalPage.history => const BrowserHistoryScreen(),
                InternalPage.bookmarks => const BookmarksScreen(),
                InternalPage.downloads => const DownloadsScreen(),
                InternalPage.settings => const BrowserSettingsScreen(),
              },
            ),
          },
      ],
    );
  }
}

/// Windows: files dragged onto a web page reach SmartDesk, not the page
/// (WebView2 is drawn by Flutter here), so they cannot be handed to the
/// site's upload area. Say how to upload instead of offering SmartDesk's
/// own "what to do with these files". On macOS the page takes the drop.
class _UploadDropHint extends ConsumerWidget {
  const _UploadDropHint({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appPlatformProvider).isWindows) return child;
    return FileDropZone(
      label: "To upload, use the page's Choose file / Upload button",
      onFiles: (_) => showAppMessage(
        "Files can't be dropped onto web pages here. Click the page's Choose file or Upload button and pick the file.",
      ),
      child: child,
    );
  }
}

/// Keys that work while SmartDesk (not the web page) has focus. The
/// ⌘/Ctrl shortcuts are app commands (Browser menu); these add the usual
/// browser keys. While a page has focus on Windows, WebView2 handles F5,
/// Ctrl+R and Alt+Left/Right itself.
class _BrowserKeys extends ConsumerWidget {
  const _BrowserKeys({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabs = ref.read(browserTabsProvider.notifier);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f5): tabs.reload,
        const SingleActivator(LogicalKeyboardKey.f6): tabs.focusAddressBar,
        const SingleActivator(LogicalKeyboardKey.keyD, alt: true): tabs.focusAddressBar,
        const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true): tabs.goBack,
        const SingleActivator(LogicalKeyboardKey.arrowRight, alt: true): tabs.goForward,
        const SingleActivator(LogicalKeyboardKey.home, alt: true): tabs.goHome,
        const SingleActivator(LogicalKeyboardKey.escape): tabs.stopLoading,
        const SingleActivator(LogicalKeyboardKey.tab, control: true): tabs.selectNext,
        const SingleActivator(LogicalKeyboardKey.tab, control: true, shift: true): () =>
            tabs.selectNext(backwards: true),
        const SingleActivator(LogicalKeyboardKey.pageDown, control: true): tabs.selectNext,
        const SingleActivator(LogicalKeyboardKey.pageUp, control: true): () => tabs.selectNext(backwards: true),
      },
      child: Focus(child: child),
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
  const _Unavailable({required this.status, required this.section, this.detail = ''});

  final BrowserEngineStatus status;
  final AppSection section;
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
              Icon(section.icon, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: AppSpacing.lg),
              Text(section.label, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(section.description, textAlign: TextAlign.center),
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
