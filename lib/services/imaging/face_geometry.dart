import 'dart:math' as math;

import 'background_remover.dart';
import 'crop_math.dart';
import 'photo_pipeline.dart';

/// A face found in a photo. Coordinates are normalised (0–1) to the upright
/// photo (after its orientation tag), x to the right, y down.
class FoundFace {
  const FoundFace({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.eyeA,
    required this.eyeB,
    required this.chinY,
    this.score = 1,
  });

  final double left, top, width, height;

  /// The two eye centres, in any order.
  final (double, double) eyeA, eyeB;

  /// Bottom of the chin.
  final double chinY;
  final double score;

  double get area => width * height;
  (double, double) get eyeMid => ((eyeA.$1 + eyeB.$1) / 2, (eyeA.$2 + eyeB.$2) / 2);
}

/// The faces in one photo, and the photo's shape (width / height), which
/// angles need because coordinates are normalised.
class FaceScan {
  const FaceScan(this.aspect, this.faces);
  final double aspect;
  final List<FoundFace> faces;

  /// The biggest face: the person the photo is of.
  FoundFace? get main => faces.isEmpty ? null : faces.reduce((a, b) => a.area >= b.area ? a : b);
}

/// The head of [face], in pixels of the upright photo ([width]×[height]):
/// top of the head (hair included), chin, eyes.
class HeadPoints {
  const HeadPoints({required this.crown, required this.chin, required this.eyeL, required this.eyeR});

  /// On the face's centre line.
  final (double, double) crown, chin;

  /// Eyes as seen in the image: [eyeL] is the one further left.
  final (double, double) eyeL, eyeR;

  (double, double) get eyeMid => ((eyeL.$1 + eyeR.$1) / 2, (eyeL.$2 + eyeR.$2) / 2);

  /// Clockwise tilt of the eye line, in degrees.
  double get tiltDegrees => math.atan2(eyeR.$2 - eyeL.$2, eyeR.$1 - eyeL.$1) * 180 / math.pi;

  HeadPoints map((double, double) Function((double, double)) f) =>
      HeadPoints(crown: f(crown), chin: f(chin), eyeL: f(eyeL), eyeR: f(eyeR));

  /// Measures the head of [face] in a [width]×[height] photo. The top of
  /// the head comes from the person's [mask] where there is one (hair
  /// counts); otherwise it is estimated from the face's proportions.
  factory HeadPoints.measure(FoundFace face, int width, int height, {SubjectMask? mask}) {
    (double, double) px((double, double) p) => (p.$1 * width, p.$2 * height);
    final a = px(face.eyeA), b = px(face.eyeB);
    final (eyeL, eyeR) = a.$1 <= b.$1 ? (a, b) : (b, a);
    final mid = ((eyeL.$1 + eyeR.$1) / 2, (eyeL.$2 + eyeR.$2) / 2);
    final chinY = face.chinY * height;
    // The eyes sit about halfway between the top of the head and the chin.
    final estimated = mid.$2 - (chinY - mid.$2) * 1.05;
    var crownY = estimated;
    if (mask != null) {
      final fromMask = _maskTop(mask, face) * height;
      // Trust the mask if it is plausible: above the eyes, and not a raised
      // hand or a tall hat far above the head.
      final eyeToChin = chinY - mid.$2;
      // At the very top edge the head is cut off in the photo: the estimate
      // then tells how much is missing.
      if (fromMask > 1 && fromMask < mid.$2 - eyeToChin * 0.6 && fromMask > mid.$2 - eyeToChin * 2.2) {
        crownY = fromMask;
      }
    }
    // The centre line runs from between the eyes, square to the eye line.
    final tilt = math.atan2(eyeR.$2 - eyeL.$2, eyeR.$1 - eyeL.$1);
    (double, double) along(double y) => (mid.$1 - (y - mid.$2) * math.tan(tilt), y);
    return HeadPoints(crown: along(crownY), chin: along(chinY), eyeL: eyeL, eyeR: eyeR);
  }

