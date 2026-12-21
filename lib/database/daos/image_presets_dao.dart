import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/image_presets_table.dart';

part 'image_presets_dao.g.dart';

@DriftAccessor(tables: [ImagePresets])
class ImagePresetsDao extends DatabaseAccessor<AppDatabase> with _$ImagePresetsDaoMixin {
  ImagePresetsDao(super.attachedDatabase);

  Stream<List<ImagePresetRow>> watchAll() =>
      (select(imagePresets)..orderBy([
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.portal),
            (t) => OrderingTerm.asc(t.name),
          ]))
          .watch();

  Future<List<ImagePresetRow>> getAll() => select(imagePresets).get();

  Future<void> upsert(ImagePresetsCompanion row) => into(imagePresets).insertOnConflictUpdate(row);

  Future<void> upsertAll(List<ImagePresetsCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(imagePresets, rows));

  Future<int> deleteById(String id) => (delete(imagePresets)..where((t) => t.id.equals(id))).go();
}
