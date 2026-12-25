import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../services/system/desktop_integration_service.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../data/drift_documents_repository.dart';
import '../domain/document_folders.dart';
import '../domain/document_item.dart';
import '../domain/documents_repository.dart';
import 'document_import.dart';
import 'document_thumbnail.dart';
import 'documents_controller.dart';
import 'organizer.dart';
import 'studio_pdf_actions.dart';
import 'widgets/file_drop_zone.dart';

/// Smart Document Studio: imported and scanned documents organised in
/// customer, service and type folders, with search, thumbnails, duplicate
/// detection, expiry reminders, version history and export to a USB drive.
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(docQueryProvider);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Where imports go: the open customer's or service's folder.
  ({String? customerId, String? serviceId}) get _target {
    final f = ref.read(docFolderProvider);
    return (
      customerId: f.kind == DocFolderKind.customer ? f.id : null,
      serviceId: f.kind == DocFolderKind.service ? f.id : null,
    );
  }

  Future<void> _importFiles() async {
    final t = _target;
    if (t.customerId == null && t.serviceId == null) return importWithPicker(ref);
    final paths = await ref.read(documentsActionsProvider).pickFiles();
    if (paths.isEmpty) return;
    final summary = await ref
        .read(documentsActionsProvider)
        .importPaths(paths, DocumentSource.picker, customerId: t.customerId, serviceId: t.serviceId);
    reportImport(ref, summary);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(documentHashBackfillProvider);
    final docs = ref.watch(documentsListProvider);
    final grid = ref.watch(docGridProvider);
    final selection = ref.watch(docSelectionProvider);
    final all = docs.value ?? const <DocumentItem>[];
    final selected = all.where((d) => selection.contains(d.id)).toList();

    return PageScaffold(
      title: AppSections.documentStudio.label,
      subtitle: AppSections.documentStudio.description,
      actions: [
        SizedBox(
          width: 300,
          child: TextField(
            controller: _search,
            decoration: const InputDecoration(
              hintText: 'Search by file or customer name',
              prefixIcon: Icon(Icons.search, size: 20),
            ),
            onChanged: (v) => ref.read(docQueryProvider.notifier).set(v),
          ),
        ),
        IconButton(
          tooltip: grid ? 'Show as a list' : 'Show thumbnails',
          onPressed: () => ref.read(docGridProvider.notifier).set(!grid),
          icon: Icon(grid ? Icons.view_list_outlined : Icons.grid_view_outlined),
        ),
        OutlinedButton.icon(
          onPressed: () => importFolderWithPicker(ref, customerId: _target.customerId),
          icon: const Icon(Icons.drive_folder_upload_outlined, size: 18),
          label: const Text('Import folder'),
        ),
        FilledButton.icon(
          onPressed: _importFiles,
          icon: const Icon(Icons.upload_file_rounded, size: 18),
          label: const Text('Import'),
        ),
      ],
      body: FileDropZone(
        dropId: 'documents',
        label: 'Drop files or folders to import',
        onFiles: (paths) {
          final t = _target;
          importDropped(ref, paths, customerId: t.customerId, serviceId: t.serviceId);
        },
        child: docs.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Could not load documents: $e')),
          data: (all) => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 250, child: _FolderPanel(all: all)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: _DocumentArea(all: all, grid: grid, onImport: _importFiles),
                ),
              ),
              if (selected.length == 1) ...[
                const SizedBox(width: AppSpacing.md),
                SizedBox(
                  width: 360,
                  child: _DetailPanel(key: ValueKey(selected.single.id), doc: selected.single),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- folders

class _FolderPanel extends ConsumerWidget {
  const _FolderPanel({required this.all});
  final List<DocumentItem> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final current = ref.watch(docFolderProvider);
    final names = ref.watch(customerNamesProvider);
    final services = ref.watch(serviceNamesProvider);
    final unlocked = ref.watch(customerPrivacyProvider);
    final now = DateTime.now();
    final expiring = all.where((d) => d.expiresWithin(now, expiringSoonDays)).length;
    final expired = all.where((d) => d.expiredAt(now)).length;
    final dupCount = duplicateGroups(all).values.fold(0, (s, g) => s + g.length);

    Widget folder(DocFolder f, IconData icon, String label, int count, {Color? color}) => ListTile(
      dense: true,
      selected: current == f,
      selectedTileColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      leading: Icon(icon, size: 20, color: color),
      title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: count == 0 ? null : Text('$count', style: theme.textTheme.bodySmall?.copyWith(color: color)),
      onTap: () {
        ref.read(docFolderProvider.notifier).set(f);
        ref.read(docSelectionProvider.notifier).set(const {});
      },
    );

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.xs),
      child: Text(text.toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 0.8)),
    );

    final byCustomer = <String, int>{};
    final byService = <String, int>{};
    final byType = <DocType, int>{};
    for (final d in all) {
      if (d.customerId != null) byCustomer[d.customerId!] = (byCustomer[d.customerId!] ?? 0) + 1;
      if (d.serviceId != null) byService[d.serviceId!] = (byService[d.serviceId!] ?? 0) + 1;
      byType[d.docType] = (byType[d.docType] ?? 0) + 1;
    }
    final customerIds = byCustomer.keys.toList()..sort((a, b) => (names[a] ?? '').compareTo(names[b] ?? ''));

    return ListView(
      children: [
        folder(DocFolder.all, Icons.folder_outlined, 'All documents', all.length),
        folder(DocFolder.recent, Icons.history, 'Recently used', all.where((d) => d.lastOpenedAt != null).length),
        folder(DocFolder.unfiled, Icons.inbox_outlined, 'Not filed', all.where((d) => d.customerId == null).length),
        folder(
          DocFolder.expiring,
          Icons.event_busy_outlined,
          'Expiring soon',
          expiring,
          color: expired > 0 ? theme.colorScheme.error : (expiring > 0 ? context.appColors.warning : null),
        ),
        folder(DocFolder.duplicates, Icons.copy_all_outlined, 'Duplicates', dupCount),
        header('Customers'),
        if (byCustomer.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text('File documents to a customer to make their folder.', style: theme.textTheme.bodySmall),
          )
        else if (!unlocked)
          ListTile(
            dense: true,
            leading: const Icon(Icons.lock_outline, size: 20),
            title: Text('${byCustomer.length} customer folder${byCustomer.length == 1 ? '' : 's'}'),
            subtitle: const Text('Unlock to see names'),
            onTap: () => ensureCustomersUnlocked(context, ref),
          )
        else
          for (final id in customerIds)
            folder(DocFolder.customer(id), Icons.person_outline, names[id] ?? 'Customer', byCustomer[id]!),
        if (byService.isNotEmpty) ...[
          header('Services'),
          for (final e in byService.entries)
            folder(DocFolder.service(e.key), Icons.work_outline, services[e.key] ?? 'Service', e.value),
        ],
        header('Types'),
        for (final t in DocType.values)
          if ((byType[t] ?? 0) > 0) folder(DocFolder.ofType(t), Icons.label_outline, t.label, byType[t]!),
      ],
    );
  }
}