  /// Normalised y of the top of the person over the middle of the face.
  static double _maskTop(SubjectMask mask, FoundFace face) {
    final x0 = ((face.left + face.width * 0.3) * mask.width).floor().clamp(0, mask.width - 1);
    final x1 = ((face.left + face.width * 0.7) * mask.width).ceil().clamp(x0 + 1, mask.width);
    final yEnd = ((face.top + face.height * 0.5) * mask.height).round().clamp(1, mask.height);
    final tops = <int>[];
    for (var x = x0; x < x1; x++) {
      for (var y = 0; y < yEnd; y++) {
        // Hair tips fade out in the mask; faint still counts as hair.
        if (mask.alpha[y * mask.width + x] > 40) {
          tops.add(y);
          break;
        }
      }
    }
    if (tops.isEmpty) return face.top;
    tops.sort();
    return tops[tops.length ~/ 2] / mask.height;
  }
}

/// Where a point of the upright photo ([width]×[height] pixels) lands after
/// [o] (turns, flip, straightening), exactly as [applyOrientation] moves
/// pixels; with the new size.
((double, double), (int, int)) orientPoint((double, double) p, int width, int height, PhotoOrientation o) {
  var (x, y) = p;
  var (w, h) = (width, height);
  switch (o.quarterTurns % 4) {
    case 1:
      (x, y) = (h - y, x);
      (w, h) = (h, w);
    case 2:
      (x, y) = (w - x, h - y);
    case 3:
      (x, y) = (y, w - x);
      (w, h) = (h, w);
  }
  if (o.flipHorizontal) x = w - x;
  if (o.fineRotation.abs() > 0.01) {
    final rad = o.fineRotation * math.pi / 180;
    final ca = math.cos(rad), sa = math.sin(rad);
    final nw = (w * ca).abs() + (h * sa).abs(), nh = (w * sa).abs() + (h * ca).abs();
    final u = x - w / 2, v = y - h / 2;
    (x, y) = (nw / 2 + ca * u - sa * v, nh / 2 + sa * u + ca * v);
    (w, h) = (nw.toInt(), nh.toInt());
  }
  return ((x, y), (w, h));
}

/// Head-size rule: the head (top of hair to chin) as a share of the
/// photo's height.
class HeadRule {
  const HeadRule(this.min, this.max);

  /// General guidance when a preset has no rule of its own.
  static const general = HeadRule(0.6, 0.75);

  final double min, max;
  double get target => (min + max) / 2;
}

/// The straightening and crop that make a passport-style photo: eyes
/// level, head centred, head height per [rule], a little space above the
/// hair. [quarterTurns] and [flip] are kept from the editor.
({PhotoOrientation orientation, NormRect crop}) examFraming({
  required HeadPoints head,
  required int width,
  required int height,
  required double aspect,
  HeadRule rule = HeadRule.general,
  int quarterTurns = 0,
  bool flip = false,
}) {
  // Turns and flip first, to measure the tilt as it will be seen.
  final turned = PhotoOrientation(quarterTurns: quarterTurns, flipHorizontal: flip);
  final h0 = _orientHead(head, width, height, turned);
  final tilt = h0.head.tiltDegrees;
  final fine = tilt.abs() >= 1 && tilt.abs() <= 15 ? -tilt : 0.0;
  final orientation = PhotoOrientation(quarterTurns: quarterTurns, flipHorizontal: flip, fineRotation: fine);
  final o = _orientHead(head, width, height, orientation);
  final (iw, ih) = o.size;

  final headH = o.head.chin.$2 - o.head.crown.$2;
  var cropH = headH / rule.target;
  var cropW = cropH * aspect;
  // A photo taken too close cannot give the space: use what there is.
  final fit = math.min(1.0, math.min(iw / cropW, ih / cropH));
  cropH *= fit;
  cropW *= fit;
  // About a third of the free height above the hair, the rest for shoulders.
  final top = o.head.crown.$2 - (cropH - headH) * 0.35;
  final left = o.head.eyeMid.$1 - cropW / 2;
  final crop = NormRect(left / iw, top / ih, cropW / iw, cropH / ih).clampToUnit();
  return (orientation: orientation, crop: crop);
}

