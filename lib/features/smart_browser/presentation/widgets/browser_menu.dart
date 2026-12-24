import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../portals/data/portal_repository.dart';
import '../../../portals/domain/portal.dart';
import '../../../portals/presentation/portal_editor.dart';
import '../../data/repositories/browser_settings_repository.dart';
import '../../domain/internal_pages.dart';
import '../page_actions.dart';
import '../providers/browser_tabs_provider.dart';
import '../screens/browser_settings_screen.dart';
import 'find_bar.dart';

/// The page menu (⋮): add the site to the Portal Dashboard, open it in the
/// computer's browser, copy its address.
class BrowserMenu extends ConsumerWidget {
  const BrowserMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(browserProvider);
    final web = tab.url.scheme == 'https' || tab.url.scheme == 'http';
    final portals = ref.watch(portalsProvider).value ?? const <Portal>[];
    final known = portalForUrl(portals, tab.url);
    final showBar = ref.watch(browserSettingsProvider.select((s) => s.showBookmarksBar));
    final temporary = ref.watch(browserTabsProvider.select((s) => s.temporarySession));
    final mac = ref.watch(appPlatformProvider).isMacOS;

    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.search_rounded),
          onPressed: web ? () => openFindBar(ref) : null,
          child: const Text('Find in page…'),
        ),
        if (mac)
          MenuItemButton(
            leadingIcon: const Icon(Icons.zoom_in_rounded),
            onPressed: web ? ref.read(browserTabsProvider.notifier).zoomIn : null,
            child: const Text('Zoom in'),
          ),
        if (mac)
          MenuItemButton(
            leadingIcon: const Icon(Icons.zoom_out_rounded),
            onPressed: web ? ref.read(browserTabsProvider.notifier).zoomOut : null,
            child: const Text('Zoom out'),
          ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.print_outlined),
          onPressed: web ? () => printPage(ref) : null,
          child: const Text('Print…'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.picture_as_pdf_outlined),
          onPressed: web ? () => savePageAsPdf(ref) : null,
          child: const Text('Save page as PDF to Document Studio'),
        ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.history_rounded),
          onPressed: () => ref.read(browserTabsProvider.notifier).openInternal(InternalPage.history),
          child: const Text('History'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.bookmarks_outlined),
          onPressed: () => ref.read(browserTabsProvider.notifier).openInternal(InternalPage.bookmarks),
          child: const Text('Bookmarks'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.download_rounded),
          onPressed: () => ref.read(browserTabsProvider.notifier).openInternal(InternalPage.downloads),
          child: const Text('Downloads'),
        ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.visibility_off_outlined),
          onPressed: () => ref.read(browserTabsProvider.notifier).newTab(private: true, focusAddressBar: true),
          child: const Text('New private tab'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.privacy_tip_outlined),
          onPressed: temporary
              ? ref.read(browserTabsProvider.notifier).endTemporarySession
              : ref.read(browserTabsProvider.notifier).startTemporarySession,
          child: Text(temporary ? 'End temporary session' : 'Start temporary session'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.cleaning_services_outlined),
          onPressed: () => showClearBrowsingDataDialog(context, ref),
          child: const Text('Clear browsing data…'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.tune_rounded),
          onPressed: () => ref.read(browserTabsProvider.notifier).openInternal(InternalPage.settings),
          child: const Text('Browser settings'),
        ),
        MenuItemButton(
          leadingIcon: Icon(showBar ? Icons.check_box_outlined : Icons.check_box_outline_blank),
          onPressed: ref.read(browserSettingsProvider.notifier).toggleBookmarksBar,
          child: const Text('Show bookmarks bar'),
        ),
        const Divider(),
        MenuItemButton(
          leadingIcon: const Icon(Icons.add_link_rounded),
          onPressed: !web || known != null
              ? null
              : () => showPortalEditor(
                  context,
                  name: tab.title.trim().isEmpty ? tab.url.host : tab.title.trim(),
                  // The page's address without its query (session ids, search terms).
                  url: Uri(
                    scheme: tab.url.scheme,
                    host: tab.url.host,
                    port: tab.url.hasPort ? tab.url.port : null,
                    path: tab.url.path.isEmpty ? '/' : tab.url.path,
                  ).toString(),
                ),
          child: Text(known != null ? 'In Portal Dashboard: ${known.name}' : 'Add this site to Portal Dashboard…'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.open_in_new_rounded),
          onPressed: !web
              ? null
              : () async {
                  if (!await ref.read(portalLauncherProvider).openExternally(tab.url)) {
                    showAppMessage('Could not open the default browser.', error: true);
                  }
                },
          child: const Text('Open in default browser'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.link_rounded),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: tab.url.toString()));
            showAppMessage('Address copied');
          },
          child: const Text('Copy page address'),
        ),
      ],
      builder: (context, menu, _) => IconButton(
        tooltip: 'More',
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        icon: const Icon(Icons.more_vert_rounded),
      ),
    );
  }
}
