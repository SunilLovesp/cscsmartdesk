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
    final downloads = ref.watch(downloadsProvider);
    final running = downloads.where((d) => d.running).toList();
    final theme = Theme.of(context);
    final fraction = running.length == 1 ? running.single.fraction : null;

    return MenuAnchor(
      alignmentOffset: const Offset(-300, 4),
      menuChildren: [_DownloadsPanel(downloads: downloads)],
      builder: (context, menu, _) => IconButton(
        tooltip: downloads.isEmpty ? 'Downloads (none yet)' : 'Downloads',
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
  const _DownloadsPanel({required this.downloads});
  final List<BrowserDownload> downloads;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 400,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Downloads', style: theme.textTheme.titleMedium)),
                if (downloads.any((d) => !d.running))
                  TextButton(
                    onPressed: ref.read(downloadsProvider.notifier).clearFinished,
                    child: const Text('Clear list'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Saved in your Downloads folder. PDFs and images are also added to Smart Document Studio.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (downloads.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text('Nothing downloaded yet.', textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: ListView(shrinkWrap: true, children: [for (final d in downloads) _DownloadRow(download: d)]),
              ),
          ],
        ),
      ),
    );
  }
}

class _DownloadRow extends ConsumerWidget {
  const _DownloadRow({required this.download});
  final BrowserDownload download;

  String _status() {
    final d = download;
    String size(int n) => FileUtils.formatBytes(n);
    return switch (d.status) {
      DownloadStatus.running => d.total != null ? '${size(d.received)} of ${size(d.total!)}' : size(d.received),
      DownloadStatus.cancelled => 'Stopped',
      DownloadStatus.failed => 'Failed: ${d.error ?? 'unknown error'}',
      DownloadStatus.done => switch (d.studio) {
        StudioResult.added => '${size(d.received)} · In Downloads and Document Studio',
        StudioResult.duplicate => '${size(d.received)} · In Downloads (already in Document Studio)',
        StudioResult.failed => '${size(d.received)} · In Downloads (not added to Document Studio)',
        StudioResult.notADocument || null => '${size(d.received)} · In Downloads',
      },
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(switch (d.status) {
            DownloadStatus.failed => Icons.error_outline_rounded,
            DownloadStatus.cancelled => Icons.block_rounded,
            _ => FileUtils.isPdf(d.fileName) ? Icons.picture_as_pdf_outlined : Icons.insert_drive_file_outlined,
          }, color: d.status == DownloadStatus.failed ? colors.danger : theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.fileName, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
                if (d.running) ...[const SizedBox(height: 2), LinearProgressIndicator(value: d.fraction)],
                const SizedBox(height: 2),
                Text(
                  _status(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: d.status == DownloadStatus.failed ? colors.danger : colors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (d.running && controller.canCancel(d.id))
            IconButton(
              tooltip: 'Stop',
              onPressed: () => controller.cancel(d.id),
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          if (path != null && File(path).existsSync()) ...[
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
        ],
      ),
    );
  }
}
