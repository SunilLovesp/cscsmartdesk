import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/logging/app_logger.dart';
import '../core/providers/core_providers.dart';
import '../security/app_lock_controller.dart';
import '../security/secure_storage_service.dart';
import '../services/cloud/cloud_service.dart';
import '../services/storage/app_directories.dart';
import 'app.dart';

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
  final (prefs, dirs, cloud, pinConfigured) = await (
    SharedPreferences.getInstance(),
    AppDirectories.resolve(),
    CloudService.initialize(),
    _readPinConfigured(secure, log),
  ).wait;

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDirectoriesProvider.overrideWithValue(dirs),
        cloudServiceProvider.overrideWithValue(cloud),
        secureStorageProvider.overrideWithValue(secure),
        pinConfiguredAtStartupProvider.overrideWithValue(pinConfigured),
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
