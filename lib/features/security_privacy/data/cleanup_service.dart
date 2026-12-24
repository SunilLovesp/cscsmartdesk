import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../app/storage_startup.dart';
import '../../../core/providers/core_providers.dart';
import '../../../security/secure_storage_service.dart';
import '../../../services/browser_bridge/bridge_server.dart';
import '../../../utils/file_utils.dart';
import '../../autofill/presentation/fill_session_controller.dart';
import '../../crm/domain/crm_models.dart';
import '../../customers/data/customer_repository.dart';
import '../../smart_browser/data/repositories/history_repository.dart';
import '../../smart_browser/presentation/providers/browser_tabs_provider.dart';
import '../../smart_browser/services/browser_privacy_service.dart';

/// What the end-of-day cleanup can remove.
enum CleanupItem {
  scans('Scans and imports left in the staging folder', 'Temporary images and PDFs from scanning and importing'),
  workFiles('Leftover working files', 'Unfinished backups and restores, temporary copies'),
  appTemp('SmartDesk temporary folder', 'Files the app and its printing and PDF parts left in its own temp folder'),
  orphanFiles('Files no document uses', 'Copies in Document Studio storage that belong to no document'),
  documents('Document Studio documents', 'Imported and scanned customer documents (images and PDFs)'),
  temporaryCustomers('Temporary customers', 'Except those with dues or open applications'),
  fillSession('Auto-fill session', 'Customer details loaded for filling forms and shared with the browser'),
  browserPairings('Browser pairings', 'Paired browsers must pair again before they can fill forms'),
  clipboard('Clipboard', 'Whatever was last copied'),
  browserHistory('Smart Browser history', 'Visited pages and the download list (downloaded files stay)'),
  browserTabs('Smart Browser tabs', 'Every open tab closes and is not brought back at the next start'),
  browserData('Smart Browser cookies and cache', 'Signs out of portals and websites; removes their stored data');

  const CleanupItem(this.label, this.description);
  final String label;
  final String description;

  /// Selected by default: removes only temporary material.
  static const defaults = {
    scans,
    workFiles,
    appTemp,
    orphanFiles,
    temporaryCustomers,
    fillSession,
    clipboard,
    browserHistory,
    browserTabs,
  };
}

/// Which Document Studio documents go.
enum DocumentAge {
  beforeToday('Imported before today'),
  olderThanWeek('Older than 7 days'),
  all('All, including today\'s');

  const DocumentAge(this.label);
  final String label;

  DateTime cutoff(DateTime now) => switch (this) {
    DocumentAge.beforeToday => DateTime(now.year, now.month, now.day),
    DocumentAge.olderThanWeek => DateTime(now.year, now.month, now.day - 7),
    DocumentAge.all => DateTime(9999),
  };
}

/// Count and size of what an item covers (preview) or removed (report).
class CleanupLine {
  const CleanupLine(
    this.item, {
    this.count = 0,
    this.bytes = 0,
    this.images = 0,
    this.pdfs = 0,
    this.note = '',
    this.error,
  });
  final CleanupItem item;
  final int count;
  final int bytes;
  final int images;
  final int pdfs;
  final String note;
  final String? error;

  String get sizeText => bytes == 0 ? '' : FileUtils.formatBytes(bytes);
}

class CleanupReport {
  const CleanupReport(this.at, this.lines);
  final DateTime at;
  final List<CleanupLine> lines;

  int get files => lines.fold(0, (s, l) => s + (l.item.isFiles ? l.count : 0));
  int get bytes => lines.fold(0, (s, l) => s + l.bytes);
  int get images => lines.fold(0, (s, l) => s + l.images);
  int get pdfs => lines.fold(0, (s, l) => s + l.pdfs);
  bool get hadErrors => lines.any((l) => l.error != null);
}

extension on CleanupItem {
  bool get isFiles => switch (this) {
    CleanupItem.scans ||
    CleanupItem.workFiles ||
    CleanupItem.appTemp ||
    CleanupItem.orphanFiles ||
    CleanupItem.documents => true,
    _ => false,
  };
}

const _imageExt = {'jpg', 'jpeg', 'png', 'webp', 'bmp', 'gif', 'tif', 'tiff', 'heic'};

/// End-of-day cleanup. Files are removed with the operating system's normal
/// delete, which is not a secure erase: on SSDs, in backups and in synced
/// folders, deleted data may remain recoverable.
class CleanupService {
  CleanupService(this._ref, {Future<Directory?> Function()? tempDir})
    : _tempDir = tempDir ?? (() async => Platform.isMacOS ? getTemporaryDirectory() : null);
  final Ref _ref;

