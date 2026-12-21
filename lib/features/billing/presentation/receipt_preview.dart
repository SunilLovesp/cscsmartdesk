import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../services/files/file_service.dart';
import '../../../services/printing/print_service.dart';
import '../../../widgets/app_messenger.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../receipt/receipt_pdf.dart';

/// Shows a bill's receipt and prints it (58/80 mm thermal, A4 or custom).
Future<void> showReceiptPreview(BuildContext context, String billId) => showDialog<void>(
  context: context,
  builder: (_) => _ReceiptPreview(billId: billId),
);

class _ReceiptPreview extends ConsumerStatefulWidget {
  const _ReceiptPreview({required this.billId});
  final String billId;

  @override
  ConsumerState<_ReceiptPreview> createState() => _ReceiptPreviewState();
}

class _ReceiptPreviewState extends ConsumerState<_ReceiptPreview> {
  late ReceiptFormat _format = ref.read(settingsControllerProvider).receiptFormat;
  Future<Uint8List>? _pdf;
  String _key = '';
  bool _printing = false;

  ReceiptData? _data() {
    final entry = (ref.read(billingProvider).value ?? const <BillWithPayments>[])
        .where((b) => b.bill.id == widget.billId)
        .firstOrNull;
    if (entry == null) return null;
    final id = entry.bill.customerId;
    final name = id == null
        ? null
        : (ref.read(customersProvider).value?.profiles ?? const []).where((p) => p.id == id).firstOrNull?.fullName;
    return receiptFor(
      settings: ref.read(settingsControllerProvider),
      bill: entry.bill,
      payments: entry.payments,
      customerName: name,
    );
  }

  ReceiptLayout get _layout =>
      ReceiptLayout.of(_format, customWidthMm: ref.read(settingsControllerProvider).customReceiptWidthMm);

  void _rebuild(ReceiptData d) {
    final key = '${d.receiptNo}-${_format.name}-${d.paidPaise}-${d.qrData}-${d.centreName}';
    if (key == _key) return;
    _key = key;
    _pdf = buildReceiptPdf(d, _layout);
  }

