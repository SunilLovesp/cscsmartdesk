import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../widgets/app_messenger.dart';
import '../../data/repositories/browser_settings_repository.dart';
import '../../data/repositories/history_repository.dart';
import '../../data/repositories/site_permissions_repository.dart';
import '../../domain/models/browser_history.dart';
import '../../services/browser_privacy_service.dart';
import '../providers/browser_tabs_provider.dart';

/// "Clear browsing data": choose what goes.
Future<void> showClearBrowsingDataDialog(BuildContext context, WidgetRef ref) async {
  final chosen = {BrowserDataKind.history, BrowserDataKind.downloads, BrowserDataKind.cache};
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Clear browsing data'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final k in BrowserDataKind.values)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: chosen.contains(k),
                  onChanged: (v) => setState(() => v == true ? chosen.add(k) : chosen.remove(k)),
                  title: Text(k.label),
                  subtitle: Text(k.description),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: chosen.isEmpty ? null : () => Navigator.pop(context, true),
            child: const Text('Clear data'),
          ),
        ],
      ),
    ),
  );
  if (ok != true) return;
  try {
    final note = await ref.read(browserPrivacyServiceProvider).clear(chosen);
    showAppMessage(note == null ? 'Browsing data cleared' : 'Browsing data cleared. $note');
  } catch (e) {
    showAppMessage('Some browsing data could not be cleared: $e', error: true);
  }
}

/// Smart Browser settings (a SmartDesk tab): privacy, downloads and site
/// permissions.
class BrowserSettingsScreen extends ConsumerWidget {
  const BrowserSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(browserSettingsProvider);
    final settings = ref.read(browserSettingsProvider.notifier);
    final rules = ref.watch(sitePermissionsProvider);
    final session = ref.watch(browserTabsProvider.select((x) => (x.temporarySession, x.privateCount)));
    final muted = context.appColors.muted;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.xs),
      child: Text(title, style: theme.textTheme.titleMedium),
    );

    return Material(
      color: theme.colorScheme.surface,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.xxl),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text('Smart Browser settings', style: theme.textTheme.headlineSmall),
          ),
          section('Privacy'),
          SwitchListTile(
            value: s.restoreTabs,
            onChanged: (v) async {
              await settings.setRestoreTabs(v);
              if (!v) await ref.read(browserTabsProvider.notifier).forgetSavedTabs();
            },
            title: const Text('Bring back tabs when SmartDesk starts'),
            subtitle: const Text('Off: tabs are not saved; the browser starts with one new tab.'),
          ),
          SwitchListTile(
            value: s.startPage,
            onChanged: settings.setStartPage,
            title: const Text('New tabs show the SmartDesk start page'),
            subtitle: const Text('Search and your portals. Off: new tabs open Google.'),
          ),
          ListTile(
            title: const Text('Keep history for'),
            subtitle: const Text('Older pages are removed automatically. Secrets in addresses are never recorded.'),
            trailing: DropdownButton<HistoryRetention>(
              value: s.historyRetention,
              items: [for (final r in HistoryRetention.values) DropdownMenuItem(value: r, child: Text(r.label))],
              onChanged: (r) async {
                if (r == null) return;
                await settings.setHistoryRetention(r);
                await ref.read(historyRepositoryProvider).prune(r);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('Clear browsing data…'),
            subtitle: const Text('History, download list, cookies and sign-ins, cached files, saved tabs'),
            onTap: () => showClearBrowsingDataDialog(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(session.$1 ? 'Temporary session is on' : 'Temporary session'),
            subtitle: Text(
              session.$1
                  ? 'Every new tab is private. End the session to close them all (${session.$2} open).'
                  : 'For serving a customer: every new tab is private (nothing is recorded, '
                        'sign-ins are dropped when the tab closes) until you end it.',
            ),
            trailing: session.$1
                ? FilledButton(
                    onPressed: ref.read(browserTabsProvider.notifier).endTemporarySession,
                    child: const Text('End session'),
                  )
                : OutlinedButton(
                    onPressed: ref.read(browserTabsProvider.notifier).startTemporarySession,
                    child: const Text('Start'),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              "History, bookmarks, downloads list and saved tabs are kept in SmartDesk's encrypted database. "
              "Cookies and cached files are kept by the system's web engine in SmartDesk's own data folder. "
              'The end-of-day cleanup (Security & Privacy) can also clear browser history, tabs, cookies and cache.',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
          section('Ads'),
          SwitchListTile(
            value: s.blockAds,
            onChanged: (v) async {
              await settings.setBlockAds(v);
              ref.read(browserTabsProvider.notifier).applyAdBlocking();
            },
            title: const Text('Block ads and ad trackers'),
            subtitle: const Text(
              'Ad networks are blocked and ad boxes hidden (also YouTube banners and sponsored cards; video ads that '
              'YouTube plays inside the video may still appear). Government sites are never changed.',
            ),
          ),
          for (final host in (s.adBlockPaused.toList()..sort()))
            ListTile(
              leading: const Icon(Icons.remove_moderator_outlined),
              title: Text(host),
              subtitle: const Text('Ad blocking paused here'),
              trailing: TextButton(
                onPressed: () async {
                  await settings.setAdBlockPaused(host, paused: false);
                  ref.read(browserTabsProvider.notifier).applyAdBlocking();
                },
                child: const Text('Block again'),
              ),
            ),
          section('Downloads'),
          SwitchListTile(
            value: s.askWhereToSave,
            onChanged: settings.setAskWhereToSave,
            title: const Text('Ask where to save each file'),
            subtitle: const Text(
              'Off: files go to your Downloads folder. PDFs and images are also added to Smart Document Studio.',
            ),
          ),
          section('Site permissions'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              'Sites ask before using the camera or microphone. Location and other device access are always refused.',
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
          if (rules.isEmpty)
            const ListTile(title: Text('No remembered answers yet.'))
          else ...[
            for (final r in rules)
              ListTile(
                leading: Icon(r.permission == SitePermission.camera ? Icons.videocam_outlined : Icons.mic_none_rounded),
                title: Text(r.host),
                subtitle: Text('${r.permission.label}: ${r.allowed ? 'allowed' : 'blocked'}'),
                trailing: IconButton(
                  tooltip: 'Forget (the site will ask again)',
                  onPressed: () => ref.read(sitePermissionsProvider.notifier).forget(r.host, r.permission),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: ref.read(sitePermissionsProvider.notifier).forgetAll,
                child: const Text('Forget all'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
