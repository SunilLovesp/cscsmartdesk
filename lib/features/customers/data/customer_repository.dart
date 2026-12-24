import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

import '../../../core/errors/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../../../security/data_cipher.dart';
import '../../crm/data/crm_repository.dart';
import '../../crm/data/sealed_store.dart';
import '../../crm/domain/crm_models.dart';
import '../domain/customer_profile.dart';
import '../domain/data_guards.dart';

/// Decrypted profiles, plus how many records could not be read.
class CustomerList {
  const CustomerList(this.profiles, {this.unreadable = 0});
  final List<CustomerProfile> profiles;
  final int unreadable;
}

/// Profiles rejected by [guardProfile].
class ProfileRejected extends AppException {
  ProfileRejected(this.problems) : super(problems.join('\n'));
  final List<String> problems;
}

/// What a cleanup removed, and what it kept back because the customer still
/// owes money or has an open application.
class CleanupResult {
  const CleanupResult({this.removed = 0, this.kept = 0, this.files = 0});
  final int removed;
  final int kept;
  final int files;
}

/// What deleting a customer also deletes.
class CustomerFootprint {
  const CustomerFootprint({
    this.applications = 0,
    this.openApplications = 0,
    this.bills = 0,
    this.duePaise = 0,
    this.files = 0,
    this.notes = 0,
  });
  final int applications;
  final int openApplications;
  final int bills;
  final int duePaise;
  final int files;
  final int notes;

  /// What is deleted with the customer. Bills and payments are not: they
  /// stay in the accounts without the customer's name.
  String describe() => [
    if (applications > 0) plural(applications, 'application'),
    if (files > 0) plural(files, 'document'),
    if (notes > 0) plural(notes, 'note'),
  ].join(', ');
}

/// Stores customer profiles encrypted. Every save runs [guardProfile], so
/// Aadhaar numbers and secrets cannot be written, whichever screen saves.
///
/// Deleting a customer removes everything linked to them (applications,
/// notes, documents, reminders, history) through ON DELETE CASCADE, plus
/// their encrypted document files. Bills and payments stay in the accounts
/// with the customer link cleared (ON DELETE SET NULL).
class CustomerRepository {
  CustomerRepository(AppDatabase db, DataCipher cipher, {required Directory filesDir, SealedStore? store})
    : _store = store ?? SealedStore(db, cipher),
      _filesDir = filesDir; // ignore: prefer_initializing_formals

  final SealedStore _store;
  final Directory _filesDir;
  static final _log = Logger('CustomerRepository');

  AppDatabase get _db => _store.db;
  DataCipher get _cipher => _store.cipher;
  late final _crm = CrmRepository(_store, _filesDir);

  Stream<CustomerList> watchAll() => _db.select(_db.customerRecords).watch().asyncMap(_decryptAll);

  Future<CustomerList> _decryptAll(List<CustomerRecordRow> rows) async {
    final out = <CustomerProfile>[];
    var bad = 0;
    for (final r in rows) {
      try {
        final json = await _cipher.open(SealedBox(r.nonce, r.cipherText), associated: r.id);
        // The plain column is authoritative: serving a customer (bill,
        // application) updates it without re-encrypting the profile.
        out.add(CustomerProfile.fromJson(jsonDecode(json) as Map<String, dynamic>).copyWith(lastUsedAt: r.lastUsedAt));
      } catch (e) {
        bad++;
        _log.warning('Unreadable customer record', e);
      }
    }
    out.sort((a, b) => (b.lastUsedAt ?? b.updatedAt).compareTo(a.lastUsedAt ?? a.updatedAt));
    return CustomerList(out, unreadable: bad);
  }

  /// Validates, encrypts and saves. Returns the profile as stored (Aadhaar
  /// reduced to last 4) and any automatic changes.
  Future<GuardResult> save(CustomerProfile profile) async {
    final guarded = guardProfile(profile.copyWith(updatedAt: DateTime.now()));
    if (!guarded.ok) throw ProfileRejected(guarded.problems);
    final p = guarded.profile;
    final sealed = await _cipher.seal(jsonEncode(p.toJson()), associated: p.id);
    await _db.transaction(() async {
      final existed =
          await (_db.selectOnly(_db.customerRecords)
                ..addColumns([_db.customerRecords.id])
                ..where(_db.customerRecords.id.equals(p.id)))
              .getSingleOrNull() !=
          null;
      await _db
          .into(_db.customerRecords)
          .insertOnConflictUpdate(
            CustomerRecordsCompanion.insert(
              id: p.id,
              nonce: sealed.nonce,
              cipherText: sealed.cipherText,
              temporary: Value(p.temporary),
              expiresAt: Value(p.expiresAt),
              lastUsedAt: Value(p.lastUsedAt),
              updatedAt: p.updatedAt,
              createdAt: Value(p.createdAt),
            ),
          );
      await _store.logEvent(
        p.id,
        existed ? CustomerEventKind.updated : CustomerEventKind.created,
        existed ? 'Profile updated' : (p.temporary ? 'Added as a temporary customer' : 'Customer added'),
      );
    });
    return guarded;
  }

