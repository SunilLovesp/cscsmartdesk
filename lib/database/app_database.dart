import 'package:drift/drift.dart';

import 'app_database.steps.dart';
import 'daos/documents_dao.dart';
import 'daos/image_presets_dao.dart';
import 'tables/browser_tables.dart';
import 'tables/crm_tables.dart';
import 'tables/documents_table.dart';
import 'tables/image_presets_table.dart';
import 'tables/json_records_tables.dart';
import 'tables/portal_tables.dart';
import 'tables/tools_tables.dart';
import 'tables/wallet_tables.dart';

part 'app_database.g.dart';

/// The single local SQLite database.
///
/// When changing tables: bump [schemaVersion], add a step to [migration], and
/// run `dart run drift_dev make-migrations` to snapshot the schema.
@DriftDatabase(
  tables: [
    Documents,
    ImagePresets,
    CardLayouts,
    PrintCalibrations,
    CustomerRecords,
    FormTemplates,
    CustomerApplications,
    CustomerBills,
    CustomerPayments,
    CustomerNotes,
    CustomerFiles,
    CustomerEvents,
    AccessLog,
    CustomerReminders,
    Portals,
    ServiceCatalog,
    BillLines,
    Expenses,
    CashbookDays,
    WalletAccounts,
    WalletEntries,
    WalletChecks,
    Snippets,
    HindiWords,
    BackupHistory,
    DocumentVersions,
    BrowserSessionTabs,
    BrowserBookmarks,
    BrowserHistory,
    BrowserDownloads,
  ],
  daos: [DocumentsDao, ImagePresetsDao],
)
class AppDatabase extends _$AppDatabase {
  /// [presetSeeds] are inserted once, when the presets table is created
  /// (new install or upgrade from v1). Supplied by the composition root so
  /// the database layer does not depend on feature code.
  AppDatabase(
    super.executor, [
    this.presetSeeds = const [],
    this.templateSeeds = const [],
    this.catalogSeeds = const [],
    this.portalSeeds = const [],
    this.portalLinks = const [],
    this.walletSeeds = const [],
    this.snippetSeeds = const [],
  ]);

  final List<ImagePresetsCompanion> presetSeeds;
  final List<FormTemplatesCompanion> templateSeeds;
  final List<ServiceCatalogCompanion> catalogSeeds;
  final List<PortalsCompanion> portalSeeds;

  /// v7 upgrade: (catalogue id, portal id, portal name, v6 portal name).
  final List<(String, String?, String, String)> portalLinks;

  /// Starter accounts (v9), each with the portal to link when it exists.
  final List<(WalletAccountsCompanion, String?)> walletSeeds;
  final List<SnippetsCompanion> snippetSeeds;

