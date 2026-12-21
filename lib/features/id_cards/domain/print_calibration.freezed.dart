// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'print_calibration.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PrintCalibration {

/// Printer name, or null for "any printer".
 String? get printerName; CalibrationMedia get media; double get scaleXPercent; double get scaleYPercent; double get offsetXMm; double get offsetYMm; double get backOffsetXMm; double get backOffsetYMm; DateTime? get updatedAt;
/// Create a copy of PrintCalibration
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrintCalibrationCopyWith<PrintCalibration> get copyWith => _$PrintCalibrationCopyWithImpl<PrintCalibration>(this as PrintCalibration, _$identity);

  /// Serializes this PrintCalibration to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PrintCalibration;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintCalibration&&(identical(other.printerName, _this.printerName) || other.printerName == _this.printerName)&&(identical(other.media, _this.media) || other.media == _this.media)&&(identical(other.scaleXPercent, _this.scaleXPercent) || other.scaleXPercent == _this.scaleXPercent)&&(identical(other.scaleYPercent, _this.scaleYPercent) || other.scaleYPercent == _this.scaleYPercent)&&(identical(other.offsetXMm, _this.offsetXMm) || other.offsetXMm == _this.offsetXMm)&&(identical(other.offsetYMm, _this.offsetYMm) || other.offsetYMm == _this.offsetYMm)&&(identical(other.backOffsetXMm, _this.backOffsetXMm) || other.backOffsetXMm == _this.backOffsetXMm)&&(identical(other.backOffsetYMm, _this.backOffsetYMm) || other.backOffsetYMm == _this.backOffsetYMm)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PrintCalibration;
  return Object.hash(runtimeType,_this.printerName,_this.media,_this.scaleXPercent,_this.scaleYPercent,_this.offsetXMm,_this.offsetYMm,_this.backOffsetXMm,_this.backOffsetYMm,_this.updatedAt);
}

