// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'image_preset.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ImagePreset {

 String get id; String get portal; String get name; PresetKind get kind;/// Output size in [unit]; null keeps the cropped size.
 double? get width; double? get height; SizeUnit get unit; int get dpi;/// Crop aspect ratio (width : height). Defaults to width / height.
 double? get aspectWidth; double? get aspectHeight; OutputFormat get format; double? get maxKb; double? get minKb; int get jpegQuality;/// ARGB background applied when the background is replaced; null keeps it.
 int? get backgroundColor; CropPosition get cropPosition;/// Photos: the head (top of the hair to the chin) as a percentage of the
/// photo's height, for "Make exam-ready" and its checklist.
 double? get headMinPercent; double? get headMaxPercent;/// URL or description of where these values came from.
 String? get source; DateTime? get lastVerified; String? get verifiedBy; String? get notes; bool get builtIn; bool get placeholder;
/// Create a copy of ImagePreset
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImagePresetCopyWith<ImagePreset> get copyWith => _$ImagePresetCopyWithImpl<ImagePreset>(this as ImagePreset, _$identity);

  /// Serializes this ImagePreset to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ImagePreset;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImagePreset&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.portal, _this.portal) || other.portal == _this.portal)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.dpi, _this.dpi) || other.dpi == _this.dpi)&&(identical(other.aspectWidth, _this.aspectWidth) || other.aspectWidth == _this.aspectWidth)&&(identical(other.aspectHeight, _this.aspectHeight) || other.aspectHeight == _this.aspectHeight)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.maxKb, _this.maxKb) || other.maxKb == _this.maxKb)&&(identical(other.minKb, _this.minKb) || other.minKb == _this.minKb)&&(identical(other.jpegQuality, _this.jpegQuality) || other.jpegQuality == _this.jpegQuality)&&(identical(other.backgroundColor, _this.backgroundColor) || other.backgroundColor == _this.backgroundColor)&&(identical(other.cropPosition, _this.cropPosition) || other.cropPosition == _this.cropPosition)&&(identical(other.headMinPercent, _this.headMinPercent) || other.headMinPercent == _this.headMinPercent)&&(identical(other.headMaxPercent, _this.headMaxPercent) || other.headMaxPercent == _this.headMaxPercent)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.lastVerified, _this.lastVerified) || other.lastVerified == _this.lastVerified)&&(identical(other.verifiedBy, _this.verifiedBy) || other.verifiedBy == _this.verifiedBy)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.builtIn, _this.builtIn) || other.builtIn == _this.builtIn)&&(identical(other.placeholder, _this.placeholder) || other.placeholder == _this.placeholder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ImagePreset;
  return Object.hashAll([runtimeType,_this.id,_this.portal,_this.name,_this.kind,_this.width,_this.height,_this.unit,_this.dpi,_this.aspectWidth,_this.aspectHeight,_this.format,_this.maxKb,_this.minKb,_this.jpegQuality,_this.backgroundColor,_this.cropPosition,_this.headMinPercent,_this.headMaxPercent,_this.source,_this.lastVerified,_this.verifiedBy,_this.notes,_this.builtIn,_this.placeholder]);
}

@override
String toString() {
  final _this = this as ImagePreset;
  return 'ImagePreset(id: ${_this.id}, portal: ${_this.portal}, name: ${_this.name}, kind: ${_this.kind}, width: ${_this.width}, height: ${_this.height}, unit: ${_this.unit}, dpi: ${_this.dpi}, aspectWidth: ${_this.aspectWidth}, aspectHeight: ${_this.aspectHeight}, format: ${_this.format}, maxKb: ${_this.maxKb}, minKb: ${_this.minKb}, jpegQuality: ${_this.jpegQuality}, backgroundColor: ${_this.backgroundColor}, cropPosition: ${_this.cropPosition}, headMinPercent: ${_this.headMinPercent}, headMaxPercent: ${_this.headMaxPercent}, source: ${_this.source}, lastVerified: ${_this.lastVerified}, verifiedBy: ${_this.verifiedBy}, notes: ${_this.notes}, builtIn: ${_this.builtIn}, placeholder: ${_this.placeholder})';
}


}

