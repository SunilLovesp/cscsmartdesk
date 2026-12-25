import 'package:path/path.dart' as p;

/// Pure helpers for file names and sizes. No I/O here so they stay testable.
abstract final class FileUtils {
  static const imageExtensions = {'jpg', 'jpeg', 'png', 'bmp', 'gif', 'webp', 'tif', 'tiff'};
  static const pdfExtensions = {'pdf'};

  /// Extensions accepted for import (picker filter and drop validation).
  static const importableExtensions = {...imageExtensions, ...pdfExtensions};

  /// Lower-case extension without the dot, or '' if none.
  static String extensionOf(String path) {
    final ext = p.extension(path);
    return ext.isEmpty ? '' : ext.substring(1).toLowerCase();
  }

  static bool isImage(String path) => imageExtensions.contains(extensionOf(path));
  static bool isPdf(String path) => pdfExtensions.contains(extensionOf(path));
  static bool isImportable(String path) => importableExtensions.contains(extensionOf(path));

  /// iPhone photos (HEIC / HEIF): converted to JPEG when they come in.
  static const heicExtensions = {'heic', 'heif'};
  static bool isHeic(String path) => heicExtensions.contains(extensionOf(path));

  /// What the file pickers offer: everything importable, and HEIC photos.
  static List<String> get pickableExtensions => [...importableExtensions, ...heicExtensions];

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    const units = ['KB', 'MB', 'GB', 'TB'];
    var value = bytes / 1024;
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    return '${value.toStringAsFixed(value >= 100 ? 0 : 1)} ${units[unit]}';
  }

  /// Strips characters that are invalid in Windows or macOS file names.
  static String sanitizeFileName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_').trim();
    return cleaned.isEmpty ? 'file' : cleaned;
  }
}

/// Minimal extension → MIME map for the file types we accept.
String mimeTypeFor(String path) => switch (FileUtils.extensionOf(path)) {
  'pdf' => 'application/pdf',
  'jpg' || 'jpeg' => 'image/jpeg',
  'png' => 'image/png',
  'bmp' => 'image/bmp',
  'gif' => 'image/gif',
  'webp' => 'image/webp',
  'tif' || 'tiff' => 'image/tiff',
  _ => 'application/octet-stream',
};
