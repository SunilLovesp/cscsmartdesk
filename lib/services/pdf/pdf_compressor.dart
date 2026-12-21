import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart' as pdfw;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import '../imaging/target_size_encoder.dart' show formatKb;
import 'pdf_engine.dart';

class PdfCompressOptions {
  const PdfCompressOptions({
    this.targetBytes,
    this.dpi = 150,
    this.quality = 70,
    this.grayscale = false,
    this.minDpi = 72,
  });

  /// Aim for this size (auto mode). Null = use [dpi] and [quality] as given.
  final int? targetBytes;

  /// Highest resolution to use (auto mode starts here and goes down).
  final double dpi;

  /// JPEG quality in manual mode.
  final int quality;
  final bool grayscale;
  final double minDpi;
}

enum PdfCompressStatus {
  /// Original was already small enough and was kept unchanged (text intact).
  unchanged,

  /// Recompressed within the target (or as requested in manual mode).
  ok,

  /// Could not reach the target; the smallest result is returned.
  aboveTarget,
}

class PdfCompressResult {
  const PdfCompressResult({
    required this.bytes,
    required this.originalBytes,
    required this.status,
    required this.message,
    required this.pageCount,
    this.dpi,
    this.quality,
    this.grayscale = false,
  });

  final Uint8List bytes;
  final int originalBytes;
  final PdfCompressStatus status;
  final String message;
  final int pageCount;
  final double? dpi;
  final int? quality;
  final bool grayscale;

  bool get rasterized => status != PdfCompressStatus.unchanged;
  double get savedPercent => originalBytes == 0 ? 0 : (1 - bytes.length / originalBytes) * 100;
}

/// Shrinks PDFs by re-rendering pages as JPEG images.
///
/// This trades selectable text for size: text remains readable as an image
/// but can no longer be searched or copied. So a PDF already under the
/// target is left untouched. Exact sizes are not achievable; the result is
/// the best found at or under the target.
class PdfCompressor {
  PdfCompressor(this._engine);
  final PdfEngine _engine;

  static const _dpiLadder = [200.0, 150.0, 120.0, 100.0, 85.0, 72.0];

  Future<PdfCompressResult> compress(
    Uint8List original,
    PdfCompressOptions o, {
    String? password,
    void Function(String status)? onProgress,
  }) async {
    final doc = await _engine.open(original, password: password, name: 'compress');
    try {
      final n = doc.pages.length;
      final target = o.targetBytes;
      if (target == null) {
        onProgress?.call('Compressing at ${o.dpi.round()} DPI, quality ${o.quality}…');
        final bytes = await _build(doc, o.dpi, o.quality, o.grayscale, onProgress);
        return _result(bytes, original, PdfCompressStatus.ok, n, o.dpi, o.quality, o.grayscale, null);
      }
      if (original.length <= target) {
        return PdfCompressResult(
          bytes: original,
          originalBytes: original.length,
          status: PdfCompressStatus.unchanged,
          pageCount: n,
          message:
              'Already ${formatKb(original.length)}, under the ${formatKb(target)} target. '
              'Kept unchanged so text stays selectable.',
        );
      }

      final samples = _sampleIndexes(n);
      Uint8List? smallest;
      (double, int)? smallestAt;
      for (final dpi in _dpiLadder.where((d) => d <= o.dpi && d >= o.minDpi)) {
        onProgress?.call('Trying ${dpi.round()} DPI…');
        final raw = [for (final i in samples) await _raw(doc.pages[i], dpi)];
        int estimate(int q) => _estimate(raw, q, o.grayscale, n);
        final lowQ = 20, highQ = 85;
        if (await Isolate.run(() => estimate(lowQ)) > target) continue;
        // Highest quality whose estimate fits.
        var a = lowQ, b = highQ, best = lowQ;
        while (a <= b) {
          final mid = (a + b) ~/ 2;
          if (await Isolate.run(() => estimate(mid)) <= target) {
            best = mid;
            a = mid + 1;
          } else {
            b = mid - 1;
          }
        }
        // Confirm with a full build; step quality down if the estimate was optimistic.
        for (var q = best; q >= lowQ; q -= 8) {
          onProgress?.call('Building at ${dpi.round()} DPI, quality $q…');
          final bytes = await _build(doc, dpi, q, o.grayscale, onProgress);
          if (smallest == null || bytes.length < smallest.length) {
            smallest = bytes;
            smallestAt = (dpi, q);
          }
          if (bytes.length <= target) {
            return _result(bytes, original, PdfCompressStatus.ok, n, dpi, q, o.grayscale, target);
          }
        }
      }
      // Nothing fitted: return the smallest version tried (or build the floor).
      if (smallest == null) {
        onProgress?.call('Building the smallest version…');
        smallest = await _build(doc, o.minDpi, 20, o.grayscale, onProgress);
        smallestAt = (o.minDpi, 20);
      }
      return _result(
        smallest,
        original,
        PdfCompressStatus.aboveTarget,
        n,
        smallestAt!.$1,
        smallestAt.$2,
        o.grayscale,
        target,
      );
    } finally {
      await doc.dispose();
    }
  }