/// @nodoc
abstract mixin class $ImagePresetCopyWith<$Res>  {
  factory $ImagePresetCopyWith(ImagePreset value, $Res Function(ImagePreset) _then) = _$ImagePresetCopyWithImpl;
@useResult
$Res call({
 String id, String portal, String name, PresetKind kind, double? width, double? height, SizeUnit unit, int dpi, double? aspectWidth, double? aspectHeight, OutputFormat format, double? maxKb, double? minKb, int jpegQuality, int? backgroundColor, CropPosition cropPosition, double? headMinPercent, double? headMaxPercent, String? source, DateTime? lastVerified, String? verifiedBy, String? notes, bool builtIn, bool placeholder
});




}
/// @nodoc
class _$ImagePresetCopyWithImpl<$Res>
    implements $ImagePresetCopyWith<$Res> {
  _$ImagePresetCopyWithImpl(this._self, this._then);

  final ImagePreset _self;
  final $Res Function(ImagePreset) _then;

/// Create a copy of ImagePreset
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? portal = null,Object? name = null,Object? kind = null,Object? width = freezed,Object? height = freezed,Object? unit = null,Object? dpi = null,Object? aspectWidth = freezed,Object? aspectHeight = freezed,Object? format = null,Object? maxKb = freezed,Object? minKb = freezed,Object? jpegQuality = null,Object? backgroundColor = freezed,Object? cropPosition = null,Object? headMinPercent = freezed,Object? headMaxPercent = freezed,Object? source = freezed,Object? lastVerified = freezed,Object? verifiedBy = freezed,Object? notes = freezed,Object? builtIn = null,Object? placeholder = null,}) {
  return _then(ImagePreset(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,portal: null == portal ? _self.portal : portal // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PresetKind,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as SizeUnit,dpi: null == dpi ? _self.dpi : dpi // ignore: cast_nullable_to_non_nullable
as int,aspectWidth: freezed == aspectWidth ? _self.aspectWidth : aspectWidth // ignore: cast_nullable_to_non_nullable
as double?,aspectHeight: freezed == aspectHeight ? _self.aspectHeight : aspectHeight // ignore: cast_nullable_to_non_nullable
as double?,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as OutputFormat,maxKb: freezed == maxKb ? _self.maxKb : maxKb // ignore: cast_nullable_to_non_nullable
as double?,minKb: freezed == minKb ? _self.minKb : minKb // ignore: cast_nullable_to_non_nullable
as double?,jpegQuality: null == jpegQuality ? _self.jpegQuality : jpegQuality // ignore: cast_nullable_to_non_nullable
as int,backgroundColor: freezed == backgroundColor ? _self.backgroundColor : backgroundColor // ignore: cast_nullable_to_non_nullable
as int?,cropPosition: null == cropPosition ? _self.cropPosition : cropPosition // ignore: cast_nullable_to_non_nullable
as CropPosition,headMinPercent: freezed == headMinPercent ? _self.headMinPercent : headMinPercent // ignore: cast_nullable_to_non_nullable
as double?,headMaxPercent: freezed == headMaxPercent ? _self.headMaxPercent : headMaxPercent // ignore: cast_nullable_to_non_nullable
as double?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,lastVerified: freezed == lastVerified ? _self.lastVerified : lastVerified // ignore: cast_nullable_to_non_nullable
as DateTime?,verifiedBy: freezed == verifiedBy ? _self.verifiedBy : verifiedBy // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,builtIn: null == builtIn ? _self.builtIn : builtIn // ignore: cast_nullable_to_non_nullable
as bool,placeholder: null == placeholder ? _self.placeholder : placeholder // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ImagePreset].
extension ImagePresetPatterns on ImagePreset {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImagePreset value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImagePreset() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImagePreset value)  $default,){
final _that = this;
switch (_that) {
case _ImagePreset():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImagePreset value)?  $default,){
final _that = this;
switch (_that) {
case _ImagePreset() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String portal,  String name,  PresetKind kind,  double? width,  double? height,  SizeUnit unit,  int dpi,  double? aspectWidth,  double? aspectHeight,  OutputFormat format,  double? maxKb,  double? minKb,  int jpegQuality,  int? backgroundColor,  CropPosition cropPosition,  double? headMinPercent,  double? headMaxPercent,  String? source,  DateTime? lastVerified,  String? verifiedBy,  String? notes,  bool builtIn,  bool placeholder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImagePreset() when $default != null:
return $default(_that.id,_that.portal,_that.name,_that.kind,_that.width,_that.height,_that.unit,_that.dpi,_that.aspectWidth,_that.aspectHeight,_that.format,_that.maxKb,_that.minKb,_that.jpegQuality,_that.backgroundColor,_that.cropPosition,_that.headMinPercent,_that.headMaxPercent,_that.source,_that.lastVerified,_that.verifiedBy,_that.notes,_that.builtIn,_that.placeholder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String portal,  String name,  PresetKind kind,  double? width,  double? height,  SizeUnit unit,  int dpi,  double? aspectWidth,  double? aspectHeight,  OutputFormat format,  double? maxKb,  double? minKb,  int jpegQuality,  int? backgroundColor,  CropPosition cropPosition,  double? headMinPercent,  double? headMaxPercent,  String? source,  DateTime? lastVerified,  String? verifiedBy,  String? notes,  bool builtIn,  bool placeholder)  $default,) {final _that = this;
switch (_that) {
case _ImagePreset():
return $default(_that.id,_that.portal,_that.name,_that.kind,_that.width,_that.height,_that.unit,_that.dpi,_that.aspectWidth,_that.aspectHeight,_that.format,_that.maxKb,_that.minKb,_that.jpegQuality,_that.backgroundColor,_that.cropPosition,_that.headMinPercent,_that.headMaxPercent,_that.source,_that.lastVerified,_that.verifiedBy,_that.notes,_that.builtIn,_that.placeholder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String portal,  String name,  PresetKind kind,  double? width,  double? height,  SizeUnit unit,  int dpi,  double? aspectWidth,  double? aspectHeight,  OutputFormat format,  double? maxKb,  double? minKb,  int jpegQuality,  int? backgroundColor,  CropPosition cropPosition,  double? headMinPercent,  double? headMaxPercent,  String? source,  DateTime? lastVerified,  String? verifiedBy,  String? notes,  bool builtIn,  bool placeholder)?  $default,) {final _that = this;
switch (_that) {
case _ImagePreset() when $default != null:
return $default(_that.id,_that.portal,_that.name,_that.kind,_that.width,_that.height,_that.unit,_that.dpi,_that.aspectWidth,_that.aspectHeight,_that.format,_that.maxKb,_that.minKb,_that.jpegQuality,_that.backgroundColor,_that.cropPosition,_that.headMinPercent,_that.headMaxPercent,_that.source,_that.lastVerified,_that.verifiedBy,_that.notes,_that.builtIn,_that.placeholder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ImagePreset extends ImagePreset {
  const _ImagePreset({required this.id, required this.portal, required this.name, this.kind = PresetKind.photo, this.width, this.height, this.unit = SizeUnit.px, this.dpi = 300, this.aspectWidth, this.aspectHeight, this.format = OutputFormat.jpeg, this.maxKb, this.minKb, this.jpegQuality = 90, this.backgroundColor, this.cropPosition = CropPosition.center, this.headMinPercent, this.headMaxPercent, this.source, this.lastVerified, this.verifiedBy, this.notes, this.builtIn = false, this.placeholder = false}): super._();
  factory _ImagePreset.fromJson(Map<String, dynamic> json) => _$ImagePresetFromJson(json);

@override final  String id;
@override final  String portal;
@override final  String name;
@override@JsonKey() final  PresetKind kind;
/// Output size in [unit]; null keeps the cropped size.
@override final  double? width;
@override final  double? height;
@override@JsonKey() final  SizeUnit unit;
@override@JsonKey() final  int dpi;
/// Crop aspect ratio (width : height). Defaults to width / height.
@override final  double? aspectWidth;
@override final  double? aspectHeight;
@override@JsonKey() final  OutputFormat format;
@override final  double? maxKb;
@override final  double? minKb;
@override@JsonKey() final  int jpegQuality;
/// ARGB background applied when the background is replaced; null keeps it.
@override final  int? backgroundColor;
@override@JsonKey() final  CropPosition cropPosition;
/// Photos: the head (top of the hair to the chin) as a percentage of the
/// photo's height, for "Make exam-ready" and its checklist.
@override final  double? headMinPercent;
@override final  double? headMaxPercent;
/// URL or description of where these values came from.
@override final  String? source;
@override final  DateTime? lastVerified;
@override final  String? verifiedBy;
@override final  String? notes;
@override@JsonKey() final  bool builtIn;
@override@JsonKey() final  bool placeholder;

/// Create a copy of ImagePreset
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImagePresetCopyWith<_ImagePreset> get copyWith => __$ImagePresetCopyWithImpl<_ImagePreset>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImagePresetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImagePreset&&(identical(other.id, id) || other.id == id)&&(identical(other.portal, portal) || other.portal == portal)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.dpi, dpi) || other.dpi == dpi)&&(identical(other.aspectWidth, aspectWidth) || other.aspectWidth == aspectWidth)&&(identical(other.aspectHeight, aspectHeight) || other.aspectHeight == aspectHeight)&&(identical(other.format, format) || other.format == format)&&(identical(other.maxKb, maxKb) || other.maxKb == maxKb)&&(identical(other.minKb, minKb) || other.minKb == minKb)&&(identical(other.jpegQuality, jpegQuality) || other.jpegQuality == jpegQuality)&&(identical(other.backgroundColor, backgroundColor) || other.backgroundColor == backgroundColor)&&(identical(other.cropPosition, cropPosition) || other.cropPosition == cropPosition)&&(identical(other.headMinPercent, headMinPercent) || other.headMinPercent == headMinPercent)&&(identical(other.headMaxPercent, headMaxPercent) || other.headMaxPercent == headMaxPercent)&&(identical(other.source, source) || other.source == source)&&(identical(other.lastVerified, lastVerified) || other.lastVerified == lastVerified)&&(identical(other.verifiedBy, verifiedBy) || other.verifiedBy == verifiedBy)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.builtIn, builtIn) || other.builtIn == builtIn)&&(identical(other.placeholder, placeholder) || other.placeholder == placeholder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,portal,name,kind,width,height,unit,dpi,aspectWidth,aspectHeight,format,maxKb,minKb,jpegQuality,backgroundColor,cropPosition,headMinPercent,headMaxPercent,source,lastVerified,verifiedBy,notes,builtIn,placeholder]);
}

@override
String toString() {
    return 'ImagePreset(id: $id, portal: $portal, name: $name, kind: $kind, width: $width, height: $height, unit: $unit, dpi: $dpi, aspectWidth: $aspectWidth, aspectHeight: $aspectHeight, format: $format, maxKb: $maxKb, minKb: $minKb, jpegQuality: $jpegQuality, backgroundColor: $backgroundColor, cropPosition: $cropPosition, headMinPercent: $headMinPercent, headMaxPercent: $headMaxPercent, source: $source, lastVerified: $lastVerified, verifiedBy: $verifiedBy, notes: $notes, builtIn: $builtIn, placeholder: $placeholder)';
}


}

/// @nodoc
abstract mixin class _$ImagePresetCopyWith<$Res> implements $ImagePresetCopyWith<$Res> {
  factory _$ImagePresetCopyWith(_ImagePreset value, $Res Function(_ImagePreset) _then) = __$ImagePresetCopyWithImpl;
@override @useResult
$Res call({
 String id, String portal, String name, PresetKind kind, double? width, double? height, SizeUnit unit, int dpi, double? aspectWidth, double? aspectHeight, OutputFormat format, double? maxKb, double? minKb, int jpegQuality, int? backgroundColor, CropPosition cropPosition, double? headMinPercent, double? headMaxPercent, String? source, DateTime? lastVerified, String? verifiedBy, String? notes, bool builtIn, bool placeholder
});




}
/// @nodoc
class __$ImagePresetCopyWithImpl<$Res>
    implements _$ImagePresetCopyWith<$Res> {
  __$ImagePresetCopyWithImpl(this._self, this._then);

  final _ImagePreset _self;
  final $Res Function(_ImagePreset) _then;

/// Create a copy of ImagePreset
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? portal = null,Object? name = null,Object? kind = null,Object? width = freezed,Object? height = freezed,Object? unit = null,Object? dpi = null,Object? aspectWidth = freezed,Object? aspectHeight = freezed,Object? format = null,Object? maxKb = freezed,Object? minKb = freezed,Object? jpegQuality = null,Object? backgroundColor = freezed,Object? cropPosition = null,Object? headMinPercent = freezed,Object? headMaxPercent = freezed,Object? source = freezed,Object? lastVerified = freezed,Object? verifiedBy = freezed,Object? notes = freezed,Object? builtIn = null,Object? placeholder = null,}) {
  return _then(_ImagePreset(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,portal: null == portal ? _self.portal : portal // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PresetKind,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as SizeUnit,dpi: null == dpi ? _self.dpi : dpi // ignore: cast_nullable_to_non_nullable
as int,aspectWidth: freezed == aspectWidth ? _self.aspectWidth : aspectWidth // ignore: cast_nullable_to_non_nullable
as double?,aspectHeight: freezed == aspectHeight ? _self.aspectHeight : aspectHeight // ignore: cast_nullable_to_non_nullable
as double?,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as OutputFormat,maxKb: freezed == maxKb ? _self.maxKb : maxKb // ignore: cast_nullable_to_non_nullable
as double?,minKb: freezed == minKb ? _self.minKb : minKb // ignore: cast_nullable_to_non_nullable
as double?,jpegQuality: null == jpegQuality ? _self.jpegQuality : jpegQuality // ignore: cast_nullable_to_non_nullable
as int,backgroundColor: freezed == backgroundColor ? _self.backgroundColor : backgroundColor // ignore: cast_nullable_to_non_nullable
as int?,cropPosition: null == cropPosition ? _self.cropPosition : cropPosition // ignore: cast_nullable_to_non_nullable
as CropPosition,headMinPercent: freezed == headMinPercent ? _self.headMinPercent : headMinPercent // ignore: cast_nullable_to_non_nullable
as double?,headMaxPercent: freezed == headMaxPercent ? _self.headMaxPercent : headMaxPercent // ignore: cast_nullable_to_non_nullable
as double?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String?,lastVerified: freezed == lastVerified ? _self.lastVerified : lastVerified // ignore: cast_nullable_to_non_nullable
as DateTime?,verifiedBy: freezed == verifiedBy ? _self.verifiedBy : verifiedBy // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,builtIn: null == builtIn ? _self.builtIn : builtIn // ignore: cast_nullable_to_non_nullable
as bool,placeholder: null == placeholder ? _self.placeholder : placeholder // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
