import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_messenger.dart';
import '../../crm/domain/crm_models.dart';
import '../../crm/presentation/crm_dialogs.dart';
import '../../crm/presentation/crm_providers.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_privacy.dart';
import 'receipt_preview.dart';

/// Creates a bill: walk-in or a saved customer, services from the price
/// list or typed in, quantity × unit price, discount, and the payment.
/// With [print] the receipt opens after saving.
Future<CustomerBill?> showBillComposer(
  BuildContext context, {
  String? customerId,
  ServiceApplication? forApplication,
}) async {
  final result = await showDialog<(CustomerBill, bool)>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _BillComposer(customerId: customerId, forApplication: forApplication),
  );
  if (result == null) return null;
  final (bill, print) = result;
  if (print && context.mounted) await showReceiptPreview(context, bill.id);
  return bill;
}

class _Line {
  _Line({this.description = '', this.quantity = 1, int unit = 0, this.kind = BillLineKind.service, this.serviceId})
    : desc = TextEditingController(text: description),
      qty = TextEditingController(text: '$quantity'),
      price = TextEditingController(text: unit == 0 ? '' : rupeesText(unit));

  String description;
  int quantity;
  BillLineKind kind;
  String? serviceId;
  final TextEditingController desc;
  final TextEditingController qty;
  final TextEditingController price;

  int get unit => parseInr(price.text) ?? 0;
  int get amount => (int.tryParse(qty.text) ?? 0) * unit;

  void dispose() {
    desc.dispose();
    qty.dispose();
    price.dispose();
  }
}

enum _Paid { full, part, none }

class _BillComposer extends ConsumerStatefulWidget {
  const _BillComposer({this.customerId, this.forApplication});
  final String? customerId;
  final ServiceApplication? forApplication;

  @override
  ConsumerState<_BillComposer> createState() => _BillComposerState();
}

