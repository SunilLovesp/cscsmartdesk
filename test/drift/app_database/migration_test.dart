// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/applications/data/catalog_seeds.dart';
import 'package:cscsmartdesk/features/portals/data/portal_seeds.dart';
import 'package:cscsmartdesk/features/snippets/data/snippet_seeds.dart';
import 'package:cscsmartdesk/features/wallet/data/wallet_seeds.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v10.dart' as v10;
import 'generated/schema_v11.dart' as v11;
import 'generated/schema_v12.dart' as v12;
import 'generated/schema_v13.dart' as v13;
import 'generated/schema_v14.dart' as v14;
import 'generated/schema_v15.dart' as v15;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v8.dart' as v8;
import 'generated/schema_v9.dart' as v9;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // Upgrading keeps every v4 row and backfills customer_records.created_at
  // from updated_at (the encrypted payload cannot be read in SQL).
  test('migration from v4 to v5 keeps data and backfills created_at', () async {
    final blob = Uint8List.fromList([1, 2, 3, 4]);
    final oldCustomers = <v4.CustomerRecordsData>[
      v4.CustomerRecordsData(
        id: 'c1',
        nonce: blob,
        cipherText: blob,
        temporary: 0,
        updatedAt: 1766200000,
      ),
      v4.CustomerRecordsData(
        id: 'c2',
        nonce: blob,
        cipherText: blob,
        temporary: 1,
        expiresAt: 1766300000,
        lastUsedAt: 1766250000,
        updatedAt: 1766210000,
      ),
    ];
    final expectedCustomers = <v5.CustomerRecordsData>[
      v5.CustomerRecordsData(
        id: 'c1',
        nonce: blob,
        cipherText: blob,
        temporary: 0,
        updatedAt: 1766200000,
        createdAt: 1766200000,
      ),
      v5.CustomerRecordsData(
        id: 'c2',
        nonce: blob,
        cipherText: blob,
        temporary: 1,
        expiresAt: 1766300000,
        lastUsedAt: 1766250000,
        updatedAt: 1766210000,
        createdAt: 1766210000,
      ),
    ];
    const oldTemplates = <v4.FormTemplatesData>[
      v4.FormTemplatesData(
        id: 't1',
        name: 'Mine',
        payload: '{}',
        updatedAt: 1766200000,
      ),
    ];
    const expectedTemplates = <v5.FormTemplatesData>[
      v5.FormTemplatesData(
        id: 't1',
        name: 'Mine',
        payload: '{}',
        updatedAt: 1766200000,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.customerRecords, oldCustomers);
        batch.insertAll(oldDb.formTemplates, oldTemplates);
      },
      validateItems: (newDb) async {
        expect(
          await newDb.select(newDb.customerRecords).get(),
          expectedCustomers,
        );
        expect(
          await newDb.select(newDb.formTemplates).get(),
          expectedTemplates,
        );
        expect(await newDb.select(newDb.customerApplications).get(), isEmpty);
      },
    );
  });

  test(
    'after upgrading, new records link to existing customers and cascade',
    () async {
      final schema = await verifier.schemaAt(4);
      final old = v4.DatabaseAtV4(schema.newConnection());
      final blob = Uint8List.fromList([1]);
      await old
          .into(old.customerRecords)
          .insert(
            v4.CustomerRecordsData(
              id: 'c1',
              nonce: blob,
              cipherText: blob,
              temporary: 0,
              updatedAt: 1,
            ),
          );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      await db.customStatement(
        'INSERT INTO customer_applications (id, nonce, cipher_text, customer_id, status, created_at, updated_at) '
        "VALUES ('a1', x'01', x'01', 'c1', 'submitted', 1, 1)",
      );
      await expectLater(
        db.customStatement(
          'INSERT INTO customer_applications (id, nonce, cipher_text, customer_id, status, created_at, updated_at) '
          "VALUES ('a2', x'01', x'01', 'missing', 'submitted', 1, 1)",
        ),
        throwsA(anything),
        reason: 'foreign keys are on after the upgrade',
      );
      await db.customStatement("DELETE FROM customer_records WHERE id = 'c1'");
      expect(await db.select(db.customerApplications).get(), isEmpty);
      await db.close();
    },
  );

  // v6: statuses renamed, follow-up dates become reminders, the column is
  // dropped and charges/expected date added. Bills linked to applications
  // keep their link through the table rebuild.
  test(
    'migration from v5 to v6 maps statuses and turns follow-ups into reminders',
    () async {
      final blob = Uint8List.fromList([7, 7]);
      v5.CustomerApplicationsData app(
        String id,
        String status, {
        int? followUp,
      }) => v5.CustomerApplicationsData(
        id: id,
        nonce: blob,
        cipherText: blob,
        customerId: 'c1',
        status: status,
        submittedOn: 1766000000,
        followUpOn: followUp,
        createdAt: 1766000000,
        updatedAt: 1766100000,
      );

      await verifier.testWithDataIntegrity(
        oldVersion: 5,
        newVersion: 6,
        createOld: v5.DatabaseAtV5.new,
        createNew: v6.DatabaseAtV6.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insert(
            oldDb.customerRecords,
            v5.CustomerRecordsData(
              id: 'c1',
              nonce: blob,
              cipherText: blob,
              temporary: 0,
              updatedAt: 1,
              createdAt: 1,
            ),
          );
          batch.insertAll(oldDb.customerApplications, [
            app('a-draft', 'draft'),
            app('a-proc', 'inProcess', followUp: 1766500000),
            app('a-act', 'actionNeeded'),
            app('a-done', 'completed', followUp: 1766400000),
            app('a-rej', 'rejected'),
          ]);
          batch.insert(
            oldDb.customerBills,
            v5.CustomerBillsData(
              id: 'b1',
              nonce: blob,
              cipherText: blob,
              customerId: 'c1',
              applicationId: 'a-proc',
              number: 1,
              totalPaise: 5000,
              billedOn: 1,
              createdAt: 1,
            ),
          );
        },
        validateItems: (newDb) async {
          final apps = {
            for (final a
                in await newDb.select(newDb.customerApplications).get())
              a.id: a,
          };
          expect(
            {for (final e in apps.entries) e.key: e.value.status},
            {
              'a-draft': 'draft',
              'a-proc': 'underReview',
              'a-act': 'pending',
              'a-done': 'approved',
              'a-rej': 'rejected',
            },
          );
          expect(
            apps['a-done']!.closedOn,
            1766100000,
            reason: 'closed on its last update',
          );
          expect(apps['a-rej']!.closedOn, 1766100000);
          expect(apps['a-proc']!.closedOn, isNull);
          expect(apps['a-proc']!.serviceChargePaise, 0);
          expect(
            apps['a-proc']!.submittedOn,
            1766000000,
            reason: 'kept through the rebuild',
          );

          final reminders = await newDb.select(newDb.customerReminders).get();
          expect(reminders.map((r) => (r.id, r.applicationId, r.dueAt)), [
            ('fu-a-proc', 'a-proc', 1766500000),
          ], reason: 'only open applications keep their follow-up');
          expect(
            (await newDb.select(newDb.customerBills).getSingle()).applicationId,
            'a-proc',
          );
          expect(
            await newDb.select(newDb.serviceCatalog).get(),
            isEmpty,
            reason: 'seeds come from the app',
          );
        },
      );
    },
  );

  // v7: portals added and seeded; starter services linked to them unless the
  // operator renamed the portal; guide columns added empty.
  test('migration from v6 to the latest version seeds portals and links starter services', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 6,
      newVersion: 15,
      createOld: v6.DatabaseAtV6.new,
      createNew: v15.DatabaseAtV15.new,
      openTestedDatabase: (e) => AppDatabase(
        e,
        const [],
        const [],
        catalogSeedRows(),
        portalSeedRows(),
        starterPortalLinks(),
      ),
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.serviceCatalog, [
          // Unchanged starter row: gets linked.
          const v6.ServiceCatalogData(
            id: 'starter-0',
            name: 'PAN card – new',
            portal: 'Protean (NSDL) PAN',
            serviceChargePaise: 5000,
            governmentFeePaise: 0,
            archived: 0,
            updatedAt: 1,
          ),
          // Operator changed the portal name: left alone.
          const v6.ServiceCatalogData(
            id: 'starter-2',
            name: 'Income certificate',
            portal: 'My own note',
            serviceChargePaise: 0,
            governmentFeePaise: 0,
            archived: 0,
            updatedAt: 1,
          ),
        ]);
      },
      validateItems: (newDb) async {
        final rows = {
          for (final r in await newDb.select(newDb.serviceCatalog).get())
            r.id: r,
        };
        expect(
          (rows['starter-0']!.portalId, rows['starter-0']!.portal),
          ('p-protean', 'Protean (NSDL) PAN services'),
        );
        expect(
          rows['starter-0']!.serviceChargePaise,
          5000,
          reason: 'operator charge kept',
        );
        expect(
          (rows['starter-2']!.portalId, rows['starter-2']!.portal),
          (null, 'My own note'),
        );
        expect(rows['starter-0']!.requiredDocuments, '');
        expect(rows['starter-0']!.lastVerifiedOn, isNull);
        expect(
          rows.keys.where((k) => k.startsWith('starter-')).length,
          starterServices.length,
          reason: 'missing starter services added',
        );
        final portals = await newDb.select(newDb.portals).get();
        expect(portals.length, starterPortals.length);
      },
    );
  });

  test('a v5 database upgraded straight to v7 gets the catalogue with portal links', () async {
    final schema = await verifier.schemaAt(5);
    final db = AppDatabase(
      schema.newConnection(),
      const [],
      const [],
      catalogSeedRows(),
      portalSeedRows(),
      starterPortalLinks(),
    );
    final catalog = await db.select(db.serviceCatalog).get();
    expect(catalog.length, starterServices.length + counterServices.length);
    expect(
      catalog.firstWhere((c) => c.name == 'Passport application').portalId,
      'p-passport',
    );
    expect((await db.customSelect('PRAGMA foreign_key_check').get()), isEmpty);
    await db.close();
  });

  // v8: bills and payments keep their rows through the rebuild; the customer
  // link becomes optional (SET NULL); revenue is provisionally the whole
  // total until the sealed items are read; counter services are added.
  test('migration from v7 to the latest version keeps bills and payments and prepares the split', () async {
    final blob = Uint8List.fromList([5]);
    await verifier.testWithDataIntegrity(
      oldVersion: 7,
      newVersion: 15,
      createOld: v7.DatabaseAtV7.new,
      createNew: v15.DatabaseAtV15.new,
      openTestedDatabase: (e) => AppDatabase(
        e,
        const [],
        const [],
        catalogSeedRows(),
        portalSeedRows(),
        starterPortalLinks(),
      ),
      createItems: (batch, oldDb) {
        batch.insert(
          oldDb.customerRecords,
          v7.CustomerRecordsData(
            id: 'c1',
            nonce: blob,
            cipherText: blob,
            temporary: 0,
            updatedAt: 1,
            createdAt: 1,
          ),
        );
        batch.insert(
          oldDb.customerBills,
          v7.CustomerBillsData(
            id: 'b1',
            nonce: blob,
            cipherText: blob,
            customerId: 'c1',
            number: 1,
            totalPaise: 15700,
            billedOn: 1766300000,
            createdAt: 1766300000,
          ),
        );
        batch.insert(
          oldDb.customerPayments,
          v7.CustomerPaymentsData(
            id: 'p1',
            nonce: blob,
            cipherText: blob,
            customerId: 'c1',
            billId: 'b1',
            amountPaise: 5000,
            method: 'cash',
            receivedAt: 1766300000,
          ),
        );
      },
      validateItems: (newDb) async {
        final bill = await newDb.select(newDb.customerBills).getSingle();
        expect(
          (
            bill.customerId,
            bill.totalPaise,
            bill.servicePaise,
            bill.govtFeePaise,
            bill.splitKnown,
          ),
          ('c1', 15700, 15700, 0, 0),
        );
        final pay = await newDb.select(newDb.customerPayments).getSingle();
        expect(
          (pay.customerId, pay.billId, pay.amountPaise),
          ('c1', 'b1', 5000),
        );
        final counter = await (newDb.select(
          newDb.serviceCatalog,
        )..where((t) => t.serviceKind.equals('counter'))).get();
        expect(counter.length, counterServices.length);
        expect(await newDb.select(newDb.billLines).get(), isEmpty);
      },
    );
  });

  test(
    'after v8, deleting a customer keeps their bills without the link',
    () async {
      final schema = await verifier.schemaAt(7);
      final old = v7.DatabaseAtV7(schema.newConnection());
      final blob = Uint8List.fromList([1]);
      await old
          .into(old.customerRecords)
          .insert(
            v7.CustomerRecordsData(
              id: 'c1',
              nonce: blob,
              cipherText: blob,
              temporary: 0,
              updatedAt: 1,
            ),
          );
      await old
          .into(old.customerBills)
          .insert(
            v7.CustomerBillsData(
              id: 'b1',
              nonce: blob,
              cipherText: blob,
              customerId: 'c1',
              number: 1,
              totalPaise: 100,
              billedOn: 1,
              createdAt: 1,
            ),
          );
      await old.close();
      final db = AppDatabase(schema.newConnection());
      await db.customStatement("DELETE FROM customer_records WHERE id = 'c1'");
      final bill = await db.select(db.customerBills).getSingle();
      expect(bill.customerId, isNull);
      await db.close();
    },
  );

  test('v8 to v9 adds wallet accounts, linked to portals that exist, and snippets; expenses keep', () async {
    final schema = await verifier.schemaAt(8);
    final old = v8.DatabaseAtV8(schema.newConnection());
    await old.customStatement(
      'INSERT INTO portals (id, name, url, category, updated_at) '
      "VALUES ('p-digitalseva', 'CSC Digital Seva', 'https://digitalseva.csc.gov.in/', 'digitalSeva', 1)",
    );
    await old.customStatement(
      'INSERT INTO expenses (id, spent_on, amount_paise, method, category, created_at) '
      "VALUES ('e1', 1, 50000, 'cash', 'walletTopUp', 1)",
    );
    await old.close();

    final db = AppDatabase(
      schema.newConnection(),
      const [],
      const [],
      const [],
      const [],
      const [],
      walletSeedRows(),
      snippetSeedRows(),
    );
    final accounts = {
      for (final a in await db.select(db.walletAccounts).get()) a.id: a,
    };
    expect(accounts.length, 6);
    expect(accounts['wallet-digitalseva']!.portalId, 'p-digitalseva');
    // DigiPay's portal is not in this database: no dangling link.
    expect(accounts['wallet-digipay']!.portalId, isNull);
    expect(accounts['wallet-cash']!.linkedMethods, 'cash');
    expect(accounts['wallet-bank']!.linkedMethods, 'bank,upi');
    final expense = await db.select(db.expenses).getSingle();
    expect(expense.amountPaise, 50000);
    expect(expense.toAccountId, isNull);
    expect((await db.select(db.snippets).get()).length, starterSnippets.length);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    await db.close();
  });

  test('v9 to v10: accounts take several modes; the starter bank account takes UPI', () async {
    final schema = await verifier.schemaAt(9);
    final old = v9.DatabaseAtV9(schema.newConnection());
    Future<void> account(String id, String? method, {int archived = 0}) =>
        old.customStatement(
          'INSERT INTO wallet_accounts (id, name, kind, linked_method, opened_on, archived, created_at, updated_at) '
          "VALUES (?, ?, 'bank', ?, 1, ?, 1, 1)",
          [id, id, method, archived],
        );
    await account('wallet-bank', 'bank');
    await account('wallet-upi', 'upi');
    await account('wallet-cash', 'cash');
    await account('other', null);
    await old.customStatement(
      'INSERT INTO wallet_entries (id, account_id, kind, amount_paise, at, created_at) '
      "VALUES ('e1', 'wallet-bank', 'deposit', 500, 1, 1)",
    );
    await old.close();

    final db = AppDatabase(schema.newConnection());
    final rows = {
      for (final a in await db.select(db.walletAccounts).get())
        a.id: a.linkedMethods,
    };
    expect(rows, {
      'wallet-bank': 'bank,upi',
      'wallet-upi': '',
      'wallet-cash': 'cash',
      'other': '',
    });
    expect((await db.select(db.walletEntries).get()).single.amountPaise, 500);
    await db.close();
  });

  test('v9 to v10 leaves a changed setup alone', () async {
    final schema = await verifier.schemaAt(9);
    final old = v9.DatabaseAtV9(schema.newConnection());
    // The operator had moved UPI to a separate account and kept the bank on
    // bank transfers only.
    await old.customStatement(
      'INSERT INTO wallet_accounts (id, name, kind, linked_method, opened_on, created_at, updated_at) VALUES '
      "('wallet-bank', 'SBI', 'bank', 'bank', 1, 1, 1), "
      "('paytm', 'Paytm', 'upi', 'upi', 1, 1, 1)",
    );
    await old.close();
    final db = AppDatabase(schema.newConnection());
    final rows = {
      for (final a in await db.select(db.walletAccounts).get())
        a.id: a.linkedMethods,
    };
    expect(rows, {'wallet-bank': 'bank', 'paytm': 'upi'});
    await db.close();
  });

  test('v10 to v11 adds the backup history', () async {
    final schema = await verifier.schemaAt(10);
    final db = AppDatabase(schema.newConnection());
    await db
        .into(db.backupHistory)
        .insert(
          BackupHistoryCompanion.insert(
            at: DateTime(2026),
            action: 'backup',
            destination: 'thisComputer',
            ok: true,
          ),
        );
    expect((await db.select(db.backupHistory).get()).single.ok, isTrue);
    await db.close();
  });

  test(
    'v11 to v12 keeps documents and adds filing, hashes and versions',
    () async {
      final schema = await verifier.schemaAt(11);
      final old = v11.DatabaseAtV11(schema.newConnection());
      await old.customStatement(
        'INSERT INTO documents (id, display_name, stored_path, mime_type, size_bytes, source, created_at) '
        "VALUES ('d1', 'Ramesh Aadhaar.pdf', 'd1.pdf', 'application/pdf', 10, 'picker', 1)",
      );
      await old.close();
      final db = AppDatabase(schema.newConnection());
      final d = await db.select(db.documents).getSingle();
      expect(
        (d.displayName, d.customerId, d.docType, d.version, d.contentHash),
        ('Ramesh Aadhaar.pdf', null, 'other', 1, null),
      );
      await db
          .into(db.documentVersions)
          .insert(
            DocumentVersionsCompanion.insert(
              documentId: 'd1',
              version: 1,
              storedPath: 'old.pdf',
              displayName: 'x',
              sizeBytes: 1,
              createdAt: DateTime(2026),
            ),
          );
      await db.customStatement("DELETE FROM documents WHERE id = 'd1'");
      expect(
        await db.select(db.documentVersions).get(),
        isEmpty,
        reason: 'versions go with their document',
      );
      await db.close();
    },
  );

  test('v12 to v13 keeps everything and adds the browser tab table', () async {
    final schema = await verifier.schemaAt(12);
    final old = v12.DatabaseAtV12(schema.newConnection());
    await old.customStatement(
      'INSERT INTO documents (id, display_name, stored_path, mime_type, size_bytes, source, created_at) '
      "VALUES ('d1', 'a.pdf', 'd1.pdf', 'application/pdf', 10, 'picker', 1)",
    );
    await old.close();
    final db = AppDatabase(schema.newConnection());
    expect((await db.select(db.documents).getSingle()).displayName, 'a.pdf');
    await db
        .into(db.browserSessionTabs)
        .insert(
          BrowserSessionTabsCompanion.insert(
            id: 't1',
            position: 0,
            url: 'https://saralharyana.gov.in/',
          ),
        );
    final tab = await db.select(db.browserSessionTabs).getSingle();
    expect(
      (tab.url, tab.title, tab.active),
      ('https://saralharyana.gov.in/', '', false),
    );
    await db.close();
  });

  test('v13 to v14 keeps saved tabs and adds bookmarks and history', () async {
    final schema = await verifier.schemaAt(13);
    final old = v13.DatabaseAtV13(schema.newConnection());
    await old.customStatement(
      "INSERT INTO browser_session_tabs (id, position, url) VALUES ('t1', 0, 'https://saralharyana.gov.in/')",
    );
    await old.close();
    final db = AppDatabase(schema.newConnection());
    expect(
      (await db.select(db.browserSessionTabs).getSingle()).url,
      'https://saralharyana.gov.in/',
    );
    final now = DateTime(2026, 12, 24);
    await db
        .into(db.browserBookmarks)
        .insert(
          BrowserBookmarksCompanion.insert(
            id: 'f',
            title: 'Haryana',
            createdAt: now,
            isFolder: const Value(true),
          ),
        );
    await db
        .into(db.browserBookmarks)
        .insert(
          BrowserBookmarksCompanion.insert(
            id: 'b',
            title: 'Saral',
            createdAt: now,
            parentId: const Value('f'),
            url: const Value('https://saralharyana.gov.in/'),
          ),
        );
    await db
        .into(db.browserHistory)
        .insert(
          BrowserHistoryCompanion.insert(
            url: 'https://pmkisan.gov.in/',
            visitedAt: now,
          ),
        );
    await db.customStatement("DELETE FROM browser_bookmarks WHERE id = 'f'");
    expect(
      await db.select(db.browserBookmarks).get(),
      isEmpty,
      reason: 'a folder takes its bookmarks with it',
    );
    expect((await db.select(db.browserHistory).getSingle()).title, '');
    await db.close();
  });

  test('v14 to v15 keeps bookmarks and adds the downloads list', () async {
    final schema = await verifier.schemaAt(14);
    final old = v14.DatabaseAtV14(schema.newConnection());
    await old.customStatement(
      "INSERT INTO browser_bookmarks (id, title, url, created_at) VALUES ('b', 'Saral', 'https://saralharyana.gov.in/', 1)",
    );
    await old.close();
    final db = AppDatabase(schema.newConnection());
    expect((await db.select(db.browserBookmarks).getSingle()).title, 'Saral');
    await db
        .into(db.browserDownloads)
        .insert(
          BrowserDownloadsCompanion.insert(
            id: 'd',
            fileName: 'a.pdf',
            status: 'done',
            startedAt: DateTime(2026, 12, 24),
          ),
        );
    expect((await db.select(db.browserDownloads).getSingle()).sizeBytes, 0);
    await db.close();
  });
}
