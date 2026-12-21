import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:logging/logging.dart';
import 'package:uuid/uuid.dart';

import '../../../database/app_database.dart';
import '../../../security/data_cipher.dart';
import '../domain/crm_models.dart';

/// Shared plumbing for encrypted customer records: sealing JSON payloads,
/// opening them (with a cache, so a change to one row does not re-decrypt
/// the whole table), writing history and the access log.
class SealedStore {
  SealedStore(this.db, this.cipher);
  final AppDatabase db;
  final DataCipher cipher;
  static final _log = Logger('SealedStore');
  static const _uuid = Uuid();

  /// Decrypted payloads by scope, keyed by "id:nonce". Cleared on lock.
  final _cache = <String, Map<String, Object>>{};

  String newId() => _uuid.v4();

  /// The associated data binds a payload to its table and row: a ciphertext
  /// moved to another row or table fails to open.
  static String associated(String scope, String id) => '$scope:$id';

  Future<SealedBox> seal(String scope, String id, Map<String, dynamic> json) =>
      cipher.seal(jsonEncode(json), associated: associated(scope, id));

  /// Opens every row of a table. Unreadable rows are skipped (and logged);
  /// cache entries for rows no longer present are dropped. [cacheScope]
  /// separates caches for per-customer queries on the same table.
  Future<List<T>> openAll<T extends Object>(
    String scope,
    Iterable<(String id, Uint8List nonce, Uint8List cipherText)> rows,
    T Function(Map<String, dynamic> json) decode, {
    String? cacheScope,
  }) async {
    final cacheKey = cacheScope ?? scope;
    final previous = _cache[cacheKey] ?? const {};
    final next = <String, Object>{};
    final out = <T>[];
    for (final (id, nonce, cipherText) in rows) {
      final key = '$id:${base64Encode(nonce)}';
      var value = previous[key];
      if (value is! T) {
        try {
          final json = await cipher.open(SealedBox(nonce, cipherText), associated: associated(scope, id));
          value = decode(jsonDecode(json) as Map<String, dynamic>);
        } catch (e) {
          _log.warning('Unreadable $scope record', e);
          continue;
        }
      }
      next[key] = value;
      out.add(value);
    }
    _cache[cacheKey] = next;
    return out;
  }

  /// Forgets everything decrypted (called when customer data locks).
  void forgetDecrypted() => _cache.clear();

  /// Adds a line to the customer's history.
  /// Does nothing for walk-in records ([customerId] null).
  Future<void> logEvent(String? customerId, CustomerEventKind kind, String text, {DateTime? at}) async {
    if (customerId == null) return;
    final event = CustomerEvent(id: newId(), customerId: customerId, kind: kind, text: text, at: at ?? DateTime.now());
    final sealed = await seal(Scopes.events, event.id, event.toJson());
    await db
        .into(db.customerEvents)
        .insert(
          CustomerEventsCompanion.insert(
            id: event.id,
            nonce: sealed.nonce,
            cipherText: sealed.cipherText,
            customerId: customerId,
            kind: kind.name,
            at: event.at,
          ),
        );
  }

  /// Marks the customer as served now ("recently served", unused cleanup).
  Future<void> touchCustomer(String? customerId, [DateTime? at]) async {
    if (customerId == null) return;
    await (db.update(
      db.customerRecords,
    )..where((t) => t.id.equals(customerId))).write(CustomerRecordsCompanion(lastUsedAt: Value(at ?? DateTime.now())));
  }

  /// Records an action in the access log. [detail] must not contain
  /// customer details: counts and outcomes only.
  Future<void> audit(AccessAction action, [String detail = '']) => db
      .into(db.accessLog)
      .insert(AccessLogCompanion.insert(at: DateTime.now(), action: action.name, detail: Value(detail)));
}

/// Associated-data scopes, one per table.
abstract final class Scopes {
  static const applications = 'applications';
  static const bills = 'bills';
  static const payments = 'payments';
  static const notes = 'notes';
  static const files = 'files';
  static const fileBytes = 'file-bytes';
  static const events = 'events';
  static const reminders = 'reminders';
}

String plural(int n, String one, [String? many]) => '$n ${n == 1 ? one : (many ?? '${one}s')}';