class _BillComposerState extends ConsumerState<_BillComposer> {
  final _lines = <_Line>[];
  late String? _customerId = widget.customerId;
  final _walkInName = TextEditingController();
  final _discount = TextEditingController();
  bool _discountPercent = false;
  final _partAmount = TextEditingController();
  final _reference = TextEditingController();
  final _note = TextEditingController();
  var _paid = _Paid.full;
  var _method = PaymentMethod.cash;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final app = widget.forApplication;
    if (app != null) {
      _lines.add(_Line(description: app.service));
    } else {
      _lines.add(_Line());
    }
  }

  @override
  void dispose() {
    for (final l in _lines) {
      l.dispose();
    }
    for (final c in [_walkInName, _discount, _partAmount, _reference, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _service => _lines.where((l) => l.kind == BillLineKind.service).fold(0, (s, l) => s + l.amount);
  int get _govt => _lines.where((l) => l.kind == BillLineKind.govtFee).fold(0, (s, l) => s + l.amount);
  int get _discountPaise {
    final text = _discount.text.trim();
    if (text.isEmpty) return 0;
    if (_discountPercent) {
      final pct = double.tryParse(text) ?? 0;
      return (_service * pct.clamp(0, 100) / 100).round();
    }
    return parseInr(text) ?? 0;
  }

  int get _total => _service + _govt - _discountPaise;

  /// Adds a price-list service: its charge, and its government fee as a
  /// separate line when it has one. Tapping again adds one more.
  void _addService(CatalogService c) {
    setState(() {
      // Remove the empty starter line.
      if (_lines.length == 1 && _lines.first.desc.text.trim().isEmpty && _lines.first.unit == 0) {
        _lines.removeAt(0).dispose();
      }
      final existing = _lines.where((l) => l.serviceId == c.id && l.kind == BillLineKind.service).firstOrNull;
      if (existing != null) {
        existing.qty.text = '${(int.tryParse(existing.qty.text) ?? 0) + 1}';
        return;
      }
      _lines.add(_Line(description: c.name, unit: c.serviceChargePaise, serviceId: c.id));
      if (c.governmentFeePaise > 0) {
        _lines.add(
          _Line(
            description: 'Government fee · ${c.name}',
            unit: c.governmentFeePaise,
            kind: BillLineKind.govtFee,
            serviceId: c.id,
          ),
        );
      }
    });
  }

  Future<void> _save({required bool print}) async {
    final items = <BillItem>[];
    for (final l in _lines) {
      final d = l.desc.text.trim();
      if (d.isEmpty && l.price.text.trim().isEmpty) continue;
      final q = int.tryParse(l.qty.text.trim());
      if (q == null || q < 1) return setState(() => _error = 'Check the quantity for "$d".');
      if (parseInr(l.price.text) == null) return setState(() => _error = 'Enter the price for "$d".');
      items.add(BillItem.of(description: d, quantity: q, unit: l.unit, kind: l.kind, serviceId: l.serviceId));
    }
    if (_discount.text.trim().isNotEmpty && !_discountPercent && parseInr(_discount.text) == null) {
      return setState(() => _error = 'Check the discount.');
    }
    final total = _total;
    int? paidNow;
    switch (_paid) {
      case _Paid.full:
        paidNow = total;
      case _Paid.part:
        paidNow = parseInr(_partAmount.text);
        if (paidNow == null || paidNow <= 0) return setState(() => _error = 'Enter the amount received.');
      case _Paid.none:
        paidNow = null;
    }
    final store = ref.read(sealedStoreProvider);
    setState(() => _saving = true);
    try {
      final bill = await ref
          .read(crmRepositoryProvider)
          .addBill(
            CustomerBill(
              id: store.newId(),
              customerId: _customerId,
              applicationId: widget.forApplication?.id,
              number: 0,
              items: items,
              billedOn: DateTime.now(),
              walkInName: _customerId == null ? _walkInName.text : '',
              discountPaise: _discountPaise,
              note: _note.text,
              createdAt: DateTime.now(),
            ),
            paidNow: paidNow == null || paidNow <= 0
                ? null
                : CustomerPayment(
                    id: store.newId(),
                    customerId: _customerId,
                    billId: '',
                    amountPaise: paidNow,
                    method: _method,
                    reference: _method == PaymentMethod.cash ? '' : _reference.text,
                    receivedAt: DateTime.now(),
                  ),
          );
      if (mounted) Navigator.pop(context, (bill, print));
      showAppMessage('${bill.label} saved · ${formatInr(bill.totalPaise)}');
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
    const hGap = SizedBox(width: AppSpacing.sm);
    final theme = Theme.of(context);
    final unlocked = ref.watch(customerPrivacyProvider);
    final profiles = ref.watch(customersProvider).value?.profiles ?? const <CustomerProfile>[];
    final customer = profiles.where((p) => p.id == _customerId).firstOrNull;
    final catalog = [
      for (final c in ref.watch(catalogProvider).value ?? const <CatalogService>[])
        if (!c.archived && (c.serviceKind == 'counter' || c.serviceChargePaise > 0)) c,
    ]..sort((a, b) => (a.serviceKind == 'counter' ? 0 : 1).compareTo(b.serviceKind == 'counter' ? 0 : 1));

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.enter, control: true): () => _save(print: true)},
      child: AlertDialog(
        title: Text(widget.forApplication == null ? 'New bill' : 'Bill for ${widget.forApplication!.service}'),
        content: SizedBox(
          width: 860,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Customer.
                if (widget.customerId != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline),
                    title: Text(customer?.fullName ?? 'Customer'),
                  )
                else
                  Row(
                    children: [
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: false, label: Text('Walk-in'), icon: Icon(Icons.directions_walk)),
                          ButtonSegment(value: true, label: Text('Saved customer'), icon: Icon(Icons.person_outline)),
                        ],
                        selected: {_customerId != null || _pickingCustomer},
                        onSelectionChanged: (s) => setState(() {
                          _pickingCustomer = s.first;
                          if (!s.first) _customerId = null;
                        }),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: (_customerId != null || _pickingCustomer)
                            ? (unlocked
                                  ? DropdownButtonFormField<String>(
                                      initialValue: _customerId,
                                      isExpanded: true,
                                      decoration: const InputDecoration(labelText: 'Customer'),
                                      items: [
                                        for (final p in [...profiles]..sort((a, b) => a.fullName.compareTo(b.fullName)))
                                          DropdownMenuItem(
                                            value: p.id,
                                            child: Text(
                                              [p.fullName, if (p.mobile.isNotEmpty) p.maskedMobile].join(' · '),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                      ],
                                      onChanged: (v) => setState(() => _customerId = v),
                                    )
                                  : TextButton.icon(
                                      onPressed: () => ref.read(customerPrivacyProvider.notifier).unlock(context),
                                      icon: const Icon(Icons.lock_open, size: 18),
                                      label: const Text('Unlock customer data to choose a customer'),
                                    ))
                            : TextField(
                                controller: _walkInName,
                                decoration: const InputDecoration(
                                  labelText: 'Name on receipt (optional)',
                                  hintText: 'Walk-in customer',
                                ),
                              ),
                      ),
                    ],
                  ),
                gap,
                // Quick add from the price list.
                if (catalog.isNotEmpty) ...[
                  Text('Add from price list', style: theme.textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final c in catalog)
                        ActionChip(
                          avatar: Icon(
                            c.serviceKind == 'counter' ? Icons.add_shopping_cart : Icons.assignment_outlined,
                            size: 16,
                          ),
                          label: Text(
                            c.serviceChargePaise > 0 ? '${c.name} · ${formatInr(c.serviceChargePaise)}' : c.name,
                          ),
                          onPressed: () => _addService(c),
                        ),
                    ],
                  ),
                  gap,
                ],
                // Lines.
                Row(
                  children: [
                    Expanded(flex: 6, child: Text('Service', style: theme.textTheme.labelMedium)),
                    SizedBox(width: 92, child: Text('Qty', style: theme.textTheme.labelMedium)),
                    hGap,
                    SizedBox(width: 120, child: Text('Unit price', style: theme.textTheme.labelMedium)),
                    hGap,
                    SizedBox(
                      width: 110,
                      child: Text('Amount', style: theme.textTheme.labelMedium, textAlign: TextAlign.right),
                    ),
                    const SizedBox(width: 88),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final (i, l) in _lines.indexed)
                  Padding(
                    key: ObjectKey(l),
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 6,
                          child: TextField(
                            controller: l.desc,
                            autofocus: i == 0 && _lines.length == 1 && widget.forApplication == null,
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'Service or item',
                              prefixIcon: l.kind == BillLineKind.govtFee
                                  ? Tooltip(
                                      message: 'Government fee: collected for the department, not your income',
                                      child: Icon(Icons.account_balance, size: 16, color: context.appColors.warning),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        hGap,
                        SizedBox(
                          width: 92,
                          child: TextField(
                            controller: l.qty,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(isDense: true),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        hGap,
                        SizedBox(
                          width: 120,
                          child: TextField(
                            controller: l.price,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                            decoration: const InputDecoration(isDense: true, prefixText: '₹ '),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        hGap,
                        SizedBox(
                          width: 110,
                          child: Text(formatInr(l.amount, forceDecimals: true), textAlign: TextAlign.right),
                        ),
                        IconButton(
                          tooltip: l.kind == BillLineKind.govtFee ? 'Mark as your charge' : 'Mark as government fee',
                          onPressed: () => setState(
                            () => l.kind = l.kind == BillLineKind.govtFee ? BillLineKind.service : BillLineKind.govtFee,
                          ),
                          icon: Icon(
                            Icons.account_balance_outlined,
                            size: 18,
                            color: l.kind == BillLineKind.govtFee
                                ? context.appColors.warning
                                : theme.colorScheme.outline,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove line',
                          onPressed: _lines.length == 1
                              ? null
                              : () => setState(() {
                                  _lines.removeAt(i).dispose();
                                }),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _lines.add(_Line())),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add line'),
                  ),
                ),
                const Divider(),
                // Discount and totals.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: 160,
                                child: TextField(
                                  controller: _discount,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: InputDecoration(
                                    labelText: 'Discount',
                                    prefixText: _discountPercent ? null : '₹ ',
                                    suffixText: _discountPercent ? '%' : null,
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              hGap,
                              SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(value: false, label: Text('₹')),
                                  ButtonSegment(value: true, label: Text('%')),
                                ],
                                selected: {_discountPercent},
                                onSelectionChanged: (s) => setState(() => _discountPercent = s.first),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Applies to your charges only, never to government fees.',
                            style: theme.textTheme.bodySmall,
                          ),
                          gap,
                          TextField(
                            controller: _note,
                            decoration: const InputDecoration(labelText: 'Note (optional)'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    SizedBox(
                      width: 280,
                      child: Column(
                        children: [
                          _TotalRow('Your charges', _service),
                          if (_discountPaise > 0) _TotalRow('Discount', -_discountPaise),
                          if (_govt > 0) _TotalRow('Government fees', _govt),
                          const Divider(),
                          _TotalRow('Total', _total, big: true),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(),
                // Payment.
                Text('Payment', style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    SegmentedButton<_Paid>(
                      segments: const [
                        ButtonSegment(value: _Paid.full, label: Text('Paid in full')),
                        ButtonSegment(value: _Paid.part, label: Text('Part payment')),
                        ButtonSegment(value: _Paid.none, label: Text('Pending')),
                      ],
                      selected: {_paid},
                      onSelectionChanged: (s) => setState(() => _paid = s.first),
                    ),
                    if (_paid == _Paid.part) ...[
                      const SizedBox(width: AppSpacing.md),
                      SizedBox(
                        width: 150,
                        child: AmountField(controller: _partAmount, label: 'Received (₹)'),
                      ),
                    ],
                  ],
                ),
                if (_paid != _Paid.none) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final m in PaymentMethod.values)
                        ChoiceChip(
                          label: Text(m.label),
                          selected: _method == m,
                          onSelected: (_) => setState(() => _method = m),
                        ),
                      if (_method != PaymentMethod.cash)
                        SizedBox(
                          width: 220,
                          child: TextField(
                            controller: _reference,
                            decoration: const InputDecoration(isDense: true, labelText: 'Transaction ref. (optional)'),
                          ),
                        ),
                    ],
                  ),
                ],
                if (_paid != _Paid.full)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(
                      'The balance shows under pending payments and in the Daily Khata until it is paid.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                if (_error != null) ...[gap, ErrorBox(_error!)],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
          OutlinedButton(onPressed: _saving ? null : () => _save(print: false), child: const Text('Save')),
          FilledButton.icon(
            onPressed: _saving ? null : () => _save(print: true),
            icon: const Icon(Icons.receipt_long, size: 18),
            label: const Text('Save & print receipt'),
          ),
        ],
      ),
    );
  }

  bool _pickingCustomer = false;
}

class _TotalRow extends StatelessWidget {
  const _TotalRow(this.label, this.paise, {this.big = false});
  final String label;
  final int paise;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = big ? theme.textTheme.titleLarge : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(
            paise < 0 ? '− ${formatInr(-paise, forceDecimals: true)}' : formatInr(paise, forceDecimals: true),
            style: style,
          ),
        ],
      ),
    );
  }
}