  Future<void> _print({required bool direct}) async {
    final pdf = _pdf;
    if (pdf == null) return;
    setState(() => _printing = true);
    try {
      final bytes = await pdf;
      final service = ref.read(printServiceProvider);
      final format = _layout.pageFormat;
      final printer = ref.read(settingsControllerProvider).preferredPrinterUrl;
      final ok = direct && printer != null
          ? await service.printDirect(bytes, printerUrl: printer, jobName: 'Receipt', format: format)
          : await service.printWithDialog(bytes, jobName: 'Receipt', format: format);
      if (ok) showAppMessage('Receipt sent to the printer');
    } on AppException catch (e) {
      showAppMessage(e.message);
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(billingProvider);
    ref.watch(settingsControllerProvider);
    final data = _data();
    if (data != null) _rebuild(data);
    final settings = ref.watch(settingsControllerProvider);
    final unlocked = ref.watch(customerPrivacyProvider);
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      child: SizedBox(
        width: 720,
        height: size.height * 0.88,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(data == null ? 'Receipt' : 'Receipt ${data.receiptNo}'),
              subtitle: Text(
                settings.centreName.trim().isEmpty
                    ? 'Add your centre name in Receipt settings'
                    : '${settings.centreName} · ${_format.label}',
              ),
              trailing: IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final f in ReceiptFormat.values)
                    ChoiceChip(
                      label: Text(f.label),
                      selected: _format == f,
                      onSelected: (_) => setState(() => _format = f),
                    ),
                  TextButton.icon(
                    onPressed: () => showReceiptSettings(context),
                    icon: const Icon(Icons.tune, size: 18),
                    label: const Text('Receipt settings'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            Expanded(
              child: data == null
                  ? Center(child: Text(unlocked ? 'Bill not found.' : 'Unlock customer data to show this receipt.'))
                  : Container(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: FutureBuilder<Uint8List>(
                        future: _pdf,
                        builder: (context, snap) => snap.data == null
                            ? const Center(child: CircularProgressIndicator())
                            : PdfViewer.data(snap.data!, sourceName: 'receipt-$_key'),
                      ),
                    ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: data == null || _pdf == null
                        ? null
                        : () async {
                            final bytes = await _pdf!;
                            final saved = await ref
                                .read(fileServiceProvider)
                                .saveCopy(
                                  suggestedName: 'Receipt ${data.receiptNo}.pdf',
                                  bytes: bytes,
                                  mimeType: 'application/pdf',
                                );
                            if (saved) showAppMessage('Receipt saved');
                          },
                    icon: const Icon(Icons.download_outlined, size: 18),
                    label: const Text('Save PDF'),
                  ),
                  const Spacer(),
                  if (settings.preferredPrinterUrl != null) ...[
                    OutlinedButton.icon(
                      onPressed: data == null || _printing ? null : () => _print(direct: true),
                      icon: const Icon(Icons.bolt, size: 18),
                      label: Text('Quick print · ${settings.preferredPrinterName ?? 'printer'}'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  FilledButton.icon(
                    onPressed: data == null || _printing ? null : () => _print(direct: false),
                    icon: const Icon(Icons.print_outlined, size: 18),
                    label: const Text('Print…'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Centre and receipt details printed on receipts.
Future<void> showReceiptSettings(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _ReceiptSettings());

class _ReceiptSettings extends ConsumerStatefulWidget {
  const _ReceiptSettings();

  @override
  ConsumerState<_ReceiptSettings> createState() => _ReceiptSettingsState();
}

class _ReceiptSettingsState extends ConsumerState<_ReceiptSettings> {
  late final AppSettings _s = ref.read(settingsControllerProvider);
  late final _name = TextEditingController(text: _s.centreName);
  late final _address = TextEditingController(text: _s.centreAddress);
  late final _phone = TextEditingController(text: _s.centrePhone);
  late final _cscId = TextEditingController(text: _s.cscId);
  late final _operator = TextEditingController(text: _s.operatorName);
  late final _prefix = TextEditingController(text: _s.receiptPrefix);
  late final _footer = TextEditingController(text: _s.receiptFooter);
  late final _upi = TextEditingController(text: _s.upiId);
  late final _width = TextEditingController(text: _s.customReceiptWidthMm.toStringAsFixed(0));
  late ReceiptFormat _format = _s.receiptFormat;
  late ReceiptQr _qr = _s.receiptQr;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _address, _phone, _cscId, _operator, _prefix, _footer, _upi, _width]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final width = double.tryParse(_width.text.trim());
    if (width == null || width < 40 || width > 210) return setState(() => _error = 'Custom width must be 40–210 mm.');
    final upi = _upi.text.trim();
    if (upi.isNotEmpty && !RegExp(r'^[\w.\-]{2,}@[a-zA-Z][\w.\-]*$').hasMatch(upi)) {
      return setState(() => _error = 'That does not look like a UPI ID (name@bank).');
    }
    if (_qr == ReceiptQr.upiBalance && upi.isEmpty) {
      return setState(() => _error = 'Enter your UPI ID for the UPI QR code.');
    }
    ref
        .read(settingsControllerProvider.notifier)
        .updateSettings(
          (s) => s.copyWith(
            centreName: _name.text.trim(),
            centreAddress: _address.text.trim(),
            centrePhone: _phone.text.trim(),
            cscId: _cscId.text.trim(),
            operatorName: _operator.text.trim(),
            receiptPrefix: _prefix.text.trim(),
            receiptFooter: _footer.text.trim(),
            upiId: upi,
            receiptFormat: _format,
            customReceiptWidthMm: width,
            receiptQr: _qr,
          ),
        );
    Navigator.pop(context);
    showAppMessage('Receipt settings saved');
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    const hGap = SizedBox(width: AppSpacing.md);
    return AlertDialog(
      title: const Text('Receipt settings'),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'CSC centre name'),
              ),
              gap,
              TextField(
                controller: _address,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              gap,
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _phone,
                      decoration: const InputDecoration(labelText: 'Phone'),
                    ),
                  ),
                  hGap,
                  Expanded(
                    child: TextField(
                      controller: _cscId,
                      decoration: const InputDecoration(labelText: 'CSC ID / VLE ID'),
                    ),
                  ),
                ],
              ),
              gap,
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _operator,
                      decoration: const InputDecoration(labelText: 'Operator name'),
                    ),
                  ),
                  hGap,
                  SizedBox(
                    width: 160,
                    child: TextField(
                      controller: _prefix,
                      decoration: const InputDecoration(labelText: 'Receipt no. prefix', hintText: 'R'),
                    ),
                  ),
                ],
              ),
              gap,
              TextField(
                controller: _footer,
                decoration: const InputDecoration(labelText: 'Footer message'),
              ),
              gap,
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<ReceiptFormat>(
                      initialValue: _format,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Default format'),
                      items: [for (final f in ReceiptFormat.values) DropdownMenuItem(value: f, child: Text(f.label))],
                      onChanged: (f) => setState(() => _format = f!),
                    ),
                  ),
                  hGap,
                  SizedBox(
                    width: 180,
                    child: TextField(
                      controller: _width,
                      enabled: _format == ReceiptFormat.custom,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Custom width (mm)'),
                    ),
                  ),
                ],
              ),
              gap,
              DropdownButtonFormField<ReceiptQr>(
                initialValue: _qr,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'QR code'),
                items: [for (final q in ReceiptQr.values) DropdownMenuItem(value: q, child: Text(q.label))],
                onChanged: (q) => setState(() => _qr = q!),
              ),
              if (_qr == ReceiptQr.upiBalance) ...[
                gap,
                TextField(
                  controller: _upi,
                  decoration: const InputDecoration(
                    labelText: 'Your UPI ID',
                    hintText: 'name@bank',
                    helperText: 'Printed only when a balance is due; the customer scans it to pay that amount.',
                  ),
                ),
              ],
              if (_error != null) ...[gap, Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))],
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
