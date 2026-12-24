import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/storage_startup.dart';
import '../../database/app_database.dart';
import '../../database/encrypted_database.dart';
import '../../features/applications/data/catalog_seeds.dart';
import '../../features/autofill/data/template_repository.dart';
import '../../features/photo_tools/data/presets_repository.dart';
import '../../features/portals/data/portal_seeds.dart';
import '../../features/snippets/data/snippet_seeds.dart';
import '../../features/wallet/data/wallet_seeds.dart';
import '../../services/storage/app_directories.dart';
import '../platform/app_platform.dart';

/// Providers for objects created once during bootstrap. Values that need
/// async initialisation are resolved in `bootstrap()` and injected with
/// `overrideWithValue`, so the rest of the app can read them synchronously.

final appPlatformProvider = Provider<AppPlatform>((ref) => AppPlatform.detect());

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden in bootstrap'),
);

final appDirectoriesProvider = Provider<AppDirectories>(
  (ref) => throw UnimplementedError('appDirectoriesProvider must be overridden in bootstrap'),
);

/// Key of the encrypted database file, read from the credential store
/// before the app starts (see prepareStorage).
final databaseKeyProvider = Provider<String>(
  (ref) => throw UnimplementedError('databaseKeyProvider must be overridden in bootstrap'),
);

/// What happened to storage at start-up (encrypted now, restore finished).
final storageStartupProvider = Provider<StorageStartup>((ref) => const StorageStartup());

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(
    openEncryptedDatabase(ref.watch(appDirectoriesProvider).databaseFile, ref.watch(databaseKeyProvider)),
    presetSeedRows(),
    templateSeedRows(),
    catalogSeedRows(),
    portalSeedRows(),
    starterPortalLinks(),
    walletSeedRows(),
    snippetSeedRows(),
  );
  ref.onDispose(db.close);
  return db;
});
