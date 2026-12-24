import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_messenger.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../notifications/domain/app_notification.dart';
import '../../notifications/presentation/notifications_controller.dart';
import '../../snippets/presentation/snippet_actions.dart';
import '../data/document_export.dart';
import '../data/drift_documents_repository.dart';
import '../domain/document_folders.dart';
import '../domain/document_item.dart';
import '../domain/documents_repository.dart';
import 'documents_controller.dart';

// ------------------------------------------------------------------ state

class _Value<T> extends Notifier<T> {
  _Value(this._initial);
  final T _initial;
  @override
  T build() => _initial;
  void set(T v) => state = v;
}

final docFolderProvider = NotifierProvider<_Value<DocFolder>, DocFolder>(() => _Value(DocFolder.all));
final docQueryProvider = NotifierProvider<_Value<String>, String>(() => _Value(''));
final docGridProvider = NotifierProvider<_Value<bool>, bool>(() => _Value(true));
final docSelectionProvider = NotifierProvider<_Value<Set<String>>, Set<String>>(() => _Value(const {}));

/// Customer names, only while customer data is unlocked.
final customerNamesProvider = Provider<Map<String, String>>((ref) {
  final list = ref.watch(customersProvider).value?.profiles ?? const [];
  return {for (final p in list) p.id: p.fullName};
});

final serviceNamesProvider = Provider<Map<String, String>>((ref) {
  final list = ref.watch(catalogProvider).value ?? const [];
  return {for (final s in list) s.id: s.name};
});

final documentVersionsProvider = StreamProvider.family<List<DocumentVersion>, String>(
  (ref, id) => ref.watch(documentsRepositoryProvider).watchVersions(id),
);

/// Content hashes for documents from before duplicate detection; once.
final documentHashBackfillProvider = FutureProvider<int>(
  (ref) => ref.watch(documentsRepositoryProvider).backfillHashes(),
);

/// Once a day: a notification about documents expired or expiring within
/// [expiringSoonDays] days.
final documentExpiryAlertsProvider = Provider<void>((ref) {
  final docs = ref.watch(documentsListProvider).value;
  if (docs == null) return;
  final now = DateTime.now();
  final soon = docs.where((d) => d.expiresWithin(now, expiringSoonDays)).toList();
  if (soon.isEmpty) return;
  final prefs = ref.read(sharedPreferencesProvider);
  final today = '${now.year}-${now.month}-${now.day}';
  if (prefs.getString(_expiryNoticeKey) == today) return;
  unawaited(prefs.setString(_expiryNoticeKey, today));
  final expired = soon.where((d) => d.expiredAt(now)).length;
  Future.microtask(
    () => ref
        .read(notificationsProvider.notifier)
        .push(
          title: 'Documents expiring',
          message: [
            if (expired > 0) '$expired expired',
            if (soon.length > expired) '${soon.length - expired} expiring within $expiringSoonDays days',
          ].join(', '),
          level: expired > 0 ? NotificationLevel.warning : NotificationLevel.info,
          route: AppRoutes.documents,
        ),
  );
});

const _expiryNoticeKey = 'documents.expiry_notice_day';

/// Whether customer folders can be shown (unlocking when needed).
Future<bool> ensureCustomersUnlocked(BuildContext context, WidgetRef ref) =>
    ref.read(customerPrivacyProvider.notifier).unlock(context);

// ---------------------------------------------------------------- filing