// ---------------------------------------------------------------- content

String _folderTitle(DocFolder f, Map<String, String> customers, Map<String, String> services) => switch (f.kind) {
  DocFolderKind.all => 'All documents',
  DocFolderKind.recent => 'Recently used',
  DocFolderKind.unfiled => 'Not filed to a customer',
  DocFolderKind.expiring => 'Expired or expiring within $expiringSoonDays days',
  DocFolderKind.duplicates => 'Duplicates (same file imported more than once)',
  DocFolderKind.customer => customers[f.id] ?? 'Customer',
  DocFolderKind.service => services[f.id] ?? 'Service',
  DocFolderKind.type => f.type!.label,
};

class _DocumentArea extends ConsumerWidget {
  const _DocumentArea({required this.all, required this.grid, required this.onImport});
  final List<DocumentItem> all;
  final bool grid;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final platform = ref.watch(appPlatformProvider);
    final folder = ref.watch(docFolderProvider);
    final query = ref.watch(docQueryProvider);
    final customers = ref.watch(customerNamesProvider);
    final services = ref.watch(serviceNamesProvider);
    final selection = ref.watch(docSelectionProvider);
    final items = documentsIn(all, folder, query: query, customerNames: customers, serviceNames: services);
    final selected = all.where((d) => selection.contains(d.id)).toList();
    final sel = ref.read(docSelectionProvider.notifier);

