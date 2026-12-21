import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_messenger.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/customer_repository.dart';
import '../domain/customer_profile.dart';

/// Create or edit a customer profile. Returns the saved profile or null.
Future<CustomerProfile?> showCustomerEditor(BuildContext context, {CustomerProfile? profile, bool temporary = false}) =>
    showDialog<CustomerProfile>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CustomerEditor(original: profile, temporary: temporary),
    );

class _CustomerEditor extends ConsumerStatefulWidget {
  const _CustomerEditor({this.original, required this.temporary});
  final CustomerProfile? original;
  final bool temporary;

  @override
  ConsumerState<_CustomerEditor> createState() => _CustomerEditorState();
}

class _CustomerEditorState extends ConsumerState<_CustomerEditor> {
  late CustomerProfile _p =
      widget.original ??
      CustomerProfile(
        id: const Uuid().v4(),
        fullName: '',
        temporary: widget.temporary,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
  final _c = <String, TextEditingController>{};
  List<String> _problems = const [];
  bool _saving = false;

  TextEditingController _ctl(String key, String initial) =>
      _c.putIfAbsent(key, () => TextEditingController(text: initial));

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_p.fullName.trim().isEmpty) return setState(() => _problems = ['Enter the customer\'s name.']);
    setState(() => _saving = true);
    var p = _p.copyWith(fullName: _p.fullName.trim());
    if (p.temporary && p.expiresAt == null) {
      p = p.copyWith(expiresAt: ref.read(settingsControllerProvider).tempRetention.expiryFrom(DateTime.now()));
    }
    if (!p.temporary) p = p.copyWith(expiresAt: null);
    try {
      final result = await ref.read(customerRepositoryProvider).save(p);
      for (final change in result.changes) {
        showAppMessage(change);
      }
      if (mounted) Navigator.pop(context, result.profile);
    } on ProfileRejected catch (e) {
      setState(() => _problems = e.problems);
    } catch (e) {
      setState(() => _problems = ['$e']);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(
    String key,
    String label,
    String value,
    ValueChanged<String> onChanged, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    int maxLines = 1,
    String? hint,
  }) => TextField(
    controller: _ctl(key, value),
    keyboardType: keyboard,
    inputFormatters: formatters,
    maxLines: maxLines,
    decoration: InputDecoration(labelText: label, hintText: hint),
    onChanged: onChanged,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gap = SizedBox(width: AppSpacing.md, height: AppSpacing.md);
    Widget row(List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, c) in children.indexed) ...[if (i > 0) gap, Expanded(child: c)],
        ],
      ),
    );
    Widget section(String t) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.md),
      child: Text(t.toUpperCase(), style: theme.textTheme.labelSmall),
    );
    final a = _p.address;
    final dob = _p.dateOfBirth;

    return AlertDialog(
      title: Text(
        widget.original == null ? (widget.temporary ? 'New temporary customer' : 'New customer') : 'Edit customer',
      ),
      content: SizedBox(
        width: 680,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              section('Personal'),
              row([
                _field('name', 'Full name *', _p.fullName, (v) => _p = _p.copyWith(fullName: v)),
                _field(
                  'father',
                  "Father's / spouse's name",
                  _p.fatherOrSpouseName,
                  (v) => _p = _p.copyWith(fatherOrSpouseName: v),
                ),
              ]),
              row([
                DropdownButtonFormField<Gender>(
                  initialValue: _p.gender,
                  decoration: const InputDecoration(labelText: 'Gender'),
                  items: [for (final g in Gender.values) DropdownMenuItem(value: g, child: Text(g.label))],
                  onChanged: (g) => setState(() => _p = _p.copyWith(gender: g!)),
                ),
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: dob ?? DateTime(1990),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                      initialEntryMode: DatePickerEntryMode.input,
                    );
                    if (picked != null) setState(() => _p = _p.copyWith(dateOfBirth: picked));
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date of birth',
                      suffixIcon: Icon(Icons.calendar_today, size: 18),
                    ),
                    child: Text(dob == null ? 'Not set' : MaterialLocalizations.of(context).formatCompactDate(dob)),
                  ),
                ),
              ]),
              section('Contact'),
              row([
                _field(
                  'mobile',
                  'Mobile number',
                  _p.mobile,
                  (v) => _p = _p.copyWith(mobile: v),
                  keyboard: TextInputType.phone,
                  formatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                    LengthLimitingTextInputFormatter(15),
                  ],
                ),
                _field(
                  'email',
                  'Email',
                  _p.email,
                  (v) => _p = _p.copyWith(email: v),
                  keyboard: TextInputType.emailAddress,
                ),
              ]),
              section('Address'),
              row([
                _field(
                  'l1',
                  'House / street',
                  a.line1,
                  (v) => _p = _p.copyWith(address: _p.address.copyWith(line1: v)),
                ),
                _field(
                  'l2',
                  'Locality / landmark',
                  a.line2,
                  (v) => _p = _p.copyWith(address: _p.address.copyWith(line2: v)),
                ),
              ]),
              row([
                _field(
                  'city',
                  'Village / town / city',
                  a.cityOrVillage,
                  (v) => _p = _p.copyWith(address: _p.address.copyWith(cityOrVillage: v)),
                ),
                _field(
                  'district',
                  'District',
                  a.district,
                  (v) => _p = _p.copyWith(address: _p.address.copyWith(district: v)),
                ),
              ]),
              row([
                _field('state', 'State', a.state, (v) => _p = _p.copyWith(address: _p.address.copyWith(state: v))),
                _field(
                  'pin',
                  'PIN code',
                  a.pincode,
                  (v) => _p = _p.copyWith(address: _p.address.copyWith(pincode: v)),
                  formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                ),
              ]),
              Row(
                children: [
                  Expanded(child: Text('DOCUMENT REFERENCES', style: theme.textTheme.labelSmall)),
                  TextButton.icon(
                    onPressed: () => setState(
                      () => _p = _p.copyWith(
                        documents: [
                          ..._p.documents,
                          const DocumentRef(type: DocumentType.pan),
                        ],
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add document'),
                  ),
                ],
              ),
              for (final (i, d) in _p.documents.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 220,
                        child: DropdownButtonFormField<DocumentType>(
                          initialValue: d.type,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Type'),
                          items: [
                            for (final t in DocumentType.values) DropdownMenuItem(value: t, child: Text(t.label)),
                          ],
                          onChanged: (t) => setState(
                            () => _p = _p.copyWith(documents: [..._p.documents]..[i] = d.copyWith(type: t!)),
                          ),
                        ),
                      ),
                      gap,
                      Expanded(
                        child: TextField(
                          controller: _ctl('doc$i', d.number),
                          decoration: InputDecoration(
                            labelText: d.type == DocumentType.aadhaar ? 'Last 4 digits only' : 'Number',
                            helperText: d.type == DocumentType.aadhaar
                                ? 'The full Aadhaar number is never stored'
                                : null,
                          ),
                          inputFormatters: d.type == DocumentType.aadhaar
                              ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)]
                              : null,
                          onChanged: (v) =>
                              _p = _p.copyWith(documents: [..._p.documents]..[i] = _p.documents[i].copyWith(number: v)),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove',
                        onPressed: () => setState(() {
                          _c.remove('doc$i');
                          _p = _p.copyWith(documents: [..._p.documents]..removeAt(i));
                        }),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(child: Text('OTHER FIELDS', style: theme.textTheme.labelSmall)),
                  TextButton.icon(
                    onPressed: () => setState(
                      () => _p = _p.copyWith(
                        customFields: [
                          ..._p.customFields,
                          const CustomField(label: ''),
                        ],
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add field'),
                  ),
                ],
              ),
              for (final (i, f) in _p.customFields.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctl('cl$i', f.label),
                          decoration: const InputDecoration(labelText: 'Label', hintText: 'e.g. Occupation'),
                          onChanged: (v) => _p = _p.copyWith(
                            customFields: [..._p.customFields]..[i] = _p.customFields[i].copyWith(label: v),
                          ),
                        ),
                      ),
                      gap,
                      Expanded(
                        child: TextField(
                          controller: _ctl('cv$i', f.value),
                          decoration: const InputDecoration(labelText: 'Value'),
                          onChanged: (v) => _p = _p.copyWith(
                            customFields: [..._p.customFields]..[i] = _p.customFields[i].copyWith(value: v),
                          ),
                        ),
                      ),
                      Tooltip(
                        message: 'Sensitive: masked on screen, clipboard cleared after copying',
                        child: Checkbox(
                          value: f.sensitive,
                          onChanged: (v) => setState(
                            () => _p = _p.copyWith(
                              customFields: [..._p.customFields]
                                ..[i] = _p.customFields[i].copyWith(sensitive: v ?? false),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove',
                        onPressed: () => setState(() {
                          _c
                            ..remove('cl$i')
                            ..remove('cv$i');
                          _p = _p.copyWith(customFields: [..._p.customFields]..removeAt(i));
                        }),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Temporary profile'),
                subtitle: Text(
                  'Deleted automatically: ${ref.watch(settingsControllerProvider.select((s) => s.tempRetention)).label.toLowerCase()}. '
                  'Use for one-off customers.',
                ),
                value: _p.temporary,
                onChanged: (v) => setState(() => _p = _p.copyWith(temporary: v, expiresAt: null)),
              ),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(color: context.appColors.infoContainer, borderRadius: AppRadius.mdAll),
                child: Text(
                  'Never enter Aadhaar numbers (except the last 4 digits), passwords, PINs or OTPs. '
                  'Saved details are encrypted on this computer.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                ),
              ),
              if (_problems.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                for (final p in _problems) Text('• $p', style: TextStyle(color: context.appColors.danger)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _saving ? null : _save, child: const Text('Save')),
      ],
    );
  }
}
