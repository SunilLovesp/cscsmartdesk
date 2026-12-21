import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_messenger.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/snippet_repository.dart';
import '../domain/snippet.dart';

/// Copies [s] with its placeholders filled. Customer templates ask for the
/// customer (unlocking customer data first); customer details are cleared
/// from the clipboard after the delay set in Settings.
Future<bool> copySnippet(BuildContext context, WidgetRef ref, Snippet s) async {
  CustomerProfile? customer;
  if (s.needsCustomer) {
    final unlocked = await ref.read(customerPrivacyProvider.notifier).unlock(context);
    if (!unlocked || !context.mounted) return false;
    customer = await showCustomerPickerDialog(context, title: 'Fill "${s.title}" for');
    if (customer == null) return false;
  }
  final (text, empty) = fillSnippet(s.body, settings: ref.read(settingsControllerProvider), customer: customer);
  await ref.read(privateClipboardProvider).copy(text, label: s.title, sensitive: s.sensitive);
  await ref.read(snippetRepositoryProvider).markUsed(s.id);
  if (empty.isNotEmpty) {
    final missing = empty.map((p) => p.label.toLowerCase()).join(', ');
    showAppMessage(
      'Copied "${s.title}", but $missing ${empty.length == 1 ? 'is' : 'are'} empty'
      '${empty.any((p) => p.centre != null) ? ' (Settings → Centre & receipts)' : ''}',
    );
  }
  return true;
}

// -------------------------------------------------------- customer picker

/// Picks a saved customer. Customer data must already be unlocked.
Future<CustomerProfile?> showCustomerPickerDialog(BuildContext context, {String title = 'Choose a customer'}) =>
    showDialog<CustomerProfile>(
      context: context,
      builder: (_) => _CustomerPickerDialog(title: title),
    );

class _CustomerPickerDialog extends ConsumerStatefulWidget {
  const _CustomerPickerDialog({required this.title});
  final String title;

  @override
  ConsumerState<_CustomerPickerDialog> createState() => _CustomerPickerDialogState();
}

class _CustomerPickerDialogState extends ConsumerState<_CustomerPickerDialog> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<CustomerProfile> _matches(List<CustomerProfile> all) {
    final q = _query.text.trim().toLowerCase();
    final digits = q.replaceAll(RegExp(r'\D'), '');
    final list = [
      for (final p in all)
        if (q.isEmpty || p.fullName.toLowerCase().contains(q) || (digits.length >= 3 && p.mobile.contains(digits))) p,
    ];
    return list.take(30).toList();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(customersProvider);
    final matches = _matches(async.value?.profiles ?? const []);
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 460,
        height: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _query,
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_search_outlined, size: 20),
                hintText: 'Name or mobile number',
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (matches.isNotEmpty) Navigator.pop(context, matches.first);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: async.isLoading && async.value == null
                  ? const Center(child: CircularProgressIndicator())
                  : matches.isEmpty
                  ? const Center(child: Text('No matching customer'))
                  : ListView(
                      children: [
                        for (final p in matches)
                          ListTile(
                            dense: true,
                            leading: CircleAvatar(radius: 14, child: Text(p.fullName.isEmpty ? '?' : p.fullName[0])),
                            title: Text(p.fullName),
                            subtitle: Text(
                              [
                                if (p.mobile.isNotEmpty) p.maskedMobile,
                                if (p.address.district.isNotEmpty) p.address.district,
                              ].join(' · '),
                            ),
                            onTap: () => Navigator.pop(context, p),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
    );
  }
}

// ------------------------------------------------------------- quick copy

/// Search-and-copy palette for snippets (⌘/Ctrl+Shift+C anywhere).
Future<void> showQuickCopy(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _QuickCopy());

class _QuickCopy extends ConsumerStatefulWidget {
  const _QuickCopy();

  @override
  ConsumerState<_QuickCopy> createState() => _QuickCopyState();
}

class _QuickCopyState extends ConsumerState<_QuickCopy> {
  final _query = TextEditingController();
  var _index = 0;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<Snippet> _list(List<Snippet> all) {
    final list =
        [
          for (final s in all)
            if (s.matches(_query.text)) s,
        ]..sort((a, b) {
          if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
          return b.useCount.compareTo(a.useCount);
        });
    return list;
  }

