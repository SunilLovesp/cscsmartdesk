import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../../customers/domain/data_guards.dart';
import '../domain/snippet.dart';
import 'snippet_seeds.dart';

class SnippetRejected extends AppException {
  const SnippetRejected(super.message);
}

/// Saved text for quick copying. Stored as typed (not encrypted), so it
/// must not hold customer details: Aadhaar numbers, passwords and OTPs are
/// refused, and customer templates use {placeholders} filled at copy time.
class SnippetRepository {
  SnippetRepository(this._db);
  final AppDatabase _db;

  static Snippet _snippet(SnippetRow r) => Snippet(
    id: r.id,
    title: r.title,
    body: r.body,
    category: SnippetCategory.parse(r.category),
    pinned: r.pinned,
    useCount: r.useCount,
    lastUsedAt: r.lastUsedAt,
    sortOrder: r.sortOrder,
    builtIn: r.builtIn,
  );

  Stream<List<Snippet>> watchAll() =>
      (_db.select(_db.snippets)..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.createdAt)]))
          .watch()
          .map((rows) => [for (final r in rows) _snippet(r)]);

  Future<String> save(Snippet s) async {
    final title = s.title.trim();
    final body = s.body.trimRight();
    if (body.trim().isEmpty) throw const SnippetRejected('Type the text to save.');
    final problem = freeTextProblem('$title\n$body');
    if (problem != null) throw SnippetRejected(problem);
    final now = DateTime.now();
    final id = s.id.isEmpty ? const Uuid().v4() : s.id;
    final existing = await (_db.select(_db.snippets)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null) {
      final max = await _db.customSelect('SELECT COALESCE(MAX(sort_order), 0) AS m FROM snippets').getSingle();
      await _db
          .into(_db.snippets)
          .insert(
            SnippetsCompanion.insert(
              id: id,
              title: title.isEmpty ? _titleFrom(body) : title,
              body: body,
              category: s.category.name,
              pinned: Value(s.pinned),
              sortOrder: Value(max.read<int>('m') + 1),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.snippets)..where((t) => t.id.equals(id))).write(
        SnippetsCompanion(
          title: Value(title.isEmpty ? _titleFrom(body) : title),
          body: Value(body),
          category: Value(s.category.name),
          pinned: Value(s.pinned),
          updatedAt: Value(now),
        ),
      );
    }
    return id;
  }

  static String _titleFrom(String body) {
    final line = body.trim().split('\n').first.trim();
    return line.length <= 40 ? line : '${line.substring(0, 39)}…';
  }

  Future<void> setPinned(String id, bool pinned) =>
      (_db.update(_db.snippets)..where((t) => t.id.equals(id))).write(SnippetsCompanion(pinned: Value(pinned)));

  Future<void> markUsed(String id) => _db.customUpdate(
    'UPDATE snippets SET use_count = use_count + 1, last_used_at = ?1 WHERE id = ?2',
    variables: [Variable.withDateTime(DateTime.now()), Variable.withString(id)],
    updates: {_db.snippets},
    updateKind: UpdateKind.update,
  );

  Future<void> delete(String id) => (_db.delete(_db.snippets)..where((t) => t.id.equals(id))).go();

  /// Puts back starter snippets that were deleted. Edited ones stay as they are.
  Future<int> restoreStarters() async {
    final before = await _count();
    await _db.batch((b) => b.insertAll(_db.snippets, snippetSeedRows(), mode: InsertMode.insertOrIgnore));
    return await _count() - before;
  }

  Future<int> _count() async =>
      (await _db.customSelect('SELECT COUNT(*) AS n FROM snippets').getSingle()).read<int>('n');
}

final snippetRepositoryProvider = Provider<SnippetRepository>(
  (ref) => SnippetRepository(ref.watch(appDatabaseProvider)),
);

final snippetsProvider = StreamProvider<List<Snippet>>((ref) => ref.watch(snippetRepositoryProvider).watchAll());
