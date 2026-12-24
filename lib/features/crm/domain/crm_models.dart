import 'package:freezed_annotation/freezed_annotation.dart';

part 'crm_models.freezed.dart';
part 'crm_models.g.dart';

/// Where an application stands.
///
/// - pending work: draft, pending, submitted, underReview
/// - completed: approved, delivered
/// - closed without completion: rejected, cancelled
enum ApplicationStatus {
  draft('Draft'),
  pending('Pending'),
  submitted('Submitted'),
  underReview('Under review'),
  approved('Approved'),
  rejected('Rejected'),
  delivered('Delivered'),
  cancelled('Cancelled');

  const ApplicationStatus(this.label);
  final String label;

  /// Counted as "pending applications".
  bool get isPending => pendingStatuses.contains(this);

  /// Approved or delivered.
  bool get isCompleted => this == approved || this == delivered;

  /// Still needs the centre: pending work, or approved but not yet handed
  /// over. Active applications can be overdue and keep the customer from
  /// automatic cleanup.
  bool get isActive => isPending || this == approved;

  /// Reached a final state (closedOn is set).
  bool get isClosed => !isPending;

  static const pendingStatuses = [draft, pending, submitted, underReview];
  static const activeStatuses = [draft, pending, submitted, underReview, approved];

  /// Reads current and v5 names (inProcess, actionNeeded, completed).
  static ApplicationStatus parse(String name) => switch (name) {
    'inProcess' => underReview,
    'actionNeeded' => pending,
    'completed' => approved,
    _ => values.firstWhere((s) => s.name == name, orElse: () => draft),
  };

  static String sqlList(Iterable<ApplicationStatus> statuses) => statuses.map((s) => "'${s.name}'").join(',');
}

class ApplicationStatusConverter implements JsonConverter<ApplicationStatus, String> {
  const ApplicationStatusConverter();
  @override
  ApplicationStatus fromJson(String json) => ApplicationStatus.parse(json);
  @override
  String toJson(ApplicationStatus object) => object.name;
}

/// A service application made for a customer.
@freezed
abstract class ServiceApplication with _$ServiceApplication {
  const ServiceApplication._();

  const factory ServiceApplication({
    required String id,
    required String customerId,

    /// e.g. "PAN card – new", "Income certificate".
    required String service,
    @Default('') String portal,

    /// Application / acknowledgement / URN number from the portal.
    @Default('') String referenceNumber,
    @ApplicationStatusConverter() @Default(ApplicationStatus.draft) ApplicationStatus status,
    DateTime? submittedOn,

    /// Expected delivery date.
    DateTime? expectedOn,
    @Default(0) int serviceChargePaise,
    @Default(0) int governmentFeePaise,
    @Default('') String notes,
    required DateTime createdAt,
    required DateTime updatedAt,

    /// When it became approved, delivered, rejected or cancelled.
    DateTime? closedOn,
  }) = _ServiceApplication;

  factory ServiceApplication.fromJson(Map<String, dynamic> json) => _$ServiceApplicationFromJson(json);

  int get feesPaise => serviceChargePaise + governmentFeePaise;

  /// Still active after its expected delivery date.
  bool isOverdue(DateTime now) =>
      status.isActive && expectedOn != null && expectedOn!.isBefore(DateTime(now.year, now.month, now.day));

  bool submittedOnDay(DateTime day) =>
      submittedOn != null &&
      submittedOn!.year == day.year &&
      submittedOn!.month == day.month &&
      submittedOn!.day == day.day;
}

/// How much of an application's charges has been paid, from its bills.
enum PaymentStatus {
  noCharge('No charge'),
  unpaid('Unpaid'),
  partlyPaid('Part paid'),
  paid('Paid');

  const PaymentStatus(this.label);
  final String label;

  static PaymentStatus of({required int billedPaise, required int paidPaise, int expectedPaise = 0}) {
    if (billedPaise == 0) return expectedPaise > 0 ? unpaid : noCharge;
    if (paidPaise >= billedPaise) return paid;
    return paidPaise > 0 ? partlyPaid : unpaid;
  }
}

/// A reminder to follow up with a customer, optionally about one
/// application.
@freezed
abstract class CustomerReminder with _$CustomerReminder {
  const CustomerReminder._();

