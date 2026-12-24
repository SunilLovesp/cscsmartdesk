/// File names for downloads. Pure Dart, tested without files.
library;

import 'package:path/path.dart' as p;

import '../../../utils/file_utils.dart';

const _extensionsByMime = {
  'application/pdf': 'pdf',
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/gif': 'gif',
  'image/webp': 'webp',
  'image/bmp': 'bmp',
  'image/tiff': 'tif',
  'application/zip': 'zip',
  'application/x-zip-compressed': 'zip',
  'text/plain': 'txt',
  'text/csv': 'csv',
  'application/vnd.ms-excel': 'xls',
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': 'xlsx',
  'application/msword': 'doc',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document': 'docx',
  'application/xml': 'xml',
  'text/xml': 'xml',
};

/// The name from a Content-Disposition header (`filename*=UTF-8''…` or
/// `filename="…"`), or null.
String? fileNameFromContentDisposition(String? header) {
  if (header == null) return null;
  final star = RegExp(r"filename\*\s*=\s*([^']*)''([^;]+)", caseSensitive: false).firstMatch(header);
  if (star != null) {
    try {
      return Uri.decodeComponent(star.group(2)!.trim().replaceAll('"', ''));
    } on ArgumentError {
      // Fall through to the plain form.
    }
  }
  final plain = RegExp(r'filename\s*=\s*("([^"]*)"|[^;]+)', caseSensitive: false).firstMatch(header);
  final name = (plain?.group(2) ?? plain?.group(1))?.trim();
  return name == null || name.isEmpty ? null : name;
}

/// A safe file name for a download: the site's suggestion, else the
/// Content-Disposition name, else the link's last part; with an extension
/// that matches [mimeType] when it has none. Never a path.
String downloadFileName({String? suggested, String? contentDisposition, Uri? url, String? mimeType}) {
  String? fromUrl;
  if (url != null && (url.scheme == 'http' || url.scheme == 'https') && url.pathSegments.isNotEmpty) {
    final last = url.pathSegments.lastWhere((s) => s.isNotEmpty, orElse: () => '');
    if (last.isNotEmpty) fromUrl = last;
  }
  var name = [
    suggested,
    fileNameFromContentDisposition(contentDisposition),
    fromUrl,
  ].firstWhere((n) => n != null && n.trim().isNotEmpty, orElse: () => null);
  name = p.basename((name ?? 'download').replaceAll('\\', '/'));
  name = FileUtils.sanitizeFileName(name);
  if (name.startsWith('.')) name = 'download$name';
  final mime = mimeType?.split(';').first.trim().toLowerCase();
  final ext = _extensionsByMime[mime];
  if (!_hasExtension(name) && ext != null) name = '$name.$ext';
  return name;
}

/// "report.pdf" has one; "uidai.gov.in 2026-12-24" does not.
bool _hasExtension(String name) => RegExp(r'^\.[A-Za-z0-9]{1,5}$').hasMatch(p.extension(name));

/// [name] in [existing] form: "file.pdf", then "file (2).pdf", "file (3).pdf"…
/// [exists] says whether a name is taken.
String uniqueFileName(String name, bool Function(String candidate) exists) {
  if (!exists(name)) return name;
  final base = p.basenameWithoutExtension(name), ext = p.extension(name);
  for (var n = 2; ; n++) {
    final candidate = '$base ($n)$ext';
    if (!exists(candidate)) return candidate;
  }
}