  /// The app's own temp folder. On macOS it is inside the app's sandbox
  /// container; on Windows the temp folder is shared with other programs,
  /// so it is left alone.
  final Future<Directory?> Function() _tempDir;

  Future<List<File>> _filesIn(Directory dir, {bool Function(File)? where}) async {
    if (!dir.existsSync()) return const [];
    final out = <File>[];
    await for (final e in dir.list(recursive: true, followLinks: false)) {
      if (e is File && (where == null || where(e))) out.add(e);
    }
    return out;
  }

  Future<List<File>> _workFiles() async {
    final dirs = _ref.read(appDirectoriesProvider);
    final restoreLeftover = dirs.restoreStaging.existsSync() && !dirs.restoreMarker.existsSync();
    return [
      ...await _filesIn(Directory(p.join(dirs.support.path, 'backup_work'))),
      if (restoreLeftover) ...await _filesIn(dirs.restoreStaging),
      ...await _filesIn(dirs.backups, where: (f) => f.path.endsWith('.part')),
      ...dirs.support.listSync().whereType<File>().where((f) => f.path.endsWith('.part')),
    ];
  }

  Future<Set<String>> _documentPaths() async {
    final db = _ref.read(appDatabaseProvider);
    return {
      for (final r in await db.select(db.documents).get()) r.storedPath.replaceAll('\\', '/'),
      // Earlier versions are in use too.
      for (final v in await db.select(db.documentVersions).get()) v.storedPath.replaceAll('\\', '/'),
    };
  }

  Future<List<File>> _orphans() async {
    final dirs = _ref.read(appDirectoriesProvider);
    final used = await _documentPaths();
    return _filesIn(
      dirs.managedFiles,
      where: (f) => !used.contains(p.relative(f.path, from: dirs.managedFiles.path).replaceAll('\\', '/')),
    );
  }

  Future<List<(String id, File file)>> _documents(DocumentAge age) async {
    final db = _ref.read(appDatabaseProvider);
    final dirs = _ref.read(appDirectoriesProvider);
    final rows = await (db.select(
      db.documents,
    )..where((t) => t.createdAt.isSmallerThanValue(age.cutoff(DateTime.now())))).get();
    final ids = {for (final r in rows) r.id};
    final versions = await (db.select(db.documentVersions)..where((t) => t.documentId.isIn(ids))).get();
    return [
      for (final r in rows) (r.id, File(dirs.absoluteManagedPath(r.storedPath))),
      // A document's earlier versions go with it.
      for (final v in versions) (v.documentId, File(dirs.absoluteManagedPath(v.storedPath))),
    ];
  }

  CleanupLine _line(CleanupItem item, List<File> files) {
    var bytes = 0, images = 0, pdfs = 0;
    for (final f in files) {
      try {
        bytes += f.lengthSync();
      } on FileSystemException {
        // Gone already.
      }
      final ext = p.extension(f.path).replaceFirst('.', '').toLowerCase();
      if (_imageExt.contains(ext)) images++;
      if (ext == 'pdf') pdfs++;
    }
    return CleanupLine(item, count: files.length, bytes: bytes, images: images, pdfs: pdfs);
  }

  Future<List<File>> _filesFor(CleanupItem item, DocumentAge age) async {
    switch (item) {
      case CleanupItem.scans:
        return _filesIn(_ref.read(appDirectoriesProvider).scanStaging);
      case CleanupItem.workFiles:
        return _workFiles();
      case CleanupItem.appTemp:
        Directory? t;
        try {
          t = await _tempDir();
        } catch (_) {
          t = null; // no temp folder available here
        }
        return t == null ? const [] : _filesIn(t);
      case CleanupItem.orphanFiles:
        return _orphans();
      case CleanupItem.documents:
        return [for (final (_, f) in await _documents(age)) f];
      default:
        return const [];
    }
  }

  /// What each item would remove now. One item failing does not hide the
  /// others.
  Future<List<CleanupLine>> preview({DocumentAge age = DocumentAge.beforeToday}) async {
    final repo = _ref.read(customerRepositoryProvider);
    final lines = <CleanupLine>[];
    for (final item in CleanupItem.values) {
      try {
        lines.add(switch (item) {
          CleanupItem.temporaryCustomers => CleanupLine(item, count: await repo.temporaryCount()),
          CleanupItem.fillSession => CleanupLine(item, count: _ref.read(fillSessionProvider) == null ? 0 : 1),
          CleanupItem.browserPairings => CleanupLine(
            item,
            count: (await PairingStore(_ref.read(secureStorageProvider)).list()).length,
          ),
          CleanupItem.clipboard => CleanupLine(item, count: 1),
          CleanupItem.browserHistory => CleanupLine(
            item,
            count: (await _ref.read(historyRepositoryProvider).watch().first).length,
          ),
          CleanupItem.browserTabs => CleanupLine(item, count: _ref.read(browserTabsProvider).tabs.length),
          CleanupItem.browserData => CleanupLine(item, count: 1),
          _ => _line(item, await _filesFor(item, age)),
        });
      } catch (e) {
        lines.add(CleanupLine(item, error: '$e'));
      }
    }
    return lines;
  }

