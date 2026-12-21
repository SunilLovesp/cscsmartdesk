import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';

/// Resolved, app-owned directories. Created at startup.
///
/// - Windows: `%APPDATA%\<company>\<app>\`
/// - macOS (sandboxed): `~/Library/Containers/<bundle-id>/Data/Library/Application Support/<bundle-id>/`
class AppDirectories {
  const AppDirectories({required this.support, required this.managedFiles, required this.scanStaging});

  final Directory support;
  final Directory managedFiles;
  final Directory scanStaging;

  static Future<AppDirectories> resolve() async {
    final support = await getApplicationSupportDirectory();
    final managed = Directory(p.join(support.path, AppConstants.managedFilesFolder));
    final scans = Directory(p.join(support.path, AppConstants.scanStagingFolder));
    await Future.wait([managed.create(recursive: true), scans.create(recursive: true)]);
    return AppDirectories(support: support, managedFiles: managed, scanStaging: scans);
  }

  String absoluteManagedPath(String relative) => p.join(managedFiles.path, relative);
}
