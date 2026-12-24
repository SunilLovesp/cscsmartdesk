import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/documents/data/drift_documents_repository.dart';
import 'package:cscsmartdesk/features/documents/domain/document_item.dart';
import 'package:cscsmartdesk/features/documents/domain/documents_repository.dart';
import 'package:cscsmartdesk/features/notifications/presentation/notifications_controller.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/download_names.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_download.dart';
import 'package:cscsmartdesk/features/smart_browser/domain/models/browser_tab.dart';
import 'package:cscsmartdesk/features/smart_browser/presentation/providers/downloads_provider.dart';
import 'package:cscsmartdesk/features/smart_browser/services/download_service.dart';
import 'package:cscsmartdesk/services/files/file_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/fakes.dart';
import 'browser_test_helpers.dart';

/// A tiny PDF (enough for the Document Studio to accept it).
final pdfBytes = Uint8List.fromList(utf8.encode('%PDF-1.4\n1 0 obj<<>>endobj\ntrailer<<>>\n%%EOF\n'));

void main() {
  group('file names', () {
    test('from Content-Disposition, plain and UTF-8 forms', () {
      expect(fileNameFromContentDisposition('attachment; filename="e-Aadhaar.pdf"'), 'e-Aadhaar.pdf');
      expect(fileNameFromContentDisposition('attachment; filename=report.pdf'), 'report.pdf');
      expect(fileNameFromContentDisposition("attachment; filename*=UTF-8''%E0%A4%86%E0%A4%AF.pdf"), 'आय.pdf');
      expect(fileNameFromContentDisposition('inline'), isNull);
      expect(fileNameFromContentDisposition(null), isNull);
    });

    test('suggestion, then header, then the link; the type adds an extension', () {
      expect(downloadFileName(suggested: 'Certificate', mimeType: 'application/pdf'), 'Certificate.pdf');
      expect(
        downloadFileName(contentDisposition: 'attachment; filename="a.zip"', url: Uri.parse('https://x.gov.in/dl')),
        'a.zip',
      );
      expect(downloadFileName(url: Uri.parse('https://x.gov.in/files/form-16.pdf?x=1')), 'form-16.pdf');
      expect(downloadFileName(url: Uri.parse('blob:https://x.gov.in/12-34'), mimeType: 'image/png'), 'download.png');
      expect(
        downloadFileName(suggested: 'myaadhaar.uidai.gov.in 2026-12-24', mimeType: 'application/pdf'),
        'myaadhaar.uidai.gov.in 2026-12-24.pdf',
      );
    });

    test('never a path or a hidden file', () {
      expect(downloadFileName(suggested: '../../etc/passwd'), 'passwd');
      expect(downloadFileName(suggested: r'..\..\Windows\evil.exe'), 'evil.exe');
      expect(downloadFileName(suggested: 'a:b?.pdf'), 'a_b_.pdf');
      expect(downloadFileName(suggested: '.bashrc'), 'download.bashrc');
    });

    test('clashing names are numbered', () {
      final taken = {'a.pdf', 'a (2).pdf'};
      expect(uniqueFileName('a.pdf', taken.contains), 'a (3).pdf');
      expect(uniqueFileName('b.pdf', taken.contains), 'b.pdf');
    });

    test('a file shown in the browser is named from its title, or the site and date', () {
      final now = DateTime(2026, 12, 24);
      BrowserTab tab(String url, [String title = '']) => BrowserTab(id: 't', url: Uri.parse(url), title: title);
      expect(shownFileName(tab('https://x.org/f', 'EAadhaar_1234.pdf'), now), 'EAadhaar_1234.pdf');
      expect(shownFileName(tab('blob:https://myaadhaar.uidai.gov.in/de92'), now), 'myaadhaar.uidai.gov.in 2026-12-24');
      expect(
        shownFileName(tab('blob:https://myaadhaar.uidai.gov.in/de92', 'blob:https://myaadhaar.uidai.gov.in/de92'), now),
        'myaadhaar.uidai.gov.in 2026-12-24',
      );
    });

    test('data URLs from the page', () {
      final b = decodeDataUrlString('data:application/pdf;base64,${base64.encode(pdfBytes)}');
      expect(b.bytes, pdfBytes);
      expect(b.mimeType, 'application/pdf');
      expect(utf8.decode(decodeDataUrlString('data:text/plain,hello%20there').bytes), 'hello there');
      expect(() => decodeDataUrlString('nope'), throwsFormatException);
    });
  });

  group('download service', () {
    late HttpServer server;
    late Directory downloads;
    late DownloadService service;
    final cookies = <String?>[];

    setUp(() async {
      cookies.clear();
      downloads = await Directory.systemTemp.createTemp('dl');
      service = DownloadService(fallbackDir: downloads, downloadsDir: () async => downloads);
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        cookies.add(req.headers.value('cookie'));
        switch (req.uri.path) {
          case '/form.pdf':
            req.response.headers.contentType = ContentType('application', 'pdf');
            req.response.contentLength = pdfBytes.length;
            req.response.add(pdfBytes);
          case '/slow':
            req.response.contentLength = 1 << 20;
            for (var i = 0; i < 64; i++) {
              req.response.add(Uint8List(1024));
              await req.response.flush();
              await Future<void>.delayed(const Duration(milliseconds: 20));
            }
          case '/needs-login':
            req.response.statusCode = req.headers.value('cookie') == 'session=ok' ? 200 : 403;
            if (req.response.statusCode == 200) req.response.add(pdfBytes);
          default:
            req.response.statusCode = 404;
        }
        await req.response.close();
      });
    });

    tearDown(() async {
      await server.close(force: true);
      await downloads.delete(recursive: true);
    });

    Uri url(String path) => Uri.parse('http://127.0.0.1:${server.port}$path');

    test('saves with the page cookies and progress; no partial file left', () async {
      final out = await service.reserve('form.pdf');
      final progress = <int>[];
      await service.fetch(url('/form.pdf'), out, headers: {'Cookie': 'a=1'}, onProgress: (r, _) => progress.add(r));
      expect(await out.readAsBytes(), pdfBytes);
      expect(cookies.single, 'a=1');
      expect(progress.last, pdfBytes.length);
      expect(downloads.listSync().map((e) => p.basename(e.path)), ['form.pdf']);
      expect(p.basename((await service.reserve('form.pdf')).path), 'form (2).pdf', reason: 'never overwritten');
    });

    test('an error answer leaves nothing behind', () async {
      final out = await service.reserve('x.pdf');
      await expectLater(service.fetch(url('/missing'), out), throwsA(anything));
      expect(downloads.listSync(), isEmpty);
    });

    test('stopping a download removes the partial file', () async {
      final out = await service.reserve('big.bin');
      final cancel = DownloadCancel();
      final run = service.fetch(
        url('/slow'),
        out,
        cancel: cancel,
        onProgress: (r, _) {
          if (r > 4096) cancel.cancel();
        },
      );
      await expectLater(run, throwsA(isA<DownloadCancelled>()));
      expect(downloads.listSync(), isEmpty);
    });

    test('waits for a file the web view writes itself (Windows)', () async {
      final out = File(p.join(downloads.path, 'native.pdf'));
      final writing = File('${out.path}.crdownload')..writeAsBytesSync([1]);
      final done = service.waitForFile(out, total: 6, poll: const Duration(milliseconds: 20));
      await Future<void>.delayed(const Duration(milliseconds: 80));
      out.writeAsBytesSync([1, 2, 3]);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      out.writeAsBytesSync([1, 2, 3, 4, 5, 6]);
      writing.deleteSync();
      await done.timeout(const Duration(seconds: 2));
    });

    group('downloads list', () {
      late ProviderContainer c;
      late AppDatabase db;
      late DocumentsRepository repo;

      setUp(() async {
        db = AppDatabase(NativeDatabase.memory());
        repo = DriftDocumentsRepository(db.documentsDao, FileService(await tempAppDirectories()));
        c = ProviderContainer(
          overrides: [
            downloadServiceProvider.overrideWithValue(service),
            documentsRepositoryProvider.overrideWithValue(repo),
          ],
        );
      });
      tearDown(() async {
        c.dispose();
        await db.close();
      });

      DownloadsController ctl() => c.read(downloadsProvider.notifier);
      ({Uri url, String? suggestedName, String? mimeType, String? contentDisposition, int? contentLength}) req(
        Uri u, {
        String? name,
        String? mime,
      }) => (url: u, suggestedName: name, mimeType: mime, contentDisposition: null, contentLength: null);

      test('a PDF goes to Downloads and the Document Studio, with a notification', () async {
        await ctl().downloadFromPage(req(url('/form.pdf'), name: 'Form 16.pdf'), FakePage(cookie: 'k=v'));
        final d = c.read(downloadsProvider).single;
        expect(d.status, DownloadStatus.done);
        expect(d.studio, StudioResult.added);
        expect(File(d.savedPath!).readAsBytesSync(), pdfBytes);
        expect(p.dirname(d.savedPath!), downloads.path);
        final docs = await repo.watchAll().first;
        expect(docs.single.source, DocumentSource.browser);
        expect(docs.single.id, d.documentId);
        expect(c.read(notificationsProvider).first.title, 'Downloaded Form 16.pdf');
        expect(c.read(notificationsProvider).first.route, '/document-studio/${d.documentId}');

        // The same file again: saved again in Downloads, not duplicated in the Studio.
        await ctl().downloadFromPage(req(url('/form.pdf'), name: 'Form 16.pdf'), FakePage());
        expect(c.read(downloadsProvider).first.studio, StudioResult.duplicate);
        expect(c.read(downloadsProvider).first.fileName, 'Form 16 (2).pdf');
        expect(await repo.watchAll().first, hasLength(1));
      });

      test('a file the page made (blob:) is read from the page', () async {
        final blob = Uri.parse('blob:https://myaadhaar.example.org/de92');
        final page = FakePage(files: {blob.toString(): (bytes: pdfBytes, mimeType: 'application/pdf')});
        await ctl().downloadFromPage(req(blob, mime: 'application/pdf'), page);
        final d = c.read(downloadsProvider).single;
        expect((d.status, d.studio, d.fileName), (DownloadStatus.done, StudioResult.added, 'download.pdf'));
        expect(page.calls, ['fetch in page blob']);
      });

      test('a file only the page may fetch (sign-in) is read through the page', () async {
        final u = url('/needs-login');
        final page = FakePage(files: {u.toString(): (bytes: pdfBytes, mimeType: 'application/pdf')});
        await ctl().downloadFromPage(req(u, name: 'Certificate.pdf'), page);
        expect(c.read(downloadsProvider).single.status, DownloadStatus.done);
        expect(page.calls, ['fetch in page http']);
        // With the right cookie it comes directly.
        await ctl().downloadFromPage(req(u, name: 'Certificate.pdf'), FakePage(cookie: 'session=ok'));
        expect(c.read(downloadsProvider).first.status, DownloadStatus.done);
      });

      test('other files stay in Downloads only; failures say why', () async {
        await ctl().downloadFromPage((
          url: Uri.parse('data:application/zip;base64,UEsFBgAAAAAAAAAAAAAAAAAAAAAAAA=='),
          suggestedName: 'forms',
          mimeType: 'application/zip',
          contentDisposition: null,
          contentLength: null,
        ), FakePage());
        expect(
          (c.read(downloadsProvider).single.fileName, c.read(downloadsProvider).single.studio),
          ('forms.zip', StudioResult.notADocument),
        );
        await ctl().downloadFromPage(req(url('/missing'), name: 'x.pdf'), FakePage());
        expect(c.read(downloadsProvider).first.status, DownloadStatus.failed);
        expect(c.read(downloadsProvider).first.error, contains('404'));
        ctl().clearFinished();
        expect(c.read(downloadsProvider), isEmpty);
      });

      test('saving the file shown in a tab; a web page is not a file', () async {
        final blob = Uri.parse('blob:https://myaadhaar.example.org/de92');
        final page = FakePage(
          files: {
            blob.toString(): (bytes: pdfBytes, mimeType: 'application/pdf'),
            'https://x.org/': (bytes: Uint8List.fromList(utf8.encode('<html></html>')), mimeType: 'text/html'),
          },
        );
        expect(await ctl().saveShownFile(BrowserTab(id: 't', url: blob), page), isNull);
        final d = c.read(downloadsProvider).single;
        expect(d.studio, StudioResult.added);
        expect(d.fileName, startsWith('myaadhaar.example.org '));
        expect(d.fileName, endsWith('.pdf'));
        expect(
          await ctl().saveShownFile(BrowserTab(id: 't', url: Uri.parse('https://x.org/')), page),
          contains('web page'),
        );
        expect(c.read(downloadsProvider), hasLength(1));
      });
    });
  });
}