  /// Marks the profile as used, e.g. for a form-fill session.
  Future<void> markUsed(CustomerProfile p, {String? activity}) async {
    await _store.touchCustomer(p.id);
    if (activity != null) await _store.logEvent(p.id, CustomerEventKind.formFilled, activity);
  }

  /// Moves the single free-text note older profiles had into the notes list
  /// (v5). Returns how many profiles were updated.
  Future<int> moveProfileNotes(List<CustomerProfile> profiles) async {
    var moved = 0;
    for (final profile in profiles.where((p) => p.notes.trim().isNotEmpty)) {
      final now = DateTime.now();
      await _crm.saveNote(
        CustomerNote(
          id: _store.newId(),
          customerId: profile.id,
          text: profile.notes,
          createdAt: profile.updatedAt,
          updatedAt: now,
        ),
      );
      final sealed = await _cipher.seal(jsonEncode(profile.copyWith(notes: '').toJson()), associated: profile.id);
      await (_db.update(_db.customerRecords)..where((t) => t.id.equals(profile.id))).write(
        CustomerRecordsCompanion(nonce: Value(sealed.nonce), cipherText: Value(sealed.cipherText)),
      );
      moved++;
    }
    return moved;
  }

  /// What deleting [customerId] would also remove.
  Future<CustomerFootprint> footprint(String customerId) async {
    final open = ApplicationStatus.sqlList(ApplicationStatus.activeStatuses);
    final r = await _db
        .customSelect(
          '''
SELECT
  (SELECT COUNT(*) FROM customer_applications WHERE customer_id = ?1) AS apps,
  (SELECT COUNT(*) FROM customer_applications WHERE customer_id = ?1 AND status IN ($open)) AS open_apps,
  (SELECT COUNT(*) FROM customer_bills WHERE customer_id = ?1) AS bills,
  (SELECT COALESCE(SUM(b.total_paise), 0) FROM customer_bills b WHERE b.customer_id = ?1)
    - (SELECT COALESCE(SUM(p.amount_paise), 0) FROM customer_payments p WHERE p.customer_id = ?1) AS due,
  (SELECT COUNT(*) FROM customer_files WHERE customer_id = ?1) AS files,
  (SELECT COUNT(*) FROM customer_notes WHERE customer_id = ?1) AS notes
''',
          variables: [Variable.withString(customerId)],
        )
        .getSingle();
    return CustomerFootprint(
      applications: r.read<int>('apps'),
      openApplications: r.read<int>('open_apps'),
      bills: r.read<int>('bills'),
      duePaise: r.read<int>('due'),
      files: r.read<int>('files'),
      notes: r.read<int>('notes'),
    );
  }

