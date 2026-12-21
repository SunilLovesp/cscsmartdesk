import 'package:drift/drift.dart';

/// Files the operator has imported or scanned. The file itself lives in
/// app-managed storage; this row is the metadata.
@DataClassName('DocumentRow')
class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().withLength(min: 1, max: 255)();

  /// Path relative to the managed files folder, so the data directory can be
  /// moved or restored from backup without rewriting rows.
  TextColumn get storedPath => text()();
  TextColumn get originalPath => text().nullable()();
  TextColumn get mimeType => text()();
  IntColumn get sizeBytes => integer()();

  /// How the file entered the app: picker, drop, scanner.
  TextColumn get source => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
