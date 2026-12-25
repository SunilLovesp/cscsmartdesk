import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../core/errors/app_exception.dart';
import '../../features/photo_tools/domain/image_preset.dart';
import 'background_remover.dart';
import 'crop_math.dart';
import 'target_size_encoder.dart';

/// Geometric edits. Crop coordinates refer to the image *after* these.
class PhotoOrientation {
  const PhotoOrientation({this.quarterTurns = 0, this.flipHorizontal = false, this.fineRotation = 0});

  static const none = PhotoOrientation();

  /// Clockwise 90° turns (0–3).
  final int quarterTurns;
  final bool flipHorizontal;

  /// Extra rotation in degrees (−45…45) to straighten a tilted photo.
  final double fineRotation;

  PhotoOrientation copyWith({int? quarterTurns, bool? flipHorizontal, double? fineRotation}) => PhotoOrientation(
    quarterTurns: (quarterTurns ?? this.quarterTurns) % 4,
    flipHorizontal: flipHorizontal ?? this.flipHorizontal,
    fineRotation: fineRotation ?? this.fineRotation,
  );
}

/// Every edit applied to a photo, in pipeline order.
class PhotoEdits {
  const PhotoEdits({
    this.orientation = PhotoOrientation.none,
    this.crop = NormRect.full,
    this.targetWidth,
    this.targetHeight,
    this.brightness = 0,
    this.contrast = 0,
    this.replaceBackground = false,
    this.backgroundRemoverId = 'plain',
    this.backgroundTolerance = 0.18,
    this.backgroundColor = 0xFFFFFFFF,
    this.subjectMask,
  });

  final PhotoOrientation orientation;
  final NormRect crop;
  final int? targetWidth;
  final int? targetHeight;

  /// −1…1; 0 leaves the image unchanged.
  final double brightness;
  final double contrast;

  final bool replaceBackground;
  final String backgroundRemoverId;
  final double backgroundTolerance;

  /// ARGB. Fills the replaced background and any transparent areas. JPEG
  /// has no transparency, so alpha is ignored there.
  final int backgroundColor;

  /// For the AI remover: where the subject is, found beforehand (see
  /// [SubjectMask]).
  final SubjectMask? subjectMask;

  PhotoEdits withSubjectMask(SubjectMask? mask) => PhotoEdits(
    orientation: orientation,
    crop: crop,
    targetWidth: targetWidth,
    targetHeight: targetHeight,
    brightness: brightness,
    contrast: contrast,
    replaceBackground: replaceBackground,
    backgroundRemoverId: backgroundRemoverId,
    backgroundTolerance: backgroundTolerance,
    backgroundColor: backgroundColor,
    subjectMask: mask,
  );

  bool get usesSubjectMask => replaceBackground && backgroundRemoverId == AiBackgroundRemover.kId;
}

class PhotoJob {
  const PhotoJob({required this.source, required this.edits, required this.encode});
  final Uint8List source;
  final PhotoEdits edits;
  final EncodeSpec encode;
}

class PhotoResult {
  const PhotoResult({
    required this.originalBytes,
    required this.originalWidth,
    required this.originalHeight,
    required this.encoded,
  });

  final int originalBytes;
  final int originalWidth;
  final int originalHeight;
  final EncodeResult encoded;

  /// Size reduction as a percentage of the original (negative if larger).
  double get compressionPercent => originalBytes == 0 ? 0 : (1 - encoded.bytes.length / originalBytes) * 100;
}

/// Decodes and applies EXIF orientation. Strips metadata (camera details,
/// GPS location) so it never ends up in files uploaded for customers.
img.Image decodeOriented(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const AppException('This file is not a supported image (use JPG, PNG, BMP, GIF, WebP or TIFF).');
  }
  final oriented = img.bakeOrientation(decoded);
  oriented.exif = img.ExifData();
  oriented.iccProfile = null;
  return oriented;
}

img.Image applyOrientation(img.Image image, PhotoOrientation o) {
  var out = image;
  if (o.quarterTurns != 0) out = img.copyRotate(out, angle: 90 * o.quarterTurns);
  if (o.flipHorizontal) out = img.flipHorizontal(out.clone());
  if (o.fineRotation.abs() > 0.01) {
    // Rotate with transparent corners; they are filled with the background
    // colour when flattened, rather than showing black wedges.
    out = img.copyRotate(out.convert(numChannels: 4), angle: o.fineRotation, interpolation: img.Interpolation.cubic);
  }
  return out;
}

