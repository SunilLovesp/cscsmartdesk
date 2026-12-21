import 'dart:io';

import 'package:cscsmartdesk/security/secure_storage_service.dart';
import 'package:cscsmartdesk/services/storage/app_directories.dart';
import 'package:path/path.dart' as p;

class InMemorySecureStorage implements SecureStorageService {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

Future<AppDirectories> tempAppDirectories() async {
  final root = await Directory.systemTemp.createTemp('cscsmartdesk_test');
  final managed = await Directory(p.join(root.path, 'managed')).create();
  final scans = await Directory(p.join(root.path, 'scans')).create();
  return AppDirectories(support: root, managedFiles: managed, scanStaging: scans);
}
