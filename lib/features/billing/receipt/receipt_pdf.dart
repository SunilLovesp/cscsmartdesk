import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../crm/domain/crm_models.dart';
import '../../settings/domain/app_settings.dart';

/// Everything printed on a receipt.
class ReceiptData {
  const ReceiptData({
    required this.centreName,
    this.centreAddress = '',
    this.centrePhone = '',
    this.cscId = '',
    this.operatorName = '',
    required this.receiptNo,
    required this.billedAt,
    required this.customerName,
    required this.items,
    this.discountPaise = 0,
    required this.payments,
    this.footer = '',
    this.qrData,
  });

  final String centreName;
  final String centreAddress;
  final String centrePhone;
  final String cscId;
  final String operatorName;
  final String receiptNo;
  final DateTime billedAt;

  /// "Walk-in customer" when none.
  final String customerName;
  final List<BillItem> items;
  final int discountPaise;
  final List<CustomerPayment> payments;
  final String footer;
  final String? qrData;

  int get subtotalPaise => items.fold(0, (s, i) => s + i.amountPaise);
  int get govtFeePaise => items.where((i) => i.isGovtFee).fold(0, (s, i) => s + i.amountPaise);
  int get totalPaise => subtotalPaise - discountPaise;
  int get paidPaise => payments.fold(0, (s, p) => s + p.amountPaise);
  int get duePaise => totalPaise - paidPaise;

  /// "Cash", "Cash + UPI", or "Unpaid".
  String get paymentMode {
    final modes = {for (final p in payments) p.method.label};
    return modes.isEmpty ? 'Unpaid' : modes.join(' + ');
  }
}

/// Builds the receipt data for a bill from the receipt settings.
ReceiptData receiptFor({
  required AppSettings settings,
  required CustomerBill bill,
  required List<CustomerPayment> payments,
  String? customerName,
}) {
  final data = ReceiptData(
    centreName: settings.centreName.trim().isEmpty ? 'CSC Centre' : settings.centreName.trim(),
    centreAddress: settings.centreAddress,
    centrePhone: settings.centrePhone,
    cscId: settings.cscId,
    operatorName: settings.operatorName,
    receiptNo: bill.receiptNo(settings.receiptPrefix),
    billedAt: bill.createdAt,
    customerName: customerName?.trim().isNotEmpty == true
        ? customerName!.trim()
        : (bill.walkInName.isNotEmpty ? bill.walkInName : 'Walk-in customer'),
    items: bill.items,
    discountPaise: bill.discountPaise,
    payments: [...payments]..sort((a, b) => a.receivedAt.compareTo(b.receivedAt)),
    footer: settings.receiptFooter,
  );
  final qr = switch (settings.receiptQr) {
    ReceiptQr.none => null,
    // Only when there is a balance to pay and a UPI ID to pay it to.
    ReceiptQr.upiBalance when settings.upiId.trim().isNotEmpty && data.duePaise > 0 => upiPayLink(
      upiId: settings.upiId.trim(),
      payee: data.centreName,
      amountPaise: data.duePaise,
      note: 'Receipt ${data.receiptNo}',
    ),
    ReceiptQr.upiBalance => null,
    ReceiptQr.summary =>
      'Receipt ${data.receiptNo} | ${data.centreName} | ${_dateTime(data.billedAt)} | '
          'Total ${rupees(data.totalPaise)} | Paid ${rupees(data.paidPaise)}'
          '${data.duePaise > 0 ? ' | Due ${rupees(data.duePaise)}' : ''}',
  };
  return ReceiptData(
    centreName: data.centreName,
    centreAddress: data.centreAddress,
    centrePhone: data.centrePhone,
    cscId: data.cscId,
    operatorName: data.operatorName,
    receiptNo: data.receiptNo,
    billedAt: data.billedAt,
    customerName: data.customerName,
    items: data.items,
    discountPaise: data.discountPaise,
    payments: data.payments,
    footer: data.footer,
    qrData: qr,
  );
}

