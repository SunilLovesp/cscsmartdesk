import 'package:drift/drift.dart';

/// Smart Browser tabs that were open when SmartDesk last ran (v13), so they
/// come back at the next start. Web addresses and page titles only; private
/// tabs are never stored. Lives in the encrypted database.
@DataClassName('BrowserSessionTab')
class BrowserSessionTabs extends Table {
  TextColumn get id => text()();

  /// Order in the tab strip, from 0.
  IntColumn get position => integer()();
  TextColumn get url => text()();
  TextColumn get title => text().withDefault(const Constant(''))();

  /// The tab that was in front.
  BoolColumn get active => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