/// Runs the full pipeline synchronously (call from a background isolate):
/// orient → crop → resize → background → adjust → flatten → encode.
PhotoResult processPhotoSync(PhotoJob job) {
  final source = decodeOriented(job.source);
  final e = job.edits;
  var image = source;
  // The mask matches the upright photo, so it goes on before any turning,
  // straightening or cropping and follows every step after.
  if (e.usesSubjectMask) {
    final mask = e.subjectMask;
    if (mask == null) throw const AppException('The person in the photo has not been found yet.');
    image = applySubjectMask(image, mask);
  }
  image = applyOrientation(image, e.orientation);

  final c = e.crop.clampToUnit();
  final cx = (c.left * image.width).round(), cy = (c.top * image.height).round();
  final cw = (c.width * image.width).round().clamp(1, image.width - cx);
  final ch = (c.height * image.height).round().clamp(1, image.height - cy);
  if (cx != 0 || cy != 0 || cw != image.width || ch != image.height) {
    image = img.copyCrop(image, x: cx, y: cy, width: cw, height: ch);
  }

  final (ow, oh) = outputSize(image.width, image.height, e.targetWidth, e.targetHeight);
  if (ow != image.width || oh != image.height) {
    final shrinking = ow < image.width;
    image = img.copyResize(
      image,
      width: ow,
      height: oh,
      interpolation: shrinking ? img.Interpolation.average : img.Interpolation.cubic,
    );
  }

  if (e.replaceBackground) {
    image = backgroundRemoverById(e.backgroundRemoverId).removeBackground(image, tolerance: e.backgroundTolerance);
  }

  if (e.brightness != 0 || e.contrast != 0) {
    image = img.adjustColor(image, brightness: 1 + e.brightness, contrast: 1 + e.contrast);
  }

  image = flatten(
    image,
    e.backgroundColor,
    keepTransparency: job.encode.format == OutputFormat.png && (e.backgroundColor >> 24) == 0,
  );

  return PhotoResult(
    originalBytes: job.source.length,
    originalWidth: source.width,
    originalHeight: source.height,
    encoded: encodeWithinLimits(image, job.encode),
  );
}

/// Composites [image] over a solid [argb] background (unless keeping alpha).
img.Image flatten(img.Image image, int argb, {bool keepTransparency = false}) {
  if (!image.hasAlpha || keepTransparency) return image;
  final bg = img.Image(width: image.width, height: image.height, numChannels: 3)
    ..clear(img.ColorRgb8((argb >> 16) & 0xFF, (argb >> 8) & 0xFF, argb & 0xFF));
  return img.compositeImage(bg, image);
}

Future<PhotoResult> processPhoto(PhotoJob job) => Isolate.run(() => processPhotoSync(job));

/// A downscaled, oriented PNG for on-screen editing, plus the full-size
/// oriented dimensions (crop coordinates are relative, so they carry over).
class EditPreview {
  const EditPreview(this.png, this.fullWidth, this.fullHeight, this.fileBytes);
  final Uint8List png;
  final int fullWidth;
  final int fullHeight;
  final int fileBytes;
}

Future<EditPreview> buildEditPreview(Uint8List source, PhotoOrientation o, {int maxSide = 1600}) => Isolate.run(() {
  var image = decodeOriented(source);
  final scale = maxSide / (image.width > image.height ? image.width : image.height);
  final small = scale < 1
      ? img.copyResize(
          image,
          width: (image.width * scale).round(),
          height: (image.height * scale).round(),
          interpolation: img.Interpolation.average,
        )
      : image;
  final oriented = applyOrientation(small, o);
  // Full-size dims after orientation, from the small image's aspect.
  final fullW = o.fineRotation.abs() > 0.01
      ? (oriented.width / (scale < 1 ? scale : 1)).round()
      : (o.quarterTurns.isOdd ? image.height : image.width);
  final fullH = o.fineRotation.abs() > 0.01
      ? (oriented.height / (scale < 1 ? scale : 1)).round()
      : (o.quarterTurns.isOdd ? image.width : image.height);
  image = oriented;
  return EditPreview(img.encodePng(image, level: 1), fullW, fullH, source.length);
});

/// Batch helper: crops automatically to [aspect] at [position], then runs
/// the pipeline with [edits] (whose crop is ignored).
Future<PhotoResult> processAutoCropped({
  required Uint8List source,
  required PhotoEdits edits,
  required EncodeSpec encode,
  double? aspect,
  CropPosition position = CropPosition.center,
}) => Isolate.run(() {
  final oriented = applyOrientation(decodeOriented(source), edits.orientation);
  final crop = autoCrop(imageW: oriented.width, imageH: oriented.height, aspect: aspect, position: position);
  return processPhotoSync(
    PhotoJob(
      source: source,
      encode: encode,
      edits: PhotoEdits(
        orientation: edits.orientation,
        crop: crop,
        targetWidth: edits.targetWidth,
        targetHeight: edits.targetHeight,
        brightness: edits.brightness,
        contrast: edits.contrast,
        replaceBackground: edits.replaceBackground,
        backgroundRemoverId: edits.backgroundRemoverId,
        backgroundTolerance: edits.backgroundTolerance,
        backgroundColor: edits.backgroundColor,
        subjectMask: edits.subjectMask,
      ),
    ),
  );
});

/// The photo with every edit applied (orientation, crop, background,
/// brightness/contrast) at full resolution, as lossless PNG. Used to hand an
/// edited photo to other tools without compressing it twice.
Future<PhotoResult> renderEdited(Uint8List source, PhotoEdits edits, {int dpi = 300}) => processPhoto(
  PhotoJob(
    source: source,
    edits: PhotoEdits(
      orientation: edits.orientation,
      crop: edits.crop,
      brightness: edits.brightness,
      contrast: edits.contrast,
      replaceBackground: edits.replaceBackground,
      backgroundRemoverId: edits.backgroundRemoverId,
      backgroundTolerance: edits.backgroundTolerance,
      backgroundColor: edits.backgroundColor,
      subjectMask: edits.subjectMask,
    ),
    encode: EncodeSpec(format: OutputFormat.png, dpi: dpi, pngLevel: 1),
  ),
);
