import 'dart:io';
import 'dart:typed_data';

import 'package:cscsmartdesk/core/errors/app_exception.dart';
import 'package:cscsmartdesk/services/files/file_service.dart';
import 'package:cscsmartdesk/services/imaging/heic_converter.dart';
import 'package:cscsmartdesk/utils/file_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

import 'helpers/fakes.dart';

/// Pretends to convert: a small JPEG, or a failure for names containing "bad".
class FakeHeic implements HeicConverter {
  final converted = <String>[];
  @override
  Future<Uint8List> toJpeg(String path) async {
    if (path.contains('bad')) throw const AppException(PlatformHeicConverter.windowsMissingCodec);
    converted.add(p.basename(path));
    return img.encodeJpg(img.Image(width: 8, height: 6));
  }
}

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('heic'));
  tearDown(() => dir.delete(recursive: true));

  File touch(String name) => File(p.join(dir.path, name))..writeAsBytesSync([1, 2, 3]);

  test('HEIC and HEIF are recognised and offered by the pickers', () {
    expect(FileUtils.isHeic('IMG_1234.HEIC'), isTrue);
    expect(FileUtils.isHeic('x.heif'), isTrue);
    expect(FileUtils.isHeic('x.jpg'), isFalse);
    expect(FileUtils.pickableExtensions, containsAll(['heic', 'heif', 'pdf', 'jpg']));
    expect(FileUtils.isImportable('x.heic'), isFalse, reason: 'never stored as HEIC: converted first');
  });

  test('HEIC photos become JPEGs of the same name; others are kept in order; failures reported', () async {
    final heic = FakeHeic();
    final r = await convertHeicPaths(
      [touch('a.pdf').path, touch('IMG_1234.HEIC').path, touch('bad.heic').path, touch('b.jpg').path],
      converter: heic,
      outDir: Directory(p.join(dir.path, 'out')),
    );
    expect([for (final path in r.paths) p.basename(path)], ['a.pdf', 'IMG_1234.jpg', 'b.jpg']);
    expect(img.decodeJpg(File(r.paths[1]).readAsBytesSync())!.width, 8);
    expect(r.problems.single, startsWith('bad.heic: This PC cannot open HEIC photos yet.'));
    expect(heic.converted, ['IMG_1234.HEIC']);
  });

  test('importing a HEIC photo stores a JPEG of the same name', () async {
    final dirs = await tempAppDirectories();
    final service = FileService(dirs, heic: FakeHeic());
    final managed = await service.importFile(touch('IMG_9.heic').path);
    expect(managed.displayName, 'IMG_9.jpg');
    expect(managed.relativePath, endsWith('.jpg'));
    expect(img.decodeJpg(await service.resolve(managed.relativePath).readAsBytes()), isNotNull);
    await expectLater(service.importFile(touch('bad.heic').path), throwsA(isA<AppException>()));
    // Without a converter (e.g. an unsupported system) HEIC is refused as before.
    await expectLater(FileService(dirs).importFile(touch('c.heic').path), throwsA(isA<AppException>()));
  });

  test('nothing to convert: the same list comes back untouched', () async {
    final paths = [touch('a.png').path];
    expect(await prepareIncomingPaths(paths, converter: FakeHeic(), supportDir: dir), same(paths));
  });
}
