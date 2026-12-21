import 'package:flutter/foundation.dart';

import '../../../services/imaging/target_size_encoder.dart';
import 'image_preset.dart';

/// What the operator wants out: size, resolution, format and file-size
/// limits. Starts from a preset and can be adjusted for one job without
/// changing the preset.
@immutable
class OutputSettings {
  const OutputSettings({
    this.width,
    this.height,
    this.unit = SizeUnit.px,
    this.dpi = 300,
    this.format = OutputFormat.jpeg,
    this.quality = 90,
    this.maxKb,
    this.minKb,
    this.targetKb,
    this.allowDownscale = false,
    this.aspect,
  });

  factory OutputSettings.fromPreset(ImagePreset p) => OutputSettings(
    width: p.width,
    height: p.height,
    unit: p.unit,
    dpi: p.dpi,
    format: p.format,
    quality: p.jpegQuality,
    maxKb: p.maxKb,
    minKb: p.minKb,
    aspect: p.aspectRatio,
  );

  final double? width;
  final double? height;
  final SizeUnit unit;
  final int dpi;
  final OutputFormat format;
  final int quality;
  final double? maxKb;
  final double? minKb;
  final double? targetKb;
  final bool allowDownscale;

  /// Crop aspect (w/h); null = free crop.
  final double? aspect;

  int? get widthPx => width == null ? null : unit.toPixels(width!, dpi).round();
  int? get heightPx => height == null ? null : unit.toPixels(height!, dpi).round();

  /// Problems that make the settings unusable, for inline display.
  String? get validationError {
    if ((width != null && width! <= 0) || (height != null && height! <= 0)) return 'Size must be greater than 0';
    if ((widthPx ?? 1) > 12000 || (heightPx ?? 1) > 12000) return 'Size is too large (max 12000 px per side)';
    if (dpi < 50 || dpi > 1200) return 'DPI must be between 50 and 1200';
    if (minKb != null && maxKb != null && minKb! > maxKb!) return 'Minimum KB is larger than maximum KB';
    if (targetKb != null && maxKb != null && targetKb! > maxKb!) return 'Target KB is larger than maximum KB';
    return null;
  }

  EncodeSpec toEncodeSpec() => EncodeSpec(
    format: format,
    dpi: dpi,
    quality: quality,
    maxBytes: maxKb == null ? null : (maxKb! * 1024).floor(),
    minBytes: minKb == null ? null : (minKb! * 1024).ceil(),
    targetBytes: targetKb == null ? null : (targetKb! * 1024).floor(),
    allowDownscale: allowDownscale,
  );

  OutputSettings copyWith({
    ValueGetter<double?>? width,
    ValueGetter<double?>? height,
    SizeUnit? unit,
    int? dpi,
    OutputFormat? format,
    int? quality,
    ValueGetter<double?>? maxKb,
    ValueGetter<double?>? minKb,
    ValueGetter<double?>? targetKb,
    bool? allowDownscale,
    ValueGetter<double?>? aspect,
  }) => OutputSettings(
    width: width != null ? width() : this.width,
    height: height != null ? height() : this.height,
    unit: unit ?? this.unit,
    dpi: dpi ?? this.dpi,
    format: format ?? this.format,
    quality: quality ?? this.quality,
    maxKb: maxKb != null ? maxKb() : this.maxKb,
    minKb: minKb != null ? minKb() : this.minKb,
    targetKb: targetKb != null ? targetKb() : this.targetKb,
    allowDownscale: allowDownscale ?? this.allowDownscale,
    aspect: aspect != null ? aspect() : this.aspect,
  );

  /// Converts the size to another unit, keeping the pixel size.
  OutputSettings withUnit(SizeUnit next) {
    double? convert(double? v) {
      if (v == null) return null;
      final px = unit.toPixels(v, dpi);
      final out = px / next.toPixels(1, dpi);
      return double.parse(out.toStringAsFixed(next == SizeUnit.px ? 0 : 2));
    }

    return copyWith(width: () => convert(width), height: () => convert(height), unit: next);
  }

  /// One-line summary, e.g. "3.5 × 4.5 cm · 300 DPI · JPEG · 20–50 KB".
  String get summary => describeOutput(width, height, unit, dpi, format, minKb, maxKb);
}

String describeOutput(
  double? width,
  double? height,
  SizeUnit unit,
  int dpi,
  OutputFormat format,
  double? minKb,
  double? maxKb,
) {
  String n(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';
  final size = width != null && height != null ? '${n(width)} × ${n(height)} ${unit.label}' : 'Original size';
  final kb = switch ((minKb, maxKb)) {
    (final a?, final b?) => '${n(a)}–${n(b)} KB',
    (null, final b?) => '≤ ${n(b)} KB',
    (final a?, null) => '≥ ${n(a)} KB',
    _ => null,
  };
  return [size, '$dpi DPI', format.label, ?kb].join(' · ');
}

extension ImagePresetSummary on ImagePreset {
  String get summary =>
      placeholder ? 'Not configured yet' : describeOutput(width, height, unit, dpi, format, minKb, maxKb);
}

extension PresetFromOutput on ImagePreset {
  /// True when [o] (and [background]) differ from this preset's requirements.
  bool differsFrom(OutputSettings o, {int? background}) {
    final mine = OutputSettings.fromPreset(this);
    return mine.width != o.width ||
        mine.height != o.height ||
        mine.unit != o.unit ||
        mine.dpi != o.dpi ||
        mine.format != o.format ||
        mine.quality != o.quality ||
        mine.maxKb != o.maxKb ||
        mine.minKb != o.minKb ||
        (background != null && background != backgroundColor);
  }

  /// This preset with the operator's adjusted values.
  ///
  /// The old verification no longer applies to changed values, so it is
  /// cleared: the preset shows "Unverified" until someone re-checks it.
  ImagePreset withOutput(OutputSettings o, {int? background}) {
    final changed = differsFrom(o, background: background);
    final aspectFromSize = o.width != null && o.height != null;
    return copyWith(
      width: o.width,
      height: o.height,
      unit: o.unit,
      dpi: o.dpi,
      format: o.format,
      jpegQuality: o.quality,
      maxKb: o.maxKb,
      minKb: o.minKb,
      aspectWidth: aspectFromSize ? null : aspectWidth,
      aspectHeight: aspectFromSize ? null : aspectHeight,
      backgroundColor: background ?? backgroundColor,
      placeholder: placeholder && o.width == null && o.maxKb == null && o.minKb == null,
      lastVerified: changed ? null : lastVerified,
      verifiedBy: changed ? null : verifiedBy,
    );
  }
}
