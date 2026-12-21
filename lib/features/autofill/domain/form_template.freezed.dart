// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'form_template.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TemplateField {

 String get id;/// The label as it appears on the portal, e.g. "Applicant Name".
 String get label; FillSource get source; FillTransform get transform;/// For [FillSource.custom]: which custom field.
 String? get customLabel;/// For [FillSource.fixedText].
 String? get fixedText;/// Fields with the same group can be copied together (e.g. "Address").
 String get group;/// Optional CSS selector of the input on the portal, for the browser
/// extension's "Fill matching fields". Leave empty to fill by hand.
 String get selector;
/// Create a copy of TemplateField
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TemplateFieldCopyWith<TemplateField> get copyWith => _$TemplateFieldCopyWithImpl<TemplateField>(this as TemplateField, _$identity);

  /// Serializes this TemplateField to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TemplateField;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TemplateField&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.transform, _this.transform) || other.transform == _this.transform)&&(identical(other.customLabel, _this.customLabel) || other.customLabel == _this.customLabel)&&(identical(other.fixedText, _this.fixedText) || other.fixedText == _this.fixedText)&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.selector, _this.selector) || other.selector == _this.selector));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TemplateField;
  return Object.hash(runtimeType,_this.id,_this.label,_this.source,_this.transform,_this.customLabel,_this.fixedText,_this.group,_this.selector);
}

@override
String toString() {
  final _this = this as TemplateField;
  return 'TemplateField(id: ${_this.id}, label: ${_this.label}, source: ${_this.source}, transform: ${_this.transform}, customLabel: ${_this.customLabel}, fixedText: ${_this.fixedText}, group: ${_this.group}, selector: ${_this.selector})';
}


}

/// @nodoc
abstract mixin class $TemplateFieldCopyWith<$Res>  {
  factory $TemplateFieldCopyWith(TemplateField value, $Res Function(TemplateField) _then) = _$TemplateFieldCopyWithImpl;
@useResult
$Res call({
 String id, String label, FillSource source, FillTransform transform, String? customLabel, String? fixedText, String group, String selector
});




}
/// @nodoc
class _$TemplateFieldCopyWithImpl<$Res>
    implements $TemplateFieldCopyWith<$Res> {
  _$TemplateFieldCopyWithImpl(this._self, this._then);

  final TemplateField _self;
  final $Res Function(TemplateField) _then;

/// Create a copy of TemplateField
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? source = null,Object? transform = null,Object? customLabel = freezed,Object? fixedText = freezed,Object? group = null,Object? selector = null,}) {
  return _then(TemplateField(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as FillSource,transform: null == transform ? _self.transform : transform // ignore: cast_nullable_to_non_nullable
as FillTransform,customLabel: freezed == customLabel ? _self.customLabel : customLabel // ignore: cast_nullable_to_non_nullable
as String?,fixedText: freezed == fixedText ? _self.fixedText : fixedText // ignore: cast_nullable_to_non_nullable
as String?,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String,selector: null == selector ? _self.selector : selector // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TemplateField].
extension TemplateFieldPatterns on TemplateField {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TemplateField value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TemplateField() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TemplateField value)  $default,){
final _that = this;
switch (_that) {
case _TemplateField():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TemplateField value)?  $default,){
final _that = this;
switch (_that) {
case _TemplateField() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String label,  FillSource source,  FillTransform transform,  String? customLabel,  String? fixedText,  String group,  String selector)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TemplateField() when $default != null:
return $default(_that.id,_that.label,_that.source,_that.transform,_that.customLabel,_that.fixedText,_that.group,_that.selector);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String label,  FillSource source,  FillTransform transform,  String? customLabel,  String? fixedText,  String group,  String selector)  $default,) {final _that = this;
switch (_that) {
case _TemplateField():
return $default(_that.id,_that.label,_that.source,_that.transform,_that.customLabel,_that.fixedText,_that.group,_that.selector);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String label,  FillSource source,  FillTransform transform,  String? customLabel,  String? fixedText,  String group,  String selector)?  $default,) {final _that = this;
switch (_that) {
case _TemplateField() when $default != null:
return $default(_that.id,_that.label,_that.source,_that.transform,_that.customLabel,_that.fixedText,_that.group,_that.selector);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TemplateField extends TemplateField {
  const _TemplateField({required this.id, required this.label, required this.source, this.transform = FillTransform.none, this.customLabel, this.fixedText, this.group = '', this.selector = ''}): super._();
  factory _TemplateField.fromJson(Map<String, dynamic> json) => _$TemplateFieldFromJson(json);

@override final  String id;
/// The label as it appears on the portal, e.g. "Applicant Name".
@override final  String label;
@override final  FillSource source;
@override@JsonKey() final  FillTransform transform;
/// For [FillSource.custom]: which custom field.
@override final  String? customLabel;
/// For [FillSource.fixedText].
@override final  String? fixedText;
/// Fields with the same group can be copied together (e.g. "Address").
@override@JsonKey() final  String group;
/// Optional CSS selector of the input on the portal, for the browser
/// extension's "Fill matching fields". Leave empty to fill by hand.
@override@JsonKey() final  String selector;

/// Create a copy of TemplateField
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TemplateFieldCopyWith<_TemplateField> get copyWith => __$TemplateFieldCopyWithImpl<_TemplateField>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TemplateFieldToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TemplateField&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.source, source) || other.source == source)&&(identical(other.transform, transform) || other.transform == transform)&&(identical(other.customLabel, customLabel) || other.customLabel == customLabel)&&(identical(other.fixedText, fixedText) || other.fixedText == fixedText)&&(identical(other.group, group) || other.group == group)&&(identical(other.selector, selector) || other.selector == selector));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,label,source,transform,customLabel,fixedText,group,selector);
}