/// Files [docs] to a customer (and optionally a service), renaming them by
/// the filing pattern if wanted.
Future<void> fileToCustomer(BuildContext context, WidgetRef ref, List<DocumentItem> docs) async {
  if (!await ensureCustomersUnlocked(context, ref) || !context.mounted) return;
  final customer = await showCustomerPickerDialog(
    context,
    title: 'File ${docs.length == 1 ? '"${docs.single.displayName}"' : '${docs.length} documents'} for',
  );
  if (customer == null || !context.mounted) return;
  final services = ref.read(catalogProvider).value ?? const <CatalogService>[];
  String? serviceId;
  var rename = true;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text('File for ${customer.fullName}'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String?>(
                initialValue: serviceId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Service (optional)'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('No particular service')),
                  for (final s in services) DropdownMenuItem(value: s.id, child: Text(s.name)),
                ],
                onChanged: (v) => setState(() => serviceId = v),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: rename,
                onChanged: (v) => setState(() => rename = v ?? false),
                title: const Text('Rename as "Customer - Type - Date"'),
                subtitle: Text(
                  nameFromPattern(defaultFilingPattern, docs.first, 0, customer: customer.fullName),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('File')),
        ],
      ),
    ),
  );
  if (ok != true) return;
  final repo = ref.read(documentsRepositoryProvider);
  final serviceName = serviceId == null ? '' : ref.read(serviceNamesProvider)[serviceId] ?? '';
  for (final (i, d) in docs.indexed) {
    await repo.update(
      d.id,
      DocumentChanges(
        customerId: customer.id,
        serviceId: serviceId,
        displayName: rename
            ? nameFromPattern(
                docs.length > 1 ? '$defaultFilingPattern - {n}' : defaultFilingPattern,
                d,
                i,
                customer: customer.fullName,
                service: serviceName,
              )
            : null,
      ),
    );
  }
  showAppMessage('Filed ${docs.length} document${docs.length == 1 ? '' : 's'} for ${customer.fullName}');
}

/// Type, service and expiry for several documents at once.
Future<void> changeDetails(BuildContext context, WidgetRef ref, List<DocumentItem> docs) async {
  final services = ref.read(catalogProvider).value ?? const <CatalogService>[];
  DocType? type;
  String? serviceId;
  var clearService = false;
  DateTime? expires;
  var clearExpiry = false;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text('Details of ${docs.length} document${docs.length == 1 ? '' : 's'}'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Only what you change here is changed.'),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<DocType?>(
                initialValue: type,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Type'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Leave as it is')),
                  for (final t in DocType.values) DropdownMenuItem(value: t, child: Text(t.label)),
                ],
                onChanged: (v) => setState(() => type = v),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: clearService ? '-' : serviceId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Service'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Leave as it is')),
                  const DropdownMenuItem(value: '-', child: Text('No service')),
                  for (final s in services) DropdownMenuItem(value: s.id, child: Text(s.name)),
                ],
                onChanged: (v) => setState(() {
                  clearService = v == '-';
                  serviceId = v == '-' ? null : v;
                }),
              ),
              const SizedBox(height: AppSpacing.md),
              DateField(
                label: 'Valid until (expiry)',
                value: expires,
                onChanged: (d) => setState(() {
                  expires = d;
                  clearExpiry = d == null;
                }),
              ),
              if (clearExpiry) Text('The expiry date will be removed.', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    ),
  );
  if (ok != true) return;
  final repo = ref.read(documentsRepositoryProvider);
  for (final d in docs) {
    await repo.update(
      d.id,
      DocumentChanges(
        docType: type,
        serviceId: serviceId,
        expiresOn: expires,
        clear: {if (clearService) 'service', if (clearExpiry) 'expiry'},
      ),
    );
  }
  showAppMessage('Updated ${docs.length} document${docs.length == 1 ? '' : 's'}');
}

// ----------------------------------------------------------------- rename

/// Renames several documents by a pattern, with a preview.
Future<void> bulkRename(BuildContext context, WidgetRef ref, List<DocumentItem> docs) => showDialog<void>(
  context: context,
  builder: (_) => _BulkRenameDialog(docs: docs),
);

class _BulkRenameDialog extends ConsumerStatefulWidget {
  const _BulkRenameDialog({required this.docs});
  final List<DocumentItem> docs;

  @override
  ConsumerState<_BulkRenameDialog> createState() => _BulkRenameDialogState();
}

class _BulkRenameDialogState extends ConsumerState<_BulkRenameDialog> {
  late final _pattern = TextEditingController(
    text: widget.docs.length > 1 ? '{customer} - {type} - {n}' : defaultFilingPattern,
  );

  @override
  void dispose() {
    _pattern.dispose();
    super.dispose();
  }

  String _nameFor(DocumentItem d, int i) => nameFromPattern(
    _pattern.text,
    d,
    i,
    customer: ref.read(customerNamesProvider)[d.customerId] ?? '',
    service: ref.read(serviceNamesProvider)[d.serviceId] ?? '',
  );

