/// Where a stamp goes on a PDF page, as seen on screen, and the image
/// matrix that puts it there in the page's own coordinates. Pure maths:
/// tested for every page rotation.
library;

/// A corner of the page as the reader sees it.
enum StampCorner { bottomRight, bottomLeft }

/// The PDF image matrix [a b c d e f] that draws an image of aspect
/// [imageWidth]:[imageHeight] at [corner] of a page whose box is
/// ([left], [bottom])–([right], [top]) and which is shown turned clockwise
/// by [quarterTurns] × 90°. The stamp is [widthFraction] of the visible
/// page width, [marginFraction] in from the edges, and upright on screen.
List<double> stampMatrix({
  required double left,
  required double bottom,
  required double right,
  required double top,
  required int quarterTurns,
  required int imageWidth,
  required int imageHeight,
  StampCorner corner = StampCorner.bottomRight,
  double widthFraction = 0.3,
  double marginFraction = 0.04,
}) {
  final w = right - left, h = top - bottom;
  final turns = quarterTurns % 4;
  // Size of the page as seen.
  final vw = turns.isOdd ? h : w;
  final sw = vw * widthFraction;
  final sh = sw * imageHeight / imageWidth;
  final m = vw * marginFraction;
  final x0 = corner == StampCorner.bottomRight ? vw - m - sw : m;
  final y0 = m;

  // Seen (x, y), origin bottom-left → the page's own (u, v).
  (double, double) toPage(double x, double y) {
    final (u, v) = switch (turns) {
      1 => (w - y, x),
      2 => (w - x, h - y),
      3 => (y, h - x),
      _ => (x, y),
    };
    return (left + u, bottom + v);
  }

  final (ex, ey) = toPage(x0, y0); // image bottom-left
  final (rx, ry) = toPage(x0 + sw, y0); // bottom-right
  final (tx, ty) = toPage(x0, y0 + sh); // top-left
  return [rx - ex, ry - ey, tx - ex, ty - ey, ex, ey];
}
