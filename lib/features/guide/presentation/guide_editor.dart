import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_tokens.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../customers/data/customer_repository.dart';
import '../../portals/data/portal_repository.dart';
import '../../portals/domain/portal.dart';

/// Adds or edits a service and its guide details. Returns the service id.
Future<String?> showGuideEditor(BuildContext context, {CatalogService? original}) => showDialog<String>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _GuideEditor(original: original),
);

class _GuideEditor extends ConsumerStatefulWidget {
  const _GuideEditor({this.original});
  final CatalogService? original;

  @override
  ConsumerState<_GuideEditor> createState() => _GuideEditorState();
}

class _GuideEditorState extends ConsumerState<_GuideEditor> {
  CatalogService? get _o => widget.original;
  late final _name = TextEditingController(text: _o?.name ?? '');
  late final _charge = TextEditingController(
    text: (_o?.serviceChargePaise ?? 0) == 0 ? '' : rupeesText(_o!.serviceChargePaise),
  );
  late final _fee = TextEditingController(
    text: (_o?.governmentFeePaise ?? 0) == 0 ? '' : rupeesText(_o!.governmentFeePaise),
  );
  late final _feeNotes = TextEditingController(text: _o?.feeNotes ?? '');
  late final _days = TextEditingController(text: _o?.typicalDays?.toString() ?? '');
  late final _docs = TextEditingController(text: _o?.requiredDocuments ?? '');
  late final _eligibility = TextEditingController(text: _o?.eligibility ?? '');
  late final _steps = TextEditingController(text: _o?.instructions ?? '');
  late final _official = TextEditingController(text: _o?.officialUrl ?? '');
  late final _source = TextEditingController(text: _o?.sourceUrl ?? '');
  late String? _portalId = _o?.portalId;
  late bool _archived = _o?.archived ?? false;
  bool _verifiedNow = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _charge, _fee, _feeNotes, _days, _docs, _eligibility, _steps, _official, _source]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    int? amount(TextEditingController c) => c.text.trim().isEmpty ? 0 : parseInr(c.text);
    final charge = amount(_charge), fee = amount(_fee);
    if (charge == null || fee == null) return setState(() => _error = 'Check the amounts.');
    final days = _days.text.trim().isEmpty ? null : int.tryParse(_days.text.trim());
    if (_days.text.trim().isNotEmpty && days == null) return setState(() => _error = 'Typical days must be a number.');
    final feeChanged = _o != null && fee != _o!.governmentFeePaise;
    if (fee > 0 && _source.text.trim().isEmpty && _official.text.trim().isEmpty) {
      return setState(() => _error = 'Add the official link the fee comes from (Official page or Source).');
    }
    final portals = ref.read(portalsProvider).value ?? const <Portal>[];
    final portal = portals.where((p) => p.id == _portalId).firstOrNull;
    final id = _o?.id ?? ref.read(sealedStoreProvider).newId();
    try {
      await ref
          .read(crmRepositoryProvider)
          .saveCatalogService(
            CatalogService(
              id: id,
              name: _name.text,
              portalId: _portalId,
              portal: portal?.name ?? (_portalId == null ? '' : (_o?.portal ?? '')),
              serviceChargePaise: charge,
              governmentFeePaise: fee,
              typicalDays: days,
              archived: _archived,
              requiredDocuments: _docs.text,
              eligibility: _eligibility.text,
              instructions: _steps.text,
              feeNotes: _feeNotes.text,
              officialUrl: _official.text,
              sourceUrl: _source.text,
              // A changed fee needs a fresh check unless confirmed now.
              lastVerifiedOn: _verifiedNow ? DateTime.now() : (feeChanged ? null : _o?.lastVerifiedOn),
              serviceKind: _o?.serviceKind ?? 'application',
              unit: _o?.unit ?? '',
            ),
          );
      if (mounted) Navigator.pop(context, id);
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    const hGap = SizedBox(width: AppSpacing.md);
    final theme = Theme.of(context);
    final portals = [...ref.watch(portalsProvider).value ?? const <Portal>[]]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    Widget heading(String t) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.sm),
      child: Text(t, style: theme.textTheme.titleSmall),
    );
    return AlertDialog(
      title: Text(_o == null ? 'Add service' : 'Edit ${_o!.name}'),
      content: SizedBox(
        width: 720,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _name,
                      autofocus: _o == null,
                      decoration: const InputDecoration(labelText: 'Service name'),
                    ),
                  ),
                  hGap,
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: portals.any((p) => p.id == _portalId) ? _portalId : null,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Portal'),
                      items: [
                        const DropdownMenuItem(child: Text('None')),
                        for (final p in portals)
                          DropdownMenuItem(
                            value: p.id,
                            child: Text(p.name, overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: (v) => setState(() => _portalId = v),
                    ),
                  ),
                ],
              ),
              heading('Fees'),
              Row(
                children: [
                  Expanded(
                    child: AmountField(controller: _fee, label: 'Official government fee (₹)'),
                  ),
                  hGap,
                  Expanded(
                    child: AmountField(controller: _charge, label: 'Your service charge (₹)'),
                  ),
                  hGap,
                  SizedBox(
                    width: 150,
                    child: TextField(
                      controller: _days,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Typical days'),
                    ),
                  ),
                ],
              ),
              gap,
              TextField(
                controller: _feeNotes,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Official fee details',
                  hintText: 'e.g. different fee for tatkal / for address outside India, as the official page says',
                ),
              ),
              heading('Guide'),
              TextField(
                controller: _docs,
                minLines: 3,
                maxLines: 8,
                decoration: const InputDecoration(
                  labelText: 'Required documents',
                  hintText: 'One per line',
                  alignLabelWithHint: true,
                ),
              ),
              gap,
              TextField(
                controller: _eligibility,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Eligibility', alignLabelWithHint: true),
              ),
              gap,
              TextField(
                controller: _steps,
                minLines: 3,
                maxLines: 8,
                decoration: const InputDecoration(labelText: 'How to apply (steps)', alignLabelWithHint: true),
              ),
              heading('Official sources'),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _official,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(labelText: 'Official service page', hintText: 'https://…'),
                    ),
                  ),
                  hGap,
                  Expanded(
                    child: TextField(
                      controller: _source,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Where you checked these details',
                        hintText: 'https://… (notification, fee page)',
                      ),
                    ),
                  ),
                ],
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _verifiedNow,
                onChanged: (v) => setState(() => _verifiedNow = v ?? false),
                title: const Text('I checked these details against the official source today'),
                subtitle: Text(
                  _o?.lastVerifiedOn == null
                      ? 'Not verified yet'
                      : 'Last verified ${MaterialLocalizations.of(context).formatMediumDate(_o!.lastVerifiedOn!)}. '
                            'Changing the fee clears this unless you tick the box.',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Hide from new applications'),
                value: _archived,
                onChanged: (v) => setState(() => _archived = v),
              ),
              if (_error != null) ...[gap, ErrorBox(_error!)],
            ],
          ),
        ),
      ),
      actions: [
        if (_o != null)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Delete ${_o!.name}?'),
                  content: const Text('Applications already recorded for it are not affected.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                  ],
                ),
              );
              if (ok == true) {
                await ref.read(crmRepositoryProvider).deleteCatalogService(_o!.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Delete'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