  void _insert(String token) {
    final v = _pattern.value;
    final at = v.selection.isValid ? v.selection.start : v.text.length;
    _pattern.value = TextEditingValue(
      text: v.text.replaceRange(at, v.selection.isValid ? v.selection.end : at, token),
      selection: TextSelection.collapsed(offset: at + token.length),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(customerNamesProvider);
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text('Rename ${widget.docs.length} document${widget.docs.length == 1 ? '' : 's'}'),
      content: SizedBox(
        width: 560,
        height: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _pattern,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'New name pattern'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final (t, label) in const [
                  ('{customer}', 'Customer'),
                  ('{type}', 'Type'),
                  ('{service}', 'Service'),
                  ('{date}', 'Date'),
                  ('{n}', 'Number'),
                  ('{name}', 'Current name'),
                ])
                  ActionChip(label: Text(label), onPressed: () => _insert(t)),
              ],
            ),
            if (ref.watch(customerNamesProvider).isEmpty && widget.docs.any((d) => d.customerId != null))
              Text('Customer names fill in only while customer data is unlocked.', style: theme.textTheme.bodySmall),
            const SizedBox(height: AppSpacing.md),
            Text('Preview', style: theme.textTheme.labelLarge),
            Expanded(
              child: ListView(
                children: [
                  for (final (i, d) in widget.docs.indexed)
                    ListTile(dense: true, title: Text(_nameFor(d, i)), subtitle: Text('was ${d.displayName}')),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () async {
            final repo = ref.read(documentsRepositoryProvider);
            for (final (i, d) in widget.docs.indexed) {
              await repo.update(d.id, DocumentChanges(displayName: _nameFor(d, i)));
            }
            if (context.mounted) Navigator.pop(context);
            showAppMessage('Renamed ${widget.docs.length} document${widget.docs.length == 1 ? '' : 's'}');
          },
          child: const Text('Rename'),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------- export

/// Copies [docs] to a folder or USB drive, in customer/service folders.
Future<void> exportToDrive(BuildContext context, WidgetRef ref, List<DocumentItem> docs) async {
  var layout = ExportLayout.byCustomer;
  final filed = docs.where((d) => d.customerId != null).length;
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text('Export ${docs.length} document${docs.length == 1 ? '' : 's'}'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Choose the USB drive (or any folder) next. Files are copied; nothing is removed here.'),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<ExportLayout>(
                showSelectedIcon: false,
                segments: [for (final l in ExportLayout.values) ButtonSegment(value: l, label: Text(l.label))],
                selected: {layout},
                onSelectionChanged: (s) => setState(() => layout = s.first),
              ),
              if (filed > 0) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  '$filed of them belong to customers. Keep the drive safe: the copies are not encrypted.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Choose drive…')),
        ],
      ),
    ),
  );
  if (go != true || !context.mounted) return;
  if (filed > 0 && layout == ExportLayout.byCustomer && !await ensureCustomersUnlocked(context, ref)) return;
  final folder = await FilePicker.pickDirectory(dialogTitle: 'Choose the USB drive or folder');
  if (folder == null) return;
  try {
    final r = await exportDocuments(
      docs,
      folder.toFilePath(),
      fileFor: ref.read(documentsRepositoryProvider).fileFor,
      layout: layout,
      customerNames: ref.read(customerNamesProvider),
      serviceNames: ref.read(serviceNamesProvider),
    );
    if (filed > 0) {
      await ref
          .read(sealedStoreProvider)
          .audit(AccessAction.fileExported, '$filed customer documents to a folder or drive');
    }
    showAppMessage(
      'Exported ${r.files} file${r.files == 1 ? '' : 's'} (${FileUtils.formatBytes(r.bytes)}) to ${r.folder}'
      '${r.failed.isEmpty ? '' : '. Not copied: ${r.failed.join(', ')}'}',
      error: r.failed.isNotEmpty,
    );
  } on FileSystemException catch (e) {
    showAppMessage('Could not export: ${e.osError?.message ?? e.message}', error: true);
  } on AppException catch (e) {
    showAppMessage(e.message, error: true);
  }
}