  const factory CustomerReminder({
    required String id,
    required String customerId,
    String? applicationId,
    required DateTime dueAt,
    @Default('') String note,
    DateTime? doneAt,
    DateTime? notifiedAt,
    required DateTime createdAt,
  }) = _CustomerReminder;

  factory CustomerReminder.fromJson(Map<String, dynamic> json) => _$CustomerReminderFromJson(json);

  bool get done => doneAt != null;

  /// Due by the end of [now]'s day and not done.
  bool isDue(DateTime now) => !done && dueAt.isBefore(DateTime(now.year, now.month, now.day + 1));

  bool isOverdue(DateTime now) => !done && dueAt.isBefore(DateTime(now.year, now.month, now.day));
}

/// A service offered at the counter, with the operator's own charges and
/// the Service & Fee Guide details. Guide details come from official
/// sources entered by the operator; none are shipped.
@freezed
abstract class CatalogService with _$CatalogService {
  const CatalogService._();

  const factory CatalogService({
    required String id,
    required String name,

    /// Portal name as shown on applications (copied from the linked portal).
    @Default('') String portal,
    String? portalId,
    @Default(0) int serviceChargePaise,
    @Default(0) int governmentFeePaise,
    int? typicalDays,
    @Default(false) bool archived,

    /// 'application' (tracked applications) or 'counter' (billed at the desk:
    /// printing, photocopy…).
    @Default('application') String serviceKind,

    /// What the price is per, e.g. "page".
    @Default('') String unit,

    /// One document per line.
    @Default('') String requiredDocuments,
    @Default('') String eligibility,
    @Default('') String instructions,
    @Default('') String feeNotes,
    @Default('') String officialUrl,
    @Default('') String sourceUrl,
    DateTime? lastVerifiedOn,
  }) = _CatalogService;

  List<String> get documentList => [
    for (final line in requiredDocuments.split('\n'))
      if (line.replaceFirst(RegExp(r'^\s*[-•*\d.)]+\s*'), '').trim().isNotEmpty)
        line.replaceFirst(RegExp(r'^\s*[-•*\d.)]+\s*'), '').trim(),
  ];

  /// Nothing beyond the name has been filled in yet.
  bool get guideEmpty =>
      requiredDocuments.trim().isEmpty &&
      eligibility.trim().isEmpty &&
      instructions.trim().isEmpty &&
      feeNotes.trim().isEmpty &&
      governmentFeePaise == 0;
}

/// Whether a bill line is the centre's own charge (revenue) or a government
/// fee collected on the department's behalf (passed on, not revenue).
enum BillLineKind {
  service('Service'),
  govtFee('Government fee');

  const BillLineKind(this.label);
  final String label;
}

/// Bills from before v8 have no kind: lines raised from an application's
/// government fee start with "Government fee".
Object? _readKind(Map<dynamic, dynamic> json, String key) =>
    json[key] ?? ((json['description'] as String?)?.startsWith('Government fee') == true ? 'govtFee' : 'service');

@freezed
abstract class BillItem with _$BillItem {
  const BillItem._();

  const factory BillItem({
    required String description,

    /// Line total: quantity × unit price.
    required int amountPaise,
    @Default(1) int quantity,

    /// Price per unit; null on lines from before v8 (one unit = the total).
    int? unitPaise,
    @JsonKey(readValue: _readKind) @Default(BillLineKind.service) BillLineKind kind,

    /// Catalogue service the line came from, if any.
    String? serviceId,
  }) = _BillItem;

  factory BillItem.fromJson(Map<String, dynamic> json) => _$BillItemFromJson(json);

  /// A line of [quantity] × [unit].
  factory BillItem.of({
    required String description,
    required int quantity,
    required int unit,
    BillLineKind kind = BillLineKind.service,
    String? serviceId,
  }) => BillItem(
    description: description,
    amountPaise: quantity * unit,
    quantity: quantity,
    unitPaise: unit,
    kind: kind,
    serviceId: serviceId,
  );

  int get unit => unitPaise ?? amountPaise;
  bool get isGovtFee => kind == BillLineKind.govtFee;
}

/// A bill raised for a customer. Its balance comes from the payments made
/// against it (see [BillWithPayments]).
@freezed
abstract class CustomerBill with _$CustomerBill {
  const CustomerBill._();

