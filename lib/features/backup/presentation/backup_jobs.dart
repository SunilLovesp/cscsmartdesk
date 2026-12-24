import 'dart:async';
import 'dart:io';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

import '../../../app/storage_startup.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../../security/secure_storage_service.dart';
import '../../../widgets/app_messenger.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/backup_service.dart';

final _log = Logger('BackupJobs');

/// Tells the operator once what happened to storage at start-up: the
/// database was just encrypted, or a restore was finished.
final storageNoticesProvider = Provider<void>((ref) {
  final s = ref.watch(storageStartupProvider);
  final restored = s.restored;
  if (restored != null) {
    unawaited(ref.read(backupServiceProvider).recordRestoreApplied(restored.createdAt, restored.summary));
  }
  if (!s.encryptedNow && restored == null) return;
  SchedulerBinding.instance.addPostFrameCallback((_) {
    if (restored != null) {
      showAppMessage('Backup restored: ${restored.summary}');
    } else {
      showAppMessage('Your SmartDesk data is now stored encrypted on this computer');
    }
  });
});

/// Daily automatic backup to this computer, when switched on and a password
/// is remembered. Checks a few minutes after start, then every hour.
final autoBackupProvider = Provider<void>((ref) {
  final on = ref.watch(settingsControllerProvider.select((s) => s.autoBackupDaily));
  if (!on) return;
  var running = false;
  Future<void> check() async {
    if (running) return;
    running = true;
    try {
      final service = ref.read(backupServiceProvider);
      final last = await service.lastAutomatic();
      if (last != null && DateTime.now().difference(last) < const Duration(hours: 20)) return;
      final password = await ref.read(secureStorageProvider).read(SecureKeys.backupPassword);
      if (password == null) return;
      final now = DateTime.now();
      final out = ref.read(appDirectoriesProvider).backups.path;
      await service.create(
        File(p.join(out, backupFileName(now, automatic: true))),
        password: password,
        destination: BackupDestination.thisComputer,
        automatic: true,
      );
    } on AppException catch (e) {
      showAppMessage('Automatic backup failed: ${e.message}', error: true);
    } catch (e, st) {
      _log.severe('Automatic backup failed', e, st);
      showAppMessage('Automatic backup failed', error: true);
    } finally {
      running = false;
    }
  }

  final first = Timer(const Duration(minutes: 3), check);
  final hourly = Timer.periodic(const Duration(hours: 1), (_) => check());
  ref.onDispose(() {
    first.cancel();
    hourly.cancel();
  });
});
