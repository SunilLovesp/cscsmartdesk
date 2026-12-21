// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'customer_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PostalAddress {

 String get line1; String get line2; String get cityOrVillage; String get district; String get state; String get pincode;
/// Create a copy of PostalAddress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PostalAddressCopyWith<PostalAddress> get copyWith => _$PostalAddressCopyWithImpl<PostalAddress>(this as PostalAddress, _$identity);

  /// Serializes this PostalAddress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PostalAddress;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PostalAddress&&(identical(other.line1, _this.line1) || other.line1 == _this.line1)&&(identical(other.line2, _this.line2) || other.line2 == _this.line2)&&(identical(other.cityOrVillage, _this.cityOrVillage) || other.cityOrVillage == _this.cityOrVillage)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.pincode, _this.pincode) || other.pincode == _this.pincode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PostalAddress;
  return Object.hash(runtimeType,_this.line1,_this.line2,_this.cityOrVillage,_this.district,_this.state,_this.pincode);
}

@override
String toString() {
  final _this = this as PostalAddress;
  return 'PostalAddress(line1: ${_this.line1}, line2: ${_this.line2}, cityOrVillage: ${_this.cityOrVillage}, district: ${_this.district}, state: ${_this.state}, pincode: ${_this.pincode})';
}


}

/// @nodoc
abstract mixin class $PostalAddressCopyWith<$Res>  {
  factory $PostalAddressCopyWith(PostalAddress value, $Res Function(PostalAddress) _then) = _$PostalAddressCopyWithImpl;
@useResult
$Res call({
 String line1, String line2, String cityOrVillage, String district, String state, String pincode
});




}
/// @nodoc
class _$PostalAddressCopyWithImpl<$Res>
    implements $PostalAddressCopyWith<$Res> {
  _$PostalAddressCopyWithImpl(this._self, this._then);

  final PostalAddress _self;
  final $Res Function(PostalAddress) _then;

/// Create a copy of PostalAddress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? line1 = null,Object? line2 = null,Object? cityOrVillage = null,Object? district = null,Object? state = null,Object? pincode = null,}) {
  return _then(PostalAddress(
line1: null == line1 ? _self.line1 : line1 // ignore: cast_nullable_to_non_nullable
as String,line2: null == line2 ? _self.line2 : line2 // ignore: cast_nullable_to_non_nullable
as String,cityOrVillage: null == cityOrVillage ? _self.cityOrVillage : cityOrVillage // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,pincode: null == pincode ? _self.pincode : pincode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PostalAddress].
extension PostalAddressPatterns on PostalAddress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PostalAddress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PostalAddress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PostalAddress value)  $default,){
final _that = this;
switch (_that) {
case _PostalAddress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PostalAddress value)?  $default,){
final _that = this;
switch (_that) {
case _PostalAddress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String line1,  String line2,  String cityOrVillage,  String district,  String state,  String pincode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PostalAddress() when $default != null:
return $default(_that.line1,_that.line2,_that.cityOrVillage,_that.district,_that.state,_that.pincode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String line1,  String line2,  String cityOrVillage,  String district,  String state,  String pincode)  $default,) {final _that = this;
switch (_that) {
case _PostalAddress():
return $default(_that.line1,_that.line2,_that.cityOrVillage,_that.district,_that.state,_that.pincode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String line1,  String line2,  String cityOrVillage,  String district,  String state,  String pincode)?  $default,) {final _that = this;
switch (_that) {
case _PostalAddress() when $default != null:
return $default(_that.line1,_that.line2,_that.cityOrVillage,_that.district,_that.state,_that.pincode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PostalAddress extends PostalAddress {
  const _PostalAddress({this.line1 = '', this.line2 = '', this.cityOrVillage = '', this.district = '', this.state = '', this.pincode = ''}): super._();
  factory _PostalAddress.fromJson(Map<String, dynamic> json) => _$PostalAddressFromJson(json);

@override@JsonKey() final  String line1;
@override@JsonKey() final  String line2;
@override@JsonKey() final  String cityOrVillage;
@override@JsonKey() final  String district;
@override@JsonKey() final  String state;
@override@JsonKey() final  String pincode;

/// Create a copy of PostalAddress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PostalAddressCopyWith<_PostalAddress> get copyWith => __$PostalAddressCopyWithImpl<_PostalAddress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PostalAddressToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PostalAddress&&(identical(other.line1, line1) || other.line1 == line1)&&(identical(other.line2, line2) || other.line2 == line2)&&(identical(other.cityOrVillage, cityOrVillage) || other.cityOrVillage == cityOrVillage)&&(identical(other.district, district) || other.district == district)&&(identical(other.state, state) || other.state == state)&&(identical(other.pincode, pincode) || other.pincode == pincode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,line1,line2,cityOrVillage,district,state,pincode);
}

@override
String toString() {
    return 'PostalAddress(line1: $line1, line2: $line2, cityOrVillage: $cityOrVillage, district: $district, state: $state, pincode: $pincode)';
}


}

/// @nodoc
abstract mixin class _$PostalAddressCopyWith<$Res> implements $PostalAddressCopyWith<$Res> {
  factory _$PostalAddressCopyWith(_PostalAddress value, $Res Function(_PostalAddress) _then) = __$PostalAddressCopyWithImpl;
@override @useResult
$Res call({
 String line1, String line2, String cityOrVillage, String district, String state, String pincode
});




}
/// @nodoc
class __$PostalAddressCopyWithImpl<$Res>
    implements _$PostalAddressCopyWith<$Res> {
  __$PostalAddressCopyWithImpl(this._self, this._then);

  final _PostalAddress _self;
  final $Res Function(_PostalAddress) _then;

/// Create a copy of PostalAddress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? line1 = null,Object? line2 = null,Object? cityOrVillage = null,Object? district = null,Object? state = null,Object? pincode = null,}) {
  return _then(_PostalAddress(
line1: null == line1 ? _self.line1 : line1 // ignore: cast_nullable_to_non_nullable
as String,line2: null == line2 ? _self.line2 : line2 // ignore: cast_nullable_to_non_nullable
as String,cityOrVillage: null == cityOrVillage ? _self.cityOrVillage : cityOrVillage // ignore: cast_nullable_to_non_nullable
as String,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,pincode: null == pincode ? _self.pincode : pincode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DocumentRef {

 DocumentType get type; String get number; String get note;
/// Create a copy of DocumentRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentRefCopyWith<DocumentRef> get copyWith => _$DocumentRefCopyWithImpl<DocumentRef>(this as DocumentRef, _$identity);

  /// Serializes this DocumentRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DocumentRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentRef&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DocumentRef;
  return Object.hash(runtimeType,_this.type,_this.number,_this.note);
}

@override
String toString() {
  final _this = this as DocumentRef;
  return 'DocumentRef(type: ${_this.type}, number: ${_this.number}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $DocumentRefCopyWith<$Res>  {
  factory $DocumentRefCopyWith(DocumentRef value, $Res Function(DocumentRef) _then) = _$DocumentRefCopyWithImpl;
@useResult
$Res call({
 DocumentType type, String number, String note
});




}
/// @nodoc
class _$DocumentRefCopyWithImpl<$Res>
    implements $DocumentRefCopyWith<$Res> {
  _$DocumentRefCopyWithImpl(this._self, this._then);

  final DocumentRef _self;
  final $Res Function(DocumentRef) _then;

/// Create a copy of DocumentRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? number = null,Object? note = null,}) {
  return _then(DocumentRef(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DocumentType,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentRef].
extension DocumentRefPatterns on DocumentRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentRef value)  $default,){
final _that = this;
switch (_that) {
case _DocumentRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentRef value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DocumentType type,  String number,  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentRef() when $default != null:
return $default(_that.type,_that.number,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DocumentType type,  String number,  String note)  $default,) {final _that = this;
switch (_that) {
case _DocumentRef():
return $default(_that.type,_that.number,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DocumentType type,  String number,  String note)?  $default,) {final _that = this;
switch (_that) {
case _DocumentRef() when $default != null:
return $default(_that.type,_that.number,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DocumentRef implements DocumentRef {
  const _DocumentRef({required this.type, this.number = '', this.note = ''});
  factory _DocumentRef.fromJson(Map<String, dynamic> json) => _$DocumentRefFromJson(json);

@override final  DocumentType type;
@override@JsonKey() final  String number;
@override@JsonKey() final  String note;

/// Create a copy of DocumentRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentRefCopyWith<_DocumentRef> get copyWith => __$DocumentRefCopyWithImpl<_DocumentRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DocumentRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentRef&&(identical(other.type, type) || other.type == type)&&(identical(other.number, number) || other.number == number)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,number,note);
}

@override
String toString() {
    return 'DocumentRef(type: $type, number: $number, note: $note)';
}


}

/// @nodoc
abstract mixin class _$DocumentRefCopyWith<$Res> implements $DocumentRefCopyWith<$Res> {
  factory _$DocumentRefCopyWith(_DocumentRef value, $Res Function(_DocumentRef) _then) = __$DocumentRefCopyWithImpl;
@override @useResult
$Res call({
 DocumentType type, String number, String note
});




}
/// @nodoc
class __$DocumentRefCopyWithImpl<$Res>
    implements _$DocumentRefCopyWith<$Res> {
  __$DocumentRefCopyWithImpl(this._self, this._then);

  final _DocumentRef _self;
  final $Res Function(_DocumentRef) _then;

/// Create a copy of DocumentRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? number = null,Object? note = null,}) {
  return _then(_DocumentRef(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DocumentType,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CustomField {

 String get label; String get value; bool get sensitive;
/// Create a copy of CustomField
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomFieldCopyWith<CustomField> get copyWith => _$CustomFieldCopyWithImpl<CustomField>(this as CustomField, _$identity);

  /// Serializes this CustomField to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomField;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomField&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.sensitive, _this.sensitive) || other.sensitive == _this.sensitive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomField;
  return Object.hash(runtimeType,_this.label,_this.value,_this.sensitive);
}

@override
String toString() {
  final _this = this as CustomField;
  return 'CustomField(label: ${_this.label}, value: ${_this.value}, sensitive: ${_this.sensitive})';
}


}

/// @nodoc
abstract mixin class $CustomFieldCopyWith<$Res>  {
  factory $CustomFieldCopyWith(CustomField value, $Res Function(CustomField) _then) = _$CustomFieldCopyWithImpl;
@useResult
$Res call({
 String label, String value, bool sensitive
});




}
/// @nodoc
class _$CustomFieldCopyWithImpl<$Res>
    implements $CustomFieldCopyWith<$Res> {
  _$CustomFieldCopyWithImpl(this._self, this._then);

  final CustomField _self;
  final $Res Function(CustomField) _then;

/// Create a copy of CustomField
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? value = null,Object? sensitive = null,}) {
  return _then(CustomField(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,sensitive: null == sensitive ? _self.sensitive : sensitive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomField].
extension CustomFieldPatterns on CustomField {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomField value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomField() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomField value)  $default,){
final _that = this;
switch (_that) {
case _CustomField():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomField value)?  $default,){
final _that = this;
switch (_that) {
case _CustomField() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  String value,  bool sensitive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomField() when $default != null:
return $default(_that.label,_that.value,_that.sensitive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  String value,  bool sensitive)  $default,) {final _that = this;
switch (_that) {
case _CustomField():
return $default(_that.label,_that.value,_that.sensitive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  String value,  bool sensitive)?  $default,) {final _that = this;
switch (_that) {
case _CustomField() when $default != null:
return $default(_that.label,_that.value,_that.sensitive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomField implements CustomField {
  const _CustomField({required this.label, this.value = '', this.sensitive = false});
  factory _CustomField.fromJson(Map<String, dynamic> json) => _$CustomFieldFromJson(json);

@override final  String label;
@override@JsonKey() final  String value;
@override@JsonKey() final  bool sensitive;

/// Create a copy of CustomField
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomFieldCopyWith<_CustomField> get copyWith => __$CustomFieldCopyWithImpl<_CustomField>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomFieldToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomField&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value)&&(identical(other.sensitive, sensitive) || other.sensitive == sensitive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,label,value,sensitive);
}

@override
String toString() {
    return 'CustomField(label: $label, value: $value, sensitive: $sensitive)';
}


}

/// @nodoc
abstract mixin class _$CustomFieldCopyWith<$Res> implements $CustomFieldCopyWith<$Res> {
  factory _$CustomFieldCopyWith(_CustomField value, $Res Function(_CustomField) _then) = __$CustomFieldCopyWithImpl;
@override @useResult
$Res call({
 String label, String value, bool sensitive
});




}
/// @nodoc
class __$CustomFieldCopyWithImpl<$Res>
    implements _$CustomFieldCopyWith<$Res> {
  __$CustomFieldCopyWithImpl(this._self, this._then);

  final _CustomField _self;
  final $Res Function(_CustomField) _then;

/// Create a copy of CustomField
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? value = null,Object? sensitive = null,}) {
  return _then(_CustomField(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,sensitive: null == sensitive ? _self.sensitive : sensitive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$CustomerProfile {

 String get id; String get fullName; String get fatherOrSpouseName; Gender get gender; DateTime? get dateOfBirth; String get mobile; String get email; PostalAddress get address; List<DocumentRef> get documents; List<CustomField> get customFields; String get notes;/// Temporary profiles are deleted automatically at [expiresAt].
 bool get temporary; DateTime? get expiresAt; DateTime get createdAt; DateTime get updatedAt; DateTime? get lastUsedAt;
/// Create a copy of CustomerProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerProfileCopyWith<CustomerProfile> get copyWith => _$CustomerProfileCopyWithImpl<CustomerProfile>(this as CustomerProfile, _$identity);

  /// Serializes this CustomerProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.fatherOrSpouseName, _this.fatherOrSpouseName) || other.fatherOrSpouseName == _this.fatherOrSpouseName)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.dateOfBirth, _this.dateOfBirth) || other.dateOfBirth == _this.dateOfBirth)&&(identical(other.mobile, _this.mobile) || other.mobile == _this.mobile)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.address, _this.address) || other.address == _this.address)&&const DeepCollectionEquality().equals(other.documents, _this.documents)&&const DeepCollectionEquality().equals(other.customFields, _this.customFields)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.temporary, _this.temporary) || other.temporary == _this.temporary)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.lastUsedAt, _this.lastUsedAt) || other.lastUsedAt == _this.lastUsedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerProfile;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.fatherOrSpouseName,_this.gender,_this.dateOfBirth,_this.mobile,_this.email,_this.address,const DeepCollectionEquality().hash(_this.documents),const DeepCollectionEquality().hash(_this.customFields),_this.notes,_this.temporary,_this.expiresAt,_this.createdAt,_this.updatedAt,_this.lastUsedAt);
}

@override
String toString() {
  final _this = this as CustomerProfile;
  return 'CustomerProfile(id: ${_this.id}, fullName: ${_this.fullName}, fatherOrSpouseName: ${_this.fatherOrSpouseName}, gender: ${_this.gender}, dateOfBirth: ${_this.dateOfBirth}, mobile: ${_this.mobile}, email: ${_this.email}, address: ${_this.address}, documents: ${_this.documents}, customFields: ${_this.customFields}, notes: ${_this.notes}, temporary: ${_this.temporary}, expiresAt: ${_this.expiresAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, lastUsedAt: ${_this.lastUsedAt})';
}


}

/// @nodoc
abstract mixin class $CustomerProfileCopyWith<$Res>  {
  factory $CustomerProfileCopyWith(CustomerProfile value, $Res Function(CustomerProfile) _then) = _$CustomerProfileCopyWithImpl;
@useResult
$Res call({
 String id, String fullName, String fatherOrSpouseName, Gender gender, DateTime? dateOfBirth, String mobile, String email, PostalAddress address, List<DocumentRef> documents, List<CustomField> customFields, String notes, bool temporary, DateTime? expiresAt, DateTime createdAt, DateTime updatedAt, DateTime? lastUsedAt
});


$PostalAddressCopyWith<$Res> get address;

}
/// @nodoc
class _$CustomerProfileCopyWithImpl<$Res>
    implements $CustomerProfileCopyWith<$Res> {
  _$CustomerProfileCopyWithImpl(this._self, this._then);

  final CustomerProfile _self;
  final $Res Function(CustomerProfile) _then;

/// Create a copy of CustomerProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? fatherOrSpouseName = null,Object? gender = null,Object? dateOfBirth = freezed,Object? mobile = null,Object? email = null,Object? address = null,Object? documents = null,Object? customFields = null,Object? notes = null,Object? temporary = null,Object? expiresAt = freezed,Object? createdAt = null,Object? updatedAt = null,Object? lastUsedAt = freezed,}) {
  return _then(CustomerProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,fatherOrSpouseName: null == fatherOrSpouseName ? _self.fatherOrSpouseName : fatherOrSpouseName // ignore: cast_nullable_to_non_nullable
as String,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,mobile: null == mobile ? _self.mobile : mobile // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as PostalAddress,documents: null == documents ? _self.documents : documents // ignore: cast_nullable_to_non_nullable
as List<DocumentRef>,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as List<CustomField>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,temporary: null == temporary ? _self.temporary : temporary // ignore: cast_nullable_to_non_nullable
as bool,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of CustomerProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PostalAddressCopyWith<$Res> get address {
  
  return $PostalAddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}
}


/// Adds pattern-matching-related methods to [CustomerProfile].
extension CustomerProfilePatterns on CustomerProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerProfile value)  $default,){
final _that = this;
switch (_that) {
case _CustomerProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerProfile value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fullName,  String fatherOrSpouseName,  Gender gender,  DateTime? dateOfBirth,  String mobile,  String email,  PostalAddress address,  List<DocumentRef> documents,  List<CustomField> customFields,  String notes,  bool temporary,  DateTime? expiresAt,  DateTime createdAt,  DateTime updatedAt,  DateTime? lastUsedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerProfile() when $default != null:
return $default(_that.id,_that.fullName,_that.fatherOrSpouseName,_that.gender,_that.dateOfBirth,_that.mobile,_that.email,_that.address,_that.documents,_that.customFields,_that.notes,_that.temporary,_that.expiresAt,_that.createdAt,_that.updatedAt,_that.lastUsedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fullName,  String fatherOrSpouseName,  Gender gender,  DateTime? dateOfBirth,  String mobile,  String email,  PostalAddress address,  List<DocumentRef> documents,  List<CustomField> customFields,  String notes,  bool temporary,  DateTime? expiresAt,  DateTime createdAt,  DateTime updatedAt,  DateTime? lastUsedAt)  $default,) {final _that = this;
switch (_that) {
case _CustomerProfile():
return $default(_that.id,_that.fullName,_that.fatherOrSpouseName,_that.gender,_that.dateOfBirth,_that.mobile,_that.email,_that.address,_that.documents,_that.customFields,_that.notes,_that.temporary,_that.expiresAt,_that.createdAt,_that.updatedAt,_that.lastUsedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fullName,  String fatherOrSpouseName,  Gender gender,  DateTime? dateOfBirth,  String mobile,  String email,  PostalAddress address,  List<DocumentRef> documents,  List<CustomField> customFields,  String notes,  bool temporary,  DateTime? expiresAt,  DateTime createdAt,  DateTime updatedAt,  DateTime? lastUsedAt)?  $default,) {final _that = this;
switch (_that) {
case _CustomerProfile() when $default != null:
return $default(_that.id,_that.fullName,_that.fatherOrSpouseName,_that.gender,_that.dateOfBirth,_that.mobile,_that.email,_that.address,_that.documents,_that.customFields,_that.notes,_that.temporary,_that.expiresAt,_that.createdAt,_that.updatedAt,_that.lastUsedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerProfile extends CustomerProfile {
  const _CustomerProfile({required this.id, required this.fullName, this.fatherOrSpouseName = '', this.gender = Gender.unspecified, this.dateOfBirth, this.mobile = '', this.email = '', this.address = const PostalAddress(),  List<DocumentRef> documents = const [],  List<CustomField> customFields = const [], this.notes = '', this.temporary = false, this.expiresAt, required this.createdAt, required this.updatedAt, this.lastUsedAt}): _documents = documents,_customFields = customFields,super._();
  factory _CustomerProfile.fromJson(Map<String, dynamic> json) => _$CustomerProfileFromJson(json);

@override final  String id;
@override final  String fullName;
@override@JsonKey() final  String fatherOrSpouseName;
@override@JsonKey() final  Gender gender;
@override final  DateTime? dateOfBirth;
@override@JsonKey() final  String mobile;
@override@JsonKey() final  String email;
@override@JsonKey() final  PostalAddress address;
 final  List<DocumentRef> _documents;
@override@JsonKey() List<DocumentRef> get documents {
  if (_documents is EqualUnmodifiableListView) return _documents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_documents);
}

 final  List<CustomField> _customFields;
@override@JsonKey() List<CustomField> get customFields {
  if (_customFields is EqualUnmodifiableListView) return _customFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_customFields);
}

@override@JsonKey() final  String notes;
/// Temporary profiles are deleted automatically at [expiresAt].
@override@JsonKey() final  bool temporary;
@override final  DateTime? expiresAt;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  DateTime? lastUsedAt;

/// Create a copy of CustomerProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerProfileCopyWith<_CustomerProfile> get copyWith => __$CustomerProfileCopyWithImpl<_CustomerProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.fatherOrSpouseName, fatherOrSpouseName) || other.fatherOrSpouseName == fatherOrSpouseName)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.dateOfBirth, dateOfBirth) || other.dateOfBirth == dateOfBirth)&&(identical(other.mobile, mobile) || other.mobile == mobile)&&(identical(other.email, email) || other.email == email)&&(identical(other.address, address) || other.address == address)&&const DeepCollectionEquality().equals(other.documents, _documents)&&const DeepCollectionEquality().equals(other.customFields, _customFields)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.temporary, temporary) || other.temporary == temporary)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.lastUsedAt, lastUsedAt) || other.lastUsedAt == lastUsedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,fatherOrSpouseName,gender,dateOfBirth,mobile,email,address,const DeepCollectionEquality().hash(_documents),const DeepCollectionEquality().hash(_customFields),notes,temporary,expiresAt,createdAt,updatedAt,lastUsedAt);
}

@override
String toString() {
    return 'CustomerProfile(id: $id, fullName: $fullName, fatherOrSpouseName: $fatherOrSpouseName, gender: $gender, dateOfBirth: $dateOfBirth, mobile: $mobile, email: $email, address: $address, documents: $documents, customFields: $customFields, notes: $notes, temporary: $temporary, expiresAt: $expiresAt, createdAt: $createdAt, updatedAt: $updatedAt, lastUsedAt: $lastUsedAt)';
}


}

/// @nodoc
abstract mixin class _$CustomerProfileCopyWith<$Res> implements $CustomerProfileCopyWith<$Res> {
  factory _$CustomerProfileCopyWith(_CustomerProfile value, $Res Function(_CustomerProfile) _then) = __$CustomerProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName, String fatherOrSpouseName, Gender gender, DateTime? dateOfBirth, String mobile, String email, PostalAddress address, List<DocumentRef> documents, List<CustomField> customFields, String notes, bool temporary, DateTime? expiresAt, DateTime createdAt, DateTime updatedAt, DateTime? lastUsedAt
});


@override $PostalAddressCopyWith<$Res> get address;

}
/// @nodoc
class __$CustomerProfileCopyWithImpl<$Res>
    implements _$CustomerProfileCopyWith<$Res> {
  __$CustomerProfileCopyWithImpl(this._self, this._then);

  final _CustomerProfile _self;
  final $Res Function(_CustomerProfile) _then;

/// Create a copy of CustomerProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? fatherOrSpouseName = null,Object? gender = null,Object? dateOfBirth = freezed,Object? mobile = null,Object? email = null,Object? address = null,Object? documents = null,Object? customFields = null,Object? notes = null,Object? temporary = null,Object? expiresAt = freezed,Object? createdAt = null,Object? updatedAt = null,Object? lastUsedAt = freezed,}) {
  return _then(_CustomerProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,fatherOrSpouseName: null == fatherOrSpouseName ? _self.fatherOrSpouseName : fatherOrSpouseName // ignore: cast_nullable_to_non_nullable
as String,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender,dateOfBirth: freezed == dateOfBirth ? _self.dateOfBirth : dateOfBirth // ignore: cast_nullable_to_non_nullable
as DateTime?,mobile: null == mobile ? _self.mobile : mobile // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as PostalAddress,documents: null == documents ? _self._documents : documents // ignore: cast_nullable_to_non_nullable
as List<DocumentRef>,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as List<CustomField>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,temporary: null == temporary ? _self.temporary : temporary // ignore: cast_nullable_to_non_nullable
as bool,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of CustomerProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PostalAddressCopyWith<$Res> get address {
  
  return $PostalAddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}
}

// dart format on