    if (all.isEmpty) {
      return EmptyState(
        icon: Icons.inbox_outlined,
        title: 'No documents yet',
        message:
            'Drag files or whole folders here from ${platform.isMacOS ? 'Finder' : 'File Explorer'}, '
            'or use Import (${platform.primaryModifierLabel}O). PDFs and images are supported.',
        action: FilledButton.tonalIcon(
          onPressed: onImport,
          icon: const Icon(Icons.upload_file_rounded),
          label: const Text('Import files'),
        ),
      );
    }

    void toggle(DocumentItem d) =>
        sel.set(selection.contains(d.id) ? ({...selection}..remove(d.id)) : {...selection, d.id});
    void tap(DocumentItem d) {
      final multi =
          HardwareKeyboard.instance.isControlPressed ||
          HardwareKeyboard.instance.isMetaPressed ||
          HardwareKeyboard.instance.isShiftPressed;
      multi ? toggle(d) : sel.set({d.id});
    }

    Future<void> open(DocumentItem d) async {
      await ref.read(documentsRepositoryProvider).markOpened(d.id);
      if (context.mounted) context.go(AppRoutes.documentPreview(d.id));
    }

    final actions = Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        TextButton.icon(
          onPressed: () => fileToCustomer(context, ref, selected),
          icon: const Icon(Icons.person_add_alt, size: 18),
          label: const Text('File to customer'),
        ),
        TextButton.icon(
          onPressed: () => changeDetails(context, ref, selected),
          icon: const Icon(Icons.tune, size: 18),
          label: const Text('Details'),
        ),
        TextButton.icon(
          onPressed: () => bulkRename(context, ref, selected),
          icon: const Icon(Icons.drive_file_rename_outline, size: 18),
          label: const Text('Rename'),
        ),
        TextButton.icon(
          onPressed: () => exportToDrive(context, ref, selected),
          icon: const Icon(Icons.usb, size: 18),
          label: const Text('Export to USB'),
        ),
        // PDF: one combined PDF (optionally under a portal's size limit),
        // or on to PDF Tools.
        if (selected.any((d) => d.isPdf || d.isImage))
          TextButton.icon(
            onPressed: () => makePdfFromDocuments(context, ref, selected),
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
            label: Text(selected.length == 1 ? 'Make PDF' : 'Combine into one PDF'),
          ),
        if (selected.length == 1 && (selected.single.isPdf || selected.single.isImage))
          TextButton.icon(
            onPressed: () => selfAttest(context, ref, selected.single),
            icon: const Icon(Icons.approval_outlined, size: 18),
            label: const Text('Self-attest…'),
          ),
        if (selected.length == 1 && selected.single.isPdf)
          TextButton.icon(
            onPressed: () => compressInPdfTools(context, ref, selected.single),
            icon: const Icon(Icons.compress, size: 18),
            label: const Text('Compress'),
          ),
        if (selected.any((d) => d.isPdf || d.isImage))
          TextButton.icon(
            onPressed: () => openInPdfTools(context, ref, selected),
            icon: const Icon(Icons.dashboard_customize_outlined, size: 18),
            label: const Text('Open in PDF Tools'),
          ),
        TextButton.icon(
          onPressed: () => _confirmDelete(context, ref, selected),
          icon: Icon(Icons.delete_outline, size: 18, color: theme.colorScheme.error),
          label: Text('Delete', style: TextStyle(color: theme.colorScheme.error)),
        ),
      ],
    );

    final toolbar = Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  selected.isEmpty
                      ? '${_folderTitle(folder, customers, services)} · ${items.length}'
                            '${query.isEmpty ? '' : ' matching "$query"'}'
                      : '${selected.length} selected',
                  style: theme.textTheme.titleSmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (selected.isNotEmpty)
                IconButton(
                  tooltip: 'Clear selection',
                  icon: const Icon(Icons.close),
                  onPressed: () => sel.set(const {}),
                )
              else ...[
                if (items.isNotEmpty)
                  TextButton(onPressed: () => sel.set({for (final d in items) d.id}), child: const Text('Select all')),
                if (folder.kind == DocFolderKind.customer && items.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => exportToDrive(context, ref, items),
                    icon: const Icon(Icons.usb, size: 18),
                    label: const Text('Export folder to USB'),
                  ),
              ],
            ],
          ),
          if (selected.isNotEmpty) actions,
        ],
      ),
    );

    final body = items.isEmpty
        ? EmptyState(
            icon: query.isEmpty ? Icons.folder_open_outlined : Icons.search_off,
            title: query.isEmpty ? 'Nothing in this folder' : 'No documents match "$query"',
            message: folder.kind == DocFolderKind.customer
                ? 'Drop files here or use Import: they are filed for this customer automatically.'
                : null,
          )
        : grid
        ? GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 190,
              mainAxisExtent: 250,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => _DocCard(
              doc: items[i],
              selected: selection.contains(items[i].id),
              customer: customers[items[i].customerId],
              onTap: () => tap(items[i]),
              onToggle: () => toggle(items[i]),
              onOpen: () => open(items[i]),
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.sm),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final d = items[i];
              return ListTile(
                selected: selection.contains(d.id),
                selectedTileColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
                leading: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(value: selection.contains(d.id), onChanged: (_) => toggle(d)),
                    IconBadge(d.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined, size: 36),
                  ],
                ),
                title: Text(d.displayName, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  [
                    d.docType.label,
                    if (customers[d.customerId] != null) customers[d.customerId]!,
                    if (services[d.serviceId] != null) services[d.serviceId]!,
                    FileUtils.formatBytes(d.sizeBytes),
                    MaterialLocalizations.of(context).formatShortDate(d.createdAt),
                  ].join(' · '),
                ),
                trailing: _Badges(doc: d),
                onTap: () => tap(d),
                onLongPress: () => toggle(d),
              );
            },
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toolbar,
        if (folder.kind == DocFolderKind.duplicates && items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            child: Text(
              'These files have identical content. Keep one of each and delete the rest.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        const Divider(height: 1),
        Expanded(child: body),
      ],
    );
  }
}

