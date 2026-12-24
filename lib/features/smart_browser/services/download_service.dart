import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../domain/download_names.dart';

/// Lets a running download be stopped.
class DownloadCancel {
  var _cancelled = false;
  HttpClientRequest? _request;
  bool get cancelled => _cancelled;

  void cancel() {
    _cancelled = true;
    _request?.abort();
  }
}

class DownloadCancelled implements Exception {
  const DownloadCancelled();
}

/// Saving downloads to the computer's Downloads folder.
class DownloadService {
  DownloadService({required this.fallbackDir, Future<Directory?> Function()? downloadsDir})
    : _downloadsDir = downloadsDir ?? getDownloadsDirectory;

  /// Used when the system has no Downloads folder.
  final Directory fallbackDir;
  final Future<Directory?> Function() _downloadsDir;

  /// The Downloads folder (on macOS SmartDesk may use it: the
  /// downloads entitlement).
  Future<Directory> downloadsFolder() async {
    Directory? dir;
    try {
      dir = await _downloadsDir();
    } catch (_) {
      dir = null;
    }
    dir ??= fallbackDir;
    await dir.create(recursive: true);
    return dir;
  }

  /// A file in Downloads named [name], or "name (2)…" if that is taken.
  /// Nothing is ever overwritten.
  Future<File> reserve(String name) async {
    final dir = await downloadsFolder();
    final unique = uniqueFileName(
      name,
      (n) => File(p.join(dir.path, n)).existsSync() || File(p.join(dir.path, '$n.part')).existsSync(),
    );
    return File(p.join(dir.path, unique));
  }

  /// Downloads [url] into [out] with the page's [headers] (cookies, so a
  /// signed-in portal's files come too). Written to `out.part` first and
  /// renamed when complete, so a half file never looks finished.
  Future<void> fetch(
    Uri url,
    File out, {
    Map<String, String> headers = const {},
    void Function(int received, int? total)? onProgress,
    DownloadCancel? cancel,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
    final part = File('${out.path}.part');
    IOSink? sink;
    try {
      final request = await client.getUrl(url);
      cancel?._request = request;
      headers.forEach(request.headers.set);
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AppException('The site answered ${response.statusCode}');
      }
      final total = response.contentLength >= 0 ? response.contentLength : null;
      sink = part.openWrite();
      var received = 0;
      var lastReport = DateTime.fromMillisecondsSinceEpoch(0);
      await for (final chunk in response) {
        if (cancel?.cancelled ?? false) throw const DownloadCancelled();
        sink.add(chunk);
        received += chunk.length;
        final now = DateTime.now();
        if (now.difference(lastReport) > const Duration(milliseconds: 150)) {
          lastReport = now;
          onProgress?.call(received, total);
        }
      }
      await sink.flush();
      await sink.close();
      sink = null;
      onProgress?.call(received, total);
      await part.rename(out.path);
    } catch (e) {
      await sink?.close();
      if (await part.exists()) await part.delete();
      if (cancel?.cancelled ?? false) throw const DownloadCancelled();
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  /// Writes bytes the page produced (a `blob:` or `data:` file).
  Future<void> writeBytes(File out, Uint8List bytes) async {
    final part = File('${out.path}.part');
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(out.path);
  }

  /// Waits for a file the system web view is saving itself (Windows
  /// WebView2) to finish: present, not still being written, and the same
  /// size twice in a row (and [total] bytes when known).
  Future<void> waitForFile(
    File out, {
    int? total,
    void Function(int received)? onProgress,
    Duration poll = const Duration(milliseconds: 500),
    Duration timeout = const Duration(hours: 2),
  }) async {
    final end = DateTime.now().add(timeout);
    var lastSize = -1;
    while (DateTime.now().isBefore(end)) {
      await Future<void>.delayed(poll);
      final writing = File('${out.path}.crdownload').existsSync();
      if (!out.existsSync()) continue;
      final size = out.lengthSync();
      onProgress?.call(size);
      final complete = total == null || total <= 0 || size >= total;
      if (!writing && size > 0 && size == lastSize && complete) return;
      lastSize = size;
    }
    throw const AppException('The download did not finish');
  }
}

/// The bytes of a `data:` URL.
Uint8List bytesOfDataUrl(Uri url) => UriData.fromUri(url).contentAsBytes();

/// Decodes the `data:…;base64,…` string a page returned for a `blob:` file.
({Uint8List bytes, String? mimeType}) decodeDataUrlString(String dataUrl) {
  final comma = dataUrl.indexOf(',');
  if (!dataUrl.startsWith('data:') || comma < 0) throw const FormatException('Not a data URL');
  final meta = dataUrl.substring(5, comma);
  final mime = meta.split(';').first;
  final body = dataUrl.substring(comma + 1);
  final bytes = meta.contains(';base64')
      ? base64.decode(body)
      : Uint8List.fromList(utf8.encode(Uri.decodeComponent(body)));
  return (bytes: bytes, mimeType: mime.isEmpty ? null : mime);
}

final downloadServiceProvider = Provider<DownloadService>(
  (ref) => DownloadService(fallbackDir: Directory(p.join(ref.watch(appDirectoriesProvider).support.path, 'Downloads'))),
);
