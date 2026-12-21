import 'package:freezed_annotation/freezed_annotation.dart';

part 'print_calibration.freezed.dart';
part 'print_calibration.g.dart';

enum CalibrationMedia { a4, pvc }

/// Corrections for one printer and medium.
///
/// Printers shift and scale output slightly. We pre-compensate every
/// position: x' = x·sx + ox (likewise y). The back of a double-sided job
/// usually lands differently, so it has its own offsets.
@freezed
abstract class PrintCalibration with _$PrintCalibration {
  const PrintCalibration._();

  const factory PrintCalibration({
    /// Printer name, or null for "any printer".
    String? printerName,
    @Default(CalibrationMedia.a4) CalibrationMedia media,
    @Default(100) double scaleXPercent,
    @Default(100) double scaleYPercent,
    @Default(0) double offsetXMm,
    @Default(0) double offsetYMm,
    @Default(0) double backOffsetXMm,
    @Default(0) double backOffsetYMm,
    DateTime? updatedAt,
  }) = _PrintCalibration;

  factory PrintCalibration.fromJson(Map<String, dynamic> json) => _$PrintCalibrationFromJson(json);

  static String keyFor(String? printerName, CalibrationMedia media) => '${media.name}:${printerName ?? '*'}';
  String get key => keyFor(printerName, media);

  bool get isIdentity =>
      scaleXPercent == 100 &&
      scaleYPercent == 100 &&
      offsetXMm == 0 &&
      offsetYMm == 0 &&
      backOffsetXMm == 0 &&
      backOffsetYMm == 0;

  /// Applies the correction to a rectangle in mm.
  ({double x, double y, double w, double h}) apply(double x, double y, double w, double h, {bool back = false}) {
    final sx = scaleXPercent / 100, sy = scaleYPercent / 100;
    return (
      x: x * sx + (back ? backOffsetXMm : offsetXMm),
      y: y * sy + (back ? backOffsetYMm : offsetYMm),
      w: w * sx,
      h: h * sy,
    );
  }
}

/// What the operator measured on a printed calibration page, in mm.
class CalibrationMeasurement {
  const CalibrationMeasurement({
    required this.expectedLength,
    required this.measuredHorizontal,
    required this.measuredVertical,
    required this.expectedLeft,
    required this.expectedTop,
    required this.measuredLeft,
    required this.measuredTop,
    this.measuredBackLeft,
    this.measuredBackTop,
  });

  /// Length of the printed rulers as drawn (e.g. 100 mm).
  final double expectedLength;
  final double measuredHorizontal;
  final double measuredVertical;

  /// Where the reference cross is drawn, from the paper's left/top edge.
  final double expectedLeft;
  final double expectedTop;
  final double measuredLeft;
  final double measuredTop;
  final double? measuredBackLeft;
  final double? measuredBackTop;
}

/// Derives corrections from measurements.
///
/// The printer maps a requested position p to s·p + shift, where
/// s = measured / expected ruler length and shift = measuredPos − s·expectedPos.
/// To land at p we request p' with s·p' + shift = p, i.e.
/// p' = p·(1/s) + (−shift/s). So the scale factor is 1/s and the offset is
/// expectedPos − measuredPos/s.
PrintCalibration calibrationFrom(
  CalibrationMeasurement m, {
  required String? printerName,
  required CalibrationMedia media,
  DateTime? now,
}) {
  final sx = m.measuredHorizontal / m.expectedLength;
  final sy = m.measuredVertical / m.expectedLength;
  double offset(double expected, double measured, double s) => expected - measured / s;
  return PrintCalibration(
    printerName: printerName,
    media: media,
    scaleXPercent: 100 / sx,
    scaleYPercent: 100 / sy,
    offsetXMm: offset(m.expectedLeft, m.measuredLeft, sx),
    offsetYMm: offset(m.expectedTop, m.measuredTop, sy),
    backOffsetXMm: m.measuredBackLeft == null ? 0 : offset(m.expectedLeft, m.measuredBackLeft!, sx),
    backOffsetYMm: m.measuredBackTop == null ? 0 : offset(m.expectedTop, m.measuredBackTop!, sy),
    updatedAt: now ?? DateTime.now(),
  );
}
