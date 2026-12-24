/// App-wide constants. Values that vary per build belong in `AppConfig`.
abstract final class AppConstants {
  static const appName = 'CSC SmartDesk';
  static const databaseName = 'cscsmartdesk';

  /// Sub-folder (inside the app support directory) holding imported files.
  static const managedFilesFolder = 'managed_files';

  /// Sub-folder for scanner output before it is imported.
  static const scanStagingFolder = 'scans';

  /// PBKDF2 iterations for the local unlock PIN.
  static const pinHashIterations = 120000;
  static const pinMinLength = 4;
  static const pinMaxLength = 8;
}

/// Keys used in secure storage. Keep in one place so they can be audited.
abstract final class SecureKeys {
  static const pinHash = 'security.pin_hash';
  static const pinSalt = 'security.pin_salt';
  static const installId = 'device.install_id';

  /// 256-bit key of the encrypted database file (hex).
  static const databaseKey = 'database.key.v1';

  /// Remembered only when automatic backups are switched on.
  static const backupPassword = 'backup.password';

  // A restore waiting for the next start: the backup's keys and PIN.
  static const restoreDataKey = 'restore.pending.data_key';
  static const restoreDbKey = 'restore.pending.db_key';
  static const restorePinHash = 'restore.pending.pin_hash';
  static const restorePinSalt = 'restore.pending.pin_salt';

  /// The data key in use before the last restore, kept so the data moved
  /// aside then stays readable.
  static const previousDataKey = 'restore.previous.data_key';
}

/// Keys used in shared preferences (non-sensitive only).
abstract final class PrefKeys {
  static const appSettings = 'settings.app';
}
