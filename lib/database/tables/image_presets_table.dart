import 'package:drift/drift.dart';

/// Portal image presets. The preset itself is stored as JSON in [payload]
/// so new preset fields need no schema migration.
@DataClassName('ImagePresetRow')
class ImagePresets extends Table {
  TextColumn get id => text()();
  TextColumn get portal => text()();
  TextColumn get name => text()();
  TextColumn get payload => text()();
  BoolColumn get builtIn => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(1000))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