Future<void> _confirmDelete(BuildContext context, WidgetRef ref, List<DocumentItem> docs) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(docs.length == 1 ? 'Delete document?' : 'Delete ${docs.length} documents?'),
      content: Text(
        '${docs.length == 1 ? '"${docs.single.displayName}"' : 'They'} will be removed from SmartDesk with their '
        'earlier versions. Original files elsewhere are not affected.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
      ],
    ),
  );
  if (ok != true) return;
  for (final d in docs) {
    await ref.read(documentsActionsProvider).delete(d);
  }
  ref.read(docSelectionProvider.notifier).set(const {});
  showAppMessage('Deleted ${docs.length} document${docs.length == 1 ? '' : 's'}');
}

class _Badges extends StatelessWidget {
  const _Badges({required this.doc});
  final DocumentItem doc;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final loc = MaterialLocalizations.of(context);
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        if (doc.expiredAt(now))
          StatusPill('Expired ${loc.formatShortMonthDay(doc.expiresOn!)}', tone: PillTone.danger, compact: true)
        else if (doc.expiresWithin(now, expiringSoonDays))
          StatusPill('Expires ${loc.formatShortMonthDay(doc.expiresOn!)}', tone: PillTone.warning, compact: true),
        if (doc.version > 1) StatusPill('v${doc.version}', compact: true),
      ],
    );
  }
}

