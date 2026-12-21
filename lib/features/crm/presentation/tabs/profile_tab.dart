import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../customers/domain/customer_profile.dart';
import '../../../customers/presentation/customer_editor_dialog.dart';
import '../../../customers/presentation/customer_privacy.dart';

/// All saved details, sensitive ones masked until revealed.
class ProfileTab extends ConsumerStatefulWidget {
  const ProfileTab({super.key, required this.profile});
  final CustomerProfile profile;

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<ProfileTab> {
  bool _revealed = false;
  Timer? _hide;

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _toggle() {
    _hide?.cancel();
    setState(() => _revealed = !_revealed);
    if (_revealed) {
      _hide = Timer(const Duration(seconds: 30), () {
        if (mounted) setState(() => _revealed = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final theme = Theme.of(context);
    final loc = MaterialLocalizations.of(context);
    String show(String v, {bool sensitive = true}) => !sensitive || _revealed ? v : maskValue(v);
    final age = p.ageOn(DateTime.now());

    final rows = <(String, String, bool)>[
      ('Full name', p.fullName, false),
      if (p.fatherOrSpouseName.isNotEmpty) ('Father / spouse', p.fatherOrSpouseName, false),
      if (p.gender != Gender.unspecified) ('Gender', p.gender.label, false),
      if (p.dateOfBirth != null)
        (
          'Date of birth',
          _revealed ? '${loc.formatMediumDate(p.dateOfBirth!)}${age == null ? '' : ' (age $age)'}' : '••/••/••••',
          true,
        ),
      if (p.mobile.isNotEmpty) ('Mobile', show(p.mobile), true),
      if (p.email.isNotEmpty) ('Email', _revealed ? p.email : maskValue(p.email, visible: 6), true),
      if (p.address.singleLine.isNotEmpty) ('Address', p.address.singleLine, false),
      for (final d in p.documents)
        if (d.number.isNotEmpty)
          (
            d.type.label,
            d.type == DocumentType.aadhaar ? 'XXXX XXXX ${d.number}' : show(d.number),
            d.type != DocumentType.aadhaar,
          ),
      for (final f in p.customFields)
        if (f.value.isNotEmpty) (f.label, show(f.value, sensitive: f.sensitive), f.sensitive),
    ];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: _toggle,
              icon: Icon(_revealed ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
              label: Text(_revealed ? 'Hide details' : 'Show details for 30 seconds'),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton.tonalIcon(
              onPressed: () => showCustomerEditor(context, profile: p),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit profile'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final (label, value, sensitive) in rows)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 38),
            child: Row(
              children: [
                SizedBox(
                  width: 180,
                  child: Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
                Flexible(child: SelectableText(value)),
                if (_revealed || !sensitive)
                  IconButton(
                    tooltip: 'Copy',
                    visualDensity: VisualDensity.compact,
                    iconSize: 16,
                    onPressed: () => ref
                        .read(privateClipboardProvider)
                        .copy(
                          label == 'Date of birth' && p.dateOfBirth != null
                              ? '${p.dateOfBirth!.day.toString().padLeft(2, '0')}/${p.dateOfBirth!.month.toString().padLeft(2, '0')}/${p.dateOfBirth!.year}'
                              : value,
                          label: label.toLowerCase(),
                          sensitive: sensitive,
                        ),
                    icon: const Icon(Icons.copy),
                  ),
              ],
            ),
          ),
        const Divider(height: AppSpacing.xxl),
        Text(
          'Added ${loc.formatMediumDate(p.createdAt)} · last changed ${loc.formatMediumDate(p.updatedAt)}'
          '${p.temporary ? ' · temporary' : ''}',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
