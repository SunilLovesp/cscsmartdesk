import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../utils/file_utils.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../data/cleanup_service.dart';

/// No secure-erase claim: what deleting a file really does.
const cleanupErasureNote =
    'Files are deleted with the normal delete of your computer. That is not a secure erase: on SSDs, in the '
    'Recycle Bin of other programs, in backups and in cloud-synced folders, copies may still be recoverable.';

/// End-of-day cleanup: choose what goes, then see a report.
Future<void> showCleanupDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _CleanupDialog());

class _CleanupDialog extends ConsumerStatefulWidget {
  const _CleanupDialog();

  @override
  ConsumerState<_CleanupDialog> createState() => _CleanupDialogState();
}

class _CleanupDialogState extends ConsumerState<_CleanupDialog> {
  final _selected = {...CleanupItem.defaults};
  var _age = DocumentAge.beforeToday;
  List<CleanupLine>? _preview;
  CleanupReport? _report;
  var _running = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final lines = await ref.read(cleanupServiceProvider).preview(age: _age);
    if (mounted) setState(() => _preview = lines);
  }

  Future<void> _run() async {
    final risky = _selected.contains(CleanupItem.documents) || _selected.contains(CleanupItem.browserPairings);
    if (risky) {
      final privacy = ref.read(customerPrivacyProvider.notifier);
      final ok = await privacy.confirmSensitive(
        context,
        title: 'Delete documents and pairings?',
        message: [
          if (_selected.contains(CleanupItem.documents))
            'Document Studio documents (${_age.label.toLowerCase()}) are deleted.',
          if (_selected.contains(CleanupItem.browserPairings)) 'Paired browsers have to pair again.',
        ].join('\n'),
        action: 'Clean up',
      );
      if (!ok) return;
    }
    setState(() => _running = true);
    final report = await ref.read(cleanupServiceProvider).run(_selected, age: _age);
    if (mounted) {
      setState(() {
        _running = false;
        _report = report;
      });
    }
  }

  String _what(CleanupLine l) => switch (l.item) {
    CleanupItem.temporaryCustomers => '${l.count} customer${l.count == 1 ? '' : 's'}',
    CleanupItem.fillSession => l.count == 0 ? 'none open' : 'open',
    CleanupItem.browserPairings => '${l.count} browser${l.count == 1 ? '' : 's'}',
    CleanupItem.clipboard => '',
    _ => [
      '${l.count} file${l.count == 1 ? '' : 's'}',
      if (l.images > 0) '${l.images} image${l.images == 1 ? '' : 's'}',
      if (l.pdfs > 0) '${l.pdfs} PDF${l.pdfs == 1 ? '' : 's'}',
      if (l.bytes > 0) l.sizeText,
    ].join(' · '),
  };

  Widget _reportView(CleanupReport r) {
    final theme = Theme.of(context);
    final c = context.appColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Removed ${r.files} file${r.files == 1 ? '' : 's'} (${r.images} images, ${r.pdfs} PDFs), '
          '${FileUtils.formatBytes(r.bytes)} freed.',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final l in r.lines)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              l.error == null ? Icons.check_circle_outline : Icons.error_outline,
              color: l.error == null ? c.success : theme.colorScheme.error,
              size: 20,
            ),
            title: Text(l.item.label),
            subtitle: Text(
              [
                if (_what(l).isNotEmpty) _what(l) else 'cleared',
                if (l.note.isNotEmpty) l.note,
                if (l.error != null) l.error!,
              ].join(' · '),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(cleanupErasureNote, style: theme.textTheme.bodySmall),
        const SizedBox(height: AppSpacing.xs),
        Text('Recorded in the access log (counts only).', style: theme.textTheme.bodySmall),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = _preview;
    final report = _report;
    return AlertDialog(
      title: Text(report == null ? 'End-of-day cleanup' : 'Cleanup report'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: report != null
              ? _reportView(report)
              : preview == null || _running
              ? const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final l in preview)
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: _selected.contains(l.item),
                        onChanged: (v) => setState(() => v! ? _selected.add(l.item) : _selected.remove(l.item)),
                        title: Text(l.item.label),
                        subtitle: Text(
                          [l.item.description, if (_what(l).isNotEmpty) _what(l)].join(' · '),
                          style: theme.textTheme.bodySmall,
                        ),
                        secondary: l.item == CleanupItem.documents
                            ? DropdownButton<DocumentAge>(
                                value: _age,
                                items: [
                                  for (final a in DocumentAge.values) DropdownMenuItem(value: a, child: Text(a.label)),
                                ],
                                onChanged: (a) {
                                  setState(() {
                                    _age = a!;
                                    _preview = null;
                                  });
                                  _load();
                                },
                              )
                            : null,
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(cleanupErasureNote, style: theme.textTheme.bodySmall),
                  ],
                ),
        ),
      ),
      actions: report != null
          ? [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))]
          : [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              FilledButton.icon(
                onPressed: preview == null || _running || _selected.isEmpty ? null : _run,
                icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                label: const Text('Clean up now'),
              ),
            ],
    );
  }
}
