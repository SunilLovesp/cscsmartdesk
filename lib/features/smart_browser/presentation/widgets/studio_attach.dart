import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../utils/file_utils.dart';
import '../../../../widgets/app_messenger.dart';
import '../../../documents/data/drift_documents_repository.dart';
import '../../../documents/domain/document_item.dart';
import '../../../documents/presentation/documents_controller.dart';
import '../../domain/browser_url_policy.dart';
import '../../domain/internal_pages.dart';
import '../providers/browser_tabs_provider.dart';

/// Most a page is given at once.
const _maxFiles = 10;
const _maxBytes = 60 * 1024 * 1024;

/// "Attach from Document Studio": the operator picks documents, which are
/// handed to the page in front: WhatsApp's open chat (its send preview
/// opens; the operator presses Send) or the page's upload field. Nothing
/// is sent or submitted by SmartDesk.
Future<void> attachFromStudio(BuildContext context, WidgetRef ref) async {
  final tab = ref.read(browserProvider);
  final page = ref.read(browserTabsProvider.notifier).pageFor(tab.id);
  if (page == null || internalPageOf(tab.url) != null) {
    showAppMessage('Open the web page to attach to first.');
    return;
  }
  final whatsapp = isWhatsApp(tab.url);
  final chosen = await showDialog<List<DocumentItem>>(
    context: context,
    builder: (_) => _StudioPicker(whatsapp: whatsapp),
  );
  if (chosen == null || chosen.isEmpty) return;

  final repo = ref.read(documentsRepositoryProvider);
  final files = <AttachedFile>[];
  for (final d in chosen) {
    final file = repo.fileFor(d);
    if (!await file.exists()) {
      showAppMessage('"${d.displayName}" is missing from storage.', error: true);
      return;
    }
    files.add((name: d.displayName, mimeType: d.mimeType, bytes: await file.readAsBytes()));
  }
  final result = await page.attachFiles(files, whatsapp: whatsapp);
  final n = files.length == 1 ? '"${files.single.name}"' : '${files.length} files';
  switch (result) {
    case 'dropped':
      showAppMessage('$n added to the chat. Check the preview, add a caption and press Send in WhatsApp.');
    case final r? when r.startsWith('set:'):
      showAppMessage('$n put in the upload field. Finish the upload on the page.');
    case 'no-chat':
      showAppMessage("Open the customer's chat in WhatsApp first, then attach.", error: true);
    case 'many-inputs':
      showAppMessage(
        'This page has several upload fields. Click into the one you want (cancel the file window), then attach again.',
        error: true,
      );
    case 'single-only':
      showAppMessage('This upload field takes one file. Choose one document.', error: true);
    case 'no-input':
      showAppMessage(
        "No upload field found on this page. Open the page's upload step first. (Fields inside frames can't be reached.)",
        error: true,
      );
    default:
      showAppMessage('The files could not be handed to this page.', error: true);
  }
  for (final d in chosen) {
    await repo.markOpened(d.id);
  }
}

class _StudioPicker extends ConsumerStatefulWidget {
  const _StudioPicker({required this.whatsapp});
  final bool whatsapp;

  @override
  ConsumerState<_StudioPicker> createState() => _StudioPickerState();
}

class _StudioPickerState extends ConsumerState<_StudioPicker> {
  final _selected = <String>{};
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = ref.watch(documentsListProvider).value ?? const <DocumentItem>[];
    final docs = [
      for (final d in all)
        if ((d.isPdf || d.isImage) && (_query.isEmpty || d.displayName.toLowerCase().contains(_query))) d,
    ]..sort((a, b) => (b.lastOpenedAt ?? b.createdAt).compareTo(a.lastOpenedAt ?? a.createdAt));
    final picked = [
      for (final d in all)
        if (_selected.contains(d.id)) d,
    ];
    final bytes = picked.fold<int>(0, (s, d) => s + d.sizeBytes);
    final tooBig = bytes > _maxBytes;
    final loc = MaterialLocalizations.of(context);

    return AlertDialog(
      title: Text(widget.whatsapp ? 'Send from Document Studio' : 'Upload from Document Studio'),
      content: SizedBox(
        width: 560,
        height: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                isDense: true,
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search documents',
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: docs.isEmpty
                  ? Center(child: Text(all.isEmpty ? 'Document Studio is empty.' : 'No PDFs or images match.'))
                  : ListView(
                      children: [
                        for (final d in docs)
                          CheckboxListTile(
                            dense: true,
                            value: _selected.contains(d.id),
                            onChanged: (v) => setState(() {
                              if (v == true && _selected.length < _maxFiles) {
                                _selected.add(d.id);
                              } else {
                                _selected.remove(d.id);
                              }
                            }),
                            secondary: Icon(d.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined),
                            title: Text(d.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                              '${d.docType.label} · ${loc.formatShortDate(d.createdAt)} · '
                              '${FileUtils.formatBytes(d.sizeBytes)}',
                            ),
                          ),
                      ],
                    ),
            ),
            Text(
              tooBig
                  ? 'Too large together (${FileUtils.formatBytes(bytes)}). Choose fewer.'
                  : widget.whatsapp
                  ? 'They open in WhatsApp\'s send preview of the open chat. You press Send.'
                  : "They go into the page's upload field. You finish the upload on the page.",
              style: theme.textTheme.bodySmall?.copyWith(
                color: tooBig ? theme.colorScheme.error : context.appColors.muted,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: picked.isEmpty || tooBig ? null : () => Navigator.pop(context, picked),
          child: Text(picked.isEmpty ? 'Attach' : 'Attach ${picked.length}'),
        ),
      ],
    );
  }
}
