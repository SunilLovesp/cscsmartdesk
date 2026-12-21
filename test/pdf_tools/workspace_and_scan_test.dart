import 'dart:io';

import 'package:cscsmartdesk/core/providers/core_providers.dart';
import 'package:cscsmartdesk/features/id_cards/domain/card_type.dart';
import 'package:cscsmartdesk/features/id_cards/presentation/id_cards_controller.dart';
import 'package:cscsmartdesk/features/pdf_tools/presentation/pdf_workspace_controller.dart';
import 'package:cscsmartdesk/features/scanner/presentation/scan_session_controller.dart';
import 'package:cscsmartdesk/services/pdf/pdf_engine.dart';
import 'package:cscsmartdesk/services/scanner/scanner_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';
import 'pdf_engine_test.dart' show textPdf, texts;

/// Writes fake scanned pages (lines of "text", tilted [tilt]°) and returns them.
class FakeScanner implements ScannerService {
  FakeScanner(this.dir, {this.tilt = 0});
  final Directory dir;
  final double tilt;
  int calls = 0;

  @override
  ScanCapability get capability => ScanCapability.directAcquire;
  @override
  String get systemAppName => 'Fake';
  @override
  Future<List<ScannerDevice>> devices() async => const [
    ScannerDevice(id: 'fake', name: 'Fake scanner', hasFeeder: true),
  ];

  @override
  Future<List<String>> scan(ScanRequest r) async {
    calls++;
    final count = r.source == ScanSource.feeder ? 3 : 1;
    return [
      for (var i = 0; i < count; i++)
        () {
          var page = img.Image(width: 620, height: 877, numChannels: 4)..clear(img.ColorRgba8(250, 250, 248, 255));
          for (var line = 0; line < 30; line++) {
            img.fillRect(
              page,
              x1: 60,
              y1: 70 + line * 25,
              x2: 150 + (line * 53) % 400,
              y2: 77 + line * 25,
              color: img.ColorRgb8(20, 20, 20),
            );
          }
          if (tilt != 0) {
            page = img.copyRotate(page, angle: tilt);
            for (final px in page) {
              if (px.a == 0) {
                px
                  ..r = 250
                  ..g = 250
                  ..b = 248
                  ..a = 255;
              }
            }
          }
          final f = File(p.join(dir.path, 'scan_${calls}_$i.jpg'))..writeAsBytesSync(img.encodeJpg(page));
          return f.path;
        }(),
    ];
  }

  @override
  Future<void> openSystemScanApp() async {}
}

void main() {
  setUpAll(pdfrxInitialize);

  group('parseRanges', () {
    test('ranges, singles, reversed and out-of-range parts', () {
      expect(parseRanges('1-3, 5', 10), [
        [0, 1, 2],
        [4],
      ]);
      expect(parseRanges('4-2', 10), [
        [3, 2, 1],
      ]);
      expect(parseRanges('8-12, x, 0', 9), [
        [7, 8],
      ]);
      expect(chunk(5, 2), [
        [0, 1],
        [2, 3],
        [4],
      ]);
    });
  });

  test('workspace: merge two PDFs, reorder, rotate, delete, extract and split', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final ws = c.read(pdfWorkspaceProvider.notifier);
    await ws.addPdf(await textPdf('A', 3), 'a.pdf');
    await ws.addPdf(await textPdf('B', 2), 'b.pdf');
    expect(c.read(pdfWorkspaceProvider).pages, hasLength(5));

    ws
      ..move(4, 0) // B2 first
      ..toggle(c.read(pdfWorkspaceProvider).pages[1].id) // A1
      ..rotate(1)
      ..selectNone()
      ..delete(id: c.read(pdfWorkspaceProvider).pages[2].id); // A2

    final engine = PdfEngine();
    final merged = await engine.open(await ws.buildPdf());
    expect(await texts(merged), ['B2', 'A1', 'A3', 'B1']);
    expect(merged.pages[1].rotation, PdfPageRotation.clockwise90);
    await merged.dispose();

    final parts = await ws.split(ranges: '1-2, 4');
    expect(parts.map((x) => x.$1), ['p1-2', 'p4']);
    final second = await engine.open(parts[1].$2);
    expect(await texts(second), ['B1']);
    await second.dispose();

    final images = await ws.exportImages(format: ImageFormat.png, dpi: 30);
    expect(images, hasLength(4));
    final rotated = img.decodePng(images[1])!;
    expect(rotated.width, greaterThan(rotated.height), reason: 'rotation applied to exported image');
  });

  group('scan session', () {
    late Directory dir;
    late ProviderContainer c;
    late FakeScanner scanner;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      dir = await Directory.systemTemp.createTemp('scans');
      scanner = FakeScanner(dir, tilt: 3);
      c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
          appDirectoriesProvider.overrideWithValue(await tempAppDirectories()),
          scannerServiceProvider.overrideWithValue(scanner),
        ],
      );
    });
    tearDown(() async {
      c.dispose();
      await dir.delete(recursive: true);
    });

    test('feeder scan adds every page, straightened; reorder; PDF has all pages', () async {
      final s = c.read(scanSessionProvider.notifier);
      await s.refreshDevices();
      expect(c.read(scanSessionProvider).deviceId, 'fake');
      s.setSource(ScanSource.feeder);
      expect(await s.scan(), 3);
      s.setSource(ScanSource.flatbed);
      expect(await s.scan(), 1);

      final pages = c.read(scanSessionProvider).pages;
      expect(pages, hasLength(4));
      for (final page in pages) {
        expect(page.detectedSkew, closeTo(3, 0.5));
        expect(page.orientation.fineRotation, closeTo(-3, 0.5), reason: 'auto-straightened');
      }
      final lastId = pages.last.id;
      s.move(3, 0);
      expect(c.read(scanSessionProvider).pages.first.id, lastId);

      final pdf = await s.buildPdf();
      final doc = await PdfEngine().open(pdf);
      expect(doc.pages, hasLength(4));
      await doc.dispose();
      expect(dir.listSync(), isEmpty, reason: 'scanner temp files are cleaned up');
    });

    test('importing a protected PDF asks for the password', () async {
      final s = c.read(scanSessionProvider.notifier);
      var asked = 0;
      final n = await s.importFiles([
        'test/fixtures/protected_SMAR1985.pdf',
      ], askPassword: (name, {required wrong}) async => ++asked == 1 ? 'wrong' : 'SMAR1985');
      expect(asked, 2, reason: 'asked again after a wrong password');
      expect(n, 2);
      expect(c.read(scanSessionProvider).pages, hasLength(2));
    });
  });

  test('ID cards: an e-Aadhaar-style protected PDF opens with its password', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final ctrl = c.read(idCardsProvider.notifier)..addCard(CardType.aadhaar);
    final id = c.read(idCardsProvider).cards.single.id;
    await ctrl.loadPath(
      id,
      CardFace.front,
      'test/fixtures/protected_SMAR1985.pdf',
      askPassword: (name, {required wrong}) async => 'SMAR1985',
    );
    final front = c.read(idCardsProvider).cards.single.front;
    expect(front.error, isNull);
    expect(front.pages, hasLength(2));
    expect(front.preview, isNotNull);
  });
}