  /// Deletes customers and everything linked to them.
  Future<void> deleteMany(Iterable<String> ids, {AccessAction? audit}) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    final fileIds = <String>[];
    await _db.transaction(() async {
      final files =
          await (_db.selectOnly(_db.customerFiles)
                ..addColumns([_db.customerFiles.id])
                ..where(_db.customerFiles.customerId.isIn(list)))
              .get();
      fileIds.addAll(files.map((r) => r.read(_db.customerFiles.id)!));
      await (_db.delete(_db.customerRecords)..where((t) => t.id.isIn(list))).go();
      if (audit != null) await _store.audit(audit, plural(list.length, 'customer'));
    });
    await _crm.deleteBlobs(fileIds);
  }

  Future<void> delete(String id) async {
    final f = await footprint(id);
    await deleteMany([id]);
    await _store.audit(
      AccessAction.customerDeleted,
      [
        f.describe(),
        if (f.bills > 0) '${plural(f.bills, 'bill')} kept without the name',
      ].where((x) => x.isNotEmpty).join(', '),
    );
  }

  /// Temporary profiles there are now.
  Future<int> temporaryCount() async =>
      (await (_db.select(_db.customerRecords)..where((t) => t.temporary.equals(true))).get()).length;

  /// Deletes temporary profiles now ("close the day"), except customers who
  /// still owe money or have an open application.
  Future<CleanupResult> deleteTemporary() async {
    final rows = await (_db.select(_db.customerRecords)..where((t) => t.temporary.equals(true))).get();
    final result = await _deleteUnlessProtected(rows.map((r) => r.id));
    await _store.audit(
      AccessAction.closeDay,
      '${plural(result.removed, 'temporary customer')} removed'
      '${result.kept > 0 ? ', ${result.kept} kept (dues or open applications)' : ''}',
    );
    return result;
  }

  Future<CleanupResult> _deleteUnlessProtected(Iterable<String> candidates) async {
    final ids = candidates.toSet();
    if (ids.isEmpty) return const CleanupResult();
    final keep = (await _crm.protectedCustomerIds()).intersection(ids);
    await deleteMany(ids.difference(keep));
    return CleanupResult(removed: ids.length - keep.length, kept: keep.length);
  }

  /// Deletes all customer data and the encryption key. Nothing previously
  /// stored can be recovered afterwards.
  Future<void> eraseAll() async {
    await _db.transaction(() async {
      // Child tables cascade from customer_records. Bills are kept when one
      // customer is deleted, but here their sealed details become unreadable
      // with the key, so they go too (payments and lines cascade). Expenses
      // and cashbook days hold no customer data and stay.
      await _db.delete(_db.customerBills).go();
      await _db.delete(_db.customerRecords).go();
      await _store.audit(AccessAction.erasedAll);
    });
    await _crm.deleteAllBlobs();
    _store.forgetDecrypted();
    await _cipher.destroyKey();
  }

  /// Removes expired temporary profiles, expired documents and, when
  /// [unusedDays] is set, saved profiles not used for that long. Customers
  /// who owe money or have an open application are kept.
  Future<CleanupResult> cleanup({required DateTime now, int? unusedDays}) async {
    final expired =
        await (_db.selectOnly(_db.customerRecords)
              ..addColumns([_db.customerRecords.id])
              ..where(
                _db.customerRecords.temporary.equals(true) & _db.customerRecords.expiresAt.isSmallerOrEqualValue(now),
              ))
            .get();
    final candidates = {for (final r in expired) r.read(_db.customerRecords.id)!};
    if (unusedDays != null) {
      final cutoff = now.subtract(Duration(days: unusedDays));
      final t = _db.customerRecords;
      final unused =
          await (_db.selectOnly(t)
                ..addColumns([t.id])
                ..where(
                  t.temporary.equals(false) &
                      (t.lastUsedAt.isSmallerThanValue(cutoff) |
                          (t.lastUsedAt.isNull() & t.updatedAt.isSmallerThanValue(cutoff))),
                ))
              .get();
      candidates.addAll(unused.map((r) => r.read(t.id)!));
    }
    final result = await _deleteUnlessProtected(candidates);
    final files = await _crm.deleteExpiredFiles(now);
    if (result.removed > 0 || files > 0) {
      await _store.audit(
        AccessAction.cleanup,
        [
          if (result.removed > 0) '${plural(result.removed, 'customer')} removed',
          if (files > 0) '${plural(files, 'expired document')} removed',
        ].join(', '),
      );
    }
    return CleanupResult(removed: result.removed, kept: result.kept, files: files);
  }
}

/// Shared by the customer and CRM repositories (one decryption cache).
final sealedStoreProvider = Provider<SealedStore>(
  (ref) => SealedStore(ref.watch(appDatabaseProvider), ref.watch(dataCipherProvider)),
);

/// Encrypted customer documents live here, inside the app's own folder.
final customerFilesDirProvider = Provider<Directory>(
  (ref) => Directory(p.join(ref.watch(appDirectoriesProvider).support.path, 'customer_files')),
);

final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => CustomerRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(dataCipherProvider),
    store: ref.watch(sealedStoreProvider),
    filesDir: ref.watch(customerFilesDirProvider),
  ),
);

final crmRepositoryProvider = Provider<CrmRepository>(
  (ref) => CrmRepository(ref.watch(sealedStoreProvider), ref.watch(customerFilesDirProvider)),
);
