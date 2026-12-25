import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

import '../../core/errors/app_exception.dart';
import '../../core/platform/app_platform.dart';
import '../../core/providers/core_providers.dart';
import '../../utils/file_utils.dart';
import '../system/windows_powershell.dart';

final _log = Logger('Heic');

/// HEIC / HEIF photos (iPhones) → JPEG, upright, so every tool can use them.
/// macOS: Apple's ImageIO (built in). Windows: WIC with Microsoft's HEIF and
/// HEVC extensions (free in the Microsoft Store; on many PCs already).
abstract interface class HeicConverter {
  Future<Uint8List> toJpeg(String path);
}

class PlatformHeicConverter implements HeicConverter {
  PlatformHeicConverter(this._platform);
  final AppPlatform _platform;

  static const _channel = MethodChannel('cscsmartdesk/heic');

  static const windowsMissingCodec =
      'This PC cannot open HEIC photos yet. Install "HEIF Image Extensions" and "HEVC Video Extensions" from the '
      'Microsoft Store, then try again. Or save the photo as JPG on the phone.';

  @override
  Future<Uint8List> toJpeg(String path) async {
    if (_platform.isMacOS) {
      try {
        final bytes = await _channel.invokeMethod<Uint8List>('toJpeg', {'path': path});
        if (bytes == null || bytes.isEmpty) throw const AppException('The HEIC photo could not be read.');
        return bytes;
      } on PlatformException catch (e) {
        throw AppException('The HEIC photo could not be read: ${e.message}');
      }
    }
    if (_platform.isWindows) return _windows(path);
    throw const AppException('HEIC photos are not supported on this system. Save the photo as JPG.');
  }

  Future<Uint8List> _windows(String path) async {
    final out = File(p.join(Directory.systemTemp.path, 'csc_heic_${DateTime.now().microsecondsSinceEpoch}.jpg'));
    // WPF's decoder uses the WIC codecs installed (HEIF + HEVC extensions);
    // the photo is turned upright from its orientation tag.
    const script = r'''
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore
$stream = [System.IO.File]::OpenRead($env:CSC_IN)
try {
  try {
    $decoder = [System.Windows.Media.Imaging.BitmapDecoder]::Create($stream,
      [System.Windows.Media.Imaging.BitmapCreateOptions]::PreservePixelFormat,
      [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
  } catch {
    Write-Output 'NO-CODEC'
    exit 3
  }
  $frame = $decoder.Frames[0]
  $orientation = $null
  try { $orientation = $frame.Metadata.GetQuery('System.Photo.Orientation') } catch {}
  $angle = switch ($orientation) { 3 { 180 } 6 { 90 } 8 { 270 } default { 0 } }
  $image = $frame
  if ($angle -ne 0) {
    $image = New-Object System.Windows.Media.Imaging.TransformedBitmap($frame, (New-Object System.Windows.Media.RotateTransform($angle)))
  }
  $encoder = New-Object System.Windows.Media.Imaging.JpegBitmapEncoder
  $encoder.QualityLevel = 92
  $encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($image))
  $file = [System.IO.File]::Create($env:CSC_OUT)
  try { $encoder.Save($file) } finally { $file.Close() }
} finally {
  $stream.Close()
}
''';
    final result = await runPowerShell(script, environment: {'CSC_IN': path, 'CSC_OUT': out.path});
    try {
      if (result.exitCode == 3 || '${result.stdout}'.contains('NO-CODEC')) {
        throw const AppException(windowsMissingCodec);
      }
      if (result.exitCode != 0 || !out.existsSync()) {
        _log.warning('HEIC conversion failed: ${result.stderr}');
        throw const AppException('The HEIC photo could not be converted.');
      }
      return await out.readAsBytes();
    } finally {
      if (out.existsSync()) await out.delete();
    }
  }
}

final heicConverterProvider = Provider<HeicConverter>((ref) => PlatformHeicConverter(ref.watch(appPlatformProvider)));

/// Folder for photos converted from HEIC.
Directory convertedPhotosDir(Directory support) => Directory(p.join(support.path, 'converted_photos'));

/// [paths] with every HEIC / HEIF photo replaced by a JPEG of the same name
/// ("IMG_1234.HEIC" → "IMG_1234.jpg") in [outDir]. Other paths are kept in
/// order. A photo that cannot be converted is left out and its problem
/// reported in `problems`.
Future<({List<String> paths, List<String> problems})> convertHeicPaths(
  List<String> paths, {
  required HeicConverter converter,
  required Directory outDir,
}) async {
  final out = <String>[];
  final problems = <String>[];
  for (final path in paths) {
    if (!FileUtils.isHeic(path)) {
      out.add(path);
      continue;
    }
    try {
      final jpeg = await converter.toJpeg(path);
      // A folder per photo keeps the original name without clashes.
      final dir = Directory(p.join(outDir.path, '${DateTime.now().microsecondsSinceEpoch}'));
      await dir.create(recursive: true);
      final file = File(p.join(dir.path, '${p.basenameWithoutExtension(path)}.jpg'));
      await file.writeAsBytes(jpeg, flush: true);
      out.add(file.path);
    } on AppException catch (e) {
      problems.add('${p.basename(path)}: ${e.message}');
    } catch (e) {
      problems.add('${p.basename(path)}: could not be converted');
    }
  }
  return (paths: out, problems: problems);
}

/// For pickers and drop areas: HEIC photos become JPEGs; the first
/// problem (if any) is reported to the operator.
Future<List<String>> prepareIncomingPaths(
  List<String> paths, {
  required HeicConverter converter,
  required Directory supportDir,
  void Function(String problem)? report,
}) async {
  if (!paths.any(FileUtils.isHeic)) return paths;
  final r = await convertHeicPaths(paths, converter: converter, outDir: convertedPhotosDir(supportDir));
  if (r.problems.isNotEmpty) report?.call(r.problems.first);
  return r.paths;
}
