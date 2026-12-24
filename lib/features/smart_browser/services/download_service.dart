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

/// Lets a running download be stopped, or paused (the part already
/// downloaded is kept so it can continue).
class DownloadCancel {
  var _cancelled = false;
  var _keepPart = false;
  HttpClientRequest? _request;
  bool get cancelled => _cancelled;

  void cancel() {
    _cancelled = true;
    _request?.abort();
  }

  void pause() {
    _keepPart = true;
    cancel();
  }
}

class DownloadCancelled implements Exception {
  const DownloadCancelled({this.paused = false});

  /// Stopped by a pause: the part file was kept.
  final bool paused;
}

/// Saving downloads to the computer's Downloads folder.
class DownloadService {
  DownloadService({required this.fallbackDir, Directory? stagingDir, Future<Directory?> Function()? downloadsDir})
    : stagingDir = stagingDir ?? Directory(p.join(fallbackDir.path, '.staging')),
      _downloadsDir = downloadsDir ?? getDownloadsDirectory;

  /// Used when the system has no Downloads folder.
  final Directory fallbackDir;

  /// Private holding folder for downloads that are saved where the operator
  /// chooses once they are complete.
  final Directory stagingDir;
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

  /// A new file in the holding folder (for "ask where to save").
  Future<File> staging(String name) async {
    final dir = Directory(p.join(stagingDir.path, '${DateTime.now().microsecondsSinceEpoch}'));
    await dir.create(recursive: true);
    return File(p.join(dir.path, name));
  }

  /// Downloads [url] into [out] with the page's [headers] (cookies, so a
  /// signed-in portal's files come too). Written to `out.part` first and
  /// renamed when complete, so a half file never looks finished. With
  /// [resume], continues a paused `out.part` if the site allows (HTTP
  /// Range); otherwise starts again.
  Future<void> fetch(
    Uri url,
    File out, {
    Map<String, String> headers = const {},
    void Function(int received, int? total)? onProgress,
    DownloadCancel? cancel,
    bool resume = false,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
    final part = File('${out.path}.part');
    final already = resume && part.existsSync() ? part.lengthSync() : 0;
    IOSink? sink;
    try {
      final request = await client.getUrl(url);
      cancel?._request = request;
      headers.forEach(request.headers.set);
      if (already > 0) request.headers.set(HttpHeaders.rangeHeader, 'bytes=$already-');
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AppException('The site answered ${response.statusCode}');
      }
      // 206: the site sends the rest; 200: it starts again from the beginning.
      final continuing = already > 0 && response.statusCode == HttpStatus.partialContent;
      final rest = response.contentLength >= 0 ? response.contentLength : null;
      final total = rest == null ? null : (continuing ? already + rest : rest);
      sink = part.openWrite(mode: continuing ? FileMode.append : FileMode.write);
      var received = continuing ? already : 0;
      var lastReport = DateTime.fromMillisecondsSinceEpoch(0);
      await for (final chunk in response) {
        if (cancel?.cancelled ?? false) throw DownloadCancelled(paused: cancel!._keepPart);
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
      final paused = cancel?._keepPart ?? false;
      if (!paused && await part.exists()) await part.delete();
      if (cancel?.cancelled ?? false) throw DownloadCancelled(paused: paused);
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
  (ref) => DownloadService(
    fallbackDir: Directory(p.join(ref.watch(appDirectoriesProvider).support.path, 'Downloads')),
    stagingDir: Directory(p.join(ref.watch(appDirectoriesProvider).support.path, 'download_staging')),
  ),
);
