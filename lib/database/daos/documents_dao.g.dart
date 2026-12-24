// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'documents_dao.dart';

// ignore_for_file: type=lint
mixin _$DocumentsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CustomerRecordsTable get customerRecords => attachedDatabase.customerRecords;
  $PortalsTable get portals => attachedDatabase.portals;
  $ServiceCatalogTable get serviceCatalog => attachedDatabase.serviceCatalog;
  $DocumentsTable get documents => attachedDatabase.documents;
  DocumentsDaoManager get managers => DocumentsDaoManager(this);
}

class DocumentsDaoManager {
  final _$DocumentsDaoMixin _db;
  DocumentsDaoManager(this._db);
  $$CustomerRecordsTableTableManager get customerRecords =>
      $$CustomerRecordsTableTableManager(_db.attachedDatabase, _db.customerRecords);
  $$PortalsTableTableManager get portals => $$PortalsTableTableManager(_db.attachedDatabase, _db.portals);
  $$ServiceCatalogTableTableManager get serviceCatalog =>
      $$ServiceCatalogTableTableManager(_db.attachedDatabase, _db.serviceCatalog);
  $$DocumentsTableTableManager get documents => $$DocumentsTableTableManager(_db.attachedDatabase, _db.documents);
}
