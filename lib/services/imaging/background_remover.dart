import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Separates the subject from the background, returning a copy of the image
/// with an alpha channel (background transparent).
///
/// Implementations run inside a background isolate, so they must be plain,
/// synchronous and hold no platform resources. An offline AI implementation
/// (e.g. an ONNX segmentation model through FFI) plugs in here later.
abstract interface class BackgroundRemover {
  String get id;
  String get label;
  String get description;

  /// False when the method cannot run on this installation.
  bool get isAvailable;
  String? get unavailableReason;

  img.Image removeBackground(img.Image image, {double tolerance = 0.18});
}

/// Offline AI background removal. Not bundled yet: needs a segmentation model
/// and a native inference runtime for Windows and macOS.
class AiBackgroundRemover implements BackgroundRemover {
  const AiBackgroundRemover();

  @override
  String get id => 'ai';
  @override
  String get label => 'AI (offline)';
  @override
  String get description => 'Handles any background, including busy ones.';
  @override
  bool get isAvailable => false;
  @override
  String get unavailableReason => 'The offline AI model is not installed yet. It will arrive in a later update.';

  @override
  img.Image removeBackground(img.Image image, {double tolerance = 0.18}) => throw UnsupportedError(unavailableReason);
}

/// Removes a plain, evenly-coloured background (a wall or sheet behind the
/// person), which covers most counter photos.
///
/// Flood-fills from the image border through pixels close in colour to the
/// border's dominant colour, then feathers the edge. It does not work on
/// busy backgrounds, or where clothing matches the background.
class PlainBackgroundRemover implements BackgroundRemover {
  const PlainBackgroundRemover();

  @override
  String get id => 'plain';
  @override
  String get label => 'Plain background';
  @override
  String get description => 'For photos taken against a plain wall or sheet.';
  @override
  bool get isAvailable => true;
  @override
  String? get unavailableReason => null;

  @override
  img.Image removeBackground(img.Image image, {double tolerance = 0.18}) {
    final w = image.width, h = image.height;
    final ref = _borderColour(image);
    final maxDist = tolerance * 441.7; // 441.7 = max RGB distance
    final bg = Uint8List(w * h); // 1 = background
    final queue = Queue<int>();

    bool similar(int x, int y) {
      final p = image.getPixel(x, y);
      final dr = p.r - ref.$1, dg = p.g - ref.$2, db = p.b - ref.$3;
      return math.sqrt(dr * dr + dg * dg + db * db) <= maxDist;
    }

    void seed(int x, int y) {
      final i = y * w + x;
      if (bg[i] == 0 && similar(x, y)) {
        bg[i] = 1;
        queue.add(i);
      }
    }

    for (var x = 0; x < w; x++) {
      seed(x, 0);
      seed(x, h - 1);
    }
    for (var y = 0; y < h; y++) {
      seed(0, y);
      seed(w - 1, y);
    }
    while (queue.isNotEmpty) {
      final i = queue.removeFirst();
      final x = i % w, y = i ~/ w;
      if (x > 0) seed(x - 1, y);
      if (x < w - 1) seed(x + 1, y);
      if (y > 0) seed(x, y - 1);
      if (y < h - 1) seed(x, y + 1);
    }

    // Alpha mask: 0 for background, 255 for subject, softened at the edge.
    var mask = img.Image(width: w, height: h, numChannels: 1);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        mask.setPixelR(x, y, bg[y * w + x] == 1 ? 0 : 255);
      }
    }
    final feather = math.max(1, (math.min(w, h) / 300).round());
    mask = img.gaussianBlur(mask, radius: feather);

    final out = image.convert(numChannels: 4);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        out.getPixel(x, y).a = mask.getPixel(x, y).r * out.maxChannelValue / 255;
      }
    }
    return out;
  }

  /// Median colour of the border pixels.
  static (num, num, num) _borderColour(img.Image image) {
    final rs = <num>[], gs = <num>[], bs = <num>[];
    void add(int x, int y) {
      final p = image.getPixel(x, y);
      rs.add(p.r);
      gs.add(p.g);
      bs.add(p.b);
    }

    final stepX = math.max(1, image.width ~/ 64), stepY = math.max(1, image.height ~/ 64);
    for (var x = 0; x < image.width; x += stepX) {
      add(x, 0);
      add(x, image.height - 1);
    }
    for (var y = 0; y < image.height; y += stepY) {
      add(0, y);
      add(image.width - 1, y);
    }
    num median(List<num> v) => (v..sort())[v.length ~/ 2];
    return (median(rs), median(gs), median(bs));
  }
}

/// Removers known to the app, in display order.
const backgroundRemovers = <BackgroundRemover>[PlainBackgroundRemover(), AiBackgroundRemover()];

BackgroundRemover backgroundRemoverById(String id) =>
    backgroundRemovers.firstWhere((r) => r.id == id, orElse: () => const PlainBackgroundRemover());
