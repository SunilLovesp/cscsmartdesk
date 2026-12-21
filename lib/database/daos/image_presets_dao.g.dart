// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'image_presets_dao.dart';

// ignore_for_file: type=lint
mixin _$ImagePresetsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ImagePresetsTable get imagePresets => attachedDatabase.imagePresets;
  ImagePresetsDaoManager get managers => ImagePresetsDaoManager(this);
}

class ImagePresetsDaoManager {
  final _$ImagePresetsDaoMixin _db;
  ImagePresetsDaoManager(this._db);
  $$ImagePresetsTableTableManager get imagePresets =>
      $$ImagePresetsTableTableManager(_db.attachedDatabase, _db.imagePresets);
}
