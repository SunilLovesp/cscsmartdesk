import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_messenger.dart';
import '../../billing/presentation/bill_composer.dart';
import '../../customers/data/customer_repository.dart';
import '../data/crm_repository.dart';
import '../data/sealed_store.dart';
import '../domain/crm_models.dart';
import 'crm_providers.dart';

/// Catalogue services plus services used before, most recent first.
List<String> serviceSuggestions(WidgetRef ref) {
  final seen = <String>{
    for (final a in [...?ref.read(applicationsProvider).value]..sort((x, y) => y.updatedAt.compareTo(x.updatedAt)))
      a.service,
  };
  final catalog = [
    for (final c in ref.read(catalogProvider).value ?? const <CatalogService>[])
      if (!c.archived && c.serviceKind == 'application') c.name,
  ];
  return [...seen, ...catalog.where((s) => !seen.contains(s))];
}

Widget serviceField({
  Key? key,
  required List<String> options,
  required String initial,
  required ValueChanged<String> onChanged,
  ValueChanged<String>? onSelected,
  String label = 'Service',
  bool autofocus = false,
}) => Autocomplete<String>(
  key: key,
  initialValue: TextEditingValue(text: initial),
  optionsBuilder: (v) {
    final q = v.text.trim().toLowerCase();
    return q.isEmpty ? const <String>[] : options.where((o) => o.toLowerCase().contains(q)).take(8);
  },
  onSelected: onSelected ?? onChanged,
  fieldViewBuilder: (context, controller, focus, onSubmit) => TextField(
    controller: controller,
    focusNode: focus,
    autofocus: autofocus,
    decoration: InputDecoration(labelText: label),
    onChanged: onChanged,
  ),
);

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.allowClear = true,
  });
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool allowClear;

  @override
  Widget build(BuildContext context) {
    final loc = MaterialLocalizations.of(context);
    return InkWell(
      borderRadius: AppRadius.mdAll,
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(now.year - 10),
          lastDate: DateTime(now.year + 5),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: value != null && allowClear
              ? IconButton(tooltip: 'Clear', icon: const Icon(Icons.close, size: 18), onPressed: () => onChanged(null))
              : const Icon(Icons.event_outlined, size: 18),
        ),
        child: Text(value == null ? 'Not set' : loc.formatMediumDate(value!)),
      ),
    );
  }
}

class ErrorBox extends StatelessWidget {
  const ErrorBox(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(color: context.appColors.dangerContainer, borderRadius: AppRadius.mdAll),
    child: Text(message),
  );
}

/// Amount input in rupees, e.g. "150" or "99.50".
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.label = 'Amount (₹)',
    this.onChanged,
    this.autofocus = false,
  });
  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,₹]'))],
    decoration: InputDecoration(labelText: label, prefixText: '₹ '),
    onChanged: onChanged,
  );
}

String rupeesText(int paise) => paise % 100 == 0 ? '${paise ~/ 100}' : (paise / 100).toStringAsFixed(2);

// ------------------------------------------------------------------- bill

/// Raises a bill, optionally for an application, using the bill composer.
Future<void> showBillEditor(BuildContext context, {required String customerId, ServiceApplication? forApplication}) =>
    showBillComposer(context, customerId: customerId, forApplication: forApplication);

// ---------------------------------------------------------------- payment

/// Records money received against a bill.
Future<void> showPaymentDialog(BuildContext context, BillWithPayments bill) =>
    showDialog<void>(context: context, builder: (_) => _PaymentDialog(bill));

class _PaymentDialog extends ConsumerStatefulWidget {
  const _PaymentDialog(this.bill);
  final BillWithPayments bill;

  @override
  ConsumerState<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends ConsumerState<_PaymentDialog> {
  late final _amount = TextEditingController(text: rupeesText(widget.bill.duePaise));
  final _reference = TextEditingController();
  final _note = TextEditingController();
  var _method = PaymentMethod.cash;
  DateTime _on = DateTime.now();
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final paise = parseInr(_amount.text);
    if (paise == null || paise <= 0) return setState(() => _error = 'Enter the amount received.');
    final now = DateTime.now();
    final receivedAt = DateUtils.isSameDay(_on, now) ? now : DateTime(_on.year, _on.month, _on.day, 12);
    try {
      await ref
          .read(crmRepositoryProvider)
          .addPayment(
            CustomerPayment(
              id: ref.read(sealedStoreProvider).newId(),
              customerId: widget.bill.bill.customerId,
              billId: widget.bill.bill.id,
              amountPaise: paise,
              method: _method,
              reference: _reference.text,
              note: _note.text,
              receivedAt: receivedAt,
            ),
          );
      if (mounted) Navigator.pop(context);
      showAppMessage('Payment of ${formatInr(paise)} recorded');
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    final b = widget.bill;
    return AlertDialog(
      title: Text('Payment for ${b.bill.label}'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Total ${formatInr(b.bill.totalPaise)} · paid ${formatInr(b.paidPaise)} · '
              'due ${formatInr(b.duePaise, forceDecimals: true)}',
            ),
            gap,
            Row(
              children: [
                Expanded(child: AmountField(controller: _amount, autofocus: true)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: DropdownButtonFormField<PaymentMethod>(
                    isExpanded: true,
                    initialValue: _method,
                    decoration: const InputDecoration(labelText: 'Paid by'),
                    items: [for (final m in PaymentMethod.values) DropdownMenuItem(value: m, child: Text(m.label))],
                    onChanged: (m) => setState(() => _method = m!),
                  ),
                ),
              ],
            ),
            gap,
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _reference,
                    decoration: const InputDecoration(labelText: 'Transaction ref. (optional)'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: DateField(
                    label: 'Received on',
                    value: _on,
                    allowClear: false,
                    onChanged: (d) => setState(() => _on = d ?? _on),
                  ),
                ),
              ],
            ),
            gap,
            TextField(
              controller: _note,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            if (_error != null) ...[gap, ErrorBox(_error!)],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Record payment')),
      ],
    );
  }
}