  Future<void> _copy(Snippet s) async {
    // Customer templates open their dialogs over the palette; it closes
    // once the text is on the clipboard (or the choice was cancelled).
    final copied = await copySnippet(context, ref, s);
    if (mounted && copied) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final list = _list(ref.watch(snippetsProvider).value ?? const []);
    final index = list.isEmpty ? 0 : _index.clamp(0, list.length - 1);
    return Dialog(
      alignment: const Alignment(0, -0.6),
      child: SizedBox(
        width: 560,
        height: 460,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                setState(() => _index = (index + 1).clamp(0, list.isEmpty ? 0 : list.length - 1)),
            const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                setState(() => _index = (index - 1).clamp(0, list.isEmpty ? 0 : list.length - 1)),
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: TextField(
                  controller: _query,
                  autofocus: true,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.content_paste_search_outlined, size: 20),
                    hintText: 'Find a snippet to copy',
                  ),
                  onChanged: (_) => setState(() => _index = 0),
                  onSubmitted: (_) {
                    // Read the list now, not as it was when this was built.
                    final current = _list(ref.read(snippetsProvider).value ?? const []);
                    if (current.isNotEmpty) _copy(current[_index.clamp(0, current.length - 1)]);
                  },
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: list.isEmpty
                    ? const Center(child: Text('No snippets match'))
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final s = list[i];
                          return ListTile(
                            selected: i == index,
                            selectedTileColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
                            leading: Icon(s.category.icon, size: 20),
                            title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                              s.body.replaceAll('\n', ' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: s.needsCustomer ? const Icon(Icons.person_outline, size: 18) : null,
                            onTap: () => _copy(s),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(
                  '↑ ↓ to choose · Enter to copy · Esc to close',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- editor

/// Adds or edits a snippet.
Future<void> showSnippetEditor(BuildContext context, {Snippet? original, SnippetCategory? category, String? body}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _SnippetEditor(original: original, category: category, body: body),
    );

class _SnippetEditor extends ConsumerStatefulWidget {
  const _SnippetEditor({this.original, this.category, this.body});
  final Snippet? original;
  final SnippetCategory? category;
  final String? body;

  @override
  ConsumerState<_SnippetEditor> createState() => _SnippetEditorState();
}

class _SnippetEditorState extends ConsumerState<_SnippetEditor> {
  late final _title = TextEditingController(text: widget.original?.title ?? '');
  late final _body = TextEditingController(text: widget.original?.body ?? widget.body ?? '');
  late var _category = widget.original?.category ?? widget.category ?? SnippetCategory.general;
  late var _pinned = widget.original?.pinned ?? false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _insert(String token) {
    final v = _body.value;
    final start = v.selection.isValid ? v.selection.start : v.text.length;
    final end = v.selection.isValid ? v.selection.end : v.text.length;
    _body.value = TextEditingValue(
      text: v.text.replaceRange(start, end, token),
      selection: TextSelection.collapsed(offset: start + token.length),
    );
    setState(() {});
  }

  Future<void> _save() async {
    try {
      await ref
          .read(snippetRepositoryProvider)
          .save(
            (widget.original ?? Snippet(id: '', title: '', body: '', category: _category)).copyWith(
              title: _title.text,
              body: _body.text,
              category: _category,
              pinned: _pinned,
            ),
          );
      if (mounted) Navigator.pop(context);
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final (preview, _) = fillSnippet(
      _body.text.replaceAllMapped(RegExp(r'\{([a-z_]+)\}'), (m) {
        final p = snippetPlaceholders.where((p) => p.key == m.group(1)).firstOrNull;
        return p?.customer != null ? '[${p!.label}]' : m.group(0)!;
      }),
      settings: settings,
    );
    Widget chips(String label, bool customer) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final p in snippetPlaceholders)
              if ((p.customer != null) == customer)
                ActionChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(p.label),
                  tooltip: 'Insert ${p.token}',
                  onPressed: () => _insert(p.token),
                ),
          ],
        ),
      ],
    );
    return AlertDialog(
      title: Text(widget.original == null ? 'New snippet' : 'Edit snippet'),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _title,
                      decoration: const InputDecoration(labelText: 'Title', hintText: 'Taken from the text if empty'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<SnippetCategory>(
                      initialValue: _category,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Group'),
                      items: [for (final c in SnippetCategory.values) DropdownMenuItem(value: c, child: Text(c.label))],
                      onChanged: (c) => setState(() => _category = c!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _body,
                autofocus: true,
                minLines: 4,
                maxLines: 10,
                decoration: const InputDecoration(labelText: 'Text', alignLabelWithHint: true),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.md),
              chips('Insert centre details (from Settings)', false),
              const SizedBox(height: AppSpacing.sm),
              chips('Insert customer details (filled when copying)', true),
              const SizedBox(height: AppSpacing.md),
              Text('Preview', style: theme.textTheme.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: AppRadius.mdAll,
                ),
                child: SelectableText(preview.isEmpty ? ' ' : preview),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Saved as typed on this computer. Do not save Aadhaar numbers, passwords or OTPs; use customer '
                'placeholders instead of typing customer details.',
                style: theme.textTheme.bodySmall,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _pinned,
                onChanged: (v) => setState(() => _pinned = v ?? false),
                title: const Text('Pin to the top'),
              ),
              if (_error != null) ErrorBox(_error!),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
