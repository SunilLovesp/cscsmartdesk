import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../services/imaging/crop_math.dart';

enum _Drag { none, move, topLeft, topRight, bottomLeft, bottomRight }

/// Shows the oriented image with a draggable crop window.
///
/// Drag inside to move, drag a corner to resize. With an [aspect], resizing
/// keeps it. [faceGuide] draws an oval to help frame passport-style photos.
/// Brightness/contrast are previewed with a GPU colour filter; the exact
/// result is rendered by the pipeline.
class CropCanvas extends StatefulWidget {
  const CropCanvas({
    super.key,
    required this.image,
    required this.imageWidth,
    required this.imageHeight,
    required this.crop,
    required this.onCropChanged,
    this.aspect,
    this.faceGuide = false,
    this.brightness = 0,
    this.contrast = 0,
  });

  final Uint8List image;

  /// Full-size oriented dimensions (for aspect maths).
  final int imageWidth;
  final int imageHeight;
  final NormRect crop;
  final double? aspect;
  final bool faceGuide;
  final double brightness;
  final double contrast;
  final ValueChanged<NormRect> onCropChanged;

  @override
  State<CropCanvas> createState() => _CropCanvasState();
}

class _CropCanvasState extends State<CropCanvas> {
  static const _handle = 16.0;
  static const _minSize = 0.04;
  NormRect? _dragCrop;
  _Drag _drag = _Drag.none;

  NormRect get _crop => _dragCrop ?? widget.crop;

  Rect _imageRect(Size box) {
    final scale = math.min(box.width / widget.imageWidth, box.height / widget.imageHeight);
    final w = widget.imageWidth * scale, h = widget.imageHeight * scale;
    return Rect.fromLTWH((box.width - w) / 2, (box.height - h) / 2, w, h);
  }

  Rect _toScreen(NormRect c, Rect img) => Rect.fromLTWH(
    img.left + c.left * img.width,
    img.top + c.top * img.height,
    c.width * img.width,
    c.height * img.height,
  );

  _Drag _hit(Offset pos, Rect r) {
    bool near(Offset corner) => (pos - corner).distance <= _handle * 1.4;
    if (near(r.topLeft)) return _Drag.topLeft;
    if (near(r.topRight)) return _Drag.topRight;
    if (near(r.bottomLeft)) return _Drag.bottomLeft;
    if (near(r.bottomRight)) return _Drag.bottomRight;
    return r.contains(pos) ? _Drag.move : _Drag.none;
  }

  void _update(Offset pos, Offset delta, Rect img) {
    final c = _crop;
    if (_drag == _Drag.move) {
      setState(
        () => _dragCrop = NormRect(
          c.left + delta.dx / img.width,
          c.top + delta.dy / img.height,
          c.width,
          c.height,
        ).clampToUnit(),
      );
      return;
    }
    // Opposite corner stays fixed.
    final (ax, ay) = switch (_drag) {
      _Drag.topLeft => (c.right, c.bottom),
      _Drag.topRight => (c.left, c.bottom),
      _Drag.bottomLeft => (c.right, c.top),
      _ => (c.left, c.top),
    };
    final px = ((pos.dx - img.left) / img.width).clamp(0.0, 1.0);
    final py = ((pos.dy - img.top) / img.height).clamp(0.0, 1.0);
    var w = math.max(_minSize, (px - ax).abs());
    var h = math.max(_minSize, (py - ay).abs());
    final aspect = widget.aspect;
    if (aspect != null) {
      // Normalised height for a normalised width, at this aspect.
      final hForW = w * widget.imageWidth / (aspect * widget.imageHeight);
      h = hForW;
      final maxH = (_drag == _Drag.topLeft || _drag == _Drag.topRight) ? ay : 1 - ay;
      final maxW = (_drag == _Drag.topLeft || _drag == _Drag.bottomLeft) ? ax : 1 - ax;
      if (h > maxH) {
        h = maxH;
        w = h * aspect * widget.imageHeight / widget.imageWidth;
      }
      if (w > maxW) {
        w = maxW;
        h = w * widget.imageWidth / (aspect * widget.imageHeight);
      }
    }
    final left = (_drag == _Drag.topLeft || _drag == _Drag.bottomLeft) ? ax - w : ax;
    final top = (_drag == _Drag.topLeft || _drag == _Drag.topRight) ? ay - h : ay;
    setState(() => _dragCrop = NormRect(left, top, w, h).clampToUnit());
  }

