import 'package:drift/drift.dart';

import 'json_records_tables.dart';
import 'portal_tables.dart';
import 'wallet_tables.dart';

// Customer management (CRM) tables, schema v5.
//
// Rule: every piece of free text (service names, reference numbers, notes,
// file names, history entries) is sealed with AES-256-GCM in `nonce` +
// `cipherText`, bound to the row id. Only ids, amounts, statuses and dates
// are plain, so the dashboard can count and total without decrypting, and
// cleanup can run while customer data is locked.
//
// Rows reference `customer_records` with ON DELETE CASCADE, so deleting a
// customer removes everything about them in one statement.

mixin _Sealed on Table {
  TextColumn get id => text()();
  BlobColumn get nonce => blob()();
  BlobColumn get cipherText => blob()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Service applications made for a customer (PAN, ration card, …).
@DataClassName('ApplicationRow')
@TableIndex(name: 'customer_applications_customer', columns: {#customerId})
@TableIndex(name: 'customer_applications_status', columns: {#status})
@TableIndex(name: 'customer_applications_expected', columns: {#expectedOn})
class CustomerApplications extends Table with _Sealed {
  TextColumn get customerId => text().references(CustomerRecords, #id, onDelete: KeyAction.cascade)();

  /// ApplicationStatus.name. Authoritative over the copy in the payload.
  TextColumn get status => text()();
  DateTimeColumn get submittedOn => dateTime().nullable()();

  /// Expected delivery date (v6). Past it while still active = overdue.
  DateTimeColumn get expectedOn => dateTime().nullable()();

  /// When the application reached a final or completed status (v6).
  DateTimeColumn get closedOn => dateTime().nullable()();

  /// Service charge and government fee in paise (v6).
  IntColumn get serviceChargePaise =>
      // ignore: recursive_getters
      integer().withDefault(const Constant(0)).check(serviceChargePaise.isBiggerOrEqualValue(0))();
  IntColumn get governmentFeePaise =>
      // ignore: recursive_getters
      integer().withDefault(const Constant(0)).check(governmentFeePaise.isBiggerOrEqualValue(0))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Follow-up reminders about a customer, optionally for one application
/// (v6). The note is sealed; reminders migrated from v5 follow-up dates have
/// no note, so the sealed columns are nullable here.
@DataClassName('ReminderRow')
@TableIndex(name: 'customer_reminders_due', columns: {#dueAt})
@TableIndex(name: 'customer_reminders_customer', columns: {#customerId})
class CustomerReminders extends Table {
  TextColumn get id => text()();
  TextColumn get customerId => text().references(CustomerRecords, #id, onDelete: KeyAction.cascade)();
  TextColumn get applicationId =>
      text().nullable().references(CustomerApplications, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get dueAt => dateTime()();
  DateTimeColumn get doneAt => dateTime().nullable()();

  /// When an in-app notification was shown for it, so it is shown once.
  DateTimeColumn get notifiedAt => dateTime().nullable()();
  BlobColumn get nonce => blob().nullable()();
  BlobColumn get cipherText => blob().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Services offered at the counter, with the portal and the operator's own
/// charges (v6). No customer data, so plain. Government fees change and
/// differ by state, so none are shipped: the operator enters them.
@DataClassName('CatalogRow')
class ServiceCatalog extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get portal => text().withDefault(const Constant(''))();
  IntColumn get serviceChargePaise => integer().withDefault(const Constant(0))();
  IntColumn get governmentFeePaise => integer().withDefault(const Constant(0))();

  /// Typical days from submission to delivery, used to suggest the
  /// expected delivery date.
  IntColumn get typicalDays => integer().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  /// ServiceKind.name: an application service or a counter service such as
  /// printing (v8).
  TextColumn get serviceKind => text().withDefault(const Constant('application'))();

  /// What the price is per, e.g. "page", "copy" (v8).
  TextColumn get unit => text().withDefault(const Constant(''))();

  // Service & Fee Guide (v7). Filled in by the operator from official
  // sources; nothing here is shipped as fact.
  TextColumn get portalId => text().nullable().references(Portals, #id, onDelete: KeyAction.setNull)();

  /// One document per line.
  TextColumn get requiredDocuments => text().withDefault(const Constant(''))();
  TextColumn get eligibility => text().withDefault(const Constant(''))();
  TextColumn get instructions => text().withDefault(const Constant(''))();

  /// What the official fee is and when it applies, in words.
  TextColumn get feeNotes => text().withDefault(const Constant(''))();

  /// The service's own page on the official site.
  TextColumn get officialUrl => text().withDefault(const Constant(''))();

  /// Where the guide information was checked.
  TextColumn get sourceUrl => text().withDefault(const Constant(''))();
  DateTimeColumn get lastVerifiedOn => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Bills (charges) raised for a customer. Amounts are in paise.
@DataClassName('BillRow')
@TableIndex(name: 'customer_bills_customer', columns: {#customerId})
class CustomerBills extends Table with _Sealed {
  /// Null for walk-in bills, and after the customer is deleted: bills stay
  /// in the accounts without the name (v8).
  TextColumn get customerId => text().nullable().references(CustomerRecords, #id, onDelete: KeyAction.setNull)();
  TextColumn get applicationId =>
      text().nullable().references(CustomerApplications, #id, onDelete: KeyAction.setNull)();

  /// Sequential bill number shown to the customer (the receipt number).
  IntColumn get number => integer().unique()();

  /// What the customer pays: service lines − discount + government fees.
  // ignore: recursive_getters
  IntColumn get totalPaise => integer().check(totalPaise.isBiggerThanValue(0))();

  /// The centre's own charges before discount (revenue) (v8).
  IntColumn get servicePaise => integer().withDefault(const Constant(0))();
  IntColumn get discountPaise => integer().withDefault(const Constant(0))();

  /// Government fees collected on behalf of the department: passed on, not
  /// revenue (v8).
  IntColumn get govtFeePaise => integer().withDefault(const Constant(0))();

  /// Whether the split above (and bill_lines) has been filled in. Bills from
  /// before v8 are split once customer data is unlocked.
  BoolColumn get splitKnown => boolean().withDefault(const Constant(false))();
  DateTimeColumn get billedOn => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Money received against a bill. Amounts are in paise.
@DataClassName('PaymentRow')
@TableIndex(name: 'customer_payments_bill', columns: {#billId})
@TableIndex(name: 'customer_payments_received', columns: {#receivedAt})
class CustomerPayments extends Table with _Sealed {
  TextColumn get customerId => text().nullable().references(CustomerRecords, #id, onDelete: KeyAction.setNull)();
  TextColumn get billId => text().references(CustomerBills, #id, onDelete: KeyAction.cascade)();
  // ignore: recursive_getters
  IntColumn get amountPaise => integer().check(amountPaise.isBiggerThanValue(0))();

  /// PaymentMethod.name.
  TextColumn get method => text()();
  DateTimeColumn get receivedAt => dateTime()();
}

/// The lines of a bill, numbers only (v8): which service, how many, at what
/// price. Descriptions stay in the bill's sealed payload; these let reports
/// run without decrypting anything.
@DataClassName('BillLineRow')
@TableIndex(name: 'bill_lines_bill', columns: {#billId})
class BillLines extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get billId => text().references(CustomerBills, #id, onDelete: KeyAction.cascade)();

  /// service_catalog id, or null for a free-text line.
  TextColumn get serviceId => text().nullable()();

  /// BillLineKind.name: service (revenue) or govtFee (pass-through).
  TextColumn get kind => text()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  IntColumn get unitPaise => integer()();
  IntColumn get amountPaise => integer()();
}

/// Money spent or moved out (v8). No customer data, so plain.
@DataClassName('ExpenseRow')
@TableIndex(name: 'expenses_spent', columns: {#spentOn})
class Expenses extends Table {
  TextColumn get id => text()();
  DateTimeColumn get spentOn => dateTime()();
  // ignore: recursive_getters
  IntColumn get amountPaise => integer().check(amountPaise.isBiggerThanValue(0))();

  /// PaymentMethod.name the money left by (cash drawer, UPI, bank…).
  TextColumn get method => text()();

  /// ExpenseCategory.name.
  TextColumn get category => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  /// Wallet top-ups and bank deposits (v9): the account the money went into.
  TextColumn get toAccountId => text().nullable().references(WalletAccounts, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One cashbook day (v8): the opening cash and, once counted, the closing
/// cash in the drawer.
@DataClassName('CashbookDayRow')
class CashbookDays extends Table {
  /// yyyy-mm-dd.
  TextColumn get day => text()();
  IntColumn get openingPaise => integer()();
  IntColumn get countedClosingPaise => integer().nullable()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {day};
}

/// Timestamped notes about a customer.
@DataClassName('NoteRow')
@TableIndex(name: 'customer_notes_customer', columns: {#customerId})
class CustomerNotes extends Table with _Sealed {
  TextColumn get customerId => text().references(CustomerRecords, #id, onDelete: KeyAction.cascade)();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Files kept for a customer. The file itself is stored encrypted in the
/// app's `customer_files` folder under the row id.
@DataClassName('CustomerFileRow')
@TableIndex(name: 'customer_files_customer', columns: {#customerId})
class CustomerFiles extends Table with _Sealed {
  TextColumn get customerId => text().references(CustomerRecords, #id, onDelete: KeyAction.cascade)();

  /// CustomerFileKind.name (image, pdf, other) — for icons without decrypting.
  TextColumn get kind => text()();
  IntColumn get sizeBytes => integer()();
  DateTimeColumn get addedAt => dateTime()();

  /// Deleted by cleanup after this time, when set.
  DateTimeColumn get expiresAt => dateTime().nullable()();
}

/// Customer history: what was done for the customer, and when.
@DataClassName('CustomerEventRow')
@TableIndex(name: 'customer_events_customer', columns: {#customerId, #at})
class CustomerEvents extends Table with _Sealed {
  TextColumn get customerId => text().references(CustomerRecords, #id, onDelete: KeyAction.cascade)();

  /// CustomerEventKind.name.
  TextColumn get kind => text()();
  DateTimeColumn get at => dateTime()();
}

/// Who did what to customer data, for the access log in Security & Privacy.
/// Holds no customer details (no names, no text typed by the operator), so it
/// stays readable after the data key is destroyed.
@DataClassName('AccessLogRow')
@TableIndex(name: 'access_log_at', columns: {#at})
class AccessLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();

  /// AccessAction.name.
  TextColumn get action => text()();

  /// Counts and outcomes only, e.g. "3 applications, 1 bill".
  TextColumn get detail => text().withDefault(const Constant(''))();
}
