import 'dart:convert';
import 'dart:io';

import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/crm/data/crm_repository.dart';
import 'package:cscsmartdesk/features/crm/data/sealed_store.dart';
import 'package:cscsmartdesk/features/crm/domain/crm_models.dart';
import 'package:cscsmartdesk/features/crm/presentation/crm_providers.dart';
import 'package:cscsmartdesk/features/customers/data/customer_repository.dart';
import 'package:cscsmartdesk/features/customers/domain/customer_profile.dart';
import 'package:cscsmartdesk/features/customers/domain/data_guards.dart';
import 'package:cscsmartdesk/security/data_cipher.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

CustomerProfile person(String id, {String name = 'Sunita Devi', bool temporary = false, DateTime? expiresAt}) =>
    CustomerProfile(
      id: id,
      fullName: name,
      mobile: '9812345678',
      address: const PostalAddress(district: 'Hisar', state: 'Haryana'),
      temporary: temporary,
      expiresAt: expiresAt,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

class Env {
  Env._(this.db, this.secure, this.dir, this.dbFile) {
    store = SealedStore(db, DataCipher(secure));
    customers = CustomerRepository(db, store.cipher, store: store, filesDir: Directory('${dir.path}/files'));
    crm = CrmRepository(store, Directory('${dir.path}/files'));
  }

  static Future<Env> create({bool onDisk = false}) async {
    final dir = await Directory.systemTemp.createTemp('crm');
    final file = File('${dir.path}/db.sqlite');
    final db = AppDatabase(onDisk ? NativeDatabase(file) : NativeDatabase.memory());
    return Env._(db, InMemorySecureStorage(), dir, file);
  }

  final AppDatabase db;
  final InMemorySecureStorage secure;
  final Directory dir;
  final File dbFile;
  late final SealedStore store;
  late final CustomerRepository customers;
  late final CrmRepository crm;

  ServiceApplication app(String customerId, {ApplicationStatus status = ApplicationStatus.submitted}) =>
      ServiceApplication(
        id: store.newId(),
        customerId: customerId,
        service: 'PAN card – new',
        portal: 'NSDL',
        referenceNumber: 'ACK8812345',
        status: status,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

  CustomerBill bill(String customerId, List<int> amounts) => CustomerBill(
    id: store.newId(),
    customerId: customerId,
    number: 0,
    items: [for (final (i, a) in amounts.indexed) BillItem(description: 'Service charge ${i + 1}', amountPaise: a)],
    billedOn: DateTime.now(),
    createdAt: DateTime.now(),
  );

  CustomerPayment pay(String billId, int paise, {PaymentMethod method = PaymentMethod.cash}) => CustomerPayment(
    id: store.newId(),
    customerId: '',
    billId: billId,
    amountPaise: paise,
    method: method,
    reference: 'UPI-REF-77123',
    receivedAt: DateTime.now(),
  );

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle()).read<int>('n');

  Future<void> dispose() async {
    await db.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('money', () {
    test('Indian rupee formatting and parsing', () {
      expect(formatInr(0), '₹0');
      expect(formatInr(5000), '₹50');
      expect(formatInr(12345678), '₹1,23,456.78');
      expect(formatInr(1000000000), '₹1,00,00,000');
      expect(formatInr(99950, forceDecimals: true), '₹999.50');
      expect(formatInr(-2500), '−₹25');
      expect(parseInr('₹1,250.5'), 125050);
      expect(parseInr('99'), 9900);
      expect(parseInr('12.345'), isNull);
      expect(parseInr('abc'), isNull);
      expect(parseInr(''), isNull);
    });
  });

  group('free-text guard', () {
    test('Aadhaar numbers and written-down secrets are refused; postal PIN codes are fine', () async {
      final env = await Env.create();
      await env.customers.save(person('c1'));
      // 2345 6789 0124 with a valid Verhoeff check digit.
      String aadhaar() {
        for (var d = 0; d <= 9; d++) {
          if (looksLikeAadhaar('23456789012$d')) return '23456789012$d';
        }
        throw StateError('unreachable');
      }

      final note = CustomerNote(
        id: 'n',
        customerId: 'c1',
        text: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      for (final bad in ['Aadhaar ${aadhaar()}', 'OTP 482913', 'password: Ram@123', 'UPI PIN 4455', 'mpin=1234']) {
        await expectLater(env.crm.saveNote(note.copyWith(text: bad)), throwsA(isA<LedgerRejected>()), reason: bad);
      }
      await expectLater(
        env.crm.saveApplication(env.app('c1').copyWith(referenceNumber: aadhaar())),
        throwsA(isA<LedgerRejected>()),
      );
      for (final ok in ['Address PIN 124001', 'Aadhaar last 4: 0124', 'OTP sent to mobile, will call back']) {
        await env.crm.saveNote(note.copyWith(id: ok, text: ok));
      }
      expect((await env.crm.watchNotes('c1').first).length, 3);
      await env.dispose();
    });
  });

  group('ledger', () {
    late Env env;
    setUp(() async => env = await Env.create());
    tearDown(() => env.dispose());

    test('bills are numbered in order; payments cannot exceed what is due', () async {
      await env.customers.save(person('c1'));
      final b1 = await env.crm.addBill(env.bill('c1', [10000, 5000]), paidNow: env.pay('', 4000));
      final b2 = await env.crm.addBill(env.bill('c1', [2000]));
      expect([b1.number, b2.number], [1, 2]);
      expect(b1.totalPaise, 15000);

      await expectLater(env.crm.addPayment(env.pay(b1.id, 11001)), throwsA(isA<LedgerRejected>()));
      await env.crm.addPayment(env.pay(b1.id, 11000, method: PaymentMethod.upi));
      await expectLater(env.crm.addPayment(env.pay(b1.id, 1)), throwsA(isA<LedgerRejected>()), reason: 'settled');
      await expectLater(
        env.crm.addBill(env.bill('c1', [0])),
        throwsA(isA<LedgerRejected>()),
        reason: 'zero amount item',
      );

      final payments = await env.crm.watchPayments().first;
      expect(payments.map((p) => p.amountPaise).toList()..sort(), [4000, 11000]);
      expect(payments.every((p) => p.customerId == 'c1'), isTrue, reason: 'customer taken from the bill');

      final stats = await env.crm.watchStats(DateTime.now()).first;
      expect(stats.pendingPaise, 2000);
      expect(stats.billsWithDues, 1);
      expect(stats.customersWithDues, 1);
      expect(stats.collectedTodayPaise, 15000);
    });

    test('the database refuses non-positive amounts even if code is bypassed', () async {
      await env.customers.save(person('c1'));
      final b = await env.crm.addBill(env.bill('c1', [500]));
      await expectLater(
        env.db.customStatement(
          'INSERT INTO customer_payments (id, nonce, cipher_text, customer_id, bill_id, amount_paise, method, received_at) '
          "VALUES ('x', x'00', x'00', 'c1', '${b.id}', -5, 'cash', 0)",
        ),
        throwsA(anything),
      );
      await expectLater(
        env.db.customStatement(
          'INSERT INTO customer_payments (id, nonce, cipher_text, customer_id, bill_id, amount_paise, method, received_at) '
          "VALUES ('y', x'00', x'00', 'nobody', '${b.id}', 5, 'cash', 0)",
        ),
        throwsA(anything),
        reason: 'foreign keys are enforced',
      );
    });

    test('dashboard counts', () async {
      await env.customers.save(person('c1'));
      await env.customers.save(person('c2'));
      await env.crm.saveApplication(env.app('c1'));
      await env.crm.saveApplication(env.app('c1', status: ApplicationStatus.approved));
      final late = env.app('c2').copyWith(expectedOn: DateTime.now().subtract(const Duration(days: 1)));
      await env.crm.saveApplication(late);
      await env.crm.saveReminder(
        CustomerReminder(
          id: 'r1',
          customerId: 'c2',
          applicationId: late.id,
          dueAt: DateTime.now().subtract(const Duration(hours: 1)),
          createdAt: DateTime.now(),
        ),
      );

      final s = await env.crm.watchStats(DateTime.now()).first;
      expect(s.totalCustomers, 2);
      expect(s.newToday, 2);
      expect(s.pendingApplications, 2);
      expect(s.completedApplications, 1);
      expect(s.overdueApplications, 1);
      expect(s.followUpsDue, 1);
      expect(s.servedToday, 2, reason: 'adding an application marks the customer as served');

      final tomorrow = DateTime.now().add(const Duration(days: 1));
      expect((await env.crm.watchStats(tomorrow).first).newToday, 0);
    });

    test('history records what was done, in order, encrypted', () async {
      await env.customers.save(person('c1'));
      final a = env.app('c1');
      await env.crm.saveApplication(a);
      await env.crm.saveApplication(a.copyWith(status: ApplicationStatus.approved), previous: a);
      final bill = await env.crm.addBill(env.bill('c1', [15000]));
      await env.crm.addPayment(env.pay(bill.id, 5000, method: PaymentMethod.upi));
      await env.crm.saveNote(
        CustomerNote(
          id: 'n1',
          customerId: 'c1',
          text: 'Prefers Hindi',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        isNew: true,
      );
      await env.customers.markUsed(person('c1'), activity: 'Form assistant: Personal details');

      final events = await env.crm.watchEvents('c1').first;
      final texts = events.map((e) => e.text).toList();
      expect(events.map((e) => e.kind).toSet(), {
        CustomerEventKind.created,
        CustomerEventKind.applicationAdded,
        CustomerEventKind.applicationStatus,
        CustomerEventKind.billAdded,
        CustomerEventKind.paymentReceived,
        CustomerEventKind.noteAdded,
        CustomerEventKind.formFilled,
      });
      expect(texts, contains('PAN card – new: Submitted → Approved'));
      expect(texts, contains('₹50 by UPI for Bill #0001 · ₹100 still due'));
      expect(events.first.at.isAfter(events.last.at) || events.first.at == events.last.at, isTrue);
    });
  });

  group('application tracker', () {
    late Env env;
    setUp(() async => env = await Env.create());
    tearDown(() => env.dispose());

    Future<ApplicationMoney> moneyOf(String appId) async {
      final bills = await env.crm.watchBills().first;
      final payments = await env.crm.watchPayments().first;
      var billed = 0, paid = 0;
      for (final b in bills.where((b) => b.applicationId == appId)) {
        billed += b.totalPaise;
        paid += payments.where((p) => p.billId == b.id).fold(0, (s, p) => s + p.amountPaise);
      }
      return ApplicationMoney(billedPaise: billed, paidPaise: paid);
    }

    test('charges become a linked bill that follows edits; payment status comes from it', () async {
      await env.customers.save(person('c1'));
      var a = env.app('c1').copyWith(serviceChargePaise: 5000, governmentFeePaise: 10700);
      a = await env.crm.saveApplication(a, paidNow: const PaymentNow(10000, method: PaymentMethod.upi));
      var m = await moneyOf(a.id);
      expect((m.billedPaise, m.paidPaise), (15700, 10000));
      expect(m.statusFor(a), PaymentStatus.partlyPaid);
      final bill = (await env.crm.watchBills().first).single;
      expect(bill.fromApplicationFees, isTrue);
      expect(bill.items.map((i) => i.description), [
        'Service charge · PAN card – new',
        'Government fee · PAN card – new',
      ]);

      // Raising the charge updates the same bill; paying the rest settles it.
      final raised = await env.crm.saveApplication(a.copyWith(serviceChargePaise: 7000), previous: a);
      m = await moneyOf(a.id);
      expect(m.billedPaise, 17700);
      expect((await env.crm.watchBills().first).length, 1, reason: 'no second bill');
      await env.crm.saveApplication(raised, previous: raised, paidNow: const PaymentNow(7700));
      m = await moneyOf(a.id);
      expect(m.statusFor(raised), PaymentStatus.paid);

      // Charges cannot drop below what was received.
      await expectLater(
        env.crm.saveApplication(raised.copyWith(serviceChargePaise: 0, governmentFeePaise: 1000), previous: raised),
        throwsA(isA<LedgerRejected>()),
      );
      // Overpaying is refused.
      await expectLater(
        env.crm.saveApplication(raised, previous: raised, paidNow: const PaymentNow(1)),
        throwsA(isA<LedgerRejected>()),
      );
    });

    test('no charges: no bill, "No charge"; removing unpaid charges removes the bill', () async {
      await env.customers.save(person('c1'));
      final free = await env.crm.saveApplication(env.app('c1'));
      expect(await env.crm.watchBills().first, isEmpty);
      expect((await moneyOf(free.id)).statusFor(free), PaymentStatus.noCharge);
      await expectLater(
        env.crm.saveApplication(free, previous: free, paidNow: const PaymentNow(100)),
        throwsA(isA<LedgerRejected>()),
      );

      final charged = await env.crm.saveApplication(free.copyWith(serviceChargePaise: 3000), previous: free);
      expect((await moneyOf(free.id)).statusFor(charged), PaymentStatus.unpaid);
      await env.crm.saveApplication(charged.copyWith(serviceChargePaise: 0), previous: charged);
      expect(await env.crm.watchBills().first, isEmpty);
    });

    test('closed date, overdue and today\'s submissions', () async {
      await env.customers.save(person('c1'));
      final now = DateTime.now();
      final a = await env.crm.saveApplication(
        env.app('c1').copyWith(submittedOn: now, expectedOn: now.subtract(const Duration(days: 2))),
      );
      expect(a.isOverdue(now), isTrue);
      var s = await env.crm.watchStats(now).first;
      expect((s.overdueApplications, s.submittedToday, s.pendingApplications), (1, 1, 1));

      // Approved but not delivered is still active (and still overdue).
      final approved = await env.crm.saveApplication(a.copyWith(status: ApplicationStatus.approved), previous: a);
      expect(approved.closedOn, isNotNull);
      s = await env.crm.watchStats(now).first;
      expect((s.overdueApplications, s.pendingApplications, s.completedApplications), (1, 0, 1));
      expect(await env.crm.protectedCustomerIds(), {'c1'}, reason: 'not delivered yet');

      final delivered = await env.crm.saveApplication(
        approved.copyWith(status: ApplicationStatus.delivered),
        previous: approved,
      );
      s = await env.crm.watchStats(now).first;
      expect(s.overdueApplications, 0);
      expect(await env.crm.protectedCustomerIds(), isEmpty);

      final reopened = await env.crm.saveApplication(
        delivered.copyWith(status: ApplicationStatus.underReview),
        previous: delivered,
      );
      expect(reopened.closedOn, isNull);
      final stored = (await env.crm.watchApplications().first).single;
      expect(stored.status, ApplicationStatus.underReview);
    });

    test('reminders: announced once when due, re-armed when moved, notes encrypted', () async {
      await env.customers.save(person('c1'));
      final now = DateTime.now();
      final r = CustomerReminder(
        id: 'r1',
        customerId: 'c1',
        dueAt: now.subtract(const Duration(minutes: 1)),
        note: 'Call about photo',
        createdAt: now,
      );
      await env.crm.saveReminder(r, isNew: true);
      await env.crm.saveReminder(r.copyWith(id: 'r2', dueAt: now.add(const Duration(days: 2))));
      expect(await env.crm.takeNewlyDueReminders(now), 1);
      expect(await env.crm.takeNewlyDueReminders(now), 0, reason: 'announced once');

      final list = await env.crm.watchReminders().first;
      expect(list.firstWhere((x) => x.id == 'r1').note, 'Call about photo');
      final raw = await env.db.customSelect("SELECT cipher_text FROM customer_reminders WHERE id = 'r1'").getSingle();
      expect(latin1.decode(raw.read<Uint8List>('cipher_text'), allowInvalid: true).contains('photo'), isFalse);

      // Snoozed into the past again (a moved date) → announced again.
      await env.crm.saveReminder(
        list.first.copyWith(dueAt: now.subtract(const Duration(seconds: 5)), notifiedAt: null),
      );
      expect(await env.crm.takeNewlyDueReminders(now), 1);
      await env.crm.setReminderDone(list.first, done: true);
      expect((await env.crm.watchStats(now).first).followUpsDue, 0);
      await expectLater(env.crm.saveReminder(r.copyWith(id: 'r3', note: 'OTP 112233')), throwsA(isA<LedgerRejected>()));
    });

    test('catalogue: validated; plain names', () async {
      await env.crm.saveCatalogService(
        const CatalogService(
          id: 's1',
          name: ' Income certificate ',
          portal: 'State e-District',
          serviceChargePaise: 3000,
          typicalDays: 7,
        ),
      );
      final list = await env.crm.watchCatalog().first;
      expect(list.single.name, 'Income certificate');
      await expectLater(
        env.crm.saveCatalogService(const CatalogService(id: 's2', name: '')),
        throwsA(isA<LedgerRejected>()),
      );
      await expectLater(
        env.crm.saveCatalogService(const CatalogService(id: 's3', name: 'X', serviceChargePaise: -1)),
        throwsA(isA<LedgerRejected>()),
      );
    });

    test('v5 status names in old payloads still read', () {
      expect(ApplicationStatus.parse('inProcess'), ApplicationStatus.underReview);
      expect(ApplicationStatus.parse('actionNeeded'), ApplicationStatus.pending);
      expect(ApplicationStatus.parse('completed'), ApplicationStatus.approved);
      final legacy = ServiceApplication.fromJson({
        'id': 'a',
        'customerId': 'c',
        'service': 'x',
        'status': 'inProcess',
        'followUpOn': '2026-12-20T00:00:00.000',
        'createdAt': '2026-12-20T00:00:00.000',
        'updatedAt': '2026-12-20T00:00:00.000',
      });
      expect(legacy.status, ApplicationStatus.underReview);
    });
  });

  group('documents', () {
    late Env env;
    setUp(() async => env = await Env.create());
    tearDown(() => env.dispose());

    test('files are encrypted on disk, bound to their id, and round-trip', () async {
      await env.customers.save(person('c1'));
      final content = Uint8List.fromList(utf8.encode('%PDF-1.4 PAN ABCDE1234F Sunita Devi'));
      final f = await env.crm.addFile(customerId: 'c1', fileName: 'pan.pdf', bytes: content, title: 'PAN card');
      expect(f.kind, CustomerFileKind.pdf);

      final blob = File('${env.dir.path}/files/${f.id}.bin');
      final onDisk = latin1.decode(blob.readAsBytesSync());
      expect(onDisk.contains('ABCDE1234F'), isFalse);
      expect(onDisk.contains('PDF'), isFalse);
      expect(await env.crm.readFile(f), content);

      // A blob swapped under another record's id does not open.
      final other = await env.crm.addFile(customerId: 'c1', fileName: 'x.jpg', bytes: Uint8List.fromList([1, 2, 3]));
      blob.copySync('${env.dir.path}/files/${other.id}.bin');
      await expectLater(env.crm.readFile(other), throwsA(anything));

      await expectLater(
        env.crm.addFile(customerId: 'c1', fileName: 'big.pdf', bytes: Uint8List(maxCustomerFileBytes + 1)),
        throwsA(isA<LedgerRejected>()),
      );
    });

    test('expired documents are removed by cleanup', () async {
      await env.customers.save(person('c1'));
      final now = DateTime.now();
      final f = await env.crm.addFile(
        customerId: 'c1',
        fileName: 'aadhaar.pdf',
        bytes: Uint8List.fromList([1, 2, 3]),
        expiresAt: now.subtract(const Duration(minutes: 1)),
      );
      await env.crm.addFile(customerId: 'c1', fileName: 'photo.jpg', bytes: Uint8List.fromList([4]));
      final r = await env.customers.cleanup(now: now);
      expect(r.files, 1);
      expect(File('${env.dir.path}/files/${f.id}.bin').existsSync(), isFalse);
      expect((await env.crm.watchFiles('c1').first).map((x) => x.fileName), ['photo.jpg']);
    });
  });

  group('deletion and cleanup', () {
    late Env env;
    setUp(() async => env = await Env.create());
    tearDown(() => env.dispose());

    test('deleting a customer removes their records but keeps bills in the accounts; the log keeps no names', () async {
      await env.customers.save(person('c1'));
      await env.customers.save(person('c2', name: 'Other Person'));
      await env.crm.saveApplication(env.app('c1'));
      final bill = await env.crm.addBill(env.bill('c1', [1000]), paidNow: env.pay('', 1000));
      expect(bill.number, 1);
      final f = await env.crm.addFile(customerId: 'c1', fileName: 'a.jpg', bytes: Uint8List.fromList([9, 9]));
      await env.crm.saveNote(
        CustomerNote(id: 'n', customerId: 'c1', text: 'x', createdAt: DateTime.now(), updatedAt: DateTime.now()),
      );

      final footprint = await env.customers.footprint('c1');
      expect(footprint.describe(), '1 application, 1 document, 1 note');
      expect(footprint.bills, 1);
      await env.customers.delete('c1');

      for (final t in ['customer_applications', 'customer_notes', 'customer_files']) {
        expect(await env.count(t), 0, reason: t);
      }
      // Accounts keep the bill and payment, without the customer link.
      expect(await env.count('customer_bills'), 1);
      expect(await env.count('customer_payments'), 1);
      expect(
        (await env.db
                .customSelect('SELECT COUNT(*) AS n FROM customer_bills WHERE customer_id IS NOT NULL')
                .getSingle())
            .read<int>('n'),
        0,
      );
      expect(
        (await env.db.customSelect("SELECT COUNT(*) AS n FROM customer_events WHERE customer_id = 'c1'").getSingle())
            .read<int>('n'),
        0,
      );
      expect(File('${env.dir.path}/files/${f.id}.bin').existsSync(), isFalse);
      expect(await env.count('customer_records'), 1, reason: 'the other customer is untouched');

      final log = await env.crm.watchAccessLog().first;
      expect(log.first.action, AccessAction.customerDeleted.name);
      expect(log.first.detail, '1 application, 1 document, 1 note, 1 bill kept without the name');
      expect(log.any((l) => l.detail.contains('Sunita')), isFalse);
    });

    test('cleanup and close-the-day keep customers who owe money or have open applications', () async {
      final now = DateTime.now();
      final past = now.subtract(const Duration(minutes: 5));
      await env.customers.save(person('owes', temporary: true, expiresAt: past));
      await env.customers.save(person('open-app', temporary: true, expiresAt: past));
      await env.customers.save(person('done', temporary: true, expiresAt: past));
      await env.customers.save(person('today', temporary: true, expiresAt: now.add(const Duration(hours: 2))));
      await env.crm.addBill(env.bill('owes', [5000]), paidNow: env.pay('', 1000));
      await env.crm.saveApplication(env.app('open-app'));
      final settled = await env.crm.addBill(env.bill('done', [100]));
      await env.crm.addPayment(env.pay(settled.id, 100));

      final r = await env.customers.cleanup(now: now);
      expect((r.removed, r.kept), (1, 2));
      final left = (await env.customers.watchAll().first).profiles.map((p) => p.id).toSet();
      expect(left, {'owes', 'open-app', 'today'});

      final day = await env.customers.deleteTemporary();
      expect((day.removed, day.kept), (1, 2));
    });

    test('erase all removes every record, every file and the key', () async {
      await env.customers.save(person('c1'));
      await env.crm.addBill(env.bill('c1', [100]));
      await env.crm.addFile(customerId: 'c1', fileName: 'a.png', bytes: Uint8List.fromList([1]));
      await env.customers.eraseAll();
      expect(await env.count('customer_records'), 0);
      expect(await env.count('customer_bills'), 0);
      expect(await env.count('customer_events'), 0);
      expect(Directory('${env.dir.path}/files').existsSync(), isFalse);
      expect(await env.secure.read(DataCipher.keyName), isNull);
      final log = await env.crm.watchAccessLog().first;
      expect(log.first.action, AccessAction.erasedAll.name);
    });

    test('notes kept on older profiles move into the notes list once', () async {
      await env.customers.save(person('c1').copyWith(notes: 'Old remark from v4'));
      final profiles = (await env.customers.watchAll().first).profiles;
      expect(await env.customers.moveProfileNotes(profiles), 1);
      final after = (await env.customers.watchAll().first).profiles;
      expect(after.single.notes, '');
      expect(await env.customers.moveProfileNotes(after), 0);
      expect((await env.crm.watchNotes('c1').first).single.text, 'Old remark from v4');
    });
  });

  test('nothing typed about a customer is readable in the database file', () async {
    final env = await Env.create(onDisk: true);
    await env.customers.save(person('c1'));
    final a = env.app('c1').copyWith(notes: 'Biometric pending at Hisar');
    await env.crm.saveApplication(a);
    await env.crm.addBill(env.bill('c1', [15000]), paidNow: env.pay('', 5000));
    await env.crm.saveNote(
      CustomerNote(
        id: 'n1',
        customerId: 'c1',
        text: 'Comes on Tuesdays',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      isNew: true,
    );
    await env.crm.addFile(customerId: 'c1', fileName: 'ration_card.pdf', bytes: Uint8List.fromList([1, 2]));
    await env.db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    await env.db.close();
    final raw = latin1.decode(await env.dbFile.readAsBytes());
    for (final secret in [
      'Sunita',
      '9812345678',
      'PAN card',
      'ACK8812345',
      'NSDL',
      'Biometric',
      'Service charge',
      'UPI-REF',
      'Tuesdays',
      'ration_card',
    ]) {
      expect(raw.contains(secret), isFalse, reason: '"$secret" must not appear in the file');
    }
    await env.dir.delete(recursive: true);
  });

  test('a row moved onto another id does not decrypt', () async {
    final env = await Env.create();
    await env.customers.save(person('c1'));
    final a = env.app('c1');
    await env.crm.saveApplication(a);
    await env.crm.saveApplication(env.app('c1').copyWith(service: 'Other'));
    final rows = await env.db.select(env.db.customerApplications).get();
    // Copy the first row's ciphertext over the second.
    await (env.db.update(env.db.customerApplications)..where((t) => t.id.equals(rows[1].id))).write(
      CustomerApplicationsCompanion(nonce: Value(rows[0].nonce), cipherText: Value(rows[0].cipherText)),
    );
    env.store.forgetDecrypted();
    final apps = await env.crm.watchApplications().first;
    expect(apps.length, 1, reason: 'the tampered row is skipped, not shown with another record\'s data');
    await env.dispose();
  });
}