class _DocCard extends ConsumerWidget {
  const _DocCard({
    required this.doc,
    required this.selected,
    required this.onTap,
    required this.onToggle,
    required this.onOpen,
    this.customer,
  });
  final DocumentItem doc;
  final bool selected;
  final String? customer;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final file = ref.read(documentsRepositoryProvider).fileFor(doc);
    return Material(
      color: selected ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4) : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DocumentThumbnail(file: file, isPdf: doc.isPdf, width: 190),
                  Positioned(
                    top: 2,
                    left: 2,
                    child: Checkbox(value: selected, onChanged: (_) => onToggle()),
                  ),
                  Positioned(bottom: 4, right: 4, child: _Badges(doc: doc)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.displayName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [doc.docType == DocType.other ? null : doc.docType.label, customer].whereType<String>().join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- details

class _DetailPanel extends ConsumerStatefulWidget {
  const _DetailPanel({super.key, required this.doc});
  final DocumentItem doc;

  @override
  ConsumerState<_DetailPanel> createState() => _DetailPanelState();
}

class _DetailPanelState extends ConsumerState<_DetailPanel> {
  late final _name = TextEditingController(text: widget.doc.displayName);
  late final _note = TextEditingController(text: widget.doc.note);

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  DocumentsRepository get _repo => ref.read(documentsRepositoryProvider);

  Future<void> _save(DocumentChanges c) => _repo.update(widget.doc.id, c);

  Future<void> _newVersion() async {
    final picked = await FilePicker.pickFiles(
      dialogTitle: 'Choose the new version of ${widget.doc.displayName}',
      type: FileType.custom,
      allowedExtensions: FileUtils.pickableExtensions,
    );
    final path = picked.isEmpty ? null : picked.first.path;
    if (path == null) return;
    await _repo.addVersion(widget.doc, path);
    showAppMessage('New version saved; the previous one is kept in the history');
  }

  Future<void> _dropVersion(String path) async {
    if (FileSystemEntity.isDirectorySync(path) || !(FileUtils.isImportable(path) || FileUtils.isHeic(path))) {
      return showAppMessage('Drop a PDF or image to save it as a new version', error: true);
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save as a new version?'),
        content: Text(
          '"${p.basename(path)}" becomes the current file of "${widget.doc.displayName}". The current file is kept '
          'in the version history.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save new version')),
        ],
      ),
    );
    if (ok != true) return;
    await _repo.addVersion(widget.doc, path);
    showAppMessage('New version saved; the previous one is kept in the history');
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.doc;
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    final file = _repo.fileFor(d);
    final customers = ref.watch(customerNamesProvider);
    final services = ref.watch(catalogProvider).value ?? const <CatalogService>[];
    final versions = ref.watch(documentVersionsProvider(d.id)).value ?? const <DocumentVersion>[];
    final unlocked = ref.watch(customerPrivacyProvider);

