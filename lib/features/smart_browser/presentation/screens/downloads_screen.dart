import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../services/system/desktop_integration_service.dart';
import '../../../../widgets/app_messenger.dart';
import '../../data/repositories/browser_settings_repository.dart';
import '../../data/repositories/downloads_repository.dart';
import '../../services/download_service.dart';
import '../providers/downloads_provider.dart';
import '../widgets/downloads_button.dart';

/// The Downloads page (a SmartDesk tab): every download, where files go,
/// and clearing the list.
class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final downloads = ref.watch(allDownloadsProvider);
    final ask = ref.watch(browserSettingsProvider.select((s) => s.askWhereToSave));

    return Material(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.sm),
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Downloads', style: theme.textTheme.headlineSmall),
                OutlinedButton.icon(
                  onPressed: () async {
                    final folder = await ref.read(downloadServiceProvider).downloadsFolder();
                    try {
                      await ref.read(desktopIntegrationProvider).revealInFileManager(folder.path);
                    } catch (_) {
                      showAppMessage('Could not open the folder.', error: true);
                    }
                  },
                  icon: const Icon(Icons.folder_open_outlined),
                  label: const Text('Open Downloads folder'),
                ),
                OutlinedButton.icon(
                  onPressed: downloads.any((d) => !d.active)
                      ? () async {
                          await ref.read(downloadsRepositoryProvider).clear();
                          showAppMessage('Download list cleared. The files are still on the computer.');
                        }
                      : null,
                  icon: const Icon(Icons.clear_all_rounded),
                  label: const Text('Clear list'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SwitchListTile(
              value: ask,
              onChanged: (v) => ref.read(browserSettingsProvider.notifier).setAskWhereToSave(v),
              title: const Text('Ask where to save each file'),
              subtitle: const Text(
                'Off: files go to your Downloads folder. PDFs and images are also added to Smart Document Studio.',
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: downloads.isEmpty
                ? Center(
                    child: Text('Nothing downloaded yet.', style: TextStyle(color: context.appColors.muted)),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xl),
                    children: [for (final d in downloads) DownloadRow(download: d)],
                  ),
          ),
        ],
      ),
    );
  }
}
