import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/documents_table.dart';

part 'documents_dao.g.dart';

@DriftAccessor(tables: [Documents])
class DocumentsDao extends DatabaseAccessor<AppDatabase> with _$DocumentsDaoMixin {
  DocumentsDao(super.attachedDatabase);

  Stream<List<DocumentRow>> watchAll() => (select(documents)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();

  Future<DocumentRow?> findById(String id) => (select(documents)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertDocument(DocumentsCompanion entry) => into(documents).insert(entry);

  Future<int> deleteById(String id) => (delete(documents)..where((t) => t.id.equals(id))).go();
}
