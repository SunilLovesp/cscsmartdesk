import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import '../../../database/app_database.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/domain/customer_profile.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../data/crm_repository.dart';
import '../domain/crm_models.dart';

/// Today's date; rebuilds just after midnight so "today" counts roll over.
final todayProvider = Provider<DateTime>((ref) {
  final now = DateTime.now();
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(midnight.difference(now) + const Duration(seconds: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return DateTime(now.year, now.month, now.day);
});

/// Dashboard counts. Plain columns only, so available while locked.
final crmStatsProvider = StreamProvider<CrmStats>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(crmRepositoryProvider).watchStats(today);
});

StreamProvider<List<T>> _unlockedList<T>(Stream<List<T>> Function(CrmRepository repo) watch) =>
    StreamProvider<List<T>>((ref) {
      if (!ref.watch(customerPrivacyProvider)) return Stream.value(<T>[]);
      return watch(ref.watch(crmRepositoryProvider));
    });

/// All applications, decrypted (empty while locked).
final applicationsProvider = _unlockedList((r) => r.watchApplications());

final billsProvider = _unlockedList((r) => r.watchBills());

final paymentsProvider = _unlockedList((r) => r.watchPayments());

/// Bills with their payments, newest first.
final billingProvider = Provider<AsyncValue<List<BillWithPayments>>>((ref) {
  final bills = ref.watch(billsProvider);
  final payments = ref.watch(paymentsProvider);
  if (bills.hasError) return AsyncError(bills.error!, bills.stackTrace!);
  if (payments.hasError) return AsyncError(payments.error!, payments.stackTrace!);
  if (!bills.hasValue || !payments.hasValue) return const AsyncLoading();
  final byBill = <String, List<CustomerPayment>>{};
  for (final p in payments.requireValue) {
    byBill.putIfAbsent(p.billId, () => []).add(p);
  }
  return AsyncData([
    for (final b in [...bills.requireValue]..sort((a, b) => b.number.compareTo(a.number)))
      BillWithPayments(b, (byBill[b.id] ?? [])..sort((x, y) => x.receivedAt.compareTo(y.receivedAt))),
  ]);
});

/// What is going on with one customer, for list badges and the dashboard.
class CustomerSummary {
  const CustomerSummary({
    this.openApplications = 0,
    this.overdueApplications = 0,
    this.followUpsDue = 0,
    this.applications = 0,
    this.billedPaise = 0,
    this.paidPaise = 0,
    this.billsWithDues = 0,
  });

  /// Active: pending work, or approved but not yet delivered.
  final int openApplications;
  final int overdueApplications;
  final int followUpsDue;
  final int applications;
  final int billedPaise;
  final int paidPaise;
  final int billsWithDues;

  int get duePaise => billedPaise - paidPaise;

  CustomerSummary copyWith({
    int? openApplications,
    int? overdueApplications,
    int? followUpsDue,
    int? applications,
    int? billedPaise,
    int? paidPaise,
    int? billsWithDues,
  }) => CustomerSummary(
    openApplications: openApplications ?? this.openApplications,
    overdueApplications: overdueApplications ?? this.overdueApplications,
    followUpsDue: followUpsDue ?? this.followUpsDue,
    applications: applications ?? this.applications,
    billedPaise: billedPaise ?? this.billedPaise,
    paidPaise: paidPaise ?? this.paidPaise,
    billsWithDues: billsWithDues ?? this.billsWithDues,
  );
}

final customerSummariesProvider = Provider<Map<String, CustomerSummary>>((ref) {
  final apps = ref.watch(applicationsProvider).value ?? const [];
  final billing = ref.watch(billingProvider).value ?? const [];
  final reminders = ref.watch(remindersProvider).value ?? const [];
  final now = DateTime.now();
  final out = <String, CustomerSummary>{};
  CustomerSummary of(String id) => out[id] ?? const CustomerSummary();
  for (final a in apps) {
    final s = of(a.customerId);
    out[a.customerId] = s.copyWith(
      applications: s.applications + 1,
      openApplications: s.openApplications + (a.status.isActive ? 1 : 0),
      overdueApplications: s.overdueApplications + (a.isOverdue(now) ? 1 : 0),
    );
  }
  for (final r in reminders) {
    if (!r.isDue(now)) continue;
    final s = of(r.customerId);
    out[r.customerId] = s.copyWith(followUpsDue: s.followUpsDue + 1);
  }
  for (final b in billing) {
    final id = b.bill.customerId;
    if (id == null) continue; // walk-in
    final s = of(id);
    out[id] = s.copyWith(
      billedPaise: s.billedPaise + b.bill.totalPaise,
      paidPaise: s.paidPaise + b.paidPaise,
      billsWithDues: s.billsWithDues + (b.settled ? 0 : 1),
    );
  }
  return out;
});

