import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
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
import '../../data/repositories/browser_settings_repository.dart';
import '../../data/repositories/downloads_repository.dart';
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

/// Asks where to save a finished download ("Ask where to save each file")
/// and writes [bytes] there. Returns the saved file's path; null if the
/// operator cancels. Replaceable in tests.
typedef SaveLocationPicker = Future<String?> Function(String suggestedName, Uint8List bytes);

final saveLocationPickerProvider = Provider<SaveLocationPicker>(
  (ref) => (name, bytes) async {
    final saved = await FilePicker.saveFile(dialogTitle: 'Save download as', fileName: name, bytes: bytes);
    return saved == null ? null : (saved.isScheme('file') ? saved.toFilePath() : saved.path);
  },
);

/// What is needed to continue a paused download.
typedef _Resumable = ({Uri url, File file, Map<String, String> headers});

/// Downloads of this run that are not finished (running or paused). When
/// one finishes, fails or is stopped it is saved to the downloads list
/// ([downloadHistoryProvider]). Each file goes to Downloads (or where the
/// operator chose) and, if it is a PDF or image, into the Document Studio.
class DownloadsController extends Notifier<List<BrowserDownload>> {
  final _cancels = <String, DownloadCancel>{};
  final _resumable = <String, _Resumable>{};

  /// Downloads from private tabs: the files are saved, but the list
  /// remembers them for this run only.
  final _private = <String>{};

  @override
  List<BrowserDownload> build() => const [];

  DownloadService get _service => ref.read(downloadServiceProvider);

  BrowserDownload? _byId(String id) => state.where((d) => d.id == id).firstOrNull;

  void _set(String id, BrowserDownload Function(BrowserDownload d) change) {
    state = [for (final d in state) d.id == id ? change(d) : d];
  }

  /// Done, failed or stopped: into the downloads list, out of this one.
  Future<void> _settle(String id, BrowserDownload Function(BrowserDownload d) change) async {
    final d = _byId(id);
    if (d == null) return;
    final settled = change(d);
    _resumable.remove(id);
    if (_private.contains(id)) {
      _set(id, (_) => settled);
      return;
    }
    try {
      await ref.read(downloadsStoreProvider).save(settled);
      state = [
        for (final x in state)
          if (x.id != id) x,
      ];
    } catch (e, st) {
      // Keep it on screen if it could not be saved.
      _log.warning('Could not save the download to the list', e, st);
      _set(id, (_) => settled);
    }
  }

