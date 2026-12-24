import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_exception.dart';
import '../core/logging/app_logger.dart';
import '../core/providers/core_providers.dart';
import '../features/backup/data/backup_service.dart';
import '../security/app_lock_controller.dart';
import '../security/secure_storage_service.dart';
import '../services/cloud/cloud_service.dart';
import '../services/storage/app_directories.dart';
import 'app.dart';
import 'startup_problem_app.dart';
import 'storage_startup.dart';

/// Resolves everything that needs async setup, then starts the app with
/// those values injected as provider overrides.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureLogging();
  final log = Logger('Bootstrap');

  FlutterError.onError = (details) {
    log.severe('Flutter error', details.exception, details.stack);
    FlutterError.presentError(details);
  };

  // PDFium for the PDF tools (opening, editing and rendering PDFs).
  await pdfrxFlutterInitialize();

  final secure = SecureStorageService();
  final (prefs, dirs, cloud) = await (
    SharedPreferences.getInstance(),
    AppDirectories.resolve(),
    CloudService.initialize(),
  ).wait;

  await _start(secure: secure, prefs: prefs, dirs: dirs, cloud: cloud, log: log);
}

/// Prepares the encrypted database (finishing a staged restore first) and
/// starts the app, or the recovery screen when the database cannot be
/// opened. The recovery screen calls this again after each action.
Future<void> _start({
  required SecureStorageService secure,
  required SharedPreferences prefs,
  required AppDirectories dirs,
  required CloudService cloud,
  required Logger log,
}) async {
  Future<void> again() => _start(secure: secure, prefs: prefs, dirs: dirs, cloud: cloud, log: log);

  final startup = await prepareStorage(dirs, secure, prefs);
  final key = startup.databaseKey;
  if (startup.problem != null || key == null) {
    log.severe('Storage problem at startup: ${startup.problem} ${startup.detail}');
    runApp(
      StartupProblemApp(
        startup: startup,
        onRetry: () => unawaited(again()),
        onRestore: (File file, String password) async {
          try {
            await stageBackupForRestore(dirs: dirs, secure: secure, file: file, password: password);
          } on AppException catch (e) {
            return e.message;
          } catch (e, st) {
            log.severe('Staging the restore failed', e, st);
            return 'The backup could not be restored: $e';
          }
          unawaited(again());
          return null;
        },
        onStartFresh: () async {
          final aside = await startFresh(dirs, secure);
          log.warning('Unreadable database moved to $aside');
          await again();
        },
      ),
    );
    return;
  }

  // Read after prepareStorage: a restore may have brought its own PIN.
  final pinConfigured = await _readPinConfigured(secure, log);

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDirectoriesProvider.overrideWithValue(dirs),
        cloudServiceProvider.overrideWithValue(cloud),
        secureStorageProvider.overrideWithValue(secure),
        pinConfiguredAtStartupProvider.overrideWithValue(pinConfigured),
        databaseKeyProvider.overrideWithValue(key),
        storageStartupProvider.overrideWithValue(startup),
      ],
      child: const SmartDeskApp(),
    ),
  );
}

Future<bool> _readPinConfigured(SecureStorageService secure, Logger log) async {
  try {
    return await secure.read(SecureKeys.pinHash) != null;
  } catch (e) {
    // If the credential store is unavailable, start unlocked rather than
    // locking the operator out with no way to verify a PIN.
    log.warning('Secure storage unavailable at startup', e);
    return false;
  }
}
