import 'package:drift/drift.dart';

import 'portal_tables.dart';

// Wallet reconciliation (v9). Amounts, kinds and dates only: no customer
// details. Balances are the centre's own records; nothing here is read from
// a portal or bank.

/// An account whose balance the centre tracks: a portal wallet, the bank,
/// the cash drawer, UPI.
@DataClassName('WalletAccountRow')
class WalletAccounts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// WalletKind.name.
  TextColumn get kind => text()();

  /// PaymentMethod names, comma-separated (v10; v9 had one `linked_method`):
  /// billing payments received and expenses paid these ways count in this
  /// account automatically, e.g. "bank,upi" when UPI lands in the bank. Each
  /// mode belongs to at most one active account (checked when saving).
  TextColumn get linkedMethods => text().withDefault(const Constant(''))();

  /// Portal opened to check the balance (never read automatically).
  TextColumn get portalId => text().nullable().references(Portals, #id, onDelete: KeyAction.setNull)();
  IntColumn get openingPaise => integer().withDefault(const Constant(0))();

  /// Movements from this instant on count towards the balance.
  DateTimeColumn get openedOn => dateTime()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get builtIn => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Deposits, withdrawals, transfers and reconciliation adjustments entered
/// in the wallet module.
@DataClassName('WalletEntryRow')
@TableIndex(name: 'wallet_entries_account', columns: {#accountId, #at})
@TableIndex(name: 'wallet_entries_to', columns: {#toAccountId, #at})
class WalletEntries extends Table {
  TextColumn get id => text()();
  @ReferenceName('entries')
  TextColumn get accountId => text().references(WalletAccounts, #id, onDelete: KeyAction.cascade)();

  /// Transfers only: the receiving account.
  @ReferenceName('incomingTransfers')
  TextColumn get toAccountId => text().nullable().references(WalletAccounts, #id, onDelete: KeyAction.cascade)();

  /// WalletEntryKind.name: deposit, withdrawal, transfer, adjustment.
  TextColumn get kind => text()();

  /// WalletPurpose.name.
  TextColumn get purpose => text().withDefault(const Constant('other'))();

  /// Positive, except adjustments, which carry their sign.
  // ignore: recursive_getters
  IntColumn get amountPaise => integer().check(amountPaise.equals(0).not())();
  DateTimeColumn get at => dateTime()();

  /// Transaction id / UTR from the portal or bank.
  TextColumn get reference => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A manual reconciliation: the balance the operator saw on the portal,
/// statement or in the drawer, against the balance in the records.
@DataClassName('WalletCheckRow')
@TableIndex(name: 'wallet_checks_account', columns: {#accountId, #at})
class WalletChecks extends Table {
  TextColumn get id => text()();
  TextColumn get accountId => text().references(WalletAccounts, #id, onDelete: KeyAction.cascade)();

  /// The moment the actual balance refers to.
  DateTimeColumn get at => dateTime()();
  IntColumn get bookPaise => integer()();
  IntColumn get actualPaise => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// The adjustment entry posted to make the records match, if any.
  TextColumn get adjustmentId => text().nullable().references(WalletEntries, #id, onDelete: KeyAction.setNull)();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
