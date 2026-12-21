import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../../core/errors/app_exception.dart';
import '../../../database/app_database.dart';
import '../../../security/data_cipher.dart';
import '../../customers/domain/data_guards.dart';
import '../domain/crm_models.dart';
import 'sealed_store.dart';

/// Counts for the customer and application dashboards. Computed from plain
/// columns only, so they are available while customer data is locked.
class CrmStats {
  const CrmStats({
    this.totalCustomers = 0,
    this.newToday = 0,
    this.servedToday = 0,
    this.pendingApplications = 0,
    this.completedApplications = 0,
    this.rejectedApplications = 0,
    this.submittedToday = 0,
    this.overdueApplications = 0,
    this.followUpsDue = 0,
    this.pendingPaise = 0,
    this.billsWithDues = 0,
    this.customersWithDues = 0,
    this.collectedTodayPaise = 0,
  });

  final int totalCustomers;
  final int newToday;
  final int servedToday;

  /// Draft, pending, submitted or under review.
  final int pendingApplications;

  /// Approved or delivered.
  final int completedApplications;
  final int rejectedApplications;
  final int submittedToday;

  /// Still active after the expected delivery date.
  final int overdueApplications;

  /// Reminders not done and due by the end of today.
  final int followUpsDue;
  final int pendingPaise;
  final int billsWithDues;
  final int customersWithDues;
  final int collectedTodayPaise;
}

/// Money received together with an application.
class PaymentNow {
  const PaymentNow(this.amountPaise, {this.method = PaymentMethod.cash, this.reference = ''});
  final int amountPaise;
  final PaymentMethod method;
  final String reference;
}

/// Thrown when a payment or bill does not add up.
class LedgerRejected extends AppException {
  const LedgerRejected(super.message);
}

/// Refuses Aadhaar numbers and written-down secrets in free text, whichever
/// screen saves it.
void _guardText(Iterable<String> texts) {
  for (final t in texts) {
    final problem = freeTextProblem(t);
    if (problem != null) throw LedgerRejected(problem);
  }
}

/// Largest document kept for a customer.
const maxCustomerFileBytes = 25 * 1024 * 1024;

/// Applications, bills, payments, notes, documents and history for
/// customers. All text is encrypted (see crm_tables.dart).
class CrmRepository {
  CrmRepository(this.store, this.filesDir);
  final SealedStore store;

  /// Where encrypted customer documents are kept.
  final Directory filesDir;

  AppDatabase get _db => store.db;
  DataCipher get _cipher => store.cipher;

  // ---------------------------------------------------------------- stats

