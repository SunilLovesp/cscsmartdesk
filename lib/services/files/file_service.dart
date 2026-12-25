import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../core/providers/core_providers.dart';
import '../../utils/file_utils.dart';
import '../../widgets/app_messenger.dart';
import '../imaging/heic_converter.dart';
import '../storage/app_directories.dart';

/// Result of copying an external file into app-managed storage.
class ManagedFile {
  const ManagedFile({
    required this.id,
    required this.relativePath,
    required this.originalPath,
    required this.displayName,
    required this.sizeBytes,
  });

  final String id;
  final String relativePath;
  final String? originalPath;
  final String displayName;
  final int sizeBytes;
}

/// File selection and storage.
///
/// Uses the native dialog on each OS (IFileOpenDialog on Windows, NSOpenPanel
/// on macOS) via `file_picker`. Picked or dropped files are *copied* into the
/// app's own folder: on macOS the sandbox grant for a user-selected file does
/// not survive a restart, and on both platforms the original may be moved or
/// deleted by the operator.
class FileService {
  FileService(this._dirs, {Uuid? uuid, this.heic, this.onProblem}) : _uuid = uuid ?? const Uuid();

  final AppDirectories _dirs;
  final Uuid _uuid;

  /// Turns iPhone (HEIC) photos into JPEGs; null: HEIC is not accepted.
  final HeicConverter? heic;

  /// Tells the operator about a photo that could not be converted.
  final void Function(String problem)? onProblem;

  /// Opens the native picker. Returns local paths; empty if cancelled.
  Future<List<String>> pickImportableFiles() async {
    final files = await FilePicker.pickFiles(
      dialogTitle: 'Select documents or images',
      type: FileType.custom,
      allowedExtensions: heic == null ? FileUtils.importableExtensions.toList() : FileUtils.pickableExtensions,
    );
    final paths = [for (final f in files) ?f.path];
    final converter = heic;
    if (converter == null) return paths;
    return prepareIncomingPaths(paths, converter: converter, supportDir: _dirs.support, report: onProblem);
  }

  /// Copies [sourcePath] into managed storage. An iPhone (HEIC) photo is
  /// stored as a JPEG of the same name.
  Future<ManagedFile> importFile(String sourcePath, {bool deleteSource = false}) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw AppException('File not found: ${p.basename(sourcePath)}');
    }
    final converter = heic;
    if (converter != null && FileUtils.isHeic(sourcePath)) {
      final converted = await convertHeicPaths(
        [sourcePath],
        converter: converter,
        outDir: convertedPhotosDir(_dirs.support),
      );
      if (converted.paths.isEmpty) throw AppException(converted.problems.first);
      final managed = await importFile(converted.paths.single, deleteSource: true);
      if (deleteSource) await source.delete();
      return ManagedFile(
        id: managed.id,
        relativePath: managed.relativePath,
        originalPath: deleteSource ? null : sourcePath,
        displayName: managed.displayName,
        sizeBytes: managed.sizeBytes,
      );
    }
    if (!FileUtils.isImportable(sourcePath)) {
      throw AppException('Unsupported file type: ${p.basename(sourcePath)}');
    }
    final id = _uuid.v4();
    final ext = FileUtils.extensionOf(sourcePath);
    final relative = '$id.$ext';
    final target = File(_dirs.absoluteManagedPath(relative));
    try {
      await source.copy(target.path);
      if (deleteSource) await source.delete();
    } on FileSystemException catch (e) {
      throw AppException('Could not copy ${p.basename(sourcePath)}', cause: e);
    }
    return ManagedFile(
      id: id,
      relativePath: relative,
      originalPath: deleteSource ? null : sourcePath,
      displayName: FileUtils.sanitizeFileName(p.basename(sourcePath)),
      sizeBytes: await target.length(),
    );
  }

  File resolve(String relativePath) => File(_dirs.absoluteManagedPath(relativePath));

  Future<void> deleteManaged(String relativePath) async {
    final file = resolve(relativePath);
    if (await file.exists()) await file.delete();
  }

  /// Native "Save as" dialog. Returns false if cancelled.
  Future<bool> saveCopy({
    required String suggestedName,
    required Uint8List bytes,
    String mimeType = 'application/octet-stream',
  }) async {
    final uri = await FilePicker.saveFile(
      dialogTitle: 'Save a copy',
      fileName: suggestedName,
      bytes: bytes,
      mimeType: mimeType,
    );
    return uri != null;
  }
}

extension SaveMany on FileService {
  /// Asks for a folder and writes every file into it, never overwriting:
  /// clashing names get " (2)", " (3)"… Returns the folder, or null if
  /// cancelled.
  Future<String?> saveAllToFolder(List<(String, Uint8List)> files, {String title = 'Choose a folder'}) async {
    final uri = await FilePicker.pickDirectory(dialogTitle: title);
    if (uri == null) return null;
    final dir = uri.toFilePath();
    for (final (name, bytes) in files) {
      final base = p.basenameWithoutExtension(name), ext = p.extension(name);
      var target = File(p.join(dir, name));
      for (var n = 2; await target.exists(); n++) {
        target = File(p.join(dir, '$base ($n)$ext'));
      }
      await target.writeAsBytes(bytes);
    }
    return dir;
  }
}

final fileServiceProvider = Provider<FileService>(
  (ref) => FileService(
    ref.watch(appDirectoriesProvider),
    heic: ref.watch(heicConverterProvider),
    onProblem: (problem) => showAppMessage(problem, error: true),
  ),
);
