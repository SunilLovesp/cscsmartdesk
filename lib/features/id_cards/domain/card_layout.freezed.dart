// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'card_layout.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CardSheetSettings {

/// 1, 2, 4, 5…; 0 means a custom grid ([customColumns] × [customRows]).
 int get cardsPerSheet; int get customColumns; int get customRows; CardArrangement get arrangement; double get marginMm; double get gapMm;/// Space between a card's front and back.
 double get pairGapMm; SheetAlign get align; CutGuides get guides; bool get roundCorners;
/// Create a copy of CardSheetSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CardSheetSettingsCopyWith<CardSheetSettings> get copyWith => _$CardSheetSettingsCopyWithImpl<CardSheetSettings>(this as CardSheetSettings, _$identity);

  /// Serializes this CardSheetSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CardSheetSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CardSheetSettings&&(identical(other.cardsPerSheet, _this.cardsPerSheet) || other.cardsPerSheet == _this.cardsPerSheet)&&(identical(other.customColumns, _this.customColumns) || other.customColumns == _this.customColumns)&&(identical(other.customRows, _this.customRows) || other.customRows == _this.customRows)&&(identical(other.arrangement, _this.arrangement) || other.arrangement == _this.arrangement)&&(identical(other.marginMm, _this.marginMm) || other.marginMm == _this.marginMm)&&(identical(other.gapMm, _this.gapMm) || other.gapMm == _this.gapMm)&&(identical(other.pairGapMm, _this.pairGapMm) || other.pairGapMm == _this.pairGapMm)&&(identical(other.align, _this.align) || other.align == _this.align)&&(identical(other.guides, _this.guides) || other.guides == _this.guides)&&(identical(other.roundCorners, _this.roundCorners) || other.roundCorners == _this.roundCorners));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CardSheetSettings;
  return Object.hash(runtimeType,_this.cardsPerSheet,_this.customColumns,_this.customRows,_this.arrangement,_this.marginMm,_this.gapMm,_this.pairGapMm,_this.align,_this.guides,_this.roundCorners);
}

@override
String toString() {
  final _this = this as CardSheetSettings;
  return 'CardSheetSettings(cardsPerSheet: ${_this.cardsPerSheet}, customColumns: ${_this.customColumns}, customRows: ${_this.customRows}, arrangement: ${_this.arrangement}, marginMm: ${_this.marginMm}, gapMm: ${_this.gapMm}, pairGapMm: ${_this.pairGapMm}, align: ${_this.align}, guides: ${_this.guides}, roundCorners: ${_this.roundCorners})';
}


}

