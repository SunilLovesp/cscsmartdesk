import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/data/crm_repository.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_editor_dialog.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../portals/data/portal_repository.dart';
import '../../portals/domain/portal.dart';
import 'status_style.dart';

/// Creates or edits an application. With no [customerId] the operator picks
/// the customer (or adds one).
Future<void> showApplicationEditor(BuildContext context, {String? customerId, ServiceApplication? original}) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ApplicationEditor(customerId: customerId ?? original?.customerId, original: original),
    );

enum _PaidNow { full, part, none }

class ApplicationEditor extends ConsumerStatefulWidget {
  const ApplicationEditor({super.key, this.customerId, this.original});
  final String? customerId;
  final ServiceApplication? original;

  @override
  ConsumerState<ApplicationEditor> createState() => _ApplicationEditorState();
}

class _ApplicationEditorState extends ConsumerState<ApplicationEditor> {
  late String? _customerId = widget.customerId;
  late ServiceApplication _a =
      widget.original ??
      ServiceApplication(
        id: ref.read(sealedStoreProvider).newId(),
        customerId: widget.customerId ?? '',
        service: '',
        status: ApplicationStatus.submitted,
        submittedOn: DateUtils.dateOnly(DateTime.now()),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
  late final _portal = TextEditingController(text: _a.portal);
  late final _number = TextEditingController(text: _a.referenceNumber);
  late final _notes = TextEditingController(text: _a.notes);
  late final _charge = TextEditingController(text: _a.serviceChargePaise == 0 ? '' : rupeesText(_a.serviceChargePaise));
  late final _fee = TextEditingController(text: _a.governmentFeePaise == 0 ? '' : rupeesText(_a.governmentFeePaise));
  final _partAmount = TextEditingController();
  final _payRef = TextEditingController();
  final _reminderNote = TextEditingController();
  var _paid = _PaidNow.full;
  var _method = PaymentMethod.cash;
  bool _expectedTouched = false;
  bool _remind = false;
  DateTime _remindOn = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 3));
  int _portalVersion = 0;
  String? _error;
  bool _saving = false;

  bool get _isNew => widget.original == null;

  @override
  void dispose() {
    for (final c in [_portal, _number, _notes, _charge, _fee, _partAmount, _payRef, _reminderNote]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _chargePaise => parseInr(_charge.text) ?? 0;
  int get _feePaise => parseInr(_fee.text) ?? 0;

  /// Picking a catalogue service fills in its portal, charges and the
  /// expected date (when the operator has not set them).
  void _pickService(String name) {
    _a = _a.copyWith(service: name);
    final c = (ref.read(catalogProvider).value ?? const <CatalogService>[]).where((x) => x.name == name).firstOrNull;
    if (c == null) return;
    setState(() {
      if (_portal.text.trim().isEmpty && c.portal.isNotEmpty) {
        _portal.text = c.portal;
        _portalVersion++;
      }
      if (_charge.text.trim().isEmpty && c.serviceChargePaise > 0) _charge.text = rupeesText(c.serviceChargePaise);
      if (_fee.text.trim().isEmpty && c.governmentFeePaise > 0) _fee.text = rupeesText(c.governmentFeePaise);
      if (!_expectedTouched && c.typicalDays != null && _a.submittedOn != null) {
        _a = _a.copyWith(expectedOn: _a.submittedOn!.add(Duration(days: c.typicalDays!)));
      }
    });
  }

  Future<void> _newCustomer() async {
    final p = await showCustomerEditor(context);
    if (p != null) setState(() => _customerId = p.id);
  }

  Future<void> _save() async {
    if (_customerId == null || _customerId!.isEmpty) return setState(() => _error = 'Choose the customer.');
    for (final (c, label) in [(_charge, 'service charge'), (_fee, 'government fee')]) {
      if (c.text.trim().isNotEmpty && parseInr(c.text) == null) return setState(() => _error = 'Check the $label.');
    }
    if (_a.expectedOn != null && _a.submittedOn != null && _a.expectedOn!.isBefore(_a.submittedOn!)) {
      return setState(() => _error = 'The expected delivery date is before the submission date.');
    }
    final total = _chargePaise + _feePaise;
    PaymentNow? paidNow;
    if (_isNew && total > 0) {
      switch (_paid) {
        case _PaidNow.full:
          paidNow = PaymentNow(total, method: _method, reference: _payRef.text);
        case _PaidNow.part:
          final part = parseInr(_partAmount.text);
          if (part == null || part <= 0) return setState(() => _error = 'Enter the amount received.');
          paidNow = PaymentNow(part, method: _method, reference: _payRef.text);
        case _PaidNow.none:
          break;
      }
    }
    setState(() => _saving = true);
    final repo = ref.read(crmRepositoryProvider);
    try {
      final saved = await repo.saveApplication(
        _a.copyWith(
          customerId: _customerId!,
          portal: _portal.text,
          referenceNumber: _number.text.trim(),
          notes: _notes.text.trim(),
          serviceChargePaise: _chargePaise,
          governmentFeePaise: _feePaise,
        ),
        previous: widget.original,
        paidNow: paidNow,
      );
      if (_remind) {
        await repo.saveReminder(
          CustomerReminder(
            id: ref.read(sealedStoreProvider).newId(),
            customerId: saved.customerId,
            applicationId: saved.id,
            dueAt: DateTime(_remindOn.year, _remindOn.month, _remindOn.day, 10),
            note: _reminderNote.text,
            createdAt: DateTime.now(),
          ),
          isNew: true,
          about: saved.service,
        );
      }
      if (mounted) Navigator.pop(context);
      showAppMessage(_isNew ? 'Application saved' : 'Application updated');
    } on AppException catch (e) {
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    const hGap = SizedBox(width: AppSpacing.md);
    final theme = Theme.of(context);
    final profiles = ref.watch(customersProvider).value?.profiles ?? const <CustomerProfile>[];
    final customer = profiles.where((p) => p.id == _customerId).firstOrNull;
    final catalog = ref.watch(catalogProvider).value ?? const <CatalogService>[];
    final portals = <String>{
      for (final p in ref.watch(portalsProvider).value ?? const <Portal>[]) p.name,
      for (final c in catalog)
        if (c.portal.isNotEmpty) c.portal,
    }.toList();
    final money = widget.original == null ? null : ref.watch(applicationMoneyProvider)[widget.original!.id];
    final total = _chargePaise + _feePaise;

    return AlertDialog(
      title: Text(_isNew ? 'New application' : 'Edit application'),
      content: SizedBox(
        width: 680,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Customer
              if (widget.customerId != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_outline),
                  title: Text(customer?.fullName ?? 'Customer'),
                  subtitle: customer == null ? null : Text(_customerLine(customer)),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _CustomerPicker(
                        profiles: profiles,
                        selected: customer,
                        onSelected: (p) => setState(() => _customerId = p.id),
                      ),
                    ),
                    hGap,
                    TextButton.icon(
                      onPressed: _newCustomer,
                      icon: const Icon(Icons.person_add_alt, size: 18),
                      label: const Text('New customer'),
                    ),
                  ],
                ),
              gap,
              // Service and portal
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: serviceField(
                      options: serviceSuggestions(ref),
                      initial: _a.service,
                      autofocus: _isNew && widget.customerId != null,
                      onChanged: (v) => _a = _a.copyWith(service: v),
                      onSelected: _pickService,
                    ),
                  ),
                  hGap,
                  Expanded(
                    child: Autocomplete<String>(
                      key: ValueKey(_portalVersion),
                      initialValue: TextEditingValue(text: _portal.text),
                      optionsBuilder: (v) {
                        final q = v.text.trim().toLowerCase();
                        return q.isEmpty ? portals : portals.where((o) => o.toLowerCase().contains(q));
                      },
                      onSelected: (v) => _portal.text = v,
                      fieldViewBuilder: (context, controller, focus, _) => TextField(
                        controller: controller,
                        focusNode: focus,
                        decoration: const InputDecoration(labelText: 'Portal'),
                        onChanged: (v) => _portal.text = v,
                      ),
                    ),
                  ),
                ],
              ),
              gap,
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _number,
                      decoration: const InputDecoration(
                        labelText: 'Application number',
                        hintText: 'Acknowledgement / URN',
                        helperText: 'Never a password or OTP',
                      ),
                    ),
                  ),
                  hGap,
                  Expanded(
                    child: DropdownButtonFormField<ApplicationStatus>(
                      initialValue: _a.status,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Application status', helperText: ' '),
                      items: [
                        for (final s in ApplicationStatus.values)
                          DropdownMenuItem(
                            value: s,
                            child: Row(
                              children: [
                                Icon(statusIcon(s), size: 16, color: statusColor(context, s)),
                                const SizedBox(width: AppSpacing.sm),
                                Text(s.label),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (s) => setState(() => _a = _a.copyWith(status: s!)),
                    ),
                  ),
                ],
              ),
              gap,
              Row(
                children: [
                  Expanded(
                    child: DateField(
                      label: 'Submission date',
                      value: _a.submittedOn,
                      onChanged: (d) => setState(() => _a = _a.copyWith(submittedOn: d)),
                    ),
                  ),
                  hGap,
                  Expanded(
                    child: DateField(
                      label: 'Expected delivery date',
                      value: _a.expectedOn,
                      onChanged: (d) => setState(() {
                        _expectedTouched = true;
                        _a = _a.copyWith(expectedOn: d);
                      }),
                    ),
                  ),
                ],
              ),
              gap,
              Row(
                children: [
                  Expanded(
                    child: AmountField(
                      controller: _charge,
                      label: 'Service charge (₹)',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  hGap,
                  Expanded(
                    child: AmountField(
                      controller: _fee,
                      label: 'Government fee (₹)',
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  hGap,
                  SizedBox(
                    width: 140,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Total', style: theme.textTheme.bodySmall),
                        Text(formatInr(total, forceDecimals: true), style: theme.textTheme.titleLarge),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Government fees change; check the portal. Charges go on a bill for this application.',
                style: theme.textTheme.bodySmall,
              ),
              gap,
              // Payment
              if (_isNew && total > 0) ...[
                Text('Payment received now', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<_PaidNow>(
                  segments: const [
                    ButtonSegment(value: _PaidNow.full, label: Text('Paid in full')),
                    ButtonSegment(value: _PaidNow.part, label: Text('Part payment')),
                    ButtonSegment(value: _PaidNow.none, label: Text('Not paid yet')),
                  ],
                  selected: {_paid},
                  onSelectionChanged: (s) => setState(() => _paid = s.first),
                ),
                if (_paid != _PaidNow.none) ...[
                  gap,
                  Row(
                    children: [
                      if (_paid == _PaidNow.part) ...[
                        SizedBox(
                          width: 160,
                          child: AmountField(controller: _partAmount, label: 'Received (₹)'),
                        ),
                        hGap,
                      ],
                      Expanded(
                        child: DropdownButtonFormField<PaymentMethod>(
                          initialValue: _method,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Paid by'),
                          items: [
                            for (final m in PaymentMethod.values) DropdownMenuItem(value: m, child: Text(m.label)),
                          ],
                          onChanged: (m) => setState(() => _method = m!),
                        ),
                      ),
                      if (_method != PaymentMethod.cash) ...[
                        hGap,
                        Expanded(
                          child: TextField(
                            controller: _payRef,
                            decoration: const InputDecoration(labelText: 'Transaction ref. (optional)'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
                gap,
              ] else if (money != null || (widget.original?.feesPaise ?? 0) > 0) ...[
                Row(
                  children: [
                    Text('Payment status  ', style: theme.textTheme.titleSmall),
                    StatusPill(
                      (money ?? const ApplicationMoney()).statusFor(widget.original!).label,
                      tone: paymentTone((money ?? const ApplicationMoney()).statusFor(widget.original!)),
                      compact: true,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    if (money != null)
                      Text(
                        '${formatInr(money.paidPaise)} of ${formatInr(money.billedPaise)} received',
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
                gap,
              ],
              // Reminder
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _remind,
                onChanged: (v) => setState(() => _remind = v ?? false),
                title: const Text('Remind me to follow up with the customer'),
              ),
              if (_remind)
                Row(
                  children: [
                    SizedBox(
                      width: 200,
                      child: DateField(
                        label: 'On',
                        value: _remindOn,
                        allowClear: false,
                        onChanged: (d) => setState(() => _remindOn = d ?? _remindOn),
                      ),
                    ),
                    hGap,
                    Expanded(
                      child: TextField(
                        controller: _reminderNote,
                        decoration: const InputDecoration(
                          labelText: 'What to follow up',
                          hintText: 'e.g. check status, ask for missing document',
                        ),
                      ),
                    ),
                  ],
                ),
              gap,
              TextField(
                controller: _notes,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Notes', hintText: 'Documents pending, next step…'),
              ),
              if (_error != null) ...[gap, ErrorBox(_error!)],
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

String _customerLine(CustomerProfile p) =>
    [if (p.mobile.isNotEmpty) p.maskedMobile, if (p.address.district.isNotEmpty) p.address.district].join(' · ');

class _CustomerPicker extends StatelessWidget {
  const _CustomerPicker({required this.profiles, required this.selected, required this.onSelected});
  final List<CustomerProfile> profiles;
  final CustomerProfile? selected;
  final ValueChanged<CustomerProfile> onSelected;

  @override
  Widget build(BuildContext context) => Autocomplete<CustomerProfile>(
    key: ValueKey(selected?.id),
    initialValue: TextEditingValue(text: selected?.fullName ?? ''),
    displayStringForOption: (p) => p.fullName,
    optionsBuilder: (v) {
      final q = v.text.trim().toLowerCase();
      final digits = q.replaceAll(RegExp(r'\D'), '');
      return profiles
          .where(
            (p) =>
                q.isEmpty || p.fullName.toLowerCase().contains(q) || (digits.length >= 3 && p.mobile.contains(digits)),
          )
          .take(8);
    },
    onSelected: onSelected,
    optionsViewBuilder: (context, onPick, options) => Align(
      alignment: Alignment.topLeft,
      child: Material(
        elevation: 4,
        borderRadius: AppRadius.mdAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460, maxHeight: 320),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [
              for (final p in options)
                ListTile(
                  dense: true,
                  leading: CircleAvatar(radius: 14, child: Text(p.fullName.isEmpty ? '?' : p.fullName[0])),
                  title: Text(p.fullName),
                  subtitle: Text(_customerLine(p)),
                  onTap: () => onPick(p),
                ),
            ],
          ),
        ),
      ),
    ),
    fieldViewBuilder: (context, controller, focus, _) => TextField(
      controller: controller,
      focusNode: focus,
      autofocus: selected == null,
      decoration: const InputDecoration(
        labelText: 'Customer',
        hintText: 'Type a name or mobile number',
        prefixIcon: Icon(Icons.person_search_outlined, size: 20),
      ),
    ),
  );
}
