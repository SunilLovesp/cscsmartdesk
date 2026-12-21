import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../domain/transliterator.dart';

/// Hindi spellings the operator picked for typed words, offered first next
/// time. Kept on this computer only.
class HindiWordsRepository {
  HindiWordsRepository(this._db);
  final AppDatabase _db;

  Stream<Map<String, String>> watchAll() =>
      _db.select(_db.hindiWords).watch().map((rows) => {for (final r in rows) r.latin: r.hindi});

  Future<void> learn(String latin, String hindi) async {
    final key = latin.toLowerCase().trim();
    if (!isLatinWord(key) || hindi.trim().isEmpty) return;
    await _db.customUpdate(
      'INSERT INTO hindi_words (latin, hindi, uses, updated_at) VALUES (?1, ?2, 1, ?3) '
      'ON CONFLICT(latin) DO UPDATE SET hindi = excluded.hindi, uses = uses + 1, updated_at = excluded.updated_at',
      variables: [Variable.withString(key), Variable.withString(hindi.trim()), Variable.withDateTime(DateTime.now())],
      updates: {_db.hindiWords},
      updateKind: UpdateKind.insert,
    );
  }

  Future<void> forget(String latin) => (_db.delete(_db.hindiWords)..where((t) => t.latin.equals(latin))).go();

  Future<void> forgetAll() => _db.delete(_db.hindiWords).go();
}

final hindiWordsRepositoryProvider = Provider<HindiWordsRepository>(
  (ref) => HindiWordsRepository(ref.watch(appDatabaseProvider)),
);

final learnedHindiProvider = StreamProvider<Map<String, String>>(
  (ref) => ref.watch(hindiWordsRepositoryProvider).watchAll(),
);