// -------------------------------------------------------------- documents

/// How long an attached document is kept.
enum KeepFor {
  forever('Until I delete it', null),
  week('7 days', 7),
  month('30 days', 30),
  quarter('90 days', 90);

  const KeepFor(this.label, this.days);
  final String label;
  final int? days;
}

final _aadhaarHint = RegExp(r'aadh?aa?r|\buid\b|e-?aadhaar', caseSensitive: false);

/// Attaches files to a customer. [paths] come from the picker or a drop.
Future<void> showAttachFiles(BuildContext context, {required String customerId, required List<String> paths}) async {
  final usable = paths.where(FileUtils.isImportable).toList();
  if (usable.length < paths.length) {
    showAppMessage('Only PDF and image files can be kept for customers');
  }
  if (usable.isEmpty || !context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _AttachDialog(customerId: customerId, paths: usable),
  );
}

class _AttachDialog extends ConsumerStatefulWidget {
  const _AttachDialog({required this.customerId, required this.paths});
  final String customerId;
  final List<String> paths;

  @override
  ConsumerState<_AttachDialog> createState() => _AttachDialogState();
}

class _AttachDialogState extends ConsumerState<_AttachDialog> {
  late final _titles = [for (final _ in widget.paths) TextEditingController()];
  var _keep = KeepFor.forever;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _titles) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _mentionsAadhaar =>
      widget.paths.any((x) => _aadhaarHint.hasMatch(p.basename(x))) ||
      _titles.any((c) => _aadhaarHint.hasMatch(c.text));

  Future<void> _save() async {
    setState(() => _saving = true);
    final repo = ref.read(crmRepositoryProvider);
    final expires = _keep.days == null ? null : DateTime.now().add(Duration(days: _keep.days!));
    var saved = 0;
    try {
      for (final (i, path) in widget.paths.indexed) {
        final file = File(path);
        if (await file.length() > maxCustomerFileBytes) {
          throw AppException('${p.basename(path)} is over 25 MB. Compress it in PDF Tools first.');
        }
        await repo.addFile(
          customerId: widget.customerId,
          fileName: FileUtils.sanitizeFileName(p.basename(path)),
          bytes: await file.readAsBytes(),
          title: _titles[i].text,
          expiresAt: expires,
        );
        saved++;
      }
      if (mounted) Navigator.pop(context);
      showAppMessage('${plural(saved, 'document')} saved, encrypted');
    } on AppException catch (e) {
      setState(() {
        _saving = false;
        _error = saved > 0 ? '$saved saved. ${e.message}' : e.message;
      });
    } on FileSystemException catch (e) {
      setState(() {
        _saving = false;
        _error = 'Could not read ${e.path == null ? 'the file' : p.basename(e.path!)}.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text('Keep ${plural(widget.paths.length, 'document')} for this customer'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Files are encrypted and stored inside the app. The originals are not changed.',
                style: theme.textTheme.bodySmall,
              ),
              gap,
              for (final (i, path) in widget.paths.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: TextField(
                    controller: _titles[i],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: p.basename(path),
                      hintText: 'What is it? e.g. PAN card, photo, ration card',
                      prefixIcon: Icon(
                        CustomerFileKind.forName(path) == CustomerFileKind.pdf
                            ? Icons.picture_as_pdf_outlined
                            : Icons.image_outlined,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              gap,
              DropdownButtonFormField<KeepFor>(
                isExpanded: true,
                initialValue: _keep,
                decoration: const InputDecoration(labelText: 'Keep for'),
                items: [for (final k in KeepFor.values) DropdownMenuItem(value: k, child: Text(k.label))],
                onChanged: (k) => setState(() => _keep = k!),
              ),
              if (_mentionsAadhaar) ...[
                gap,
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: context.appColors.warningContainer, borderRadius: AppRadius.mdAll),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.privacy_tip_outlined, color: context.appColors.warning),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'Aadhaar copies show the full Aadhaar number. Keep one only if the service needs it, prefer '
                          'the masked Aadhaar, and choose a short "Keep for" period.',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_error != null) ...[gap, ErrorBox(_error!)],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Encrypting…' : 'Save')),
      ],
    );
  }
}
