import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../core/navigation/app_sections.dart';
import '../../core/providers/core_providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_tokens.dart';
import '../../services/imaging/heic_converter.dart';
import '../../utils/file_utils.dart';
import '../../widgets/app_messenger.dart';
import '../backup/data/backup_archive.dart';
import '../crm/presentation/crm_dialogs.dart';
import '../customers/presentation/customer_privacy.dart';
import '../documents/presentation/document_import.dart';
import '../documents/presentation/widgets/file_drop_zone.dart';
import '../id_cards/presentation/id_cards_controller.dart';
import '../pdf_tools/presentation/pdf_tools_navigation.dart';
import '../photo_tools/presentation/photo_tools_navigation.dart';
import '../snippets/presentation/snippet_actions.dart';

/// What was dropped, sorted by kind.
class DroppedFiles {
  DroppedFiles(this.paths)
    : folders = [
        for (final x in paths)
          if (FileSystemEntity.isDirectorySync(x)) x,
      ],
      images = [
        for (final x in paths)
          if (FileUtils.isImage(x)) x,
      ],
      pdfs = [
        for (final x in paths)
          if (FileUtils.isPdf(x)) x,
      ],
      backups = [
        for (final x in paths)
          if (x.toLowerCase().endsWith('.$backupExtension')) x,
      ];

  final List<String> paths;
  final List<String> folders;
  final List<String> images;
  final List<String> pdfs;
  final List<String> backups;

  List<String> get files => [
    for (final x in paths)
      if (!folders.contains(x)) x,
  ];
  bool get hasImportable => folders.isNotEmpty || files.any(FileUtils.isImportable);

  String describe() {
    String n(int c, String one, String many) => '$c ${c == 1 ? one : many}';
    final others = files.length - images.length - pdfs.length - backups.length;
    return [
      if (images.isNotEmpty) n(images.length, 'photo', 'photos'),
      if (pdfs.isNotEmpty) n(pdfs.length, 'PDF', 'PDFs'),
      if (folders.isNotEmpty) n(folders.length, 'folder', 'folders'),
      if (backups.isNotEmpty) n(backups.length, 'backup', 'backups'),
      if (others > 0) n(others, 'other file', 'other files'),
    ].join(', ');
  }
}

/// One place the dropped files can go.
class DropDestination {
  const DropDestination(this.title, this.subtitle, this.icon, this.run);
  final String title;
  final String subtitle;
  final IconData icon;
  final Future<void> Function(BuildContext context, WidgetRef ref) run;
}

/// The tools that can take [d], most likely first.
List<DropDestination> destinationsFor(DroppedFiles d) {
  void deliver(WidgetRef ref, String id, List<String> paths) =>
      ref.read(pendingDropProvider.notifier).deliver(id, paths);

  Future<void> Function(BuildContext, WidgetRef) photo(PhotoToolsTab tab, String id, List<String> paths) =>
      (context, ref) async {
        ref.read(photoToolsTabProvider.notifier).show(tab);
        deliver(ref, id, paths);
        context.go(AppSections.photoResizer.path);
      };

  Future<void> Function(BuildContext, WidgetRef) pdf(PdfToolsTab tab, String id, List<String> paths) =>
      (context, ref) async {
        ref.read(pdfToolsNavProvider.notifier).show(tab);
        deliver(ref, id, paths);
        context.go(AppSections.pdfTools.path);
      };

  Future<void> Function(BuildContext, WidgetRef) office(String tool, String id, List<String> paths) =>
      (context, ref) async {
        deliver(ref, id, paths);
        context.go('${AppSections.officeTools.path}?tool=$tool');
      };

  final images = d.images, pdfs = d.pdfs;
  return [
    if (d.backups.isNotEmpty)
      DropDestination('Restore this backup', p.basename(d.backups.first), Icons.settings_backup_restore, (
        context,
        ref,
      ) async {
        deliver(ref, 'backup-restore', d.backups);
        context.go(AppSections.backup.path);
      }),
    if (d.hasImportable)
      DropDestination(
        'Add to the Document Studio',
        'Keep, file to a customer, print and find later${d.folders.isNotEmpty ? ' (folders searched through)' : ''}',
        Icons.auto_awesome_mosaic_outlined,
        (context, ref) async {
          context.go(AppSections.documentStudio.path);
          await importDropped(ref, d.paths);
        },
      ),
    if (d.files.any(FileUtils.isImportable))
      DropDestination(
        'Attach to a customer\'s record',
        'Kept encrypted with the customer\'s details',
        Icons.person_add_alt,
        (context, ref) async {
          if (!await ref.read(customerPrivacyProvider.notifier).unlock(context) || !context.mounted) return;
          final c = await showCustomerPickerDialog(context, title: 'Attach the files to');
          if (c == null || !context.mounted) return;
          await showAttachFiles(context, customerId: c.id, paths: d.files.where(FileUtils.isImportable).toList());
        },
      ),
    if (images.length == 1) ...[
      DropDestination(
        'Edit the photo',
        'Crop, rotate, background, brightness',
        Icons.tune,
        photo(PhotoToolsTab.editor, 'photo-editor', images),
      ),
      DropDestination(
        'Resize to a size in KB',
        'For portal upload limits',
        Icons.compress,
        photo(PhotoToolsTab.compressor, 'compressor', images),
      ),
    ],
    if (images.isNotEmpty) ...[
      DropDestination(
        'Batch resize',
        'Resize many photos with one preset',
        Icons.photo_library_outlined,
        photo(PhotoToolsTab.batch, 'batch', images),
      ),
      DropDestination(
        'Passport photo sheet',
        'Print copies on one page',
        Icons.grid_view,
        photo(PhotoToolsTab.sheet, 'photo-sheet', images),
      ),
    ],
    if (images.length + pdfs.length == 1)
      DropDestination(
        'Format an ID card',
        'Crop and print Aadhaar, PAN, voter ID… at true size',
        Icons.badge_outlined,
        (context, ref) async {
          ref.read(idCardsProvider.notifier).showTab(IdCardsTab.cards);
          deliver(ref, 'id-cards', [...images, ...pdfs]);
          context.go(AppSections.idCardFormatter.path);
        },
      ),
    if (pdfs.isNotEmpty || images.isNotEmpty)
      DropDestination(
        pdfs.length > 1 || images.isNotEmpty ? 'Merge or arrange pages' : 'Arrange, rotate or split pages',
        'PDF tools: organise',
        Icons.dashboard_customize_outlined,
        pdf(PdfToolsTab.organize, 'pdf-organize', [...pdfs, ...images]),
      ),
    if (pdfs.length == 1) ...[
      DropDestination(
        'Compress the PDF',
        'Smaller file for uploading',
        Icons.compress,
        pdf(PdfToolsTab.compress, 'pdf-compress', pdfs),
      ),
      DropDestination(
        'Unlock the PDF',
        'Remove a known password',
        Icons.lock_open_outlined,
        pdf(PdfToolsTab.unlock, 'pdf-unlock', pdfs),
      ),
      DropDestination(
        'PDF to images',
        'Each page as JPG or PNG',
        Icons.image_outlined,
        pdf(PdfToolsTab.convert, 'pdf-to-images', pdfs),
      ),
    ],
    if (images.isNotEmpty) ...[
      DropDestination(
        'Images to PDF',
        'One PDF from the photos',
        Icons.picture_as_pdf_outlined,
        pdf(PdfToolsTab.convert, 'images-to-pdf', images),
      ),
      DropDestination(
        'Convert image format',
        'JPG, PNG, BMP, TIFF',
        Icons.transform,
        office('converter', 'image-converter', images),
      ),
    ],
    if (d.folders.isNotEmpty || d.files.isNotEmpty)
      DropDestination(
        'Rename files',
        d.folders.isNotEmpty ? 'Batch rename the folder\'s files' : 'Batch rename these files',
        Icons.drive_file_rename_outline,
        office('renamer', 'renamer', d.paths),
      ),
    if (d.folders.isNotEmpty)
      DropDestination(
        'Organise the folder',
        'Sort files into subfolders by type, month or name',
        Icons.folder_copy_outlined,
        office('organiser', 'organiser', d.folders),
      ),
  ];
}

