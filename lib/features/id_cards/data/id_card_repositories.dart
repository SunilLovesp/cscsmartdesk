import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../domain/card_layout.dart';
import '../domain/print_calibration.dart';

final _log = Logger('IdCardRepositories');

/// Saved, reusable card layouts.
class CardLayoutsRepository {
  CardLayoutsRepository(this._db);
  final AppDatabase _db;

  Stream<List<CardLayout>> watchAll() => (_db.select(_db.cardLayouts)..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .watch()
      .map((rows) => [for (final r in rows) ?_decode(r.payload, CardLayout.fromJson)]);

  Future<void> save(CardLayout layout) => _db
      .into(_db.cardLayouts)
      .insertOnConflictUpdate(
        CardLayoutsCompanion.insert(
          id: layout.id,
          name: layout.name,
          payload: jsonEncode(layout.toJson()),
          updatedAt: DateTime.now(),
        ),
      );

  Future<void> delete(String id) => (_db.delete(_db.cardLayouts)..where((t) => t.id.equals(id))).go();
}

/// Printer calibrations, one per printer and medium.
class CalibrationRepository {
  CalibrationRepository(this._db);
  final AppDatabase _db;

  Stream<List<PrintCalibration>> watchAll() => _db
      .select(_db.printCalibrations)
      .watch()
      .map((rows) => [for (final r in rows) ?_decode(r.payload, PrintCalibration.fromJson)]);

  Future<void> save(PrintCalibration c) => _db
      .into(_db.printCalibrations)
      .insertOnConflictUpdate(
        PrintCalibrationsCompanion.insert(id: c.key, payload: jsonEncode(c.toJson()), updatedAt: DateTime.now()),
      );

  Future<void> delete(PrintCalibration c) => (_db.delete(_db.printCalibrations)..where((t) => t.id.equals(c.key))).go();
}

T? _decode<T>(String payload, T Function(Map<String, dynamic>) fromJson) {
  try {
    return fromJson(jsonDecode(payload) as Map<String, dynamic>);
  } catch (e) {
    _log.warning('Skipping unreadable record', e);
    return null;
  }
}

final cardLayoutsRepositoryProvider = Provider((ref) => CardLayoutsRepository(ref.watch(appDatabaseProvider)));
final calibrationRepositoryProvider = Provider((ref) => CalibrationRepository(ref.watch(appDatabaseProvider)));

final cardLayoutsProvider = StreamProvider<List<CardLayout>>(
  (ref) => ref.watch(cardLayoutsRepositoryProvider).watchAll(),
);
final calibrationsProvider = StreamProvider<List<PrintCalibration>>(
  (ref) => ref.watch(calibrationRepositoryProvider).watchAll(),
);

/// The calibration for [printerName] on [media], falling back to the
/// "any printer" profile, then to no correction.
PrintCalibration calibrationFor(List<PrintCalibration> all, String? printerName, CalibrationMedia media) =>
    all.where((c) => c.key == PrintCalibration.keyFor(printerName, media)).firstOrNull ??
    all.where((c) => c.key == PrintCalibration.keyFor(null, media)).firstOrNull ??
    PrintCalibration(printerName: printerName, media: media);