({HeadPoints head, (int, int) size}) _orientHead(HeadPoints head, int width, int height, PhotoOrientation o) {
  late (int, int) size;
  final mapped = head.map((p) {
    final (q, s) = orientPoint(p, width, height, o);
    size = s;
    return q;
  });
  return (head: mapped, size: size);
}

enum CheckLevel { ok, warn, fail }

class ExamCheck {
  const ExamCheck(this.level, this.text);
  final CheckLevel level;
  final String text;
}

/// What an exam or passport photo is usually checked for, for the photo
/// as it is now set up in the editor.
List<ExamCheck> examChecklist({
  required FaceScan? scan,
  required HeadPoints? head,
  required int width,
  required int height,
  required PhotoOrientation orientation,
  required NormRect crop,
  required bool whiteBackground,
  required HeadRule rule,
  bool? withinSize,
  String? sizeMessage,
}) {
  final checks = <ExamCheck>[];
  if (scan == null || head == null) {
    checks.add(const ExamCheck(CheckLevel.fail, 'No face found. Use a clear, front-facing photo.'));
  } else {
    if (scan.faces.length > 1) {
      checks.add(ExamCheck(CheckLevel.warn, '${scan.faces.length} faces in the photo; the largest is used.'));
    } else {
      checks.add(const ExamCheck(CheckLevel.ok, 'One face found'));
    }
    final o = _orientHead(head, width, height, orientation);
    final (iw, ih) = o.size;
    final cropTop = crop.top * ih, cropH = crop.height * ih;
    final cropLeft = crop.left * iw, cropW = crop.width * iw;
    final share = (o.head.chin.$2 - o.head.crown.$2) / cropH;
    final pct = (share * 100).round();
    final range = '${(rule.min * 100).round()}–${(rule.max * 100).round()}%';
    if (o.head.crown.$2 < cropTop - cropH * 0.01) {
      checks.add(const ExamCheck(CheckLevel.fail, 'Top of the head is cut off'));
    } else if (o.head.chin.$2 > cropTop + cropH) {
      checks.add(const ExamCheck(CheckLevel.fail, 'Chin is cut off'));
    } else if (share < rule.min) {
      checks.add(ExamCheck(CheckLevel.warn, 'Head is small: $pct% of the height (needs $range)'));
    } else if (share > rule.max) {
      checks.add(ExamCheck(CheckLevel.warn, 'Head is large: $pct% of the height (needs $range)'));
    } else {
      checks.add(ExamCheck(CheckLevel.ok, 'Head size $pct% of the height ($range)'));
    }
    final centre = (o.head.eyeMid.$1 - cropLeft) / cropW;
    checks.add(
      (centre - 0.5).abs() <= 0.06
          ? const ExamCheck(CheckLevel.ok, 'Face centred')
          : ExamCheck(CheckLevel.warn, 'Face is off-centre (${centre < 0.5 ? 'left' : 'right'})'),
    );
    final tilt = o.head.tiltDegrees;
    checks.add(
      tilt.abs() <= 2.5
          ? const ExamCheck(CheckLevel.ok, 'Eyes level')
          : ExamCheck(CheckLevel.warn, 'Head is tilted ${tilt.abs().toStringAsFixed(0)}°'),
    );
  }
  checks.add(
    whiteBackground
        ? const ExamCheck(CheckLevel.ok, 'Plain background')
        : const ExamCheck(CheckLevel.warn, 'Background not replaced'),
  );
  if (withinSize != null) {
    checks.add(
      withinSize
          ? const ExamCheck(CheckLevel.ok, 'Size and file size within the limits')
          : ExamCheck(CheckLevel.fail, sizeMessage ?? 'File size outside the limits'),
    );
  }
  return checks;
}