/// @nodoc
abstract mixin class $CardSheetSettingsCopyWith<$Res>  {
  factory $CardSheetSettingsCopyWith(CardSheetSettings value, $Res Function(CardSheetSettings) _then) = _$CardSheetSettingsCopyWithImpl;
@useResult
$Res call({
 int cardsPerSheet, int customColumns, int customRows, CardArrangement arrangement, double marginMm, double gapMm, double pairGapMm, SheetAlign align, CutGuides guides, bool roundCorners
});




}
/// @nodoc
class _$CardSheetSettingsCopyWithImpl<$Res>
    implements $CardSheetSettingsCopyWith<$Res> {
  _$CardSheetSettingsCopyWithImpl(this._self, this._then);

  final CardSheetSettings _self;
  final $Res Function(CardSheetSettings) _then;

/// Create a copy of CardSheetSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cardsPerSheet = null,Object? customColumns = null,Object? customRows = null,Object? arrangement = null,Object? marginMm = null,Object? gapMm = null,Object? pairGapMm = null,Object? align = null,Object? guides = null,Object? roundCorners = null,}) {
  return _then(CardSheetSettings(
cardsPerSheet: null == cardsPerSheet ? _self.cardsPerSheet : cardsPerSheet // ignore: cast_nullable_to_non_nullable
as int,customColumns: null == customColumns ? _self.customColumns : customColumns // ignore: cast_nullable_to_non_nullable
as int,customRows: null == customRows ? _self.customRows : customRows // ignore: cast_nullable_to_non_nullable
as int,arrangement: null == arrangement ? _self.arrangement : arrangement // ignore: cast_nullable_to_non_nullable
as CardArrangement,marginMm: null == marginMm ? _self.marginMm : marginMm // ignore: cast_nullable_to_non_nullable
as double,gapMm: null == gapMm ? _self.gapMm : gapMm // ignore: cast_nullable_to_non_nullable
as double,pairGapMm: null == pairGapMm ? _self.pairGapMm : pairGapMm // ignore: cast_nullable_to_non_nullable
as double,align: null == align ? _self.align : align // ignore: cast_nullable_to_non_nullable
as SheetAlign,guides: null == guides ? _self.guides : guides // ignore: cast_nullable_to_non_nullable
as CutGuides,roundCorners: null == roundCorners ? _self.roundCorners : roundCorners // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CardSheetSettings].
extension CardSheetSettingsPatterns on CardSheetSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CardSheetSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CardSheetSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CardSheetSettings value)  $default,){
final _that = this;
switch (_that) {
case _CardSheetSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CardSheetSettings value)?  $default,){
final _that = this;
switch (_that) {
case _CardSheetSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int cardsPerSheet,  int customColumns,  int customRows,  CardArrangement arrangement,  double marginMm,  double gapMm,  double pairGapMm,  SheetAlign align,  CutGuides guides,  bool roundCorners)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CardSheetSettings() when $default != null:
return $default(_that.cardsPerSheet,_that.customColumns,_that.customRows,_that.arrangement,_that.marginMm,_that.gapMm,_that.pairGapMm,_that.align,_that.guides,_that.roundCorners);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int cardsPerSheet,  int customColumns,  int customRows,  CardArrangement arrangement,  double marginMm,  double gapMm,  double pairGapMm,  SheetAlign align,  CutGuides guides,  bool roundCorners)  $default,) {final _that = this;
switch (_that) {
case _CardSheetSettings():
return $default(_that.cardsPerSheet,_that.customColumns,_that.customRows,_that.arrangement,_that.marginMm,_that.gapMm,_that.pairGapMm,_that.align,_that.guides,_that.roundCorners);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int cardsPerSheet,  int customColumns,  int customRows,  CardArrangement arrangement,  double marginMm,  double gapMm,  double pairGapMm,  SheetAlign align,  CutGuides guides,  bool roundCorners)?  $default,) {final _that = this;
switch (_that) {
case _CardSheetSettings() when $default != null:
return $default(_that.cardsPerSheet,_that.customColumns,_that.customRows,_that.arrangement,_that.marginMm,_that.gapMm,_that.pairGapMm,_that.align,_that.guides,_that.roundCorners);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CardSheetSettings extends CardSheetSettings {
  const _CardSheetSettings({this.cardsPerSheet = 1, this.customColumns = 2, this.customRows = 3, this.arrangement = CardArrangement.sideBySide, this.marginMm = 12, this.gapMm = 6, this.pairGapMm = 4, this.align = SheetAlign.top, this.guides = CutGuides.lines, this.roundCorners = true}): super._();
  factory _CardSheetSettings.fromJson(Map<String, dynamic> json) => _$CardSheetSettingsFromJson(json);

/// 1, 2, 4, 5…; 0 means a custom grid ([customColumns] × [customRows]).
@override@JsonKey() final  int cardsPerSheet;
@override@JsonKey() final  int customColumns;
@override@JsonKey() final  int customRows;
@override@JsonKey() final  CardArrangement arrangement;
@override@JsonKey() final  double marginMm;
@override@JsonKey() final  double gapMm;
/// Space between a card's front and back.
@override@JsonKey() final  double pairGapMm;
@override@JsonKey() final  SheetAlign align;
@override@JsonKey() final  CutGuides guides;
@override@JsonKey() final  bool roundCorners;

/// Create a copy of CardSheetSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CardSheetSettingsCopyWith<_CardSheetSettings> get copyWith => __$CardSheetSettingsCopyWithImpl<_CardSheetSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CardSheetSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CardSheetSettings&&(identical(other.cardsPerSheet, cardsPerSheet) || other.cardsPerSheet == cardsPerSheet)&&(identical(other.customColumns, customColumns) || other.customColumns == customColumns)&&(identical(other.customRows, customRows) || other.customRows == customRows)&&(identical(other.arrangement, arrangement) || other.arrangement == arrangement)&&(identical(other.marginMm, marginMm) || other.marginMm == marginMm)&&(identical(other.gapMm, gapMm) || other.gapMm == gapMm)&&(identical(other.pairGapMm, pairGapMm) || other.pairGapMm == pairGapMm)&&(identical(other.align, align) || other.align == align)&&(identical(other.guides, guides) || other.guides == guides)&&(identical(other.roundCorners, roundCorners) || other.roundCorners == roundCorners));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,cardsPerSheet,customColumns,customRows,arrangement,marginMm,gapMm,pairGapMm,align,guides,roundCorners);
}

@override
String toString() {
    return 'CardSheetSettings(cardsPerSheet: $cardsPerSheet, customColumns: $customColumns, customRows: $customRows, arrangement: $arrangement, marginMm: $marginMm, gapMm: $gapMm, pairGapMm: $pairGapMm, align: $align, guides: $guides, roundCorners: $roundCorners)';
}


}

/// @nodoc
abstract mixin class _$CardSheetSettingsCopyWith<$Res> implements $CardSheetSettingsCopyWith<$Res> {
  factory _$CardSheetSettingsCopyWith(_CardSheetSettings value, $Res Function(_CardSheetSettings) _then) = __$CardSheetSettingsCopyWithImpl;
@override @useResult
$Res call({
 int cardsPerSheet, int customColumns, int customRows, CardArrangement arrangement, double marginMm, double gapMm, double pairGapMm, SheetAlign align, CutGuides guides, bool roundCorners
});




}
/// @nodoc
class __$CardSheetSettingsCopyWithImpl<$Res>
    implements _$CardSheetSettingsCopyWith<$Res> {
  __$CardSheetSettingsCopyWithImpl(this._self, this._then);

  final _CardSheetSettings _self;
  final $Res Function(_CardSheetSettings) _then;

/// Create a copy of CardSheetSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cardsPerSheet = null,Object? customColumns = null,Object? customRows = null,Object? arrangement = null,Object? marginMm = null,Object? gapMm = null,Object? pairGapMm = null,Object? align = null,Object? guides = null,Object? roundCorners = null,}) {
  return _then(_CardSheetSettings(
cardsPerSheet: null == cardsPerSheet ? _self.cardsPerSheet : cardsPerSheet // ignore: cast_nullable_to_non_nullable
as int,customColumns: null == customColumns ? _self.customColumns : customColumns // ignore: cast_nullable_to_non_nullable
as int,customRows: null == customRows ? _self.customRows : customRows // ignore: cast_nullable_to_non_nullable
as int,arrangement: null == arrangement ? _self.arrangement : arrangement // ignore: cast_nullable_to_non_nullable
as CardArrangement,marginMm: null == marginMm ? _self.marginMm : marginMm // ignore: cast_nullable_to_non_nullable
as double,gapMm: null == gapMm ? _self.gapMm : gapMm // ignore: cast_nullable_to_non_nullable
as double,pairGapMm: null == pairGapMm ? _self.pairGapMm : pairGapMm // ignore: cast_nullable_to_non_nullable
as double,align: null == align ? _self.align : align // ignore: cast_nullable_to_non_nullable
as SheetAlign,guides: null == guides ? _self.guides : guides // ignore: cast_nullable_to_non_nullable
as CutGuides,roundCorners: null == roundCorners ? _self.roundCorners : roundCorners // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PvcSettings {

 bool get doubleSided; PvcMedia get media;/// Card position on the A4 page for [PvcMedia.trayA4].
 double get trayXMm; double get trayYMm;/// Some card printers flip the card end-over-end for the back.
 bool get rotateBack180;/// Extends the image past the card edge so edge-to-edge printing leaves
/// no white border.
 double get bleedMm;
/// Create a copy of PvcSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PvcSettingsCopyWith<PvcSettings> get copyWith => _$PvcSettingsCopyWithImpl<PvcSettings>(this as PvcSettings, _$identity);

  /// Serializes this PvcSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PvcSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PvcSettings&&(identical(other.doubleSided, _this.doubleSided) || other.doubleSided == _this.doubleSided)&&(identical(other.media, _this.media) || other.media == _this.media)&&(identical(other.trayXMm, _this.trayXMm) || other.trayXMm == _this.trayXMm)&&(identical(other.trayYMm, _this.trayYMm) || other.trayYMm == _this.trayYMm)&&(identical(other.rotateBack180, _this.rotateBack180) || other.rotateBack180 == _this.rotateBack180)&&(identical(other.bleedMm, _this.bleedMm) || other.bleedMm == _this.bleedMm));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PvcSettings;
  return Object.hash(runtimeType,_this.doubleSided,_this.media,_this.trayXMm,_this.trayYMm,_this.rotateBack180,_this.bleedMm);
}

@override
String toString() {
  final _this = this as PvcSettings;
  return 'PvcSettings(doubleSided: ${_this.doubleSided}, media: ${_this.media}, trayXMm: ${_this.trayXMm}, trayYMm: ${_this.trayYMm}, rotateBack180: ${_this.rotateBack180}, bleedMm: ${_this.bleedMm})';
}


}

/// @nodoc
abstract mixin class $PvcSettingsCopyWith<$Res>  {
  factory $PvcSettingsCopyWith(PvcSettings value, $Res Function(PvcSettings) _then) = _$PvcSettingsCopyWithImpl;
@useResult
$Res call({
 bool doubleSided, PvcMedia media, double trayXMm, double trayYMm, bool rotateBack180, double bleedMm
});




}
/// @nodoc
class _$PvcSettingsCopyWithImpl<$Res>
    implements $PvcSettingsCopyWith<$Res> {
  _$PvcSettingsCopyWithImpl(this._self, this._then);

  final PvcSettings _self;
  final $Res Function(PvcSettings) _then;

/// Create a copy of PvcSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? doubleSided = null,Object? media = null,Object? trayXMm = null,Object? trayYMm = null,Object? rotateBack180 = null,Object? bleedMm = null,}) {
  return _then(PvcSettings(
doubleSided: null == doubleSided ? _self.doubleSided : doubleSided // ignore: cast_nullable_to_non_nullable
as bool,media: null == media ? _self.media : media // ignore: cast_nullable_to_non_nullable
as PvcMedia,trayXMm: null == trayXMm ? _self.trayXMm : trayXMm // ignore: cast_nullable_to_non_nullable
as double,trayYMm: null == trayYMm ? _self.trayYMm : trayYMm // ignore: cast_nullable_to_non_nullable
as double,rotateBack180: null == rotateBack180 ? _self.rotateBack180 : rotateBack180 // ignore: cast_nullable_to_non_nullable
as bool,bleedMm: null == bleedMm ? _self.bleedMm : bleedMm // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PvcSettings].
extension PvcSettingsPatterns on PvcSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PvcSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PvcSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PvcSettings value)  $default,){
final _that = this;
switch (_that) {
case _PvcSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PvcSettings value)?  $default,){
final _that = this;
switch (_that) {
case _PvcSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool doubleSided,  PvcMedia media,  double trayXMm,  double trayYMm,  bool rotateBack180,  double bleedMm)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PvcSettings() when $default != null:
return $default(_that.doubleSided,_that.media,_that.trayXMm,_that.trayYMm,_that.rotateBack180,_that.bleedMm);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool doubleSided,  PvcMedia media,  double trayXMm,  double trayYMm,  bool rotateBack180,  double bleedMm)  $default,) {final _that = this;
switch (_that) {
case _PvcSettings():
return $default(_that.doubleSided,_that.media,_that.trayXMm,_that.trayYMm,_that.rotateBack180,_that.bleedMm);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool doubleSided,  PvcMedia media,  double trayXMm,  double trayYMm,  bool rotateBack180,  double bleedMm)?  $default,) {final _that = this;
switch (_that) {
case _PvcSettings() when $default != null:
return $default(_that.doubleSided,_that.media,_that.trayXMm,_that.trayYMm,_that.rotateBack180,_that.bleedMm);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PvcSettings implements PvcSettings {
  const _PvcSettings({this.doubleSided = true, this.media = PvcMedia.cardPage, this.trayXMm = 20, this.trayYMm = 20, this.rotateBack180 = false, this.bleedMm = 0});
  factory _PvcSettings.fromJson(Map<String, dynamic> json) => _$PvcSettingsFromJson(json);

@override@JsonKey() final  bool doubleSided;
@override@JsonKey() final  PvcMedia media;
/// Card position on the A4 page for [PvcMedia.trayA4].
@override@JsonKey() final  double trayXMm;
@override@JsonKey() final  double trayYMm;
/// Some card printers flip the card end-over-end for the back.
@override@JsonKey() final  bool rotateBack180;
/// Extends the image past the card edge so edge-to-edge printing leaves
/// no white border.
@override@JsonKey() final  double bleedMm;

/// Create a copy of PvcSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PvcSettingsCopyWith<_PvcSettings> get copyWith => __$PvcSettingsCopyWithImpl<_PvcSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PvcSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PvcSettings&&(identical(other.doubleSided, doubleSided) || other.doubleSided == doubleSided)&&(identical(other.media, media) || other.media == media)&&(identical(other.trayXMm, trayXMm) || other.trayXMm == trayXMm)&&(identical(other.trayYMm, trayYMm) || other.trayYMm == trayYMm)&&(identical(other.rotateBack180, rotateBack180) || other.rotateBack180 == rotateBack180)&&(identical(other.bleedMm, bleedMm) || other.bleedMm == bleedMm));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,doubleSided,media,trayXMm,trayYMm,rotateBack180,bleedMm);
}

@override
String toString() {
    return 'PvcSettings(doubleSided: $doubleSided, media: $media, trayXMm: $trayXMm, trayYMm: $trayYMm, rotateBack180: $rotateBack180, bleedMm: $bleedMm)';
}


}

/// @nodoc
abstract mixin class _$PvcSettingsCopyWith<$Res> implements $PvcSettingsCopyWith<$Res> {
  factory _$PvcSettingsCopyWith(_PvcSettings value, $Res Function(_PvcSettings) _then) = __$PvcSettingsCopyWithImpl;
@override @useResult
$Res call({
 bool doubleSided, PvcMedia media, double trayXMm, double trayYMm, bool rotateBack180, double bleedMm
});




}
/// @nodoc
class __$PvcSettingsCopyWithImpl<$Res>
    implements _$PvcSettingsCopyWith<$Res> {
  __$PvcSettingsCopyWithImpl(this._self, this._then);

  final _PvcSettings _self;
  final $Res Function(_PvcSettings) _then;

/// Create a copy of PvcSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? doubleSided = null,Object? media = null,Object? trayXMm = null,Object? trayYMm = null,Object? rotateBack180 = null,Object? bleedMm = null,}) {
  return _then(_PvcSettings(
doubleSided: null == doubleSided ? _self.doubleSided : doubleSided // ignore: cast_nullable_to_non_nullable
as bool,media: null == media ? _self.media : media // ignore: cast_nullable_to_non_nullable
as PvcMedia,trayXMm: null == trayXMm ? _self.trayXMm : trayXMm // ignore: cast_nullable_to_non_nullable
as double,trayYMm: null == trayYMm ? _self.trayYMm : trayYMm // ignore: cast_nullable_to_non_nullable
as double,rotateBack180: null == rotateBack180 ? _self.rotateBack180 : rotateBack180 // ignore: cast_nullable_to_non_nullable
as bool,bleedMm: null == bleedMm ? _self.bleedMm : bleedMm // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$CardLayout {

 String get id; String get name; LayoutTarget get target; double get cardWidthMm; double get cardHeightMm; CardSheetSettings get sheet; PvcSettings get pvc;
/// Create a copy of CardLayout
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CardLayoutCopyWith<CardLayout> get copyWith => _$CardLayoutCopyWithImpl<CardLayout>(this as CardLayout, _$identity);

  /// Serializes this CardLayout to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CardLayout;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CardLayout&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.cardWidthMm, _this.cardWidthMm) || other.cardWidthMm == _this.cardWidthMm)&&(identical(other.cardHeightMm, _this.cardHeightMm) || other.cardHeightMm == _this.cardHeightMm)&&(identical(other.sheet, _this.sheet) || other.sheet == _this.sheet)&&(identical(other.pvc, _this.pvc) || other.pvc == _this.pvc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CardLayout;
  return Object.hash(runtimeType,_this.id,_this.name,_this.target,_this.cardWidthMm,_this.cardHeightMm,_this.sheet,_this.pvc);
}

@override
String toString() {
  final _this = this as CardLayout;
  return 'CardLayout(id: ${_this.id}, name: ${_this.name}, target: ${_this.target}, cardWidthMm: ${_this.cardWidthMm}, cardHeightMm: ${_this.cardHeightMm}, sheet: ${_this.sheet}, pvc: ${_this.pvc})';
}


}

/// @nodoc
abstract mixin class $CardLayoutCopyWith<$Res>  {
  factory $CardLayoutCopyWith(CardLayout value, $Res Function(CardLayout) _then) = _$CardLayoutCopyWithImpl;
@useResult
$Res call({
 String id, String name, LayoutTarget target, double cardWidthMm, double cardHeightMm, CardSheetSettings sheet, PvcSettings pvc
});


$CardSheetSettingsCopyWith<$Res> get sheet;$PvcSettingsCopyWith<$Res> get pvc;

}
/// @nodoc
class _$CardLayoutCopyWithImpl<$Res>
    implements $CardLayoutCopyWith<$Res> {
  _$CardLayoutCopyWithImpl(this._self, this._then);

  final CardLayout _self;
  final $Res Function(CardLayout) _then;

/// Create a copy of CardLayout
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? target = null,Object? cardWidthMm = null,Object? cardHeightMm = null,Object? sheet = null,Object? pvc = null,}) {
  return _then(CardLayout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as LayoutTarget,cardWidthMm: null == cardWidthMm ? _self.cardWidthMm : cardWidthMm // ignore: cast_nullable_to_non_nullable
as double,cardHeightMm: null == cardHeightMm ? _self.cardHeightMm : cardHeightMm // ignore: cast_nullable_to_non_nullable
as double,sheet: null == sheet ? _self.sheet : sheet // ignore: cast_nullable_to_non_nullable
as CardSheetSettings,pvc: null == pvc ? _self.pvc : pvc // ignore: cast_nullable_to_non_nullable
as PvcSettings,
  ));
}
/// Create a copy of CardLayout
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardSheetSettingsCopyWith<$Res> get sheet {
  
  return $CardSheetSettingsCopyWith<$Res>(_self.sheet, (value) {
    return _then(_self.copyWith(sheet: value));
  });
}/// Create a copy of CardLayout
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PvcSettingsCopyWith<$Res> get pvc {
  
  return $PvcSettingsCopyWith<$Res>(_self.pvc, (value) {
    return _then(_self.copyWith(pvc: value));
  });
}
}


/// Adds pattern-matching-related methods to [CardLayout].
extension CardLayoutPatterns on CardLayout {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CardLayout value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CardLayout() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CardLayout value)  $default,){
final _that = this;
switch (_that) {
case _CardLayout():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CardLayout value)?  $default,){
final _that = this;
switch (_that) {
case _CardLayout() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  LayoutTarget target,  double cardWidthMm,  double cardHeightMm,  CardSheetSettings sheet,  PvcSettings pvc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CardLayout() when $default != null:
return $default(_that.id,_that.name,_that.target,_that.cardWidthMm,_that.cardHeightMm,_that.sheet,_that.pvc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  LayoutTarget target,  double cardWidthMm,  double cardHeightMm,  CardSheetSettings sheet,  PvcSettings pvc)  $default,) {final _that = this;
switch (_that) {
case _CardLayout():
return $default(_that.id,_that.name,_that.target,_that.cardWidthMm,_that.cardHeightMm,_that.sheet,_that.pvc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  LayoutTarget target,  double cardWidthMm,  double cardHeightMm,  CardSheetSettings sheet,  PvcSettings pvc)?  $default,) {final _that = this;
switch (_that) {
case _CardLayout() when $default != null:
return $default(_that.id,_that.name,_that.target,_that.cardWidthMm,_that.cardHeightMm,_that.sheet,_that.pvc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CardLayout implements CardLayout {
  const _CardLayout({required this.id, required this.name, this.target = LayoutTarget.a4, this.cardWidthMm = cr80WidthMm, this.cardHeightMm = cr80HeightMm, this.sheet = const CardSheetSettings(), this.pvc = const PvcSettings()});
  factory _CardLayout.fromJson(Map<String, dynamic> json) => _$CardLayoutFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  LayoutTarget target;
@override@JsonKey() final  double cardWidthMm;
@override@JsonKey() final  double cardHeightMm;
@override@JsonKey() final  CardSheetSettings sheet;
@override@JsonKey() final  PvcSettings pvc;

/// Create a copy of CardLayout
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CardLayoutCopyWith<_CardLayout> get copyWith => __$CardLayoutCopyWithImpl<_CardLayout>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CardLayoutToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CardLayout&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.target, target) || other.target == target)&&(identical(other.cardWidthMm, cardWidthMm) || other.cardWidthMm == cardWidthMm)&&(identical(other.cardHeightMm, cardHeightMm) || other.cardHeightMm == cardHeightMm)&&(identical(other.sheet, sheet) || other.sheet == sheet)&&(identical(other.pvc, pvc) || other.pvc == pvc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,target,cardWidthMm,cardHeightMm,sheet,pvc);
}

@override
String toString() {
    return 'CardLayout(id: $id, name: $name, target: $target, cardWidthMm: $cardWidthMm, cardHeightMm: $cardHeightMm, sheet: $sheet, pvc: $pvc)';
}


}

/// @nodoc
abstract mixin class _$CardLayoutCopyWith<$Res> implements $CardLayoutCopyWith<$Res> {
  factory _$CardLayoutCopyWith(_CardLayout value, $Res Function(_CardLayout) _then) = __$CardLayoutCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, LayoutTarget target, double cardWidthMm, double cardHeightMm, CardSheetSettings sheet, PvcSettings pvc
});


@override $CardSheetSettingsCopyWith<$Res> get sheet;@override $PvcSettingsCopyWith<$Res> get pvc;

}
/// @nodoc
class __$CardLayoutCopyWithImpl<$Res>
    implements _$CardLayoutCopyWith<$Res> {
  __$CardLayoutCopyWithImpl(this._self, this._then);

  final _CardLayout _self;
  final $Res Function(_CardLayout) _then;

/// Create a copy of CardLayout
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? target = null,Object? cardWidthMm = null,Object? cardHeightMm = null,Object? sheet = null,Object? pvc = null,}) {
  return _then(_CardLayout(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as LayoutTarget,cardWidthMm: null == cardWidthMm ? _self.cardWidthMm : cardWidthMm // ignore: cast_nullable_to_non_nullable
as double,cardHeightMm: null == cardHeightMm ? _self.cardHeightMm : cardHeightMm // ignore: cast_nullable_to_non_nullable
as double,sheet: null == sheet ? _self.sheet : sheet // ignore: cast_nullable_to_non_nullable
as CardSheetSettings,pvc: null == pvc ? _self.pvc : pvc // ignore: cast_nullable_to_non_nullable
as PvcSettings,
  ));
}

/// Create a copy of CardLayout
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CardSheetSettingsCopyWith<$Res> get sheet {
  
  return $CardSheetSettingsCopyWith<$Res>(_self.sheet, (value) {
    return _then(_self.copyWith(sheet: value));
  });
}/// Create a copy of CardLayout
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PvcSettingsCopyWith<$Res> get pvc {
  
  return $PvcSettingsCopyWith<$Res>(_self.pvc, (value) {
    return _then(_self.copyWith(pvc: value));
  });
}
}

// dart format on
