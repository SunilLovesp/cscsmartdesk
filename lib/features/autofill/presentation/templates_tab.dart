import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/ui_bits.dart';
import '../data/template_repository.dart';
import '../domain/fill_fields.dart';
import '../domain/form_template.dart';

class TemplatesTab extends ConsumerWidget {
  const TemplatesTab({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, [FormTemplate? t]) async {
    final saved = await showDialog<FormTemplate>(
      context: context,
      builder: (_) => _TemplateEditor(original: t),
    );
    if (saved != null) {
      await ref.read(templateRepositoryProvider).save(saved);
      showAppMessage('Saved "${saved.name}"');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final templates = ref.watch(templatesProvider).value ?? const <FormTemplate>[];
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'A template lists a portal form\'s fields and which customer detail goes in each.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _edit(context, ref),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('New template'),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: templates.isEmpty
                ? const EmptyState(icon: Icons.view_list_outlined, title: 'No templates yet')
                : ListView(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    children: [
                      for (final t in templates)
                        ListTile(
                          leading: const Icon(Icons.description_outlined),
                          title: Row(
                            children: [
                              Flexible(child: Text(t.name, overflow: TextOverflow.ellipsis)),
                              if (t.builtIn) ...[
                                const SizedBox(width: AppSpacing.sm),
                                const StatusPill('Starter', compact: true),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            '${t.portal.isEmpty ? 'Any portal' : t.portal} · ${t.fields.length} fields'
                            '${t.fields.any((f) => f.selector.isNotEmpty) ? ' · browser fill ready' : ''}',
                          ),
                          onTap: () => _edit(context, ref, t),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Duplicate',
                                onPressed: () => ref
                                    .read(templateRepositoryProvider)
                                    .save(t.copyWith(id: const Uuid().v4(), name: '${t.name} (copy)', builtIn: false)),
                                icon: const Icon(Icons.copy_outlined, size: 20),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                onPressed: () => ref.read(templateRepositoryProvider).delete(t.id),
                                icon: const Icon(Icons.delete_outline, size: 20),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _TemplateEditor extends StatefulWidget {
  const _TemplateEditor({this.original});
  final FormTemplate? original;

  @override
  State<_TemplateEditor> createState() => _TemplateEditorState();
}

class _TemplateEditorState extends State<_TemplateEditor> {
  static const _uuid = Uuid();
  late FormTemplate _t = widget.original ?? FormTemplate(id: _uuid.v4(), name: '');
  late final _name = TextEditingController(text: _t.name);
  late final _portal = TextEditingController(text: _t.portal);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _portal.dispose();
    super.dispose();
  }

  void _setField(int i, TemplateField f) => setState(() => _t = _t.copyWith(fields: [..._t.fields]..[i] = f));

  void _move(int i, int d) {
    final j = i + d;
    if (j < 0 || j >= _t.fields.length) return;
    final list = [..._t.fields];
    final f = list.removeAt(i);
    list.insert(j, f);
    setState(() => _t = _t.copyWith(fields: list));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.original == null ? 'New form template' : 'Edit form template'),
      content: SizedBox(
        width: 900,
        height: 600,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Template name *'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TextField(
                    controller: _portal,
                    decoration: const InputDecoration(labelText: 'Portal (optional)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text('FIELDS (in the order they appear on the portal)', style: theme.textTheme.labelSmall),
                ),
                TextButton.icon(
                  onPressed: () => setState(
                    () => _t = _t.copyWith(
                      fields: [
                        ..._t.fields,
                        TemplateField(id: _uuid.v4(), label: '', source: FillSource.fullName),
                      ],
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add field'),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final (i, f) in _t.fields.indexed)
                    Padding(
                      key: ValueKey(f.id),
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _FieldRow(
                        field: f,
                        onChanged: (nf) => _setField(i, nf),
                        onUp: i > 0 ? () => _move(i, -1) : null,
                        onDown: i < _t.fields.length - 1 ? () => _move(i, 1) : null,
                        onDelete: () => setState(() => _t = _t.copyWith(fields: [..._t.fields]..removeAt(i))),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              'Selector (optional): a CSS selector of the input on the portal page, e.g. #applicantName or [name="dob"], '
              'used by "Fill matching fields" in the browser extension. Check it on the real page.',
              style: theme.textTheme.bodySmall,
            ),
            if (_error != null) Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (_name.text.trim().isEmpty) return setState(() => _error = 'Give the template a name.');
            if (_t.fields.any((f) => f.label.trim().isEmpty)) {
              return setState(() => _error = 'Every field needs a label.');
            }
            Navigator.pop(context, _t.copyWith(name: _name.text.trim(), portal: _portal.text.trim(), builtIn: false));
          },
          child: const Text('Save template'),
        ),
      ],
    );
  }
}

class _FieldRow extends StatefulWidget {
  const _FieldRow({required this.field, required this.onChanged, this.onUp, this.onDown, required this.onDelete});
  final TemplateField field;
  final ValueChanged<TemplateField> onChanged;
  final VoidCallback? onUp, onDown;
  final VoidCallback onDelete;

  @override
  State<_FieldRow> createState() => _FieldRowState();
}

class _FieldRowState extends State<_FieldRow> {
  late final _label = TextEditingController(text: widget.field.label);
  late final _group = TextEditingController(text: widget.field.group);
  late final _selector = TextEditingController(text: widget.field.selector);
  late final _extra = TextEditingController(text: widget.field.customLabel ?? widget.field.fixedText ?? '');

  @override
  void dispose() {
    for (final c in [_label, _group, _selector, _extra]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.field;
    const gap = SizedBox(width: AppSpacing.sm);
    final needsExtra = f.source == FillSource.custom || f.source == FillSource.fixedText;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: TextField(
            controller: _label,
            decoration: const InputDecoration(labelText: 'Portal label'),
            onChanged: (v) => widget.onChanged(f.copyWith(label: v)),
          ),
        ),
        gap,
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<FillSource>(
            initialValue: f.source,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Customer detail'),
            items: [
              for (final s in FillSource.values)
                DropdownMenuItem(
                  value: s,
                  child: Text(s.label, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (s) => widget.onChanged(f.copyWith(source: s!)),
          ),
        ),
        if (needsExtra) ...[
          gap,
          Expanded(
            flex: 2,
            child: TextField(
              controller: _extra,
              decoration: InputDecoration(labelText: f.source == FillSource.custom ? 'Custom field label' : 'Text'),
              onChanged: (v) => widget.onChanged(
                f.source == FillSource.custom ? f.copyWith(customLabel: v) : f.copyWith(fixedText: v),
              ),
            ),
          ),
        ],
        gap,
        SizedBox(
          width: 130,
          child: DropdownButtonFormField<FillTransform>(
            initialValue: f.transform,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Format'),
            items: [for (final t in FillTransform.values) DropdownMenuItem(value: t, child: Text(t.label))],
            onChanged: (t) => widget.onChanged(f.copyWith(transform: t!)),
          ),
        ),
        gap,
        Expanded(
          flex: 2,
          child: TextField(
            controller: _group,
            decoration: const InputDecoration(labelText: 'Group'),
            onChanged: (v) => widget.onChanged(f.copyWith(group: v.trim())),
          ),
        ),
        gap,
        Expanded(
          flex: 2,
          child: TextField(
            controller: _selector,
            decoration: const InputDecoration(labelText: 'Selector'),
            onChanged: (v) => widget.onChanged(f.copyWith(selector: v.trim())),
          ),
        ),
        Column(
          children: [
            IconButton(
              tooltip: 'Move up',
              onPressed: widget.onUp,
              icon: const Icon(Icons.arrow_upward, size: 16),
              visualDensity: VisualDensity.compact,
            ),
            IconButton(
              tooltip: 'Move down',
              onPressed: widget.onDown,
              icon: const Icon(Icons.arrow_downward, size: 16),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        IconButton(tooltip: 'Remove', onPressed: widget.onDelete, icon: const Icon(Icons.close, size: 18)),
      ],
    );
  }
}
