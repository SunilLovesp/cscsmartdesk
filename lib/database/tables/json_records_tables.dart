import 'package:drift/drift.dart';

/// Saved ID card layouts (JSON payload, see CardLayout).
@DataClassName('CardLayoutRow')
class CardLayouts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get payload => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Printer calibrations keyed by "media:printer" (JSON payload, see
/// PrintCalibration).
@DataClassName('PrintCalibrationRow')
class PrintCalibrations extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Customer profiles, encrypted (AES-256-GCM, see DataCipher). Only
/// timestamps and the temporary flag are in plain text, so expired records
/// can be deleted without decrypting anything.
@DataClassName('CustomerRecordRow')
class CustomerRecords extends Table {
  TextColumn get id => text()();
  BlobColumn get nonce => blob()();
  BlobColumn get cipherText => blob()();
  BoolColumn get temporary => boolean().withDefault(const Constant(false))();
  DateTimeColumn get expiresAt => dateTime().nullable()();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  /// When the customer was added (v5). Plain so "new customers today" can be
  /// counted while customer data is locked. Rows from v4 are backfilled.
  DateTimeColumn get createdAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Form-fill templates (no customer data; plain JSON).
@DataClassName('FormTemplateRow')
class FormTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get payload => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