@override
String toString() {
    return 'TemplateField(id: $id, label: $label, source: $source, transform: $transform, customLabel: $customLabel, fixedText: $fixedText, group: $group, selector: $selector)';
}


}

/// @nodoc
abstract mixin class _$TemplateFieldCopyWith<$Res> implements $TemplateFieldCopyWith<$Res> {
  factory _$TemplateFieldCopyWith(_TemplateField value, $Res Function(_TemplateField) _then) = __$TemplateFieldCopyWithImpl;
@override @useResult
$Res call({
 String id, String label, FillSource source, FillTransform transform, String? customLabel, String? fixedText, String group, String selector
});




}
/// @nodoc
class __$TemplateFieldCopyWithImpl<$Res>
    implements _$TemplateFieldCopyWith<$Res> {
  __$TemplateFieldCopyWithImpl(this._self, this._then);

  final _TemplateField _self;
  final $Res Function(_TemplateField) _then;

/// Create a copy of TemplateField
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? source = null,Object? transform = null,Object? customLabel = freezed,Object? fixedText = freezed,Object? group = null,Object? selector = null,}) {
  return _then(_TemplateField(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as FillSource,transform: null == transform ? _self.transform : transform // ignore: cast_nullable_to_non_nullable
as FillTransform,customLabel: freezed == customLabel ? _self.customLabel : customLabel // ignore: cast_nullable_to_non_nullable
as String?,fixedText: freezed == fixedText ? _self.fixedText : fixedText // ignore: cast_nullable_to_non_nullable
as String?,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String,selector: null == selector ? _self.selector : selector // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$FormTemplate {

 String get id; String get name; String get portal; List<TemplateField> get fields; bool get builtIn;
/// Create a copy of FormTemplate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FormTemplateCopyWith<FormTemplate> get copyWith => _$FormTemplateCopyWithImpl<FormTemplate>(this as FormTemplate, _$identity);

  /// Serializes this FormTemplate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FormTemplate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FormTemplate&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.portal, _this.portal) || other.portal == _this.portal)&&const DeepCollectionEquality().equals(other.fields, _this.fields)&&(identical(other.builtIn, _this.builtIn) || other.builtIn == _this.builtIn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FormTemplate;
  return Object.hash(runtimeType,_this.id,_this.name,_this.portal,const DeepCollectionEquality().hash(_this.fields),_this.builtIn);
}

@override
String toString() {
  final _this = this as FormTemplate;
  return 'FormTemplate(id: ${_this.id}, name: ${_this.name}, portal: ${_this.portal}, fields: ${_this.fields}, builtIn: ${_this.builtIn})';
}


}

/// @nodoc
abstract mixin class $FormTemplateCopyWith<$Res>  {
  factory $FormTemplateCopyWith(FormTemplate value, $Res Function(FormTemplate) _then) = _$FormTemplateCopyWithImpl;
@useResult
$Res call({
 String id, String name, String portal, List<TemplateField> fields, bool builtIn
});




}
/// @nodoc
class _$FormTemplateCopyWithImpl<$Res>
    implements $FormTemplateCopyWith<$Res> {
  _$FormTemplateCopyWithImpl(this._self, this._then);

  final FormTemplate _self;
  final $Res Function(FormTemplate) _then;

/// Create a copy of FormTemplate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? portal = null,Object? fields = null,Object? builtIn = null,}) {
  return _then(FormTemplate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,portal: null == portal ? _self.portal : portal // ignore: cast_nullable_to_non_nullable
as String,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<TemplateField>,builtIn: null == builtIn ? _self.builtIn : builtIn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FormTemplate].
extension FormTemplatePatterns on FormTemplate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FormTemplate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FormTemplate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FormTemplate value)  $default,){
final _that = this;
switch (_that) {
case _FormTemplate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FormTemplate value)?  $default,){
final _that = this;
switch (_that) {
case _FormTemplate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String portal,  List<TemplateField> fields,  bool builtIn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FormTemplate() when $default != null:
return $default(_that.id,_that.name,_that.portal,_that.fields,_that.builtIn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String portal,  List<TemplateField> fields,  bool builtIn)  $default,) {final _that = this;
switch (_that) {
case _FormTemplate():
return $default(_that.id,_that.name,_that.portal,_that.fields,_that.builtIn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String portal,  List<TemplateField> fields,  bool builtIn)?  $default,) {final _that = this;
switch (_that) {
case _FormTemplate() when $default != null:
return $default(_that.id,_that.name,_that.portal,_that.fields,_that.builtIn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FormTemplate implements FormTemplate {
  const _FormTemplate({required this.id, required this.name, this.portal = '',  List<TemplateField> fields = const [], this.builtIn = false}): _fields = fields;
  factory _FormTemplate.fromJson(Map<String, dynamic> json) => _$FormTemplateFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String portal;
 final  List<TemplateField> _fields;
@override@JsonKey() List<TemplateField> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}

@override@JsonKey() final  bool builtIn;

/// Create a copy of FormTemplate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FormTemplateCopyWith<_FormTemplate> get copyWith => __$FormTemplateCopyWithImpl<_FormTemplate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FormTemplateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FormTemplate&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.portal, portal) || other.portal == portal)&&const DeepCollectionEquality().equals(other.fields, _fields)&&(identical(other.builtIn, builtIn) || other.builtIn == builtIn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,portal,const DeepCollectionEquality().hash(_fields),builtIn);
}

@override
String toString() {
    return 'FormTemplate(id: $id, name: $name, portal: $portal, fields: $fields, builtIn: $builtIn)';
}


}

/// @nodoc
abstract mixin class _$FormTemplateCopyWith<$Res> implements $FormTemplateCopyWith<$Res> {
  factory _$FormTemplateCopyWith(_FormTemplate value, $Res Function(_FormTemplate) _then) = __$FormTemplateCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String portal, List<TemplateField> fields, bool builtIn
});




}
/// @nodoc
class __$FormTemplateCopyWithImpl<$Res>
    implements _$FormTemplateCopyWith<$Res> {
  __$FormTemplateCopyWithImpl(this._self, this._then);

  final _FormTemplate _self;
  final $Res Function(_FormTemplate) _then;

/// Create a copy of FormTemplate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? portal = null,Object? fields = null,Object? builtIn = null,}) {
  return _then(_FormTemplate(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,portal: null == portal ? _self.portal : portal // ignore: cast_nullable_to_non_nullable
as String,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<TemplateField>,builtIn: null == builtIn ? _self.builtIn : builtIn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
