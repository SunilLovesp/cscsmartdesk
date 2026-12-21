import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../services/system/desktop_integration_service.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../data/drift_documents_repository.dart';
import '../domain/document_item.dart';
import 'document_import.dart';
import 'documents_controller.dart';
import 'widgets/file_drop_zone.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final docs = ref.watch(documentsListProvider);
    final platform = ref.watch(appPlatformProvider);
    final theme = Theme.of(context);

    return PageScaffold(
      title: AppSections.documentStudio.label,
      subtitle: AppSections.documentStudio.description,
      actions: [
        SizedBox(
          width: 260,
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Filter documents',
              prefixIcon: Icon(Icons.filter_list, size: 20),
            ),
            onChanged: (v) => setState(() => _filter = v.trim().toLowerCase()),
          ),
        ),
        FilledButton.icon(
          onPressed: () => importWithPicker(ref),
          icon: const Icon(Icons.upload_file_rounded, size: 18),
          label: const Text('Import'),
        ),
      ],
      body: FileDropZone(
        onFiles: (paths) => importDropped(ref, paths),
        child: AppCard(
          padding: EdgeInsets.zero,
          child: docs.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Could not load documents: $e')),
            data: (all) {
              if (all.isEmpty) {
                return EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'No documents yet',
                  message:
                      'Drag files here from ${platform.isMacOS ? 'Finder' : 'File Explorer'}, '
                      'or use Import (${platform.primaryModifierLabel}O). PDFs and images are supported.',
                  action: FilledButton.tonalIcon(
                    onPressed: () => importWithPicker(ref),
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text('Import files'),
                  ),
                );
              }
              final items = _filter.isEmpty
                  ? all
                  : all.where((d) => d.displayName.toLowerCase().contains(_filter)).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.md),
                    child: Text(
                      _filter.isEmpty ? '${all.length} documents' : '${items.length} of ${all.length} documents',
                      style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                  const Divider(),
                  Expanded(
                    child: items.isEmpty
                        ? EmptyState(icon: Icons.search_off, title: 'No documents match "$_filter"')
                        : ListView.separated(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            itemCount: items.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 2),
                            itemBuilder: (context, i) => _DocumentTile(item: items[i]),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DocumentTile extends ConsumerWidget {
  const _DocumentTile({required this.item});

  final DocumentItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final platform = ref.watch(appPlatformProvider);
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        leading: IconBadge(item.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined, size: 36),
        title: Text(item.displayName, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${FileUtils.formatBytes(item.sizeBytes)} · ${_sourceLabel(item.source)} · '
          '${MaterialLocalizations.of(context).formatShortDate(item.createdAt)}',
        ),
        onTap: () => context.go(AppRoutes.documentPreview(item.id)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.isImage)
              IconButton(
                tooltip: 'Resize / edit photo',
                icon: const Icon(Icons.photo_size_select_large_outlined),
                onPressed: () => context.go(AppRoutes.editPhoto(item.id)),
              ),
            IconButton(
              tooltip: 'Preview & print',
              icon: const Icon(Icons.print_outlined),
              onPressed: () => context.go(AppRoutes.documentPreview(item.id)),
            ),
            IconButton(
              tooltip: platform.isMacOS ? 'Show in Finder' : 'Show in folder',
              icon: const Icon(Icons.folder_open_outlined),
              onPressed: () async {
                final file = ref.read(documentsRepositoryProvider).fileFor(item);
                try {
                  await ref.read(desktopIntegrationProvider).revealInFileManager(file.path);
                } catch (e) {
                  showAppMessage('$e', error: true);
                }
              },
            ),
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  static String _sourceLabel(DocumentSource s) => switch (s) {
    DocumentSource.picker => 'Imported',
    DocumentSource.drop => 'Dropped',
    DocumentSource.scanner => 'Scanned',
    DocumentSource.photoTools => 'Resized',
  };

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete document?'),
        content: Text('"${item.displayName}" will be removed from SmartDesk. The original file is not affected.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(documentsActionsProvider).delete(item);
      showAppMessage('Deleted ${item.displayName}');
    }
  }
}
