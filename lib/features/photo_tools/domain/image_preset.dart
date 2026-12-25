import 'package:freezed_annotation/freezed_annotation.dart';

part 'image_preset.freezed.dart';
part 'image_preset.g.dart';

enum PresetKind { photo, signature, document, thumbImpression }

enum SizeUnit {
  px('px'),
  mm('mm'),
  cm('cm'),
  inch('in');

  const SizeUnit(this.label);
  final String label;

  /// Converts a length in this unit to pixels at [dpi].
  double toPixels(double value, int dpi) => switch (this) {
    SizeUnit.px => value,
    SizeUnit.mm => value / 25.4 * dpi,
    SizeUnit.cm => value / 2.54 * dpi,
    SizeUnit.inch => value * dpi,
  };

  /// Converts pixels at [dpi] to millimetres (for print layout).
  static double pixelsToMm(double px, int dpi) => px / dpi * 25.4;
}

enum OutputFormat {
  jpeg('JPEG', 'jpg', 'image/jpeg'),
  png('PNG', 'png', 'image/png');

  const OutputFormat(this.label, this.extension, this.mimeType);
  final String label;
  final String extension;
  final String mimeType;
}

/// Where the crop window sits when it is placed automatically.
enum CropPosition {
  center('Centre'),
  top('Top'),
  bottom('Bottom'),

  /// Uses the face detector when one is installed; otherwise places the crop
  /// in the upper part of the image, which suits most head-and-shoulders photos.
  face('Face-centred');

  const CropPosition(this.label);
  final String label;
}

/// Upload requirements for one portal document type.
///
/// Portal rules change often, so presets are data, not code: administrators
/// edit them, record where the values came from ([source]) and when they
/// were last checked ([lastVerified]). Built-in presets ship unverified.
@freezed
abstract class ImagePreset with _$ImagePreset {
  const ImagePreset._();

  const factory ImagePreset({
    required String id,
    required String portal,
    required String name,
    @Default(PresetKind.photo) PresetKind kind,

    /// Output size in [unit]; null keeps the cropped size.
    double? width,
    double? height,
    @Default(SizeUnit.px) SizeUnit unit,
    @Default(300) int dpi,

    /// Crop aspect ratio (width : height). Defaults to width / height.
    double? aspectWidth,
    double? aspectHeight,
    @Default(OutputFormat.jpeg) OutputFormat format,
    double? maxKb,
    double? minKb,
    @Default(90) int jpegQuality,

    /// ARGB background applied when the background is replaced; null keeps it.
    int? backgroundColor,
    @Default(CropPosition.center) CropPosition cropPosition,

    /// Photos: the head (top of the hair to the chin) as a percentage of the
    /// photo's height, for "Make exam-ready" and its checklist.
    double? headMinPercent,
    double? headMaxPercent,

    /// URL or description of where these values came from.
    String? source,
    DateTime? lastVerified,
    String? verifiedBy,
    String? notes,
    @Default(false) bool builtIn,
    @Default(false) bool placeholder,
  }) = _ImagePreset;

  factory ImagePreset.fromJson(Map<String, dynamic> json) => _$ImagePresetFromJson(json);

  String get displayName => '$portal — $name';

  bool get isVerified => lastVerified != null;

  /// Verified more than [maxAge] ago: worth re-checking.
  bool isStale(DateTime now, {Duration maxAge = const Duration(days: 180)}) =>
      lastVerified != null && now.difference(lastVerified!) > maxAge;

  int? get widthPx => width == null ? null : unit.toPixels(width!, dpi).round();
  int? get heightPx => height == null ? null : unit.toPixels(height!, dpi).round();

  /// Crop aspect (w/h), or null for free cropping.
  double? get aspectRatio {
    if (aspectWidth != null && aspectHeight != null && aspectHeight! > 0) return aspectWidth! / aspectHeight!;
    if (width != null && height != null && height! > 0) return width! / height!;
    return null;
  }

  /// Physical size in mm at [dpi], for photo sheets.
  (double, double)? get sizeMm {
    final w = widthPx, h = heightPx;
    if (w == null || h == null) return null;
    return (SizeUnit.pixelsToMm(w.toDouble(), dpi), SizeUnit.pixelsToMm(h.toDouble(), dpi));
  }
}
