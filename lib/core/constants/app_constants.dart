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
}

/// Keys used in shared preferences (non-sensitive only).
abstract final class PrefKeys {
  static const appSettings = 'settings.app';
}