  Future<CleanupLine> _deleteFiles(CleanupItem item, List<File> files) async {
    final line = _line(item, files);
    var failed = 0;
    for (final f in files) {
      try {
        if (f.existsSync()) await f.delete();
      } on FileSystemException {
        failed++;
      }
    }
    // Empty folders left behind in staging areas.
    final dirs = _ref.read(appDirectoriesProvider);
    for (final d in [dirs.scanStaging, Directory(p.join(dirs.support.path, 'backup_work'))]) {
      if (!d.existsSync()) continue;
      for (final e in d.listSync().whereType<Directory>()) {
        try {
          if (e.listSync(recursive: true).whereType<File>().isEmpty) await e.delete(recursive: true);
        } on FileSystemException {
          // In use.
        }
      }
    }
    return CleanupLine(
      item,
      count: line.count - failed,
      bytes: line.bytes,
      images: line.images,
      pdfs: line.pdfs,
      error: failed == 0 ? null : '$failed could not be deleted (in use?)',
    );
  }

  /// Removes the selected items and reports what was removed.
  Future<CleanupReport> run(Set<CleanupItem> items, {DocumentAge age = DocumentAge.beforeToday}) async {
    final lines = <CleanupLine>[];
    for (final item in CleanupItem.values.where(items.contains)) {
      try {
        switch (item) {
          case CleanupItem.documents:
            final docs = await _documents(age);
            final db = _ref.read(appDatabaseProvider);
            final line = await _deleteFiles(item, [for (final (_, f) in docs) f]);
            await (db.delete(db.documents)..where((t) => t.id.isIn({for (final (id, _) in docs) id}))).go();
            lines.add(line);
          case CleanupItem.temporaryCustomers:
            final r = await _ref.read(customerRepositoryProvider).deleteTemporary();
            lines.add(
              CleanupLine(item, count: r.removed, note: r.kept == 0 ? '' : '${r.kept} kept: dues or open applications'),
            );
          case CleanupItem.fillSession:
            final had = _ref.read(fillSessionProvider) != null;
            _ref.read(fillSessionProvider.notifier).end();
            lines.add(CleanupLine(item, count: had ? 1 : 0));
          case CleanupItem.browserPairings:
            final store = PairingStore(_ref.read(secureStorageProvider));
            final n = (await store.list()).length;
            await store.revokeAll();
            lines.add(CleanupLine(item, count: n, note: 'The extension keeps no customer data of its own'));
          case CleanupItem.clipboard:
            await Clipboard.setData(const ClipboardData(text: ''));
            lines.add(CleanupLine(item, count: 1));
          case CleanupItem.browserHistory:
            final n = await _ref.read(historyRepositoryProvider).clear();
            await _ref.read(browserPrivacyServiceProvider).clear({BrowserDataKind.downloads});
            lines.add(CleanupLine(item, count: n));
          case CleanupItem.browserTabs:
            lines.add(CleanupLine(item, count: await _ref.read(browserTabsProvider.notifier).resetTabs()));
          case CleanupItem.browserData:
            final note = await _ref.read(browserPrivacyServiceProvider).clear({
              BrowserDataKind.cookies,
              BrowserDataKind.cache,
            });
            lines.add(CleanupLine(item, count: 1, note: note ?? ''));
          default:
            lines.add(await _deleteFiles(item, await _filesFor(item, age)));
        }
      } catch (e) {
        lines.add(CleanupLine(item, error: '$e'));
      }
    }
    final report = CleanupReport(DateTime.now(), lines);
    await _ref
        .read(sealedStoreProvider)
        .audit(
          AccessAction.endOfDayCleanup,
          'End-of-day cleanup: ${report.files} files (${report.images} images, ${report.pdfs} PDFs), '
          '${FileUtils.formatBytes(report.bytes)}${report.hadErrors ? ', some items failed' : ''}',
        );
    return report;
  }
}

final cleanupServiceProvider = Provider<CleanupService>(CleanupService.new);
