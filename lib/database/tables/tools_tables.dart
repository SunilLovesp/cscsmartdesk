import 'package:drift/drift.dart';

// Productivity tools (v9).

/// Saved text for quick copying: remarks, addresses, templates with
/// {placeholders}, Hindi phrases. The operator's own text: customer details
/// are filled in at copy time from the (encrypted) profile, never stored
/// here.
@DataClassName('SnippetRow')
class Snippets extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get body => text()();

  /// SnippetCategory.name.
  TextColumn get category => text()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  IntColumn get useCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get builtIn => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Hindi spellings the operator chose for a typed word, so the typing
/// assistant offers them first next time.
@DataClassName('HindiWordRow')
class HindiWords extends Table {
  /// Lower-case Latin spelling as typed.
  TextColumn get latin => text()();
  TextColumn get hindi => text()();
  IntColumn get uses => integer().withDefault(const Constant(1))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {latin};
}

/// Backups made and restored (v11). Paths, sizes and counts only.
@DataClassName('BackupHistoryRow')
class BackupHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get at => dateTime()();

  /// backup or restore.
  TextColumn get action => text()();

  /// BackupDestination.name: thisComputer, folder, cloud.
  TextColumn get destination => text()();
  BoolColumn get automatic => boolean().withDefault(const Constant(false))();
  TextColumn get path => text().withDefault(const Constant(''))();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  BoolColumn get ok => boolean()();

  /// Error, or a short summary such as "12 customers, 40 bills".
  TextColumn get message => text().withDefault(const Constant(''))();
}
