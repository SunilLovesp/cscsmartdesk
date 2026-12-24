import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../database/app_database.dart';
import '../../smart_browser/presentation/browser_navigation.dart';
import '../domain/portal.dart';

class PortalRejected extends AppException {
  const PortalRejected(super.message);
}

/// Portals for the launcher. Plain data (no customer details).
class PortalRepository {
  PortalRepository(this._db);
  final AppDatabase _db;

  Stream<List<Portal>> watchAll() => (_db.select(
    _db.portals,
  )..orderBy([(t) => OrderingTerm.asc(t.name)])).watch().map((rows) => [for (final r in rows) _fromRow(r)]);

  static Portal _fromRow(PortalRow r) => Portal(
    id: r.id,
    name: r.name,
    url: r.url,
    category: PortalCategory.parse(r.category),
    icon: PortalIcon.parse(r.icon),
    notes: r.notes,
    favorite: r.favorite,
    openCount: r.openCount,
    lastOpenedAt: r.lastOpenedAt,
    lastVerifiedOn: r.lastVerifiedOn,
    verifiedNote: r.verifiedNote,
    builtIn: r.builtIn,
  );

  Future<void> save(Portal p) async {
    final name = p.name.trim();
    if (name.isEmpty) throw const PortalRejected('Enter the portal name.');
    final problem = portalUrlProblem(p.url);
    if (problem != null) throw PortalRejected(problem);
    await _db
        .into(_db.portals)
        .insert(
          PortalsCompanion.insert(
            id: p.id,
            name: name,
            url: p.url.trim(),
            category: p.category.name,
            icon: Value(p.icon?.name ?? ''),
            notes: Value(p.notes.trim()),
            favorite: Value(p.favorite),
            lastVerifiedOn: Value(p.lastVerifiedOn),
            verifiedNote: Value(p.verifiedNote.trim()),
            builtIn: Value(p.builtIn),
            updatedAt: DateTime.now(),
          ),
          // Keep open count and last opened; everything else is replaced.
          onConflict: DoUpdate(
            (_) => PortalsCompanion(
              name: Value(name),
              url: Value(p.url.trim()),
              category: Value(p.category.name),
              icon: Value(p.icon?.name ?? ''),
              notes: Value(p.notes.trim()),
              favorite: Value(p.favorite),
              lastVerifiedOn: Value(p.lastVerifiedOn),
              verifiedNote: Value(p.verifiedNote.trim()),
              updatedAt: Value(DateTime.now()),
            ),
          ),
        );
  }

  Future<void> setFavorite(String id, bool favorite) =>
      (_db.update(_db.portals)..where((t) => t.id.equals(id))).write(PortalsCompanion(favorite: Value(favorite)));

  Future<void> markVerified(String id, {required String note, DateTime? on}) =>
      (_db.update(_db.portals)..where((t) => t.id.equals(id))).write(
        PortalsCompanion(lastVerifiedOn: Value(on ?? DateTime.now()), verifiedNote: Value(note)),
      );

  /// Counts an open. customUpdate (not customStatement) so the lists that
  /// watch this table refresh.
  Future<void> recordOpened(String id) => _db.customUpdate(
    'UPDATE portals SET open_count = open_count + 1, last_opened_at = ?1 WHERE id = ?2',
    variables: [Variable.withDateTime(DateTime.now()), Variable.withString(id)],
    updates: {_db.portals},
    updateKind: UpdateKind.update,
  );

  /// Deletes a portal. Services linked to it keep their portal name.
  Future<void> delete(String id) => (_db.delete(_db.portals)..where((t) => t.id.equals(id))).go();

  /// Re-adds starter portals that were deleted. Returns how many came back.
  Future<int> restoreStarters() async {
    final before = await _count();
    await _db.seedPortals();
    return await _count() - before;
  }

  Future<int> _count() async =>
      (await _db.customSelect('SELECT COUNT(*) AS n FROM portals').getSingle()).read<int>('n');
}

final portalRepositoryProvider = Provider<PortalRepository>((ref) => PortalRepository(ref.watch(appDatabaseProvider)));

final portalsProvider = StreamProvider<List<Portal>>((ref) => ref.watch(portalRepositoryProvider).watchAll());

/// Opens portal and official web addresses. Replaceable in tests.
class PortalLauncher {
  const PortalLauncher();

  /// Where portals normally open (inside SmartDesk, see [InAppPortalLauncher]).
  Future<bool> open(Uri uri) => openExternally(uri);

  /// In the computer's default browser (for a site that needs it).
  Future<bool> openExternally(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Opens portals in SmartDesk's own Smart Browser.
class InAppPortalLauncher extends PortalLauncher {
  const InAppPortalLauncher(this._ref);
  final Ref _ref;

  @override
  Future<bool> open(Uri uri) async => showInSmartBrowser(_ref, uri);
}

final portalLauncherProvider = Provider<PortalLauncher>(InAppPortalLauncher.new);

/// Opens a portal in the Smart Browser and records it as recently used.
/// Only http(s) addresses are opened. SmartDesk does not sign in, fill or
/// automate anything on the site.
Future<bool> openPortal(WidgetRef ref, Portal p) async {
  if (portalUrlProblem(p.url) != null) return false;
  final ok = await ref.read(portalLauncherProvider).open(Uri.parse(p.url.trim()));
  if (ok) await ref.read(portalRepositoryProvider).recordOpened(p.id);
  return ok;
}
