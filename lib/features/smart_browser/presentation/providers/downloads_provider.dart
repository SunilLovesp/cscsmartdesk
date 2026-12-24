import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/navigation/app_sections.dart';
import '../../../../utils/file_utils.dart';
import '../../../documents/data/drift_documents_repository.dart';
import '../../../documents/domain/document_item.dart';
import '../../../notifications/presentation/notifications_controller.dart';
import '../../domain/download_names.dart';
import '../../domain/models/browser_download.dart';
import '../../domain/models/browser_tab.dart';
import '../../services/download_service.dart';
import 'browser_tabs_provider.dart';

final _log = Logger('Downloads');

/// What a page asked to download.
typedef DownloadRequest = ({
  Uri url,
  String? suggestedName,
  String? mimeType,
  String? contentDisposition,
  int? contentLength,
});

/// Files downloaded in the Smart Browser, newest first. Each is saved in
/// the Downloads folder and, if it is a PDF or image, added to the Document
/// Studio.
class DownloadsController extends Notifier<List<BrowserDownload>> {
  final _cancels = <String, DownloadCancel>{};

  @override
  List<BrowserDownload> build() => const [];

  DownloadService get _service => ref.read(downloadServiceProvider);

  void _set(String id, BrowserDownload Function(BrowserDownload d) change) {
    state = [for (final d in state) d.id == id ? change(d) : d];
  }

  Future<(String id, File file)> _begin(DownloadRequest r) async {
    final name = downloadFileName(
      suggested: r.suggestedName,
      contentDisposition: r.contentDisposition,
      url: r.url,
      mimeType: r.mimeType,
    );
    final file = await _service.reserve(name);
    final id = const Uuid().v4();
    final total = r.contentLength != null && r.contentLength! > 0 ? r.contentLength : null;
    state = [
      BrowserDownload(id: id, fileName: p.basename(file.path), url: r.url, startedAt: DateTime.now(), total: total),
      ...state,
    ];
    return (id, file);
  }

  /// Downloads a file a page asked for, fetching it from the app (macOS:
  /// the web view hands the request over). [page] supplies the sign-in
  /// cookies and reads `blob:` files the page made.
  Future<void> downloadFromPage(DownloadRequest r, PageCommands page) async {
    final (id, file) = await _begin(r);
    final cancel = _cancels[id] = DownloadCancel();
    try {
      switch (r.url.scheme) {
        case 'data':
          await _service.writeBytes(file, bytesOfDataUrl(r.url));
        case 'blob':
          final got = await page.fetchInPage(r.url);
          if (got == null) {
            throw const AppException('The page no longer has this file. Click its download button again.');
          }
          await _service.writeBytes(file, got.bytes);
        case 'http' || 'https':
          try {
            await _service.fetch(
              r.url,
              file,
              headers: await page.requestHeaders(r.url),
              cancel: cancel,
              onProgress: (received, total) => _set(id, (d) => d.copyWith(received: received, total: total ?? d.total)),
            );
          } on DownloadCancelled {
            rethrow;
          } catch (e) {
            // Some sites only give the file to the page itself.
            _log.info('Direct download failed ($e); asking the page');
            final got = await page.fetchInPage(r.url);
            if (got == null) rethrow;
            await _service.writeBytes(file, got.bytes);
          }
        default:
          throw const AppException('This kind of link cannot be downloaded.');
      }
      await _finish(id, file);
    } on DownloadCancelled {
      _set(id, (d) => d.copyWith(status: DownloadStatus.cancelled));
    } catch (e, st) {
      _log.warning('Download failed: ${r.url.scheme} ${r.url.host}', e, st);
      _set(id, (d) => d.copyWith(status: DownloadStatus.failed, error: e is AppException ? e.message : '$e'));
    } finally {
      _cancels.remove(id);
    }
  }