  Stream<CrmStats> watchStats(DateTime now) {
    final dayStart = DateTime(now.year, now.month, now.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final pending = ApplicationStatus.sqlList(ApplicationStatus.pendingStatuses);
    final active = ApplicationStatus.sqlList(ApplicationStatus.activeStatuses);
    return _db
        .customSelect(
          '''
SELECT
  (SELECT COUNT(*) FROM customer_records) AS total,
  (SELECT COUNT(*) FROM customer_records WHERE created_at >= ?1) AS new_today,
  (SELECT COUNT(*) FROM customer_records WHERE last_used_at >= ?1) AS served_today,
  (SELECT COUNT(*) FROM customer_applications WHERE status IN ($pending)) AS pending_apps,
  (SELECT COUNT(*) FROM customer_applications WHERE status IN ('approved', 'delivered')) AS completed_apps,
  (SELECT COUNT(*) FROM customer_applications WHERE status = 'rejected') AS rejected_apps,
  (SELECT COUNT(*) FROM customer_applications WHERE submitted_on >= ?1 AND submitted_on < ?2) AS submitted_today,
  (SELECT COUNT(*) FROM customer_applications WHERE status IN ($active) AND expected_on < ?1) AS overdue,
  (SELECT COUNT(*) FROM customer_reminders WHERE done_at IS NULL AND due_at < ?2) AS follow_ups,
  (SELECT COALESCE(SUM(due), 0) FROM ($_billDues) WHERE due > 0) AS pending_paise,
  (SELECT COUNT(*) FROM ($_billDues) WHERE due > 0) AS bills_due,
  (SELECT COUNT(DISTINCT customer_id) FROM ($_billDues) WHERE due > 0) AS customers_due,
  (SELECT COALESCE(SUM(amount_paise), 0) FROM customer_payments WHERE received_at >= ?1 AND received_at < ?2) AS collected
''',
          variables: [Variable.withDateTime(dayStart), Variable.withDateTime(dayEnd)],
          readsFrom: {
            _db.customerRecords,
            _db.customerApplications,
            _db.customerBills,
            _db.customerPayments,
            _db.customerReminders,
          },
        )
        .watchSingle()
        .map(
          (r) => CrmStats(
            totalCustomers: r.read<int>('total'),
            newToday: r.read<int>('new_today'),
            servedToday: r.read<int>('served_today'),
            pendingApplications: r.read<int>('pending_apps'),
            completedApplications: r.read<int>('completed_apps'),
            rejectedApplications: r.read<int>('rejected_apps'),
            submittedToday: r.read<int>('submitted_today'),
            overdueApplications: r.read<int>('overdue'),
            followUpsDue: r.read<int>('follow_ups'),
            pendingPaise: r.read<int>('pending_paise'),
            billsWithDues: r.read<int>('bills_due'),
            customersWithDues: r.read<int>('customers_due'),
            collectedTodayPaise: r.read<int>('collected'),
          ),
        );
  }

  /// Each bill with what is still due on it.
  static const _billDues = '''
SELECT b.id, b.customer_id, b.total_paise - COALESCE((SELECT SUM(p.amount_paise) FROM customer_payments p WHERE p.bill_id = b.id), 0) AS due
FROM customer_bills b''';

  /// Customers who must not be removed by cleanup: money still owed or an
  /// application still active (pending, or approved but not delivered).
  Future<Set<String>> protectedCustomerIds() async {
    final open = ApplicationStatus.sqlList(ApplicationStatus.activeStatuses);
    final rows = await _db
        .customSelect(
          'SELECT customer_id FROM ($_billDues) WHERE due > 0 '
          'UNION SELECT customer_id FROM customer_applications WHERE status IN ($open)',
          readsFrom: {_db.customerBills, _db.customerPayments, _db.customerApplications},
        )
        .get();
    return {for (final r in rows) r.read<String>('customer_id')};
  }

  // --------------------------------------------------------- applications

  /// All applications. The plain columns (status, dates, charges) are
  /// authoritative over the copies in the encrypted payload: migrations
  /// update them in SQL.
  Stream<List<ServiceApplication>> watchApplications() =>
      _db.select(_db.customerApplications).watch().asyncMap((rows) async {
        final byId = {for (final r in rows) r.id: r};
        final apps = await store.openAll(Scopes.applications, [
          for (final r in rows) (r.id, r.nonce, r.cipherText),
        ], ServiceApplication.fromJson);
        return [
          for (final a in apps)
            a.copyWith(
              status: ApplicationStatus.parse(byId[a.id]!.status),
              submittedOn: byId[a.id]!.submittedOn,
              expectedOn: byId[a.id]!.expectedOn,
              closedOn: byId[a.id]!.closedOn,
              serviceChargePaise: byId[a.id]!.serviceChargePaise,
              governmentFeePaise: byId[a.id]!.governmentFeePaise,
            ),
        ];
      });

  /// Saves an application. Its service charge and government fee are kept
  /// in a bill linked to it (created, updated or removed to match), and
  /// [paidNow] is recorded against that bill.
  Future<ServiceApplication> saveApplication(
    ServiceApplication app, {
    ServiceApplication? previous,
    PaymentNow? paidNow,
  }) async {
    final now = DateTime.now();
    var a = app.copyWith(service: app.service.trim(), portal: app.portal.trim(), updatedAt: now);
    if (a.service.isEmpty) throw const LedgerRejected('Choose or enter the service.');
    if (a.serviceChargePaise < 0 || a.governmentFeePaise < 0) throw const LedgerRejected('Charges cannot be negative.');
    _guardText([a.service, a.portal, a.referenceNumber, a.notes]);
    if (a.status.isClosed) {
      final wasClosed = previous != null && previous.status.isClosed;
      a = a.copyWith(closedOn: wasClosed && previous.status == a.status ? (previous.closedOn ?? now) : now);
    } else {
      a = a.copyWith(closedOn: null);
    }
    final sealed = await store.seal(Scopes.applications, a.id, a.toJson());
    final saved = a;
    await _db.transaction(() async {
      await _db
          .into(_db.customerApplications)
          .insertOnConflictUpdate(
            CustomerApplicationsCompanion.insert(
              id: saved.id,
              nonce: sealed.nonce,
              cipherText: sealed.cipherText,
              customerId: saved.customerId,
              status: saved.status.name,
              submittedOn: Value(saved.submittedOn),
              expectedOn: Value(saved.expectedOn),
              closedOn: Value(saved.closedOn),
              serviceChargePaise: Value(saved.serviceChargePaise),
              governmentFeePaise: Value(saved.governmentFeePaise),
              createdAt: saved.createdAt,
              updatedAt: saved.updatedAt,
            ),
          );
      if (previous == null) {
        await store.logEvent(
          saved.customerId,
          CustomerEventKind.applicationAdded,
          [
            saved.service,
            saved.status.label,
            if (saved.referenceNumber.isNotEmpty) 'no. ${saved.referenceNumber}',
          ].join(' · '),
        );
      } else if (previous.status != saved.status) {
        await store.logEvent(
          saved.customerId,
          CustomerEventKind.applicationStatus,
          '${saved.service}: ${previous.status.label} → ${saved.status.label}',
        );
      } else {
        await store.logEvent(saved.customerId, CustomerEventKind.applicationUpdated, '${saved.service} updated');
      }
      await _syncFeesBill(saved, paidNow);
      await store.touchCustomer(saved.customerId);
    });
    return saved;
  }

  /// Keeps the application's fees bill in step with its charges.
  Future<void> _syncFeesBill(ServiceApplication a, PaymentNow? paidNow) async {
    final rows = await (_db.select(_db.customerBills)..where((t) => t.applicationId.equals(a.id))).get();
    final bills = await store.openAll(
      Scopes.bills,
      [for (final r in rows) (r.id, r.nonce, r.cipherText)],
      CustomerBill.fromJson,
      cacheScope: '${Scopes.bills}/app',
    );
    final feesBill = bills.where((b) => b.fromApplicationFees).firstOrNull;
    final items = [
      if (a.serviceChargePaise > 0)
        BillItem(description: 'Service charge · ${a.service}', amountPaise: a.serviceChargePaise),
      if (a.governmentFeePaise > 0)
        BillItem(description: 'Government fee · ${a.service}', amountPaise: a.governmentFeePaise),
    ];
    CustomerPayment? payment(String billId) => paidNow == null || paidNow.amountPaise <= 0
        ? null
        : CustomerPayment(
            id: store.newId(),
            customerId: a.customerId,
            billId: billId,
            amountPaise: paidNow.amountPaise,
            method: paidNow.method,
            reference: paidNow.reference,
            receivedAt: DateTime.now(),
          );

    if (feesBill == null) {
      if (items.isEmpty) {
        if (payment('') != null) throw const LedgerRejected('Enter the charges before recording a payment.');
        return;
      }
      await addBill(
        CustomerBill(
          id: store.newId(),
          customerId: a.customerId,
          applicationId: a.id,
          number: 0,
          items: items,
          billedOn: a.submittedOn ?? DateTime.now(),
          createdAt: DateTime.now(),
          fromApplicationFees: true,
        ),
        paidNow: payment(''),
      );
      return;
    }

    final paid = await _paidOn(feesBill.id);
    if (a.feesPaise < paid) {
      throw LedgerRejected(
        '${formatInr(paid)} has already been received for this application. Charges cannot be set below that; '
        'delete the payment first.',
      );
    }
    final changed =
        feesBill.items.length != items.length ||
        [for (var i = 0; i < items.length; i++) feesBill.items[i] != items[i]].any((x) => x);
    if (items.isEmpty) {
      await (_db.delete(_db.customerBills)..where((t) => t.id.equals(feesBill.id))).go();
      await store.logEvent(a.customerId, CustomerEventKind.billDeleted, '${feesBill.label} removed: no charges');
    } else if (changed) {
      await _updateBillItems(feesBill, items);
    }
    final p = payment(feesBill.id);
    if (p != null) await addPayment(p);
  }

  Future<int> _paidOn(String billId) async =>
      (await _db
              .customSelect(
                'SELECT COALESCE(SUM(amount_paise), 0) AS paid FROM customer_payments WHERE bill_id = ?1',
                variables: [Variable.withString(billId)],
              )
              .getSingle())
          .read<int>('paid');

  Future<void> _updateBillItems(CustomerBill bill, List<BillItem> items) async {
    final updated = bill.copyWith(items: items);
    final sealed = await store.seal(Scopes.bills, updated.id, updated.toJson());
    await (_db.update(_db.customerBills)..where((t) => t.id.equals(bill.id))).write(
      CustomerBillsCompanion(
        nonce: Value(sealed.nonce),
        cipherText: Value(sealed.cipherText),
        totalPaise: Value(updated.totalPaise),
        servicePaise: Value(updated.servicePaise),
        govtFeePaise: Value(updated.govtFeePaise),
        discountPaise: Value(updated.discountPaise),
        splitKnown: const Value(true),
      ),
    );
    await _writeLines(updated);
    await store.logEvent(
      bill.customerId,
      CustomerEventKind.billAdded,
      '${bill.label} updated: ${formatInr(bill.totalPaise)} → ${formatInr(updated.totalPaise)}',
    );
  }

  /// Replaces the plain (numbers-only) lines of a bill.
  Future<void> _writeLines(CustomerBill bill) async {
    await (_db.delete(_db.billLines)..where((t) => t.billId.equals(bill.id))).go();
    await _db.batch(
      (b) => b.insertAll(_db.billLines, [
        for (final i in bill.items)
          BillLinesCompanion.insert(
            billId: bill.id,
            serviceId: Value(i.serviceId),
            kind: i.kind.name,
            quantity: Value(i.quantity),
            unitPaise: i.unit,
            amountPaise: i.amountPaise,
          ),
      ]),
    );
  }

  /// Fills in the revenue / government fee split and the plain lines for
  /// bills saved before v8 (their items are sealed, so this needs the data
  /// key). Returns how many bills were updated.
  Future<int> backfillBillSplits() async {
    final rows = await (_db.select(_db.customerBills)..where((t) => t.splitKnown.equals(false))).get();
    if (rows.isEmpty) return 0;
    final bills = await store.openAll(
      Scopes.bills,
      [for (final r in rows) (r.id, r.nonce, r.cipherText)],
      CustomerBill.fromJson,
      cacheScope: '${Scopes.bills}/backfill',
    );
    await _db.transaction(() async {
      for (final b in bills) {
        await (_db.update(_db.customerBills)..where((t) => t.id.equals(b.id))).write(
          CustomerBillsCompanion(
            servicePaise: Value(b.servicePaise),
            govtFeePaise: Value(b.govtFeePaise),
            discountPaise: Value(b.discountPaise),
            splitKnown: const Value(true),
          ),
        );
        await _writeLines(b);
      }
    });
    return bills.length;
  }

  Future<void> deleteApplication(ServiceApplication a) => _db.transaction(() async {
    await (_db.delete(_db.customerApplications)..where((t) => t.id.equals(a.id))).go();
    await store.logEvent(a.customerId, CustomerEventKind.applicationDeleted, '${a.service} removed');
  });

  // ------------------------------------------------------------ reminders

  Stream<List<CustomerReminder>> watchReminders() =>
      (_db.select(_db.customerReminders)..orderBy([(t) => OrderingTerm.asc(t.dueAt)])).watch().asyncMap((rows) async {
        final sealed = [
          for (final r in rows)
            if (r.nonce != null && r.cipherText != null) (r.id, r.nonce!, r.cipherText!),
        ];
        final notes = {
          for (final n in await store.openAll(
            Scopes.reminders,
            sealed,
            (j) => (j['id'] as String, j['note'] as String),
          ))
            n.$1: n.$2,
        };
        return [
          for (final r in rows)
            if (r.nonce == null || notes.containsKey(r.id))
              CustomerReminder(
                id: r.id,
                customerId: r.customerId,
                applicationId: r.applicationId,
                dueAt: r.dueAt,
                note: notes[r.id] ?? '',
                doneAt: r.doneAt,
                notifiedAt: r.notifiedAt,
                createdAt: r.createdAt,
              ),
        ];
      });

  Future<void> saveReminder(CustomerReminder r, {bool isNew = false, String? about}) async {
    final note = r.note.trim();
    _guardText([note]);
    final sealed = note.isEmpty ? null : await store.seal(Scopes.reminders, r.id, {'id': r.id, 'note': note});
    await _db.transaction(() async {
      await _db
          .into(_db.customerReminders)
          .insertOnConflictUpdate(
            CustomerRemindersCompanion.insert(
              id: r.id,
              customerId: r.customerId,
              applicationId: Value(r.applicationId),
              dueAt: r.dueAt,
              doneAt: Value(r.doneAt),
              // Moving the date re-arms the notification.
              notifiedAt: Value(r.notifiedAt),
              nonce: Value(sealed?.nonce),
              cipherText: Value(sealed?.cipherText),
              createdAt: r.createdAt,
            ),
          );
      if (isNew) {
        await store.logEvent(
          r.customerId,
          CustomerEventKind.reminderAdded,
          [
            'Follow up on ${_day(r.dueAt)}',
            if (about != null && about.isNotEmpty) about,
            if (note.isNotEmpty) note,
          ].join(' · '),
        );
      }
    });
  }

  static String _day(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> setReminderDone(CustomerReminder r, {required bool done, String? about}) => _db.transaction(() async {
    await (_db.update(
      _db.customerReminders,
    )..where((t) => t.id.equals(r.id))).write(CustomerRemindersCompanion(doneAt: Value(done ? DateTime.now() : null)));
    if (done) {
      await store.logEvent(
        r.customerId,
        CustomerEventKind.reminderDone,
        ['Followed up', if (about != null && about.isNotEmpty) about, if (r.note.isNotEmpty) r.note].join(' · '),
      );
      await store.touchCustomer(r.customerId);
    }
  });

  Future<void> deleteReminder(CustomerReminder r) =>
      (_db.delete(_db.customerReminders)..where((t) => t.id.equals(r.id))).go();

  /// Reminders that have come due since they were last announced. Marks
  /// them announced and returns how many. Uses plain columns only, so it
  /// works while customer data is locked.
  Future<int> takeNewlyDueReminders(DateTime now) => _db.transaction(() async {
    final t = _db.customerReminders;
    final due = await (_db.select(
      t,
    )..where((r) => r.doneAt.isNull() & r.notifiedAt.isNull() & r.dueAt.isSmallerOrEqualValue(now))).get();
    if (due.isEmpty) return 0;
    await (_db.update(
      t,
    )..where((r) => r.id.isIn(due.map((d) => d.id)))).write(CustomerRemindersCompanion(notifiedAt: Value(now)));
    return due.length;
  });

  // -------------------------------------------------------------- catalog

  Stream<List<CatalogService>> watchCatalog() =>
      (_db.select(_db.serviceCatalog)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch().map(
        (rows) => [
          for (final r in rows)
            CatalogService(
              id: r.id,
              name: r.name,
              portal: r.portal,
              portalId: r.portalId,
              serviceChargePaise: r.serviceChargePaise,
              governmentFeePaise: r.governmentFeePaise,
              typicalDays: r.typicalDays,
              archived: r.archived,
              serviceKind: r.serviceKind,
              unit: r.unit,
              requiredDocuments: r.requiredDocuments,
              eligibility: r.eligibility,
              instructions: r.instructions,
              feeNotes: r.feeNotes,
              officialUrl: r.officialUrl,
              sourceUrl: r.sourceUrl,
              lastVerifiedOn: r.lastVerifiedOn,
            ),
        ],
      );

  Future<void> saveCatalogService(CatalogService c) async {
    final name = c.name.trim();
    if (name.isEmpty) throw const LedgerRejected('Enter the service name.');
    if (c.serviceChargePaise < 0 || c.governmentFeePaise < 0) throw const LedgerRejected('Charges cannot be negative.');
    if (c.typicalDays != null && (c.typicalDays! < 0 || c.typicalDays! > 365)) {
      throw const LedgerRejected('Typical days must be between 0 and 365.');
    }
    for (final (url, label) in [(c.officialUrl, 'official page'), (c.sourceUrl, 'source')]) {
      if (url.trim().isEmpty) continue;
      final uri = Uri.tryParse(url.trim());
      if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http') || uri.host.isEmpty) {
        throw LedgerRejected('The $label link must be a full web address (https://…).');
      }
    }
    await _db
        .into(_db.serviceCatalog)
        .insertOnConflictUpdate(
          ServiceCatalogCompanion.insert(
            id: c.id,
            name: name,
            portal: Value(c.portal.trim()),
            portalId: Value(c.portalId),
            serviceChargePaise: Value(c.serviceChargePaise),
            governmentFeePaise: Value(c.governmentFeePaise),
            typicalDays: Value(c.typicalDays),
            archived: Value(c.archived),
            serviceKind: Value(c.serviceKind),
            unit: Value(c.unit.trim()),
            requiredDocuments: Value(c.requiredDocuments.trim()),
            eligibility: Value(c.eligibility.trim()),
            instructions: Value(c.instructions.trim()),
            feeNotes: Value(c.feeNotes.trim()),
            officialUrl: Value(c.officialUrl.trim()),
            sourceUrl: Value(c.sourceUrl.trim()),
            lastVerifiedOn: Value(c.lastVerifiedOn),
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<void> deleteCatalogService(String id) => (_db.delete(_db.serviceCatalog)..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------- bills & payments

  /// All bills. The row's customer is authoritative: it is cleared when the
  /// customer is deleted, while the sealed copy keeps the old id.
  Stream<List<CustomerBill>> watchBills() => _db.select(_db.customerBills).watch().asyncMap((rows) async {
    final owner = {for (final r in rows) r.id: r.customerId};
    final bills = await store.openAll(Scopes.bills, [
      for (final r in rows) (r.id, r.nonce, r.cipherText),
    ], CustomerBill.fromJson);
    return [for (final b in bills) b.copyWith(customerId: owner[b.id])];
  });

  Stream<List<CustomerPayment>> watchPayments() => _db.select(_db.customerPayments).watch().asyncMap((rows) async {
    final owner = {for (final r in rows) r.id: r.customerId};
    final payments = await store.openAll(Scopes.payments, [
      for (final r in rows) (r.id, r.nonce, r.cipherText),
    ], CustomerPayment.fromJson);
    return [for (final p in payments) p.copyWith(customerId: owner[p.id])];
  });

  /// Saves a new bill (numbered here) and, when [paidNow] is set, a payment
  /// received with it. Returns the bill as stored. [CustomerBill.customerId]
  /// may be null for a walk-in customer.
  Future<CustomerBill> addBill(CustomerBill draft, {CustomerPayment? paidNow}) async {
    final items = [
      for (final i in draft.items)
        if (i.description.trim().isNotEmpty || i.amountPaise != 0)
          i.copyWith(
            description: i.description.trim(),
            // The line total always follows quantity × unit price.
            amountPaise: i.unitPaise == null ? i.amountPaise : i.quantity * i.unitPaise!,
          ),
    ];
    if (items.isEmpty) throw const LedgerRejected('Add at least one item.');
    if (items.any((i) => i.quantity < 1)) throw const LedgerRejected('Quantities must be 1 or more.');
    if (items.any((i) => i.amountPaise <= 0)) throw const LedgerRejected('Every item needs an amount above zero.');
    if (items.any((i) => i.description.isEmpty)) throw const LedgerRejected('Every item needs a description.');
    final draftBill = draft.copyWith(items: items, walkInName: draft.walkInName.trim(), note: draft.note.trim());
    if (draftBill.discountPaise < 0) throw const LedgerRejected('The discount cannot be negative.');
    if (draftBill.discountPaise > draftBill.servicePaise) {
      throw LedgerRejected(
        'The discount can be at most ${formatInr(draftBill.servicePaise)}: government fees cannot be discounted.',
      );
    }
    if (draftBill.totalPaise <= 0) throw const LedgerRejected('The bill total must be above zero.');
    _guardText([...items.map((i) => i.description), draftBill.note, draftBill.walkInName]);
    return _db.transaction(() async {
      final max = await _db.customSelect('SELECT COALESCE(MAX(number), 0) AS n FROM customer_bills').getSingle();
      final bill = draftBill.copyWith(number: max.read<int>('n') + 1, createdAt: DateTime.now());
      final sealed = await store.seal(Scopes.bills, bill.id, bill.toJson());
      await _db
          .into(_db.customerBills)
          .insert(
            CustomerBillsCompanion.insert(
              id: bill.id,
              nonce: sealed.nonce,
              cipherText: sealed.cipherText,
              customerId: Value(bill.customerId),
              applicationId: Value(bill.applicationId),
              number: bill.number,
              totalPaise: bill.totalPaise,
              servicePaise: Value(bill.servicePaise),
              discountPaise: Value(bill.discountPaise),
              govtFeePaise: Value(bill.govtFeePaise),
              splitKnown: const Value(true),
              billedOn: bill.billedOn,
              createdAt: bill.createdAt,
            ),
          );
      await _writeLines(bill);
      await store.logEvent(
        bill.customerId,
        CustomerEventKind.billAdded,
        '${bill.label} · ${formatInr(bill.totalPaise)} · ${items.map((i) => i.description).join(', ')}',
      );
      if (paidNow != null) await _insertPayment(paidNow.copyWith(billId: bill.id), bill: bill, alreadyPaid: 0);
      await store.touchCustomer(bill.customerId);
      return bill;
    });
  }

  /// Takes one payment against a customer's dues, oldest bill first (khata).
  /// It may not exceed the total due. Returns how many bills it touched.
  Future<int> receiveAgainstDues(String customerId, PaymentNow pay) => _db.transaction(() async {
    if (pay.amountPaise <= 0) throw const LedgerRejected('Enter an amount above zero.');
    final rows = await _db
        .customSelect(
          'SELECT b.id AS id, b.total_paise - (SELECT COALESCE(SUM(p.amount_paise), 0) FROM customer_payments p '
          'WHERE p.bill_id = b.id) AS due FROM customer_bills b WHERE b.customer_id = ?1 ORDER BY b.billed_on, b.number',
          variables: [Variable.withString(customerId)],
        )
        .get();
    final dues = [
      for (final r in rows)
        if (r.read<int>('due') > 0) (r.read<String>('id'), r.read<int>('due')),
    ];
    final total = dues.fold(0, (s, d) => s + d.$2);
    if (pay.amountPaise > total) {
      throw LedgerRejected('Only ${formatInr(total, forceDecimals: true)} is due from this customer.');
    }
    var left = pay.amountPaise, touched = 0;
    for (final (billId, due) in dues) {
      if (left == 0) break;
      final part = left < due ? left : due;
      await addPayment(
        CustomerPayment(
          id: store.newId(),
          customerId: customerId,
          billId: billId,
          amountPaise: part,
          method: pay.method,
          reference: pay.reference,
          receivedAt: DateTime.now(),
        ),
      );
      left -= part;
      touched++;
    }
    return touched;
  });

  /// Records a payment. It may not exceed what is still due on the bill.
  Future<void> addPayment(CustomerPayment payment) => _db.transaction(() async {
    final row = await (_db.select(_db.customerBills)..where((t) => t.id.equals(payment.billId))).getSingleOrNull();
    if (row == null) throw const LedgerRejected('That bill no longer exists.');
    final bill = (await store.openAll(
      Scopes.bills,
      [(row.id, row.nonce, row.cipherText)],
      CustomerBill.fromJson,
      cacheScope: '${Scopes.bills}/one',
    )).firstOrNull;
    if (bill == null) throw const LedgerRejected('That bill could not be read.');
    final paid = await _db
        .customSelect(
          'SELECT COALESCE(SUM(amount_paise), 0) AS paid FROM customer_payments WHERE bill_id = ?1',
          variables: [Variable.withString(bill.id)],
        )
        .getSingle();
    await _insertPayment(payment, bill: bill, alreadyPaid: paid.read<int>('paid'));
    await store.touchCustomer(bill.customerId);
  });

  Future<void> _insertPayment(CustomerPayment payment, {required CustomerBill bill, required int alreadyPaid}) async {
    final due = bill.totalPaise - alreadyPaid;
    if (payment.amountPaise <= 0) throw const LedgerRejected('Enter an amount above zero.');
    _guardText([payment.reference, payment.note]);
    if (payment.amountPaise > due) {
      throw LedgerRejected('Only ${formatInr(due, forceDecimals: true)} is due on ${bill.label}.');
    }
    final pay = payment.copyWith(
      customerId: bill.customerId,
      reference: payment.reference.trim(),
      note: payment.note.trim(),
    );
    final sealed = await store.seal(Scopes.payments, pay.id, pay.toJson());
    await _db
        .into(_db.customerPayments)
        .insert(
          CustomerPaymentsCompanion.insert(
            id: pay.id,
            nonce: sealed.nonce,
            cipherText: sealed.cipherText,
            customerId: Value(pay.customerId),
            billId: pay.billId,
            amountPaise: pay.amountPaise,
            method: pay.method.name,
            receivedAt: pay.receivedAt,
          ),
        );
    final left = due - pay.amountPaise;
    await store.logEvent(
      pay.customerId,
      CustomerEventKind.paymentReceived,
      '${formatInr(pay.amountPaise)} by ${pay.method.label} for ${bill.label}'
      '${left > 0 ? ' · ${formatInr(left)} still due' : ' · settled'}',
    );
  }

  /// Deletes a bill and the payments made against it.
  Future<void> deleteBill(CustomerBill bill) => _db.transaction(() async {
    final payments = await (_db.select(_db.customerPayments)..where((t) => t.billId.equals(bill.id))).get();
    await (_db.delete(_db.customerBills)..where((t) => t.id.equals(bill.id))).go();
    await store.logEvent(
      bill.customerId,
      CustomerEventKind.billDeleted,
      '${bill.label} (${formatInr(bill.totalPaise)}) deleted'
      '${payments.isEmpty ? '' : ' with ${plural(payments.length, 'payment')}'}',
    );
    await store.audit(AccessAction.billDeleted, payments.isEmpty ? '' : plural(payments.length, 'payment'));
  });

  Future<void> deletePayment(CustomerPayment payment, {required CustomerBill bill}) => _db.transaction(() async {
    await (_db.delete(_db.customerPayments)..where((t) => t.id.equals(payment.id))).go();
    await store.logEvent(
      payment.customerId,
      CustomerEventKind.paymentDeleted,
      'Payment of ${formatInr(payment.amountPaise)} for ${bill.label} deleted',
    );
    await store.audit(AccessAction.paymentDeleted);
  });

  // ---------------------------------------------------------------- notes

  Stream<List<CustomerNote>> watchNotes(String customerId) =>
      (_db.select(_db.customerNotes)..where((t) => t.customerId.equals(customerId))).watch().asyncMap((rows) async {
        final notes = await store.openAll(
          Scopes.notes,
          [for (final r in rows) (r.id, r.nonce, r.cipherText)],
          CustomerNote.fromJson,
          cacheScope: '${Scopes.notes}/$customerId',
        );
        return notes..sort((a, b) {
          if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
          return b.createdAt.compareTo(a.createdAt);
        });
      });

  Future<void> saveNote(CustomerNote note, {bool isNew = false}) async {
    final n = note.copyWith(text: note.text.trim(), updatedAt: DateTime.now());
    if (n.text.isEmpty) throw const LedgerRejected('The note is empty.');
    _guardText([n.text]);
    final sealed = await store.seal(Scopes.notes, n.id, n.toJson());
    await _db.transaction(() async {
      await _db
          .into(_db.customerNotes)
          .insertOnConflictUpdate(
            CustomerNotesCompanion.insert(
              id: n.id,
              nonce: sealed.nonce,
              cipherText: sealed.cipherText,
              customerId: n.customerId,
              pinned: Value(n.pinned),
              createdAt: n.createdAt,
              updatedAt: n.updatedAt,
            ),
          );
      if (isNew) {
        final firstLine = n.text.split('\n').first;
        await store.logEvent(
          n.customerId,
          CustomerEventKind.noteAdded,
          firstLine.length > 80 ? '${firstLine.substring(0, 80)}…' : firstLine,
        );
      }
    });
  }

  Future<void> deleteNote(CustomerNote note) =>
      (_db.delete(_db.customerNotes)..where((t) => t.id.equals(note.id))).go();

  // -------------------------------------------------------------- history

  Stream<List<CustomerEvent>> watchEvents(String customerId) =>
      (_db.select(_db.customerEvents)
            ..where((t) => t.customerId.equals(customerId))
            ..orderBy([(t) => OrderingTerm.desc(t.at)])
            ..limit(500))
          .watch()
          .asyncMap(
            (rows) => store.openAll(
              Scopes.events,
              [for (final r in rows) (r.id, r.nonce, r.cipherText)],
              CustomerEvent.fromJson,
              cacheScope: '${Scopes.events}/$customerId',
            ),
          );

  // ------------------------------------------------------------ documents

  Stream<List<CustomerFile>> watchFiles(String customerId) =>
      (_db.select(_db.customerFiles)
            ..where((t) => t.customerId.equals(customerId))
            ..orderBy([(t) => OrderingTerm.desc(t.addedAt)]))
          .watch()
          .asyncMap(
            (rows) => store.openAll(
              Scopes.files,
              [for (final r in rows) (r.id, r.nonce, r.cipherText)],
              CustomerFile.fromJson,
              cacheScope: '${Scopes.files}/$customerId',
            ),
          );

  File _blob(String fileId) => File(p.join(filesDir.path, '$fileId.bin'));

  /// Encrypts [bytes] into the customer's documents.
  Future<CustomerFile> addFile({
    required String customerId,
    required String fileName,
    required Uint8List bytes,
    String title = '',
    String note = '',
    DateTime? expiresAt,
  }) async {
    if (bytes.isEmpty) throw const LedgerRejected('The file is empty.');
    _guardText([title, note]);
    if (bytes.length > maxCustomerFileBytes) {
      throw const LedgerRejected('Files over 25 MB are not kept. Compress the PDF or image first.');
    }
    final file = CustomerFile(
      id: store.newId(),
      customerId: customerId,
      fileName: fileName,
      title: title.trim(),
      note: note.trim(),
      kind: CustomerFileKind.forName(fileName),
      sizeBytes: bytes.length,
      addedAt: DateTime.now(),
      expiresAt: expiresAt,
    );
    final content = await _cipher.sealBytes(bytes, associated: SealedStore.associated(Scopes.fileBytes, file.id));
    await filesDir.create(recursive: true);
    final blob = _blob(file.id);
    await blob.writeAsBytes([...content.nonce, ...content.cipherText], flush: true);
    final sealed = await store.seal(Scopes.files, file.id, file.toJson());
    try {
      await _db.transaction(() async {
        await _db
            .into(_db.customerFiles)
            .insert(
              CustomerFilesCompanion.insert(
                id: file.id,
                nonce: sealed.nonce,
                cipherText: sealed.cipherText,
                customerId: customerId,
                kind: file.kind.name,
                sizeBytes: file.sizeBytes,
                addedAt: file.addedAt,
                expiresAt: Value(expiresAt),
              ),
            );
        await store.logEvent(
          customerId,
          CustomerEventKind.fileAdded,
          file.title.isEmpty ? file.fileName : '${file.title} (${file.fileName})',
        );
      });
    } catch (_) {
      if (blob.existsSync()) await blob.delete();
      rethrow;
    }
    return file;
  }

  /// Decrypts a stored document.
  Future<Uint8List> readFile(CustomerFile file) async {
    final blob = _blob(file.id);
    if (!blob.existsSync()) throw const AppException('The document file is missing from this computer.');
    final data = await blob.readAsBytes();
    if (data.length < 12 + 16) throw const AppException('The document file is damaged.');
    return _cipher.openBytes(
      SealedBox(Uint8List.sublistView(data, 0, 12), Uint8List.sublistView(data, 12)),
      associated: SealedStore.associated(Scopes.fileBytes, file.id),
    );
  }

  /// Records that a document was saved outside the app (it is no longer
  /// encrypted there).
  Future<void> recordExport(CustomerFile file) async {
    await store.logEvent(
      file.customerId,
      CustomerEventKind.fileExported,
      '${file.title.isEmpty ? file.fileName : file.title} saved outside the app',
    );
    await store.audit(AccessAction.fileExported);
  }

  Future<void> deleteFile(CustomerFile file) async {
    await _db.transaction(() async {
      await (_db.delete(_db.customerFiles)..where((t) => t.id.equals(file.id))).go();
      await store.logEvent(
        file.customerId,
        CustomerEventKind.fileDeleted,
        file.title.isEmpty ? file.fileName : '${file.title} (${file.fileName})',
      );
      await store.audit(AccessAction.fileDeleted);
    });
    await deleteBlobs([file.id]);
  }

  Future<void> deleteBlobs(Iterable<String> fileIds) async {
    for (final id in fileIds) {
      final f = _blob(id);
      if (f.existsSync()) await f.delete();
    }
  }

  /// Deletes documents past their keep-until date. Returns how many.
  Future<int> deleteExpiredFiles(DateTime now) async {
    final rows = await (_db.select(_db.customerFiles)..where((t) => t.expiresAt.isSmallerOrEqualValue(now))).get();
    if (rows.isEmpty) return 0;
    await (_db.delete(_db.customerFiles)..where((t) => t.id.isIn(rows.map((r) => r.id)))).go();
    await deleteBlobs(rows.map((r) => r.id));
    return rows.length;
  }

  /// Removes every encrypted document file (used by "erase all").
  Future<void> deleteAllBlobs() async {
    if (filesDir.existsSync()) await filesDir.delete(recursive: true);
  }

  // ------------------------------------------------------------ access log

  Stream<List<AccessLogRow>> watchAccessLog({int limit = 200}) =>
      (_db.select(_db.accessLog)
            ..orderBy([(t) => OrderingTerm.desc(t.at), (t) => OrderingTerm.desc(t.id)])
            ..limit(limit))
          .watch();
}
