import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_messenger.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../data/portal_repository.dart';
import '../domain/portal.dart';

/// Adds or edits a portal.
/// Edits [original], or adds a portal (pre-filled with [name] and [url],
/// e.g. the page open in the Smart Browser).
Future<void> showPortalEditor(BuildContext context, {Portal? original, String? name, String? url}) => showDialog<void>(
  context: context,
  builder: (_) => _PortalEditor(original: original, name: name, url: url),
);

class _PortalEditor extends ConsumerStatefulWidget {
  const _PortalEditor({this.original, this.name, this.url});
  final Portal? original;
  final String? name;
  final String? url;

  @override
  ConsumerState<_PortalEditor> createState() => _PortalEditorState();
}

class _PortalEditorState extends ConsumerState<_PortalEditor> {
  late final _name = TextEditingController(text: widget.original?.name ?? widget.name ?? '');
  late final _url = TextEditingController(text: widget.original?.url ?? widget.url ?? 'https://');
  late final _notes = TextEditingController(text: widget.original?.notes ?? '');
  late final _how = TextEditingController();
  late PortalCategory _category = widget.original?.category ?? PortalCategory.other;
  late PortalIcon? _icon = widget.original?.icon;
  bool _verifyNow = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _url, _notes, _how]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final problem = portalUrlProblem(_url.text);
    if (problem != null) return setState(() => _error = problem);
    final o = widget.original;
    final urlChanged = o != null && o.url.trim() != _url.text.trim();
    // A changed address is no longer the verified one.
    final verifiedOn = _verifyNow ? DateTime.now() : (urlChanged ? null : o?.lastVerifiedOn);
    final note = _verifyNow
        ? (_how.text.trim().isEmpty ? 'Checked by the operator.' : _how.text.trim())
        : (urlChanged ? 'Address changed; not verified yet.' : (o?.verifiedNote ?? ''));
    try {
      await ref
          .read(portalRepositoryProvider)
          .save(
            Portal(
              id: o?.id ?? 'custom-${const Uuid().v4()}',
              name: _name.text,
              url: _url.text.trim(),
              category: _category,
              icon: _icon,
              notes: _notes.text,
              favorite: o?.favorite ?? false,
              lastVerifiedOn: verifiedOn,
              verifiedNote: note,
              builtIn: o?.builtIn ?? false,
            ),
          );
      if (mounted) Navigator.pop(context);
      showAppMessage(o == null ? 'Portal added' : 'Portal updated');
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    final theme = Theme.of(context);
    final uri = Uri.tryParse(_url.text.trim());
    final host = uri?.host ?? '';
    final problem = _url.text.trim().length > 8 ? portalUrlProblem(_url.text) : null;
    return AlertDialog(
      title: Text(widget.original == null ? 'Add portal' : 'Edit portal'),
      content: SizedBox(
        width: 540,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                autofocus: widget.original == null,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              gap,
              TextField(
                controller: _url,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'Official web address',
                  errorText: problem,
                  helperText: problem == null && host.isNotEmpty
                      ? (isGovernmentHost(host)
                            ? '$host · government domain'
                            : '$host · not a gov.in domain: make sure it is the official site')
                      : 'Copy it from the official site or a government page that links to it',
                  helperMaxLines: 2,
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (uri?.scheme == 'http')
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    'This address is not secure (http). Use https:// if the site supports it.',
                    style: theme.textTheme.bodySmall?.copyWith(color: context.appColors.warning),
                  ),
                ),
              gap,
              DropdownButtonFormField<PortalCategory>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final c in PortalCategory.values)
                    DropdownMenuItem(
                      value: c,
                      child: Row(
                        children: [
                          Icon(c.icon, size: 18, color: c.color),
                          const SizedBox(width: AppSpacing.sm),
                          Text(c.label),
                        ],
                      ),
                    ),
                ],
                onChanged: (c) => setState(() => _category = c!),
              ),
              gap,
              Text('Icon', style: theme.textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  _IconChoice(
                    icon: _category.icon,
                    color: _category.color,
                    selected: _icon == null,
                    tooltip: 'Category icon',
                    onTap: () => setState(() => _icon = null),
                  ),
                  for (final i in PortalIcon.values)
                    _IconChoice(
                      icon: i.icon,
                      color: _category.color,
                      selected: _icon == i,
                      tooltip: i.name,
                      onTap: () => setState(() => _icon = i),
                    ),
                ],
              ),
              gap,
              TextField(
                controller: _notes,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'e.g. use for new registrations',
                ),
              ),
              gap,
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _verifyNow,
                onChanged: (v) => setState(() => _verifyNow = v ?? false),
                title: const Text('I have checked this is the official site'),
                subtitle: Text(
                  widget.original?.lastVerifiedOn == null
                      ? 'Not verified yet'
                      : 'Last verified ${MaterialLocalizations.of(context).formatMediumDate(widget.original!.lastVerifiedOn!)}',
                ),
              ),
              if (_verifyNow)
                TextField(
                  controller: _how,
                  decoration: const InputDecoration(
                    labelText: 'How you checked (optional)',
                    hintText: 'e.g. linked from haryana.gov.in',
                  ),
                ),
              if (_error != null) ...[gap, ErrorBox(_error!)],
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

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.color,
    required this.selected,
    required this.tooltip,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      borderRadius: AppRadius.mdAll,
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : null,
          border: Border.all(color: selected ? color : Theme.of(context).colorScheme.outlineVariant),
          borderRadius: AppRadius.mdAll,
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    ),
  );
}

/// Records that the operator checked the portal is the official site.
Future<void> showVerifyDialog(BuildContext context, WidgetRef ref, Portal p) async {
  final how = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Verify ${p.name}'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Open ${p.host} and confirm it is the official site (for example, linked from a gov.in page).'),
            if (p.verifiedNote.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text('Previous check: ${p.verifiedNote}', style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: how,
              decoration: const InputDecoration(labelText: 'How you checked (optional)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => openPortal(ref, p), child: const Text('Open site')),
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Mark verified today')),
      ],
    ),
  );
  if (ok == true) {
    await ref
        .read(portalRepositoryProvider)
        .markVerified(p.id, note: how.text.trim().isEmpty ? 'Checked by the operator.' : how.text.trim());
    showAppMessage('${p.name} marked verified');
  }
}