/// A UPI payment link (NPCI deep-link format) for a QR code.
String upiPayLink({required String upiId, required String payee, required int amountPaise, required String note}) =>
    Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: {
        'pa': upiId,
        'pn': payee,
        'am': (amountPaise / 100).toStringAsFixed(2),
        'cu': 'INR',
        'tn': note,
      },
    ).toString();

/// "Rs. 1,23,456.00". The built-in PDF fonts have no ₹ sign, and "Rs." is
/// what thermal receipts use.
String rupees(int paise) => formatInr(paise, forceDecimals: true).replaceFirst('₹', 'Rs. ');

String _two(int n) => n.toString().padLeft(2, '0');
String _dateTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '${_two(d.day)}/${_two(d.month)}/${d.year} ${_two(h)}:${_two(d.minute)} ${d.hour < 12 ? 'AM' : 'PM'}';
}

/// Page width and type sizes for each receipt format.
class ReceiptLayout {
  const ReceiptLayout({required this.widthMm, required this.baseFont, this.a4 = false});
  final double widthMm;
  final double baseFont;
  final bool a4;

  factory ReceiptLayout.of(ReceiptFormat f, {double customWidthMm = 70}) => switch (f) {
    ReceiptFormat.thermal58 => const ReceiptLayout(widthMm: 58, baseFont: 7.5),
    ReceiptFormat.thermal80 => const ReceiptLayout(widthMm: 80, baseFont: 9),
    ReceiptFormat.a4 => const ReceiptLayout(widthMm: 210, baseFont: 10, a4: true),
    ReceiptFormat.custom => ReceiptLayout(
      widthMm: customWidthMm.clamp(40, 210).toDouble(),
      baseFont: customWidthMm < 65 ? 7.5 : 9,
    ),
  };

  /// Roll paper: as long as the content. A4: a sheet.
  PdfPageFormat get pageFormat => a4
      ? PdfPageFormat.a4.copyWith(
          marginLeft: 18 * PdfPageFormat.mm,
          marginRight: 18 * PdfPageFormat.mm,
          marginTop: 16 * PdfPageFormat.mm,
          marginBottom: 16 * PdfPageFormat.mm,
        )
      : PdfPageFormat(widthMm * PdfPageFormat.mm, double.infinity, marginAll: 3 * PdfPageFormat.mm);
}