  const factory CustomerBill({
    required String id,

    /// Null for a walk-in customer (see [walkInName]).
    String? customerId,
    String? applicationId,
    required int number,
    required List<BillItem> items,
    required DateTime billedOn,
    @Default('') String note,
    required DateTime createdAt,

    /// Raised automatically from an application's service charge and
    /// government fee; kept in step when those change.
    @Default(false) bool fromApplicationFees,

    /// Name printed on the receipt for walk-in customers (optional).
    @Default('') String walkInName,

    /// Discount on the centre's own charges (never on government fees).
    @Default(0) int discountPaise,
  }) = _CustomerBill;

  factory CustomerBill.fromJson(Map<String, dynamic> json) => _$CustomerBillFromJson(json);

  int get subtotalPaise => items.fold(0, (sum, i) => sum + i.amountPaise);

  /// The centre's own charges before discount.
  int get servicePaise => items.where((i) => !i.isGovtFee).fold(0, (sum, i) => sum + i.amountPaise);
  int get govtFeePaise => items.where((i) => i.isGovtFee).fold(0, (sum, i) => sum + i.amountPaise);

  /// What the customer pays.
  int get totalPaise => subtotalPaise - discountPaise;
  String get label => 'Bill #${number.toString().padLeft(4, '0')}';

  /// Receipt number as printed, e.g. "R-000123".
  String receiptNo(String prefix) => '${prefix.isEmpty ? '' : '$prefix-'}${number.toString().padLeft(6, '0')}';
}

enum PaymentMethod {
  cash('Cash'),
  upi('UPI'),
  card('Card'),
  bank('Bank transfer'),
  wallet('Wallet'),
  other('Other');

  const PaymentMethod(this.label);
  final String label;

  static PaymentMethod parse(String name) => values.firstWhere((m) => m.name == name, orElse: () => other);
}

@freezed
abstract class CustomerPayment with _$CustomerPayment {
  const factory CustomerPayment({
    required String id,

    /// Null for walk-in bills.
    String? customerId,
    required String billId,
    required int amountPaise,
    @Default(PaymentMethod.cash) PaymentMethod method,

    /// UPI transaction id, cheque number …
    @Default('') String reference,
    @Default('') String note,
    required DateTime receivedAt,
  }) = _CustomerPayment;

  factory CustomerPayment.fromJson(Map<String, dynamic> json) => _$CustomerPaymentFromJson(json);
}

