import 'package:drift/drift.dart';

/// Government and service portals for the launcher (v7). No customer data.
@DataClassName('PortalRow')
class Portals extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// https:// (or http://) address opened in the default browser.
  TextColumn get url => text()();

  /// PortalCategory.name.
  TextColumn get category => text()();

  /// PortalIcon.name; empty for the category's icon.
  TextColumn get icon => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  IntColumn get openCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();

  /// When someone confirmed the link is the official site, and how.
  DateTimeColumn get lastVerifiedOn => dateTime().nullable()();
  TextColumn get verifiedNote => text().withDefault(const Constant(''))();

  /// Shipped with the app (can still be edited or deleted).
  BoolColumn get builtIn => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