/// Follow-up reminders, decrypted (empty while locked).
final remindersProvider = _unlockedList((r) => r.watchReminders());

/// The service catalogue. Holds no customer data, so it is not locked.
final catalogProvider = StreamProvider<List<CatalogService>>((ref) => ref.watch(crmRepositoryProvider).watchCatalog());

/// Billed and paid amounts per application, from the bills linked to it.
class ApplicationMoney {
  const ApplicationMoney({this.billedPaise = 0, this.paidPaise = 0, this.bills = const []});
  final int billedPaise;
  final int paidPaise;
  final List<BillWithPayments> bills;

  int get duePaise => billedPaise - paidPaise;

  PaymentStatus statusFor(ServiceApplication a) =>
      PaymentStatus.of(billedPaise: billedPaise, paidPaise: paidPaise, expectedPaise: a.feesPaise);

  /// The bill to record a payment against: the fees bill first.
  BillWithPayments? get billWithDue =>
      (bills.where((b) => !b.settled).toList()..sort((a, b) => a.bill.fromApplicationFees ? -1 : 1)).firstOrNull;
}

final applicationMoneyProvider = Provider<Map<String, ApplicationMoney>>((ref) {
  final out = <String, ApplicationMoney>{};
  for (final b in ref.watch(billingProvider).value ?? const <BillWithPayments>[]) {
    final id = b.bill.applicationId;
    if (id == null) continue;
    final m = out[id] ?? const ApplicationMoney();
    out[id] = ApplicationMoney(
      billedPaise: m.billedPaise + b.bill.totalPaise,
      paidPaise: m.paidPaise + b.paidPaise,
      bills: [...m.bills, b],
    );
  }
  return out;
});

final customerByIdProvider = Provider.family<AsyncValue<CustomerProfile?>, String>(
  (ref, id) => ref.watch(customersProvider).whenData((list) => list.profiles.where((p) => p.id == id).firstOrNull),
);

StreamProvider<List<T>> Function(String) _perCustomer<T>(
  Stream<List<T>> Function(CrmRepository repo, String customerId) watch,
) {
  final family = StreamProvider.family<List<T>, String>((ref, customerId) {
    if (!ref.watch(customerPrivacyProvider)) return Stream.value(<T>[]);
    return watch(ref.watch(crmRepositoryProvider), customerId);
  });
  return family.call;
}

final customerNotesProvider = _perCustomer((r, id) => r.watchNotes(id));
final customerFilesProvider = _perCustomer((r, id) => r.watchFiles(id));
final customerEventsProvider = _perCustomer((r, id) => r.watchEvents(id));

final accessLogProvider = StreamProvider<List<AccessLogRow>>(
  (ref) => ref.watch(crmRepositoryProvider).watchAccessLog(),
);

/// Moves notes kept on older profiles into the notes list, once per unlock.
/// Watched by the customers screen.
final legacyNotesMigrationProvider = Provider<void>((ref) {
  final list = ref.watch(customersProvider).value;
  final pending = [
    for (final p in list?.profiles ?? const <CustomerProfile>[])
      if (p.notes.trim().isNotEmpty && !_notesMoved.contains(p.id)) p,
  ];
  if (pending.isEmpty) return;
  // Remember before the async write, so a rebuild mid-way cannot move the
  // same note twice.
  _notesMoved.addAll(pending.map((p) => p.id));
  unawaited(
    ref.read(customerRepositoryProvider).moveProfileNotes(pending).catchError((Object e) {
      Logger('CRM').warning('Moving profile notes failed', e);
      return 0;
    }),
  );
});

final _notesMoved = <String>{};

/// Splits bills saved before v8 into revenue and government fees, once
/// customer data is unlocked (their items are sealed). Watched by the shell.
final billSplitBackfillProvider = Provider<void>((ref) {
  if (!ref.watch(customerPrivacyProvider)) return;
  unawaited(
    ref.read(crmRepositoryProvider).backfillBillSplits().catchError((Object e) {
      Logger('CRM').warning('Bill split backfill failed', e);
      return 0;
    }),
  );
});
