import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/navigation/app_sections.dart';
import '../../core/providers/core_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/shortcuts/app_commands.dart';
import '../../features/documents/presentation/document_import.dart';
import '../../features/notifications/presentation/notifications_panel.dart';
import '../../features/search/presentation/command_palette.dart';
import '../../features/search/presentation/shortcuts_sheet.dart';
import '../../features/security_privacy/presentation/cleanup_dialog.dart';
import '../../features/settings/presentation/settings_controller.dart';
import '../../features/smart_browser/data/repositories/browser_settings_repository.dart';
import '../../features/smart_browser/domain/internal_pages.dart';
import '../../features/smart_browser/presentation/page_actions.dart';
import '../../features/smart_browser/presentation/providers/browser_tabs_provider.dart';
import '../../features/smart_browser/presentation/screens/browser_settings_screen.dart';
import '../../features/smart_browser/presentation/widgets/bookmark_bar.dart';
import '../../features/smart_browser/presentation/widgets/find_bar.dart';
import '../../features/smart_browser/presentation/widgets/studio_attach.dart';
import '../../features/snippets/presentation/snippet_actions.dart';
import '../../features/tools/presentation/calculator.dart';
import '../../security/app_lock_controller.dart';

const _digitKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
  LogicalKeyboardKey.digit9,
];

const settingsCommandId = 'go.settings';