  PdfCompressResult _result(
    Uint8List bytes,
    Uint8List original,
    PdfCompressStatus status,
    int pages,
    double dpi,
    int quality,
    bool gray,
    int? target,
  ) {
    final size = formatKb(bytes.length);
    final message = switch (status) {
      PdfCompressStatus.aboveTarget =>
        'Could not reach ${formatKb(target!)}: the smallest result is $size at ${dpi.round()} DPI. '
            'Try grayscale, or split the PDF into parts.',
      _ when target != null =>
        '$size (target ${formatKb(target)}) at ${dpi.round()} DPI, quality $quality — the best quality found within the target.',
      _ => '$size at ${dpi.round()} DPI, quality $quality.',
    };
    return PdfCompressResult(
      bytes: bytes,
      originalBytes: original.length,
      status: status,
      message: '$message Pages are now images: text is readable but no longer selectable.',
      pageCount: pages,
      dpi: dpi,
      quality: quality,
      grayscale: gray,
    );
  }

  static List<int> _sampleIndexes(int n) {
    final k = math.min(n, 4);
    return {for (var i = 0; i < k; i++) (i * (n - 1) / math.max(1, k - 1)).round()}.toList();
  }

  Future<(int, int, Uint8List)> _raw(PdfPage page, double dpi) async {
    final image = await page.render(
      fullWidth: page.width * dpi / 72,
      fullHeight: page.height * dpi / 72,
      backgroundColor: 0xFFFFFFFF,
    );
    if (image == null) throw StateError('render failed');
    final r = (image.width, image.height, Uint8List.fromList(image.pixels));
    image.dispose();
    return r;
  }

  static int _estimate(List<(int, int, Uint8List)> raw, int q, bool gray, int n) {
    var total = 0;
    for (final (w, h, px) in raw) {
      total += encodeBgra(w, h, px, quality: q, grayscale: gray).length;
    }
    return (total / raw.length * n * 1.02).round() + 2048;
  }

  /// Renders every page at [dpi] and rebuilds the PDF from JPEGs, keeping
  /// each page's physical size.
  Future<Uint8List> _build(PdfDocument doc, double dpi, int q, bool gray, void Function(String)? onProgress) async {
    final out = pw.Document(creator: 'CSC SmartDesk');
    for (final (i, page) in doc.pages.indexed) {
      onProgress?.call('Page ${i + 1} of ${doc.pages.length} (${dpi.round()} DPI, quality $q)…');
      final (w, h, px) = await _raw(page, dpi);
      final jpeg = await Isolate.run(() => encodeBgra(w, h, px, quality: q, grayscale: gray));
      out.addPage(
        pw.Page(
          pageFormat: pdfw.PdfPageFormat(page.width, page.height, marginAll: 0),
          build: (_) => pw.Image(pw.MemoryImage(jpeg), fit: pw.BoxFit.fill),
        ),
      );
    }
    return out.save();
  }
}

final pdfCompressorProvider = Provider<PdfCompressor>((ref) => PdfCompressor(ref.watch(pdfEngineProvider)));