    Future<void> open() async {
      await _repo.markOpened(d.id);
      if (context.mounted) context.go(AppRoutes.documentPreview(d.id));
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: FileDropZone(
        label: 'Drop a file to save it as a new version of this document',
        onFiles: (paths) => _dropVersion(paths.first),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            SizedBox(
              height: 220,
              child: InkWell(
                onTap: open,
                child: DocumentThumbnail(file: file, isPdf: d.isPdf, width: 330),
              ),
            ),
            if (d.isPdf) ...[const SizedBox(height: AppSpacing.sm), PdfPagesStrip(file: file, onPage: (_) => open())],
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: 'Name',
                suffixIcon: IconButton(
                  tooltip: 'Save name',
                  icon: const Icon(Icons.check, size: 18),
                  onPressed: () => _save(DocumentChanges(displayName: _name.text)),
                ),
              ),
              onSubmitted: (v) => _save(DocumentChanges(displayName: v)),
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_outline),
              title: Text(
                d.customerId == null
                    ? 'Not filed to a customer'
                    : (unlocked ? customers[d.customerId] ?? 'Customer' : 'A customer (unlock to see)'),
              ),
              trailing: d.customerId == null
                  ? TextButton(onPressed: () => fileToCustomer(context, ref, [d]), child: const Text('File…'))
                  : TextButton(
                      onPressed: () => _save(const DocumentChanges(clear: {'customer'})),
                      child: const Text('Unfile'),
                    ),
            ),
            DropdownButtonFormField<String?>(
              initialValue: services.any((s) => s.id == d.serviceId) ? d.serviceId : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Service'),
              items: [
                const DropdownMenuItem(value: null, child: Text('None')),
                for (final s in services) DropdownMenuItem(value: s.id, child: Text(s.name)),
              ],
              onChanged: (v) =>
                  _save(v == null ? const DocumentChanges(clear: {'service'}) : DocumentChanges(serviceId: v)),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<DocType>(
              initialValue: d.docType,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Type'),
              items: [for (final t in DocType.values) DropdownMenuItem(value: t, child: Text(t.label))],
              onChanged: (v) => _save(DocumentChanges(docType: v)),
            ),
            const SizedBox(height: AppSpacing.md),
            DateField(
              label: 'Valid until (reminder before it expires)',
              value: d.expiresOn,
              onChanged: (v) =>
                  _save(v == null ? const DocumentChanges(clear: {'expiry'}) : DocumentChanges(expiresOn: v)),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _note,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Note',
                suffixIcon: IconButton(
                  tooltip: 'Save note',
                  icon: const Icon(Icons.check, size: 18),
                  onPressed: () => _save(DocumentChanges(note: _note.text)),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${FileUtils.formatBytes(d.sizeBytes)} · imported ${loc.formatMediumDate(d.createdAt)}'
              '${d.lastOpenedAt == null ? '' : ' · last opened ${loc.formatMediumDate(d.lastOpenedAt!)}'}'
              ' · version ${d.version}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                FilledButton.tonalIcon(
                  onPressed: open,
                  icon: const Icon(Icons.print_outlined, size: 18),
                  label: const Text('Open & print'),
                ),
                if (d.isImage)
                  OutlinedButton.icon(
                    onPressed: () => context.go(AppRoutes.editPhoto(d.id)),
                    icon: const Icon(Icons.tune, size: 18),
                    label: const Text('Edit photo'),
                  ),
                OutlinedButton.icon(
                  onPressed: _newVersion,
                  icon: const Icon(Icons.upload_outlined, size: 18),
                  label: const Text('New version…'),
                ),
                OutlinedButton.icon(
                  onPressed: () => exportToDrive(context, ref, [d]),
                  icon: const Icon(Icons.usb, size: 18),
                  label: const Text('Export'),
                ),
                IconButton(
                  tooltip: ref.read(appPlatformProvider).isMacOS ? 'Show in Finder' : 'Show in folder',
                  icon: const Icon(Icons.folder_open_outlined),
                  onPressed: () async {
                    try {
                      await ref.read(desktopIntegrationProvider).revealInFileManager(file.path);
                    } catch (e) {
                      showAppMessage('$e', error: true);
                    }
                  },
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                  onPressed: () => _confirmDelete(context, ref, [d]),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Version history', style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            if (versions.isEmpty)
              Text(
                'Only this version. "New version…" keeps the current file here before replacing it.',
                style: theme.textTheme.bodySmall,
              )
            else
              for (final v in versions)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(radius: 14, child: Text('${v.version}')),
                  title: Text('${loc.formatMediumDate(v.createdAt)} · ${FileUtils.formatBytes(v.sizeBytes)}'),
                  subtitle: Text(v.note),
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Version actions',
                    onSelected: (a) async {
                      switch (a) {
                        case 'restore':
                          await _repo.restoreVersion(d, v);
                          showAppMessage('Version ${v.version} restored');
                        case 'show':
                          await ref.read(desktopIntegrationProvider).revealInFileManager(_repo.fileForVersion(v).path);
                        case 'delete':
                          await _repo.deleteVersion(v);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'restore', child: Text('Restore this version')),
                      PopupMenuItem(value: 'show', child: Text('Show the file')),
                      PopupMenuItem(value: 'delete', child: Text('Delete this version')),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