@freezed
abstract class CustomerNote with _$CustomerNote {
  const factory CustomerNote({
    required String id,
    required String customerId,
    required String text,
    @Default(false) bool pinned,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _CustomerNote;

  factory CustomerNote.fromJson(Map<String, dynamic> json) => _$CustomerNoteFromJson(json);
}

enum CustomerFileKind {
  image,
  pdf,
  other;

  static CustomerFileKind forName(String fileName) {
    final ext = fileName.toLowerCase().split('.').last;
    if (ext == 'pdf') return pdf;
    if (const ['jpg', 'jpeg', 'png', 'webp', 'bmp', 'gif', 'tif', 'tiff', 'heic'].contains(ext)) return image;
    return other;
  }

  static CustomerFileKind parse(String name) => values.firstWhere((k) => k.name == name, orElse: () => other);
}

/// A document kept for a customer. The bytes are stored encrypted on disk.
@freezed
abstract class CustomerFile with _$CustomerFile {
  const factory CustomerFile({
    required String id,
    required String customerId,
    required String fileName,

    /// What the document is, e.g. "PAN card", "Photo", "Ration card".
    @Default('') String title,
    @Default('') String note,
    @Default(CustomerFileKind.other) CustomerFileKind kind,
    required int sizeBytes,
    required DateTime addedAt,
    DateTime? expiresAt,
  }) = _CustomerFile;

  factory CustomerFile.fromJson(Map<String, dynamic> json) => _$CustomerFileFromJson(json);
}

enum CustomerEventKind {
  created,
  updated,
  formFilled,
  applicationAdded,
  applicationUpdated,
  applicationStatus,
  applicationDeleted,
  billAdded,
  billDeleted,
  paymentReceived,
  paymentDeleted,
  noteAdded,
  reminderAdded,
  reminderDone,
  fileAdded,
  fileDeleted,
  fileExported;

  static CustomerEventKind parse(String name) => values.firstWhere((k) => k.name == name, orElse: () => updated);
}

/// One line of customer history.
@freezed
abstract class CustomerEvent with _$CustomerEvent {
  const factory CustomerEvent({
    required String id,
    required String customerId,
    required CustomerEventKind kind,
    required String text,
    required DateTime at,
  }) = _CustomerEvent;

  factory CustomerEvent.fromJson(Map<String, dynamic> json) => _$CustomerEventFromJson(json);
}

/// What the access log records. No customer details are stored with it.
enum AccessAction {
  unlocked('Customer data unlocked'),
  unlockFailed('Wrong PIN for customer data'),
  customerDeleted('Customer deleted'),
  billDeleted('Bill deleted'),
  paymentDeleted('Payment deleted'),
  fileExported('Customer document saved outside the app'),
  fileDeleted('Customer document deleted'),
  closeDay('Close the day'),
  cleanup('Automatic cleanup'),
  endOfDayCleanup('End-of-day cleanup'),
  backupMade('Backup made (all data, encrypted)'),
  restoreStaged('Backup restore started'),
  erasedAll('All customer data erased');

  const AccessAction(this.label);
  final String label;

  static AccessAction? parse(String name) => values.where((a) => a.name == name).firstOrNull;
}

/// A bill with its payments and balance.
class BillWithPayments {
  const BillWithPayments(this.bill, this.payments);
  final CustomerBill bill;
  final List<CustomerPayment> payments;

  int get paidPaise => payments.fold(0, (s, p) => s + p.amountPaise);
  int get duePaise => bill.totalPaise - paidPaise;
  bool get settled => duePaise <= 0;
}

/// Formats paise as Indian rupees with Indian digit grouping, e.g.
/// 12345678 → "₹1,23,456.78". Whole rupees drop the decimals.
String formatInr(int paise, {bool forceDecimals = false}) {
  final negative = paise < 0;
  final abs = paise.abs();
  final rupees = abs ~/ 100;
  final fraction = abs % 100;
  final digits = rupees.toString();
  String grouped;
  if (digits.length <= 3) {
    grouped = digits;
  } else {
    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    grouped = '${parts.join(',')},$last3';
  }
  final decimals = (fraction != 0 || forceDecimals) ? '.${fraction.toString().padLeft(2, '0')}' : '';
  return '${negative ? '−' : ''}₹$grouped$decimals';
}

/// Parses "1,250.50" / "₹ 99" into paise. Null when not a valid amount.
int? parseInr(String input) {
  final cleaned = input.replaceAll(RegExp(r'[₹,\s]'), '');
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(cleaned)) return null;
  final parts = cleaned.split('.');
  final rupees = int.parse(parts[0]);
  final paise = parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0;
  return rupees * 100 + paise;
}

/// What kind of money an expense is, for the profit and loss report.
enum ExpenseNature {
  /// A cost of running the centre: reduces profit.
  business,

  /// Government fees / portal wallet top-ups paid out of fees collected:
  /// not a cost of the centre.
  passThrough,

  /// Cash moved to the bank: neither income nor expense.
  transfer,

  /// Money the owner takes out: not an expense.
  drawing,
}

enum ExpenseCategory {
  rent('Rent', ExpenseNature.business),
  electricity('Electricity', ExpenseNature.business),
  internet('Internet & phone', ExpenseNature.business),
  consumables('Paper, toner & consumables', ExpenseNature.business),
  staff('Staff salary', ExpenseNature.business),
  repairs('Repairs & maintenance', ExpenseNature.business),
  travel('Travel', ExpenseNature.business),
  otherBusiness('Other business expense', ExpenseNature.business),
  walletTopUp('Portal wallet / government fees paid', ExpenseNature.passThrough),
  bankDeposit('Cash deposited in bank', ExpenseNature.transfer),
  ownerWithdrawal('Owner withdrawal', ExpenseNature.drawing);

  const ExpenseCategory(this.label, this.nature);
  final String label;
  final ExpenseNature nature;

  static ExpenseCategory parse(String name) => values.firstWhere((c) => c.name == name, orElse: () => otherBusiness);
}

/// Money spent or moved out. Plain data (no customer details).
@freezed
abstract class Expense with _$Expense {
  const factory Expense({
    required String id,
    required DateTime spentOn,
    required int amountPaise,
    @Default(PaymentMethod.cash) PaymentMethod method,
    @Default(ExpenseCategory.otherBusiness) ExpenseCategory category,
    @Default('') String note,

    /// Wallet top-ups and bank deposits: the wallet account credited.
    String? toAccountId,
  }) = _Expense;
}