  @override
  Widget build(BuildContext context) {
    final b = 1 + widget.brightness, k = 1 + widget.contrast;
    final offset = 128 * (1 - k) * b;
    final filter = ColorFilter.matrix([
      k * b, 0, 0, 0, offset, //
      0, k * b, 0, 0, offset,
      0, 0, k * b, 0, offset,
      0, 0, 0, 1, 0,
    ]);

    return LayoutBuilder(
      builder: (context, constraints) {
        final box = Size(constraints.maxWidth, constraints.maxHeight);
        final img = _imageRect(box);
        final cropRect = _toScreen(_crop, img);
        return MouseRegion(
          cursor: _drag == _Drag.move ? SystemMouseCursors.grabbing : SystemMouseCursors.precise,
          child: GestureDetector(
            onPanStart: (d) => setState(() => _drag = _hit(d.localPosition, cropRect)),
            onPanUpdate: (d) {
              if (_drag != _Drag.none) _update(d.localPosition, d.delta, img);
            },
            onPanEnd: (_) {
              final committed = _dragCrop;
              setState(() {
                _drag = _Drag.none;
                _dragCrop = null;
              });
              if (committed != null) widget.onCropChanged(committed);
            },
            child: Stack(
              children: [
                Positioned.fromRect(
                  rect: img,
                  child: ColorFiltered(
                    colorFilter: filter,
                    child: Image.memory(
                      widget.image,
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CropPainter(
                      crop: cropRect,
                      image: img,
                      faceGuide: widget.faceGuide,
                      accent: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CropPainter extends CustomPainter {
  _CropPainter({required this.crop, required this.image, required this.faceGuide, required this.accent});

  final Rect crop;
  final Rect image;
  final bool faceGuide;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    // Dim everything outside the crop.
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(image), Path()..addRect(crop)),
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );

    final thin = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      final x = crop.left + crop.width * i / 3, y = crop.top + crop.height * i / 3;
      canvas.drawLine(Offset(x, crop.top), Offset(x, crop.bottom), thin);
      canvas.drawLine(Offset(crop.left, y), Offset(crop.right, y), thin);
    }

    if (faceGuide) {
      // Head roughly 50–70% of photo height, centred, with space above.
      final oval = Rect.fromLTRB(
        crop.left + crop.width * 0.24,
        crop.top + crop.height * 0.1,
        crop.right - crop.width * 0.24,
        crop.top + crop.height * 0.72,
      );
      canvas.drawOval(
        oval,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white.withValues(alpha: 0.8),
      );
    }

    canvas.drawRect(
      crop,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = accent,
    );
    final handle = Paint()..color = Colors.white;
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = accent;
    for (final c in [crop.topLeft, crop.topRight, crop.bottomLeft, crop.bottomRight]) {
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: 14, height: 14), const Radius.circular(3));
      canvas
        ..drawRRect(r, handle)
        ..drawRRect(r, border);
    }
  }

  @override
  bool shouldRepaint(_CropPainter old) =>
      old.crop != crop || old.image != image || old.faceGuide != faceGuide || old.accent != accent;
}

/// Checkerboard behind transparent previews.
class Checkerboard extends StatelessWidget {
  const Checkerboard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      painter: _CheckerPainter(
        dark ? const Color(0xFF1A2438) : const Color(0xFFEDF1F6),
        dark ? const Color(0xFF141D2F) : Colors.white,
      ),
      child: ClipRRect(borderRadius: AppRadius.smAll, child: child),
    );
  }
}

class _CheckerPainter extends CustomPainter {
  _CheckerPainter(this.a, this.b);
  final Color a, b;

  @override
  void paint(Canvas canvas, Size size) {
    const s = 10.0;
    canvas.drawRect(Offset.zero & size, Paint()..color = b);
    final p = Paint()..color = a;
    for (var y = 0.0; y < size.height; y += s) {
      for (var x = ((y / s).floor().isEven ? 0.0 : s); x < size.width; x += 2 * s) {
        canvas.drawRect(Rect.fromLTWH(x, y, s, s), p);
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter old) => old.a != a || old.b != b;
}