  /// Saves the file shown in [tab]: a PDF or image the site opened in the
  /// browser instead of downloading it (an e-Aadhaar PDF, a certificate).
  /// Returns a message for the operator when there is nothing to save.
  Future<String?> saveShownFile(BrowserTab tab, PageCommands page) async {
    final url = tab.url;
    final got = await page.fetchInPage(url);
    final mime = got?.mimeType?.toLowerCase();
    if (got != null && mime != null && (mime.startsWith('text/html') || mime.contains('xhtml'))) {
      return "This is a web page, not a file. Use the site's own download button to get its files.";
    }
    final r = (
      url: url,
      suggestedName: shownFileName(tab, DateTime.now()),
      mimeType: mime,
      contentDisposition: null,
      contentLength: got?.bytes.length,
    );
    if (got == null) {
      if (url.scheme != 'http' && url.scheme != 'https') return 'This file can no longer be read. Open it again.';
      await downloadFromPage(r, page);
      return null;
    }
    final (id, file) = await _begin(r);
    try {
      await _service.writeBytes(file, got.bytes);
      await _finish(id, file);
    } catch (e) {
      _set(id, (d) => d.copyWith(status: DownloadStatus.failed, error: '$e'));
    }
    return null;
  }

  /// Windows: WebView2 saves the file itself (keeping sign-in, forms and
  /// page-made files). Returns where it should save it; SmartDesk then
  /// watches for the file to finish.
  Future<String> nativeDownloadPath(DownloadRequest r) async {
    final (id, file) = await _begin(r);
    unawaited(() async {
      try {
        await _service.waitForFile(
          file,
          total: r.contentLength,
          onProgress: (n) => _set(id, (d) => d.copyWith(received: n)),
        );
        await _finish(id, file);
      } catch (e) {
        _set(id, (d) => d.copyWith(status: DownloadStatus.failed, error: e is AppException ? e.message : '$e'));
      }
    }());
    return file.path;
  }

  /// Saved: add PDFs and images to the Document Studio, and say so.
  Future<void> _finish(String id, File file) async {
    final size = await file.length();
    _set(id, (d) => d.copyWith(status: DownloadStatus.done, savedPath: file.path, received: size, total: size));
    var studio = StudioResult.notADocument;
    String? documentId;
    if (FileUtils.isImportable(file.path)) {
      try {
        final result = await ref.read(documentsRepositoryProvider).importFile(file.path, DocumentSource.browser);
        documentId = (result.item ?? result.duplicateOf)?.id;
        studio = result.duplicateOf != null ? StudioResult.duplicate : StudioResult.added;
      } catch (e, st) {
        _log.warning('Adding the download to the Document Studio failed', e, st);
        studio = StudioResult.failed;
      }
    }
    _set(id, (d) => d.copyWith(studio: studio, documentId: documentId));
    final name = p.basename(file.path);
    ref
        .read(notificationsProvider.notifier)
        .push(
          title: 'Downloaded $name',
          message: switch (studio) {
            StudioResult.added => 'Saved in Downloads and added to Smart Document Studio.',
            StudioResult.duplicate => 'Saved in Downloads. The same file is already in Smart Document Studio.',
            StudioResult.notADocument => 'Saved in Downloads.',
            StudioResult.failed => 'Saved in Downloads, but it could not be added to Smart Document Studio.',
          },
          route: documentId != null ? '${AppSections.documentStudio.path}/$documentId' : null,
        );
  }

  void cancel(String id) => _cancels[id]?.cancel();

  /// Whether [id] can be stopped (downloads SmartDesk fetches itself).
  bool canCancel(String id) => _cancels.containsKey(id);

  /// Removes finished entries from the list (the files stay).
  void clearFinished() => state = [
    for (final d in state)
      if (d.running) d,
  ];
}

/// A name for a file shown in the browser: its title if it has one
/// ("EAadhaar_1234.pdf"), else the site and date
/// ("myaadhaar.uidai.gov.in 2026-12-24"); the extension follows the type.
String? shownFileName(BrowserTab tab, DateTime now) {
  final title = tab.title.trim();
  if (title.isNotEmpty && title != tab.url.toString() && !title.startsWith('blob:')) return title;
  final inner = tab.url.scheme == 'blob' ? Uri.tryParse(tab.url.path) : tab.url;
  final host = inner?.host ?? '';
  if (host.isEmpty) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  return '$host ${now.year}-${two(now.month)}-${two(now.day)}';
}

final downloadsProvider = NotifierProvider<DownloadsController, List<BrowserDownload>>(DownloadsController.new);