/// Every app-level command. The first nine sections get ⌘/Ctrl+1…9 in
/// sidebar order; Settings gets ⌘/Ctrl+, (the convention on both OSes).
List<AppCommand> buildShellCommands(WidgetRef ref, {required VoidCallback toggleSidebar, String location = ''}) {
  final platform = ref.read(appPlatformProvider);
  final pinConfigured = ref.watch(appLockProvider.select((s) => s.pinConfigured));
  final router = ref.read(routerProvider);
  BuildContext? dialogContext() => rootNavigatorKey.currentContext;

  final inBrowser = const {AppSections.smartBrowser, AppSections.whatsapp}.contains(AppSections.forLocation(location));
  BrowserTabsController browser() => ref.read(browserTabsProvider.notifier);

  late final List<AppCommand> commands;
  commands = [
    AppCommand(
      id: 'search',
      label: 'Search…',
      icon: Icons.search,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyK,
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showCommandPalette(ctx, commands);
      },
    ),
    AppCommand(
      id: 'import',
      label: 'Import files…',
      subtitle: 'Add PDFs and images to the Document Studio',
      icon: Icons.upload_file_rounded,
      group: CommandGroup.file,
      key: LogicalKeyboardKey.keyO,
      keywords: const ['add', 'open', 'upload'],
      onInvoke: () {
        router.go(AppSections.documentStudio.path);
        importWithPicker(ref);
      },
    ),
    AppCommand(
      id: 'lock',
      label: 'Lock SmartDesk',
      icon: Icons.lock_outline_rounded,
      group: CommandGroup.file,
      key: LogicalKeyboardKey.keyL,
      enabled: pinConfigured,
      onInvoke: () => ref.read(appLockProvider.notifier).lock(),
    ),
    AppCommand(
      id: 'sidebar',
      label: 'Toggle sidebar',
      icon: Icons.view_sidebar_outlined,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyB,
      onInvoke: toggleSidebar,
    ),
    AppCommand(
      id: 'theme',
      label: 'Switch theme (system / light / dark)',
      icon: Icons.contrast_rounded,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyD,
      shift: true,
      keywords: const ['dark mode', 'light mode', 'appearance'],
      onInvoke: () => ref.read(settingsControllerProvider.notifier).cycleThemeMode(),
    ),
    AppCommand(
      id: 'notifications',
      label: 'Notifications',
      icon: Icons.notifications_none_rounded,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyN,
      shift: true,
      onInvoke: () {
        ref.read(notificationsPopoverProvider).toggle();
      },
    ),
    for (final (i, s) in AppSections.all.indexed)
      AppCommand(
        id: 'go.${s.id}',
        label: s.label,
        subtitle: s.description,
        icon: s.icon,
        group: CommandGroup.go,
        key: s == AppSections.settings ? LogicalKeyboardKey.comma : (i < _digitKeys.length ? _digitKeys[i] : null),
        keywords: s.keywords,
        onInvoke: () => router.go(s.path),
      ),
    AppCommand(
      id: 'quick-copy',
      label: 'Quick copy…',
      subtitle: 'Find a snippet and copy it',
      icon: Icons.content_paste_search_outlined,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyC,
      shift: true,
      keywords: const ['snippet', 'clipboard', 'copy', 'address', 'remark'],
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showQuickCopy(ctx);
      },
    ),
    AppCommand(
      id: 'calculator',
      label: 'Calculator…',
      icon: Icons.calculate_outlined,
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyM,
      shift: true,
      keywords: const ['calculate', 'maths', 'sum', 'total', 'percent'],
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showCalculatorDialog(ctx);
      },
    ),
    AppCommand(
      id: 'cleanup',
      label: 'End-of-day cleanup…',
      subtitle: 'Remove temporary files, images, PDFs and auto-fill data',
      icon: Icons.cleaning_services_outlined,
      group: CommandGroup.file,
      keywords: const ['clean', 'delete', 'temporary', 'close day', 'privacy'],
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showCleanupDialog(ctx);
      },
    ),
    AppCommand(
      id: 'backup-now',
      label: 'Back up now…',
      icon: Icons.backup_outlined,
      group: CommandGroup.file,
      keywords: const ['backup', 'save', 'usb'],
      onInvoke: () => router.go(AppSections.backup.path),
    ),
    // Smart Browser. On macOS these live in the Browser menu, whose key
    // equivalents also work while a web page has focus.
    AppCommand(
      id: 'browser.address',
      label: 'Search or type a web address',
      icon: Icons.travel_explore_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyE,
      keywords: const ['browser', 'url', 'google', 'search the web', 'address bar'],
      onInvoke: () {
        if (inBrowser) {
          browser().focusAddressBar();
        } else {
          router.go(AppSections.smartBrowser.path);
          WidgetsBinding.instance.addPostFrameCallback((_) => browser().focusAddressBar());
        }
      },
    ),
    AppCommand(
      id: 'browser.newTab',
      label: 'New tab',
      icon: Icons.add_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyT,
      keywords: const ['browser', 'tab', 'web'],
      onInvoke: () {
        if (!inBrowser) router.go(AppSections.smartBrowser.path);
        browser().newTab(focusAddressBar: true);
      },
    ),
    AppCommand(
      id: 'browser.privateTab',
      label: 'New private tab',
      icon: Icons.visibility_off_outlined,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyN,
      alt: true,
      keywords: const ['incognito', 'private', 'inprivate', 'customer', 'temporary'],
      onInvoke: () {
        if (!inBrowser) router.go(AppSections.smartBrowser.path);
        browser().newTab(private: true, focusAddressBar: true);
      },
    ),
    AppCommand(
      id: 'browser.clearData',
      label: 'Clear browsing data…',
      icon: Icons.cleaning_services_outlined,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.backspace,
      shift: true,
      keywords: const ['cookies', 'cache', 'history', 'sign out', 'privacy'],
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showClearBrowsingDataDialog(ctx, ref);
      },
    ),
    AppCommand(
      id: 'browser.closeTab',
      label: 'Close tab',
      icon: Icons.close_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyW,
      enabled: inBrowser,
      onInvoke: () => browser().closeActiveTab(),
    ),
    AppCommand(
      id: 'browser.reopenTab',
      label: 'Reopen closed tab',
      icon: Icons.restore_page_outlined,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyT,
      shift: true,
      keywords: const ['browser', 'undo close', 'tab'],
      onInvoke: () {
        if (!inBrowser) router.go(AppSections.smartBrowser.path);
        browser().reopenClosedTab();
      },
    ),
    AppCommand(
      id: 'browser.nextTab',
      label: 'Next tab',
      icon: Icons.keyboard_tab_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.arrowRight,
      alt: true,
      enabled: inBrowser,
      onInvoke: () => browser().selectNext(),
    ),
    AppCommand(
      id: 'browser.previousTab',
      label: 'Previous tab',
      icon: Icons.keyboard_tab_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.arrowLeft,
      alt: true,
      enabled: inBrowser,
      onInvoke: () => browser().selectNext(backwards: true),
    ),
    AppCommand(
      id: 'browser.bookmark',
      label: 'Bookmark this page',
      icon: Icons.star_border_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyD,
      enabled: inBrowser,
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) bookmarkCurrentPage(ctx, ref);
      },
    ),
    AppCommand(
      id: 'browser.bookmarksBar',
      label: 'Show or hide the bookmarks bar',
      icon: Icons.bookmarks_outlined,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyB,
      shift: true,
      enabled: inBrowser,
      onInvoke: () => ref.read(browserSettingsProvider.notifier).toggleBookmarksBar(),
    ),
    AppCommand(
      id: 'browser.history',
      label: 'Browser history',
      icon: Icons.history_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyY,
      keywords: const ['browser', 'visited', 'history', 'recent pages'],
      onInvoke: () {
        if (!inBrowser) router.go(AppSections.smartBrowser.path);
        browser().openInternal(InternalPage.history);
      },
    ),
    AppCommand(
      id: 'browser.bookmarks',
      label: 'Bookmarks',
      icon: Icons.bookmarks_outlined,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyO,
      shift: true,
      keywords: const ['browser', 'favourites', 'favorites', 'bookmarks', 'saved sites'],
      onInvoke: () {
        if (!inBrowser) router.go(AppSections.smartBrowser.path);
        browser().openInternal(InternalPage.bookmarks);
      },
    ),
    AppCommand(
      id: 'browser.attach',
      label: 'Attach from Document Studio',
      icon: Icons.attach_file_rounded,
      group: CommandGroup.browser,
      enabled: inBrowser,
      keywords: const ['upload', 'whatsapp', 'send', 'pdf', 'document', 'attach'],
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) attachFromStudio(ctx, ref);
      },
    ),
    AppCommand(
      id: 'browser.find',
      label: 'Find in page',
      icon: Icons.search_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyF,
      enabled: inBrowser,
      onInvoke: () => openFindBar(ref),
    ),
    AppCommand(
      id: 'browser.print',
      label: 'Print page',
      icon: Icons.print_outlined,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyP,
      enabled: inBrowser,
      onInvoke: () => printPage(ref),
    ),
    AppCommand(
      id: 'browser.savePdf',
      label: 'Save page as PDF to Document Studio',
      icon: Icons.picture_as_pdf_outlined,
      group: CommandGroup.browser,
      enabled: inBrowser,
      keywords: const ['pdf', 'save', 'acknowledgement', 'receipt'],
      onInvoke: () => savePageAsPdf(ref),
    ),
    // Zoom: WKWebView (macOS). WebView2 has its own Ctrl+= / Ctrl+− / Ctrl+0.
    AppCommand(
      id: 'browser.zoomIn',
      label: 'Zoom in',
      icon: Icons.zoom_in_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.equal,
      enabled: inBrowser && platform.isMacOS,
      onInvoke: () => browser().zoomIn(),
    ),
    AppCommand(
      id: 'browser.zoomOut',
      label: 'Zoom out',
      icon: Icons.zoom_out_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.minus,
      enabled: inBrowser && platform.isMacOS,
      onInvoke: () => browser().zoomOut(),
    ),
    AppCommand(
      id: 'browser.zoomReset',
      label: 'Actual size',
      icon: Icons.youtube_searched_for_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.digit0,
      enabled: inBrowser && platform.isMacOS,
      onInvoke: () => browser().resetZoom(),
    ),
    AppCommand(
      id: 'browser.reload',
      label: 'Reload page',
      icon: Icons.refresh_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyR,
      enabled: inBrowser,
      onInvoke: () => browser().reload(),
    ),
    AppCommand(
      id: 'browser.stop',
      label: 'Stop loading',
      icon: Icons.close_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.period,
      enabled: inBrowser,
      onInvoke: () => browser().stopLoading(),
    ),
    AppCommand(
      id: 'browser.back',
      label: 'Back',
      icon: Icons.arrow_back_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.bracketLeft,
      enabled: inBrowser,
      onInvoke: () => browser().goBack(),
    ),
    AppCommand(
      id: 'browser.forward',
      label: 'Forward',
      icon: Icons.arrow_forward_rounded,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.bracketRight,
      enabled: inBrowser,
      onInvoke: () => browser().goForward(),
    ),
    AppCommand(
      id: 'browser.home',
      label: 'Home page',
      icon: Icons.home_outlined,
      group: CommandGroup.browser,
      key: LogicalKeyboardKey.keyH,
      shift: true,
      enabled: inBrowser,
      onInvoke: () => browser().goHome(),
    ),
    AppCommand(
      id: 'shortcuts',
      label: 'Keyboard shortcuts',
      icon: Icons.keyboard_outlined,
      group: CommandGroup.help,
      key: LogicalKeyboardKey.slash,
      keywords: const ['help', 'keys'],
      onInvoke: () {
        final ctx = dialogContext();
        if (ctx != null) showShortcutsSheet(ctx, commands, platform);
      },
    ),
  ];
  return commands;
}
