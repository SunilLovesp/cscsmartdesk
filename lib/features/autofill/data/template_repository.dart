import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../domain/form_template.dart';

List<FormTemplatesCompanion> templateSeedRows() => [for (final t in starterTemplates()) TemplateRepository.toRow(t)];

class TemplateRepository {
  TemplateRepository(this._db);
  final AppDatabase _db;

  Stream<List<FormTemplate>> watchAll() => (_db.select(_db.formTemplates)..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .watch()
      .map((rows) => [for (final r in rows) FormTemplate.fromJson(jsonDecode(r.payload) as Map<String, dynamic>)]);

  Future<void> save(FormTemplate t) => _db.into(_db.formTemplates).insertOnConflictUpdate(toRow(t));

  Future<void> delete(String id) => (_db.delete(_db.formTemplates)..where((t) => t.id.equals(id))).go();

  static FormTemplatesCompanion toRow(FormTemplate t) =>
      FormTemplatesCompanion.insert(id: t.id, name: t.name, payload: jsonEncode(t.toJson()), updatedAt: DateTime.now());
}

final templateRepositoryProvider = Provider((ref) => TemplateRepository(ref.watch(appDatabaseProvider)));
final templatesProvider = StreamProvider<List<FormTemplate>>((ref) => ref.watch(templateRepositoryProvider).watchAll());