  static const currentSchemaVersion = 15;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seedPresets();
      await _seedTemplates();
      await seedPortals();
      await _seedCatalog();
      await _seedWallets();
      await _seedSnippets();
    },
    onUpgrade: (m, from, to) async {
      // Foreign keys stay off while tables are rebuilt.
      await customStatement('PRAGMA foreign_keys = OFF');
      if (from < 4) {
        // Versions 1–3 predate schema snapshots. These steps create tables
        // with today's definitions, so they also cover the v5 changes.
        if (from < 2) {
          await m.createTable(imagePresets);
          await _seedPresets();
        }
        if (from < 3) {
          await m.createTable(cardLayouts);
          await m.createTable(printCalibrations);
        }
        await m.createTable(customerRecords);
        await m.createTable(formTemplates);
        await _seedTemplates();
        // The documents table dates from v1: give it the v12 filing columns.
        for (final GeneratedColumn<Object> c in [
          documents.customerId,
          documents.serviceId,
          documents.docType,
          documents.contentHash,
          documents.expiresOn,
          documents.lastOpenedAt,
          documents.note,
          documents.version,
        ]) {
          await m.addColumn(documents, c);
        }
        await _createCrmTables(m);
        await seedPortals();
        await _seedCatalog();
        await _seedWallets();
        await _seedSnippets();
      } else {
        // From v4 on, every step is checked against the snapshots in
        // drift_schemas/ by test/drift/.
        await m.runMigrationSteps(
          from: from,
          to: to,
          steps: migrationSteps(
            from4To5: (m, schema) async {
              await m.addColumn(schema.customerRecords, schema.customerRecords.createdAt);
              await customStatement('UPDATE customer_records SET created_at = updated_at WHERE created_at IS NULL');
              await m.createTable(schema.customerApplications);
              await m.createTable(schema.customerBills);
              await m.createTable(schema.customerPayments);
              await m.createTable(schema.customerNotes);
              await m.createTable(schema.customerFiles);
              await m.createTable(schema.customerEvents);
              await m.createTable(schema.accessLog);
              for (final index in [
                schema.customerApplicationsCustomer,
                schema.customerApplicationsStatus,
                schema.customerBillsCustomer,
                schema.customerPaymentsBill,
                schema.customerNotesCustomer,
                schema.customerFilesCustomer,
                schema.customerEventsCustomer,
                schema.accessLogAt,
              ]) {
                await m.createIndex(index);
              }
            },
            from5To6: (m, schema) async {
              // Follow-up dates become reminders (open applications only).
              await m.createTable(schema.customerReminders);
              await m.createIndex(schema.customerRemindersDue);
              await m.createIndex(schema.customerRemindersCustomer);
              await customStatement(
                'INSERT INTO customer_reminders (id, customer_id, application_id, due_at, created_at) '
                "SELECT 'fu-' || id, customer_id, id, follow_up_on, updated_at FROM customer_applications "
                "WHERE follow_up_on IS NOT NULL AND status IN ('draft', 'submitted', 'inProcess', 'actionNeeded')",
              );
              // Rebuild the table: new columns, follow_up_on dropped.
              await m.alterTable(
                TableMigration(
                  schema.customerApplications,
                  newColumns: [
                    schema.customerApplications.expectedOn,
                    schema.customerApplications.closedOn,
                    schema.customerApplications.serviceChargePaise,
                    schema.customerApplications.governmentFeePaise,
                  ],
                ),
              );
              await m.createIndex(schema.customerApplicationsExpected);
              // v5 statuses → v6 statuses.
              for (final (from, to) in const [
                ('inProcess', 'underReview'),
                ('actionNeeded', 'pending'),
                ('completed', 'approved'),
              ]) {
                await customStatement('UPDATE customer_applications SET status = ? WHERE status = ?', [to, from]);
              }
              await customStatement(
                'UPDATE customer_applications SET closed_on = updated_at '
                "WHERE status IN ('approved', 'delivered', 'rejected', 'cancelled')",
              );
              // Seeded in the v7 step, once the catalogue has all its columns.
              await m.createTable(schema.serviceCatalog);
            },
            from6To7: (m, schema) async {
              await m.createTable(schema.portals);
              final c = schema.serviceCatalog;
              for (final column in [
                c.portalId,
                c.requiredDocuments,
                c.eligibility,
                c.instructions,
                c.feeNotes,
                c.officialUrl,
                c.sourceUrl,
                c.lastVerifiedOn,
              ]) {
                await m.addColumn(c, column);
              }
              // Starter rows are linked to portals after the last step, once
              // the portals are seeded (see below).
            },
            from7To8: (m, schema) async {
              // Bills and payments: customer optional (walk-ins, deleted
              // customers keep their accounts), revenue/fee split.
              await m.alterTable(
                TableMigration(
                  schema.customerBills,
                  newColumns: [
                    schema.customerBills.servicePaise,
                    schema.customerBills.discountPaise,
                    schema.customerBills.govtFeePaise,
                    schema.customerBills.splitKnown,
                  ],
                ),
              );
              // Until the sealed items are read, count everything as service.
              await customStatement('UPDATE customer_bills SET service_paise = total_paise WHERE split_known = 0');
              // alterTable recreates the tables' existing indexes itself.
              await m.alterTable(TableMigration(schema.customerPayments));
              await m.createIndex(schema.customerPaymentsReceived);
              await m.createTable(schema.billLines);
              await m.createIndex(schema.billLinesBill);
              await m.createTable(schema.expenses);
              await m.createIndex(schema.expensesSpent);
              await m.createTable(schema.cashbookDays);
              await m.addColumn(schema.serviceCatalog, schema.serviceCatalog.serviceKind);
              await m.addColumn(schema.serviceCatalog, schema.serviceCatalog.unit);
            },
            from8To9: (m, schema) async {
              // Wallet reconciliation and productivity tools.
              await m.createTable(schema.walletAccounts);
              await m.createIndex(schema.walletAccountsMethod);
              await m.createTable(schema.walletEntries);
              await m.createIndex(schema.walletEntriesAccount);
              await m.createIndex(schema.walletEntriesTo);
              await m.createTable(schema.walletChecks);
              await m.createIndex(schema.walletChecksAccount);
              await m.addColumn(schema.expenses, schema.expenses.toAccountId);
              await m.createTable(schema.snippets);
              await m.createTable(schema.hindiWords);
            },
            from9To10: (m, schema) async {
              // One account may take several payment modes: linked_method
              // becomes the comma-separated linked_methods. The unique index
              // goes first (alterTable would recreate it on the old column).
              await customStatement('DROP INDEX IF EXISTS wallet_accounts_method');
              final w = schema.walletAccounts;
              await m.alterTable(
                TableMigration(
                  w,
                  columnTransformer: {w.linkedMethods: const CustomExpression<String>("COALESCE(linked_method, '')")},
                  newColumns: [w.linkedMethods],
                ),
              );
              // UPI payments land in the bank account: the starter Bank
              // account takes UPI too, unless the operator changed either.
              await customStatement(
                "UPDATE wallet_accounts SET linked_methods = 'bank,upi' WHERE id = 'wallet-bank' "
                "AND linked_methods = 'bank' AND archived = 0 AND EXISTS "
                "(SELECT 1 FROM wallet_accounts WHERE id = 'wallet-upi' AND linked_methods = 'upi')",
              );
              await customStatement(
                "UPDATE wallet_accounts SET linked_methods = '' WHERE id = 'wallet-upi' AND linked_methods = 'upi' "
                "AND (SELECT linked_methods FROM wallet_accounts WHERE id = 'wallet-bank') = 'bank,upi'",
              );
            },
            from10To11: (m, schema) async {
              await m.createTable(schema.backupHistory);
            },
            from11To12: (m, schema) async {
              // Document organiser: filing, duplicates, expiry, versions.
              final d = schema.documents;
              for (final c in [
                d.customerId,
                d.serviceId,
                d.docType,
                d.contentHash,
                d.expiresOn,
                d.lastOpenedAt,
                d.note,
                d.version,
              ]) {
                await m.addColumn(d, c);
              }
              await m.createIndex(schema.documentsCustomer);
              await m.createIndex(schema.documentsHash);
              await m.createIndex(schema.documentsExpires);
              await m.createTable(schema.documentVersions);
              await m.createIndex(schema.documentVersionsDocument);
            },
            from12To13: (m, schema) async {
              // Smart Browser: tabs restored at the next start.
              await m.createTable(schema.browserSessionTabs);
            },
            from13To14: (m, schema) async {
              // Smart Browser: bookmarks and history.
              await m.createTable(schema.browserBookmarks);
              await m.createTable(schema.browserHistory);
              await m.createIndex(schema.browserHistoryVisited);
              await m.createIndex(schema.browserHistoryUrl);
            },
            from14To15: (m, schema) async {
              // Smart Browser: downloads list.
              await m.createTable(schema.browserDownloads);
              await m.createIndex(schema.browserDownloadsStarted);
            },
          ),
        );
        // Seed rows always have the newest shape, so they go in after the
        // last step (and only when upgrading to the current version; tests
        // also migrate to intermediate versions).
        if (to == schemaVersion) {
          await seedPortals();
          await _seedCatalog();
          // v6 → v7: link starter services still carrying their v6 portal
          // name to the portal records. Idempotent.
          if (from < 7) {
            for (final (id, portalId, portalName, v6Portal) in portalLinks) {
              await customStatement(
                'UPDATE service_catalog SET portal_id = ?, portal = ? WHERE id = ? AND portal = ?',
                [portalId, portalName, id, v6Portal],
              );
            }
          }
          // Starter accounts and snippets come once, with the version that
          // introduced them; deleting one must not bring it back later.
          if (from < 9) {
            await _seedWallets();
            await _seedSnippets();
          }
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      if (details.hadUpgrade) {
        // A migration must never leave dangling references behind.
        final broken = await customSelect('PRAGMA foreign_key_check').get();
        if (broken.isNotEmpty) throw StateError('Foreign key check failed after upgrade: ${broken.length} rows');
      }
    },
  );

  Future<void> _createCrmTables(Migrator m) async {
    for (final TableInfo<Table, Object?> table in [
      customerApplications,
      customerBills,
      customerPayments,
      customerNotes,
      customerFiles,
      customerEvents,
      accessLog,
      customerReminders,
      portals,
      serviceCatalog,
      billLines,
      expenses,
      cashbookDays,
      walletAccounts,
      walletEntries,
      walletChecks,
      snippets,
      hindiWords,
      backupHistory,
      documentVersions,
    ]) {
      await m.create(table);
    }
    for (final index in [
      customerApplicationsCustomer,
      customerApplicationsStatus,
      customerBillsCustomer,
      customerPaymentsBill,
      customerNotesCustomer,
      customerFilesCustomer,
      customerEventsCustomer,
      accessLogAt,
      customerApplicationsExpected,
      customerRemindersDue,
      customerRemindersCustomer,
      customerPaymentsReceived,
      billLinesBill,
      expensesSpent,
      walletEntriesAccount,
      walletEntriesTo,
      walletChecksAccount,
      documentsCustomer,
      documentsHash,
      documentsExpires,
      documentVersionsDocument,
    ]) {
      await m.createIndex(index);
    }
  }

  /// Inserts starter portals that are missing (also "restore starter
  /// portals"). Existing rows, edited or not, are left alone.
  Future<void> seedPortals() async {
    if (portalSeeds.isEmpty) return;
    await batch((b) => b.insertAll(portals, portalSeeds, mode: InsertMode.insertOrIgnore));
  }

  Future<void> _seedCatalog() async {
    if (catalogSeeds.isEmpty) return;
    await batch((b) => b.insertAll(serviceCatalog, catalogSeeds, mode: InsertMode.insertOrIgnore));
  }

  Future<void> _seedWallets() async {
    if (walletSeeds.isEmpty) return;
    await batch(
      (b) => b.insertAll(walletAccounts, [for (final (row, _) in walletSeeds) row], mode: InsertMode.insertOrIgnore),
    );
    for (final (row, portalId) in walletSeeds) {
      if (portalId == null) continue;
      await customStatement(
        'UPDATE wallet_accounts SET portal_id = ?1 WHERE id = ?2 AND portal_id IS NULL '
        'AND EXISTS (SELECT 1 FROM portals WHERE id = ?1)',
        [portalId, row.id.value],
      );
    }
  }

  Future<void> _seedSnippets() async {
    if (snippetSeeds.isEmpty) return;
    await batch((b) => b.insertAll(snippets, snippetSeeds, mode: InsertMode.insertOrIgnore));
  }

  Future<void> _seedPresets() async {
    if (presetSeeds.isEmpty) return;
    await batch((b) => b.insertAll(imagePresets, presetSeeds, mode: InsertMode.insertOrIgnore));
  }

  Future<void> _seedTemplates() async {
    if (templateSeeds.isEmpty) return;
    await batch((b) => b.insertAll(formTemplates, templateSeeds, mode: InsertMode.insertOrIgnore));
  }
}