Future<Uint8List> buildReceiptPdf(ReceiptData d, ReceiptLayout layout) async {
  final doc = pw.Document(title: 'Receipt ${d.receiptNo}', author: d.centreName);
  final f = layout.baseFont;
  final small = pw.TextStyle(fontSize: f - 1);
  final normal = pw.TextStyle(fontSize: f);
  final bold = pw.TextStyle(fontSize: f, fontWeight: pw.FontWeight.bold);
  final title = pw.TextStyle(fontSize: f + (layout.a4 ? 8 : 3), fontWeight: pw.FontWeight.bold);
  pw.Widget rule() => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: layout.a4
        ? pw.Divider(thickness: 0.5, height: 1)
        : pw.Text('-' * (layout.widthMm * 1.05 / (f / 7.5)).floor(), style: small, maxLines: 1),
  );
  pw.Widget row(String l, String r, {pw.TextStyle? style}) => pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(child: pw.Text(l, style: style ?? normal)),
      pw.SizedBox(width: 4),
      pw.Text(r, style: style ?? normal),
    ],
  );

  final header = <pw.Widget>[
    pw.Text(d.centreName, style: title, textAlign: pw.TextAlign.center),
    if (d.centreAddress.trim().isNotEmpty)
      pw.Text(d.centreAddress.trim(), style: small, textAlign: pw.TextAlign.center),
    if (d.centrePhone.trim().isNotEmpty) pw.Text('Phone: ${d.centrePhone.trim()}', style: small),
    if (d.cscId.trim().isNotEmpty) pw.Text('CSC ID: ${d.cscId.trim()}', style: small),
    pw.SizedBox(height: 4),
    pw.Text(layout.a4 ? 'PAYMENT RECEIPT' : 'RECEIPT', style: bold),
  ];

  final meta = <pw.Widget>[
    row('Receipt no.', d.receiptNo, style: bold),
    row('Date', _dateTime(d.billedAt)),
    row('Customer', d.customerName),
    if (d.operatorName.trim().isNotEmpty) row('Operator', d.operatorName.trim()),
  ];

  final lines = layout.a4
      ? <pw.Widget>[
          pw.TableHelper.fromTextArray(
            headers: ['Service', 'Qty', 'Rate', 'Amount'],
            data: [
              for (final i in d.items)
                [
                  i.isGovtFee ? '${i.description} (govt fee)' : i.description,
                  '${i.quantity}',
                  rupees(i.unit),
                  rupees(i.amountPaise),
                ],
            ],
            headerStyle: bold,
            cellStyle: normal,
            border: null,
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            cellAlignments: {1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight, 3: pw.Alignment.centerRight},
            columnWidths: {
              0: const pw.FlexColumnWidth(5),
              1: const pw.FlexColumnWidth(1),
              2: const pw.FlexColumnWidth(2),
              3: const pw.FlexColumnWidth(2),
            },
          ),
        ]
      : <pw.Widget>[
          for (final i in d.items) ...[
            pw.Text(i.isGovtFee ? '${i.description} (govt fee)' : i.description, style: normal),
            row(i.quantity == 1 ? '' : '  ${i.quantity} x ${rupees(i.unit)}', rupees(i.amountPaise)),
          ],
        ];

  final totals = <pw.Widget>[
    if (d.discountPaise > 0) ...[
      row('Subtotal', rupees(d.subtotalPaise)),
      row('Discount', '- ${rupees(d.discountPaise)}'),
    ],
    if (d.govtFeePaise > 0) row('Includes government fees', rupees(d.govtFeePaise), style: small),
    row(
      'TOTAL',
      rupees(d.totalPaise),
      style: pw.TextStyle(fontSize: f + 2, fontWeight: pw.FontWeight.bold),
    ),
    pw.SizedBox(height: 2),
    for (final p in d.payments)
      row('Paid by ${p.method.label}${p.reference.isEmpty ? '' : ' (${p.reference})'}', rupees(p.amountPaise)),
    row('Payment mode', d.paymentMode, style: small),
    if (d.duePaise > 0) row('BALANCE DUE', rupees(d.duePaise), style: bold) else row('Status', 'PAID', style: bold),
  ];

  final footer = <pw.Widget>[
    if (d.qrData != null) ...[
      pw.SizedBox(height: 6),
      pw.Center(
        child: pw.BarcodeWidget(
          barcode: pw.Barcode.qrCode(),
          data: d.qrData!,
          width: layout.a4 ? 90 : (layout.widthMm * 0.55) * PdfPageFormat.mm,
          height: layout.a4 ? 90 : (layout.widthMm * 0.55) * PdfPageFormat.mm,
        ),
      ),
      if (d.qrData!.startsWith('upi://')) pw.Center(child: pw.Text('Scan to pay the balance', style: small)),
    ],
    if (d.footer.trim().isNotEmpty) ...[
      pw.SizedBox(height: 6),
      pw.Center(
        child: pw.Text(d.footer.trim(), style: small, textAlign: pw.TextAlign.center),
      ),
    ],
    pw.SizedBox(height: layout.a4 ? 0 : 8),
  ];

  doc.addPage(
    pw.Page(
      pageFormat: layout.pageFormat,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Column(children: header),
          rule(),
          ...meta,
          rule(),
          ...lines,
          rule(),
          ...totals,
          ...footer,
        ],
      ),
    ),
  );
  return doc.save();
}
