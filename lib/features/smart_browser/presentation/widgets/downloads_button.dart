import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/navigation/app_sections.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../services/system/desktop_integration_service.dart';
import '../../../../utils/file_utils.dart';
import '../../../../widgets/app_messenger.dart';
import '../../data/repositories/downloads_repository.dart';
import '../../domain/internal_pages.dart';
import '../../domain/models/browser_download.dart';
import '../providers/browser_tabs_provider.dart';
import '../providers/downloads_provider.dart';

/// Saves the PDF or image shown in the tab in front (one the site opened
/// in the browser instead of downloading).
class SaveShownFileButton extends ConsumerWidget {
  const SaveShownFileButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loading = ref.watch(browserProvider.select((t) => t.loading));
    return IconButton(
      tooltip: 'Save this file (PDF or image) to Downloads and Smart Document Studio',
      onPressed: loading
          ? null
          : () async {
              final tab = ref.read(browserProvider);
              final page = ref.read(browserTabsProvider.notifier).pageFor(tab.id);
              if (page == null) return;
              final message = await ref.read(downloadsProvider.notifier).saveShownFile(tab, page);
              if (message != null) showAppMessage(message);
            },
      icon: const Icon(Icons.save_alt_rounded),
    );
  }
}

/// Toolbar button with the downloads list: progress while running, then
/// open, show in Finder / Explorer, or open in the Document Studio.
class DownloadsButton extends ConsumerWidget {
  const DownloadsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = ref.watch(downloadsProvider).where((d) => d.running).toList();
    final theme = Theme.of(context);
    final fraction = running.length == 1 ? running.single.fraction : null;

    return MenuAnchor(
      alignmentOffset: const Offset(-340, 4),
      menuChildren: const [_DownloadsPanel()],
      builder: (context, menu, _) => IconButton(
        tooltip: 'Downloads',
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        icon: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.download_rounded, color: running.isNotEmpty ? theme.colorScheme.primary : null),
            if (running.isNotEmpty)
              SizedBox.square(dimension: 30, child: CircularProgressIndicator(strokeWidth: 2, value: fraction)),
            if (running.length > 1)
              Positioned(
                right: 0,
                top: 0,
                child: CircleAvatar(
                  radius: 7,
                  backgroundColor: theme.colorScheme.primary,
                  child: Text('${running.length}', style: TextStyle(fontSize: 9, color: theme.colorScheme.onPrimary)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DownloadsPanel extends ConsumerWidget {
  const _DownloadsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final downloads = ref.watch(allDownloadsProvider);
    return SizedBox(
      width: 440,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Downloads', style: theme.textTheme.titleMedium)),
                TextButton(
                  onPressed: () => ref.read(browserTabsProvider.notifier).openInternal(InternalPage.downloads),
                  child: const Text('Show all'),
                ),
              ],
            ),
            if (downloads.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text('Nothing downloaded yet.', textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
              )
            else
              // Not a ListView: menus measure their contents, which a lazy
              // list cannot report.
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: SingleChildScrollView(
                  primary: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [for (final d in downloads.take(8)) DownloadRow(download: d)],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One download: status, progress, and what can be done with it.
class DownloadRow extends ConsumerWidget {
  const DownloadRow({super.key, required this.download});
  final BrowserDownload download;

  String _status(MaterialLocalizations loc) {
    final d = download;
    String size(int n) => FileUtils.formatBytes(n);
    final progress = d.total != null ? '${size(d.received)} of ${size(d.total!)}' : size(d.received);
    return switch (d.status) {
      DownloadStatus.running => progress,
      DownloadStatus.paused => 'Paused · $progress',
      DownloadStatus.cancelled => d.error ?? 'Stopped',
      DownloadStatus.failed => 'Failed: ${d.error ?? 'unknown error'}',
      DownloadStatus.done =>
        '${size(d.received)} · ${switch (d.studio) {
          StudioResult.added => 'Saved and added to Document Studio',
          StudioResult.duplicate => 'Saved (already in Document Studio)',
          StudioResult.failed => 'Saved (not added to Document Studio)',
          StudioResult.notADocument || null => 'Saved',
        }} · ${loc.formatShortDate(d.startedAt)}',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = download;
    final theme = Theme.of(context);
    final colors = context.appColors;
    final controller = ref.read(downloadsProvider.notifier);
    final path = d.savedPath;
    final mac = ref.read(appPlatformProvider).isMacOS;
    final exists = path != null && File(path).existsSync();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(switch (d.status) {
            DownloadStatus.failed => Icons.error_outline_rounded,
            DownloadStatus.cancelled => Icons.block_rounded,
            DownloadStatus.paused => Icons.pause_circle_outline_rounded,
            _ => FileUtils.isPdf(d.fileName) ? Icons.picture_as_pdf_outlined : Icons.insert_drive_file_outlined,
          }, color: d.status == DownloadStatus.failed ? colors.danger : theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.fileName, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
                if (d.active) ...[const SizedBox(height: 2), LinearProgressIndicator(value: d.fraction)],
                const SizedBox(height: 2),
                Text(
                  _status(MaterialLocalizations.of(context)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: d.status == DownloadStatus.failed ? colors.danger : colors.muted,
                  ),
                ),
                if (d.done && !exists)
                  Text(
                    'The file was moved or deleted.',
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.muted),
                  ),
              ],
            ),
          ),
          if (d.running && controller.canPause(d.id))
            IconButton(
              tooltip: 'Pause',
              onPressed: () => controller.pause(d.id),
              icon: const Icon(Icons.pause_rounded, size: 18),
            ),
          if (d.status == DownloadStatus.paused)
            IconButton(
              tooltip: 'Resume',
              onPressed: () => controller.resume(d.id),
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
            ),
          if (d.active && controller.canCancel(d.id))
            IconButton(
              tooltip: 'Stop',
              onPressed: () => controller.cancel(d.id),
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          if (exists) ...[
            IconButton(
              tooltip: 'Open',
              onPressed: () async {
                if (!await launchUrl(Uri.file(path))) showAppMessage('No app on this computer opens this file.');
              },
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
            ),
            IconButton(
              tooltip: mac ? 'Show in Finder' : 'Show in Explorer',
              onPressed: () async {
                try {
                  await ref.read(desktopIntegrationProvider).revealInFileManager(path);
                } catch (_) {
                  showAppMessage('Could not open the folder.', error: true);
                }
              },
              icon: const Icon(Icons.folder_open_outlined, size: 18),
            ),
          ],
          if (d.documentId != null)
            IconButton(
              tooltip: 'Open in Smart Document Studio',
              onPressed: () => context.go('${AppSections.documentStudio.path}/${d.documentId}'),
              icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 18),
            ),
          if (!d.active)
            IconButton(
              tooltip: 'Remove from list (the file stays)',
              onPressed: () => ref.read(downloadsRepositoryProvider).delete(d.id),
              icon: const Icon(Icons.playlist_remove_rounded, size: 18),
            ),
        ],
      ),
    );
  }
}