/// "Open with" for files dropped outside any drop area.
Future<void> showOpenWith(BuildContext context, WidgetRef ref, List<String> paths) async {
  final d = DroppedFiles(paths);
  final options = destinationsFor(d);
  if (options.isEmpty) {
    showDropMessage(context, 'SmartDesk cannot use these files (${d.describe()}).');
    return;
  }
  final chosen = await showDialog<DropDestination>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Use ${d.describe()} for…'),
      contentPadding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.md, AppSpacing.sm, 0),
      content: SizedBox(
        width: 460,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final o in options)
              ListTile(
                leading: Icon(o.icon),
                title: Text(o.title),
                subtitle: Text(o.subtitle),
                onTap: () => Navigator.pop(context, o),
              ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
    ),
  );
  if (chosen != null && context.mounted) await chosen.run(context, ref);
}

void showDropMessage(BuildContext context, String text) =>
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text)));

/// Catches files dropped anywhere in the app that no drop area took, and
/// offers where to use them.
class GlobalDropCatcher extends ConsumerStatefulWidget {
  const GlobalDropCatcher({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<GlobalDropCatcher> createState() => _GlobalDropCatcherState();
}

class _GlobalDropCatcherState extends ConsumerState<GlobalDropCatcher> {
  var _hovering = false;

  void _hover(Offset globalPosition) {
    final mine = !DropZoneRegistry.covers(globalPosition);
    if (mine != _hovering) setState(() => _hovering = mine);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DropTarget(
      onDragEntered: (d) => _hover(d.globalPosition),
      onDragUpdated: (d) => _hover(d.globalPosition),
      onDragExited: (_) => setState(() => _hovering = false),
      onDragDone: (details) {
        setState(() => _hovering = false);
        if (DropZoneRegistry.covers(details.globalPosition)) return; // a drop area took it
        final dropped = [
          for (final f in details.files)
            if (f.path.isNotEmpty) f.path,
        ];
        // iPhone (HEIC) photos become JPEGs before anything is offered.
        prepareIncomingPaths(
          dropped,
          converter: ref.read(heicConverterProvider),
          supportDir: ref.read(appDirectoriesProvider).support,
          report: (problem) => showAppMessage(problem, error: true),
        ).then((paths) {
          final ctx = rootNavigatorKey.currentContext;
          if (paths.isNotEmpty && ctx != null && ctx.mounted) showOpenWith(ctx, ref, paths);
        });
      },
      child: Stack(
        children: [
          widget.child,
          if (_hovering)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: scheme.primaryContainer.withValues(alpha: 0.55),
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: scheme.primary, width: 2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.file_download_outlined, size: 48, color: scheme.primary),
                        const SizedBox(height: 8),
                        Text(
                          'Drop to choose what to do with the files',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Photos, PDFs, folders or a SmartDesk backup',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