@override
String toString() {
  final _this = this as PrintCalibration;
  return 'PrintCalibration(printerName: ${_this.printerName}, media: ${_this.media}, scaleXPercent: ${_this.scaleXPercent}, scaleYPercent: ${_this.scaleYPercent}, offsetXMm: ${_this.offsetXMm}, offsetYMm: ${_this.offsetYMm}, backOffsetXMm: ${_this.backOffsetXMm}, backOffsetYMm: ${_this.backOffsetYMm}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $PrintCalibrationCopyWith<$Res>  {
  factory $PrintCalibrationCopyWith(PrintCalibration value, $Res Function(PrintCalibration) _then) = _$PrintCalibrationCopyWithImpl;
@useResult
$Res call({
 String? printerName, CalibrationMedia media, double scaleXPercent, double scaleYPercent, double offsetXMm, double offsetYMm, double backOffsetXMm, double backOffsetYMm, DateTime? updatedAt
});




}
/// @nodoc
class _$PrintCalibrationCopyWithImpl<$Res>
    implements $PrintCalibrationCopyWith<$Res> {
  _$PrintCalibrationCopyWithImpl(this._self, this._then);

  final PrintCalibration _self;
  final $Res Function(PrintCalibration) _then;

/// Create a copy of PrintCalibration
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? printerName = freezed,Object? media = null,Object? scaleXPercent = null,Object? scaleYPercent = null,Object? offsetXMm = null,Object? offsetYMm = null,Object? backOffsetXMm = null,Object? backOffsetYMm = null,Object? updatedAt = freezed,}) {
  return _then(PrintCalibration(
printerName: freezed == printerName ? _self.printerName : printerName // ignore: cast_nullable_to_non_nullable
as String?,media: null == media ? _self.media : media // ignore: cast_nullable_to_non_nullable
as CalibrationMedia,scaleXPercent: null == scaleXPercent ? _self.scaleXPercent : scaleXPercent // ignore: cast_nullable_to_non_nullable
as double,scaleYPercent: null == scaleYPercent ? _self.scaleYPercent : scaleYPercent // ignore: cast_nullable_to_non_nullable
as double,offsetXMm: null == offsetXMm ? _self.offsetXMm : offsetXMm // ignore: cast_nullable_to_non_nullable
as double,offsetYMm: null == offsetYMm ? _self.offsetYMm : offsetYMm // ignore: cast_nullable_to_non_nullable
as double,backOffsetXMm: null == backOffsetXMm ? _self.backOffsetXMm : backOffsetXMm // ignore: cast_nullable_to_non_nullable
as double,backOffsetYMm: null == backOffsetYMm ? _self.backOffsetYMm : backOffsetYMm // ignore: cast_nullable_to_non_nullable
as double,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PrintCalibration].
extension PrintCalibrationPatterns on PrintCalibration {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrintCalibration value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrintCalibration() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrintCalibration value)  $default,){
final _that = this;
switch (_that) {
case _PrintCalibration():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrintCalibration value)?  $default,){
final _that = this;
switch (_that) {
case _PrintCalibration() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? printerName,  CalibrationMedia media,  double scaleXPercent,  double scaleYPercent,  double offsetXMm,  double offsetYMm,  double backOffsetXMm,  double backOffsetYMm,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrintCalibration() when $default != null:
return $default(_that.printerName,_that.media,_that.scaleXPercent,_that.scaleYPercent,_that.offsetXMm,_that.offsetYMm,_that.backOffsetXMm,_that.backOffsetYMm,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? printerName,  CalibrationMedia media,  double scaleXPercent,  double scaleYPercent,  double offsetXMm,  double offsetYMm,  double backOffsetXMm,  double backOffsetYMm,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _PrintCalibration():
return $default(_that.printerName,_that.media,_that.scaleXPercent,_that.scaleYPercent,_that.offsetXMm,_that.offsetYMm,_that.backOffsetXMm,_that.backOffsetYMm,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? printerName,  CalibrationMedia media,  double scaleXPercent,  double scaleYPercent,  double offsetXMm,  double offsetYMm,  double backOffsetXMm,  double backOffsetYMm,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PrintCalibration() when $default != null:
return $default(_that.printerName,_that.media,_that.scaleXPercent,_that.scaleYPercent,_that.offsetXMm,_that.offsetYMm,_that.backOffsetXMm,_that.backOffsetYMm,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PrintCalibration extends PrintCalibration {
  const _PrintCalibration({this.printerName, this.media = CalibrationMedia.a4, this.scaleXPercent = 100, this.scaleYPercent = 100, this.offsetXMm = 0, this.offsetYMm = 0, this.backOffsetXMm = 0, this.backOffsetYMm = 0, this.updatedAt}): super._();
  factory _PrintCalibration.fromJson(Map<String, dynamic> json) => _$PrintCalibrationFromJson(json);

/// Printer name, or null for "any printer".
@override final  String? printerName;
@override@JsonKey() final  CalibrationMedia media;
@override@JsonKey() final  double scaleXPercent;
@override@JsonKey() final  double scaleYPercent;
@override@JsonKey() final  double offsetXMm;
@override@JsonKey() final  double offsetYMm;
@override@JsonKey() final  double backOffsetXMm;
@override@JsonKey() final  double backOffsetYMm;
@override final  DateTime? updatedAt;

/// Create a copy of PrintCalibration
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrintCalibrationCopyWith<_PrintCalibration> get copyWith => __$PrintCalibrationCopyWithImpl<_PrintCalibration>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PrintCalibrationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrintCalibration&&(identical(other.printerName, printerName) || other.printerName == printerName)&&(identical(other.media, media) || other.media == media)&&(identical(other.scaleXPercent, scaleXPercent) || other.scaleXPercent == scaleXPercent)&&(identical(other.scaleYPercent, scaleYPercent) || other.scaleYPercent == scaleYPercent)&&(identical(other.offsetXMm, offsetXMm) || other.offsetXMm == offsetXMm)&&(identical(other.offsetYMm, offsetYMm) || other.offsetYMm == offsetYMm)&&(identical(other.backOffsetXMm, backOffsetXMm) || other.backOffsetXMm == backOffsetXMm)&&(identical(other.backOffsetYMm, backOffsetYMm) || other.backOffsetYMm == backOffsetYMm)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,printerName,media,scaleXPercent,scaleYPercent,offsetXMm,offsetYMm,backOffsetXMm,backOffsetYMm,updatedAt);
}

@override
String toString() {
    return 'PrintCalibration(printerName: $printerName, media: $media, scaleXPercent: $scaleXPercent, scaleYPercent: $scaleYPercent, offsetXMm: $offsetXMm, offsetYMm: $offsetYMm, backOffsetXMm: $backOffsetXMm, backOffsetYMm: $backOffsetYMm, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PrintCalibrationCopyWith<$Res> implements $PrintCalibrationCopyWith<$Res> {
  factory _$PrintCalibrationCopyWith(_PrintCalibration value, $Res Function(_PrintCalibration) _then) = __$PrintCalibrationCopyWithImpl;
@override @useResult
$Res call({
 String? printerName, CalibrationMedia media, double scaleXPercent, double scaleYPercent, double offsetXMm, double offsetYMm, double backOffsetXMm, double backOffsetYMm, DateTime? updatedAt
});




}
/// @nodoc
class __$PrintCalibrationCopyWithImpl<$Res>
    implements _$PrintCalibrationCopyWith<$Res> {
  __$PrintCalibrationCopyWithImpl(this._self, this._then);

  final _PrintCalibration _self;
  final $Res Function(_PrintCalibration) _then;

/// Create a copy of PrintCalibration
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? printerName = freezed,Object? media = null,Object? scaleXPercent = null,Object? scaleYPercent = null,Object? offsetXMm = null,Object? offsetYMm = null,Object? backOffsetXMm = null,Object? backOffsetYMm = null,Object? updatedAt = freezed,}) {
  return _then(_PrintCalibration(
printerName: freezed == printerName ? _self.printerName : printerName // ignore: cast_nullable_to_non_nullable
as String?,media: null == media ? _self.media : media // ignore: cast_nullable_to_non_nullable
as CalibrationMedia,scaleXPercent: null == scaleXPercent ? _self.scaleXPercent : scaleXPercent // ignore: cast_nullable_to_non_nullable
as double,scaleYPercent: null == scaleYPercent ? _self.scaleYPercent : scaleYPercent // ignore: cast_nullable_to_non_nullable
as double,offsetXMm: null == offsetXMm ? _self.offsetXMm : offsetXMm // ignore: cast_nullable_to_non_nullable
as double,offsetYMm: null == offsetYMm ? _self.offsetYMm : offsetYMm // ignore: cast_nullable_to_non_nullable
as double,backOffsetXMm: null == backOffsetXMm ? _self.backOffsetXMm : backOffsetXMm // ignore: cast_nullable_to_non_nullable
as double,backOffsetYMm: null == backOffsetYMm ? _self.backOffsetYMm : backOffsetYMm // ignore: cast_nullable_to_non_nullable
as double,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