  /// The file to save to: in Downloads (numbered if the name is taken), or
  /// in the holding folder when the place is chosen at the end.
  Future<(String id, File file)> _begin(DownloadRequest r, {bool private = false}) async {
    final name = downloadFileName(
      suggested: r.suggestedName,
      contentDisposition: r.contentDisposition,
      url: r.url,
      mimeType: r.mimeType,
    );
    // "Ask where to save": into the holding folder first; the place is
    // chosen once the file is complete (see _finish).
    final file = ref.read(browserSettingsProvider).askWhereToSave
        ? await _service.staging(name)
        : await _service.reserve(name);
    final id = const Uuid().v4();
    if (private) _private.add(id);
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
  Future<void> downloadFromPage(DownloadRequest r, PageCommands page, {bool private = false}) async {
    final (id, file) = await _begin(r, private: private);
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
          final headers = await page.requestHeaders(r.url);
          _resumable[id] = (url: r.url, file: file, headers: headers);
          try {
            await _fetch(id, resume: false);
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
    } on DownloadCancelled catch (e) {
      if (e.paused) {
        _set(id, (d) => d.copyWith(status: DownloadStatus.paused));
      } else {
        await _settle(id, (d) => d.copyWith(status: DownloadStatus.cancelled));
      }
    } catch (e, st) {
      _log.warning('Download failed: ${r.url.scheme} ${r.url.host}', e, st);
      await _settle(id, (d) => d.copyWith(status: DownloadStatus.failed, error: _message(e)));
    }
  }

  Future<void> _fetch(String id, {required bool resume}) async {
    final job = _resumable[id]!;
    final cancel = _cancels[id] = DownloadCancel();
    try {
      await _service.fetch(
        job.url,
        job.file,
        headers: job.headers,
        cancel: cancel,
        resume: resume,
        onProgress: (received, total) => _set(id, (d) => d.copyWith(received: received, total: total ?? d.total)),
      );
    } finally {
      _cancels.remove(id);
    }
  }

  static String _message(Object e) => e is AppException ? e.message : '$e';

  /// Pauses a download SmartDesk is fetching; [resume] continues it.
  void pause(String id) => _cancels[id]?.pause();

  /// Continues a paused download from where it stopped (if the site
  /// allows; otherwise from the start).
  Future<void> resume(String id) async {
    final job = _resumable[id];
    if (job == null || _byId(id)?.status != DownloadStatus.paused) return;
    _set(id, (d) => d.copyWith(status: DownloadStatus.running));
    try {
      await _fetch(id, resume: true);
      await _finish(id, job.file);
    } on DownloadCancelled catch (e) {
      if (e.paused) {
        _set(id, (d) => d.copyWith(status: DownloadStatus.paused));
      } else {
        await _settle(id, (d) => d.copyWith(status: DownloadStatus.cancelled));
      }
    } catch (e) {
      await _settle(id, (d) => d.copyWith(status: DownloadStatus.failed, error: _message(e)));
    }
  }

  /// Stops a download for good (a paused one too); the partial file is removed.
  Future<void> cancel(String id) async {
    final running = _cancels[id];
    if (running != null) {
      running.cancel();
      return;
    }
    final job = _resumable[id];
    if (job != null && _byId(id)?.status == DownloadStatus.paused) {
      final part = File('${job.file.path}.part');
      if (await part.exists()) await part.delete();
      await _settle(id, (d) => d.copyWith(status: DownloadStatus.cancelled));
    }
  }

  /// Whether [id] can be paused (and stopped): downloads SmartDesk fetches
  /// itself from a web address.
  bool canPause(String id) => _cancels.containsKey(id) && _resumable.containsKey(id);

  bool canCancel(String id) => _cancels.containsKey(id) || _byId(id)?.status == DownloadStatus.paused;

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
      await downloadFromPage(r, page, private: tab.private);
      return null;
    }
    final (id, file) = await _begin(r, private: tab.private);
    try {
      await _service.writeBytes(file, got.bytes);
      await _finish(id, file);
    } catch (e) {
      await _settle(id, (d) => d.copyWith(status: DownloadStatus.failed, error: _message(e)));
    }
    return null;
  }

  /// Windows: WebView2 saves the file itself (keeping sign-in, forms and
  /// page-made files). Returns where it should save it; SmartDesk then
  /// watches for the file to finish.
  Future<String> nativeDownloadPath(DownloadRequest r, {bool private = false}) async {
    final (id, file) = await _begin(r, private: private);
    unawaited(() async {
      try {
        await _service.waitForFile(
          file,
          total: r.contentLength,
          onProgress: (n) => _set(id, (d) => d.copyWith(received: n)),
        );
        await _finish(id, file);
      } catch (e) {
        await _settle(id, (d) => d.copyWith(status: DownloadStatus.failed, error: _message(e)));
      }
    }());
    return file.path;
  }

  /// Saved: (if asked) put it where the operator chooses, add PDFs and
  /// images to the Document Studio, and say so.
  Future<void> _finish(String id, File downloaded) async {
    var file = downloaded;
    if (p.isWithin(_service.stagingDir.path, downloaded.path)) {
      final chosen = await ref.read(saveLocationPickerProvider)(
        p.basename(downloaded.path),
        await downloaded.readAsBytes(),
      );
      await downloaded.parent.delete(recursive: true);
      if (chosen == null) {
        await _settle(id, (d) => d.copyWith(status: DownloadStatus.cancelled, error: 'Not saved'));
        return;
      }
      file = File(chosen);
      _set(id, (d) => d.copyWith(fileName: p.basename(chosen)));
    }
    final size = await file.length();
    var studio = StudioResult.notADocument;
    String? documentId;
    if (FileUtils.isImportable(file.path) || FileUtils.isHeic(file.path)) {
      try {
        final result = await ref.read(documentsRepositoryProvider).importFile(file.path, DocumentSource.browser);
        documentId = (result.item ?? result.duplicateOf)?.id;
        studio = result.duplicateOf != null ? StudioResult.duplicate : StudioResult.added;
      } catch (e, st) {
        _log.warning('Adding the download to the Document Studio failed', e, st);
        studio = StudioResult.failed;
      }
    }
    await _settle(
      id,
      (d) => d.copyWith(
        status: DownloadStatus.done,
        savedPath: file.path,
        received: size,
        total: size,
        studio: studio,
        documentId: documentId,
      ),
    );
    final name = p.basename(file.path);
    final place = p.dirname(file.path) == (await _service.downloadsFolder()).path ? 'Downloads' : p.dirname(file.path);
    ref
        .read(notificationsProvider.notifier)
        .push(
          title: 'Downloaded $name',
          message: switch (studio) {
            StudioResult.added => 'Saved in $place and added to Smart Document Studio.',
            StudioResult.duplicate => 'Saved in $place. The same file is already in Smart Document Studio.',
            StudioResult.notADocument => 'Saved in $place.',
            StudioResult.failed => 'Saved in $place, but it could not be added to Smart Document Studio.',
          },
          route: documentId != null ? '${AppSections.documentStudio.path}/$documentId' : null,
        );
  }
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

/// This run's unfinished downloads, then the saved list (newest first).
final allDownloadsProvider = Provider<List<BrowserDownload>>((ref) {
  final active = ref.watch(downloadsProvider);
  final past = ref.watch(downloadHistoryProvider).value ?? const <BrowserDownload>[];
  final activeIds = {for (final d in active) d.id};
  return [...active, ...past.where((d) => !activeIds.contains(d.id))];
});
