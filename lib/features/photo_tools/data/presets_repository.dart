import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../../../database/daos/image_presets_dao.dart';
import '../domain/image_preset.dart';
import 'default_presets.dart';

/// Rows for the built-in presets, in display order.
List<ImagePresetsCompanion> presetSeedRows() => [
  for (final (i, p) in defaultPresets().indexed) PresetsRepository.toRow(p, sortOrder: i),
];

class PresetImportResult {
  const PresetImportResult(this.imported, this.skipped);
  final int imported;
  final int skipped;
}

/// Reads and writes portal presets. Export/import lets one administrator
/// verify presets and share them with other counters as a JSON file.
class PresetsRepository {
  PresetsRepository(this._dao);

  final ImagePresetsDao _dao;
  static final _log = Logger('PresetsRepository');
  static const exportFormat = 'cscsmartdesk.presets';
  static const exportVersion = 1;

  Stream<List<ImagePreset>> watchAll() => _dao.watchAll().map((rows) => [for (final r in rows) ?_fromRow(r)]);

  Future<void> save(ImagePreset preset) async {
    final existing = (await _dao.getAll()).where((r) => r.id == preset.id).firstOrNull;
    await _dao.upsert(toRow(preset, sortOrder: existing?.sortOrder ?? 1000));
  }

  Future<void> delete(String id) => _dao.deleteById(id);

  /// Re-adds built-in presets that were deleted. Edited presets are kept.
  Future<int> restoreMissingBuiltIns() async {
    final existing = {for (final r in await _dao.getAll()) r.id};
    final missing = presetSeedRows().where((r) => !existing.contains(r.id.value)).toList();
    await _dao.upsertAll(missing);
    return missing.length;
  }

  /// The shipped version of a built-in preset, for "reset to default".
  ImagePreset? builtInDefault(String id) => defaultPresets().where((p) => p.id == id).firstOrNull;

  String exportJson(List<ImagePreset> presets) => const JsonEncoder.withIndent('  ').convert({
    'format': exportFormat,
    'version': exportVersion,
    'exportedAt': DateTime.now().toUtc().toIso8601String(),
    'presets': [for (final p in presets) p.toJson()],
  });

  /// Adds or replaces presets by id. Invalid entries are skipped, not fatal.
  Future<PresetImportResult> importJson(String json) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException catch (e) {
      throw AppException('This is not a valid presets file', cause: e);
    }
    if (decoded is! Map<String, dynamic> || decoded['format'] != exportFormat || decoded['presets'] is! List) {
      throw const AppException('This is not a CSC SmartDesk presets file');
    }
    final presets = <ImagePreset>[];
    var skipped = 0;
    for (final entry in decoded['presets'] as List) {
      try {
        presets.add(ImagePreset.fromJson(entry as Map<String, dynamic>));
      } catch (e) {
        skipped++;
        _log.warning('Skipping invalid preset in import', e);
      }
    }
    for (final p in presets) {
      await save(p);
    }
    return PresetImportResult(presets.length, skipped);
  }

  static ImagePresetsCompanion toRow(ImagePreset p, {int sortOrder = 1000}) => ImagePresetsCompanion.insert(
    id: p.id,
    portal: p.portal,
    name: p.name,
    payload: jsonEncode(p.toJson()),
    builtIn: Value(p.builtIn),
    sortOrder: Value(sortOrder),
    updatedAt: DateTime.now(),
  );

  static ImagePreset? _fromRow(ImagePresetRow row) {
    try {
      return ImagePreset.fromJson(jsonDecode(row.payload) as Map<String, dynamic>);
    } catch (e) {
      _log.warning('Unreadable preset ${row.id}', e);
      return null;
    }
  }
}

final presetsRepositoryProvider = Provider<PresetsRepository>(
  (ref) => PresetsRepository(ref.watch(appDatabaseProvider).imagePresetsDao),
);

final presetsProvider = StreamProvider<List<ImagePreset>>((ref) => ref.watch(presetsRepositoryProvider).watchAll());
