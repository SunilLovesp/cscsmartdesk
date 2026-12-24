// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'document_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DocumentItem {

 String get id; String get displayName; String get relativePath; String get mimeType; int get sizeBytes; DocumentSource get source; DateTime get createdAt; String? get originalPath; String? get customerId; String? get serviceId; DocType get docType; String? get contentHash; DateTime? get expiresOn; DateTime? get lastOpenedAt; String get note; int get version;
/// Create a copy of DocumentItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DocumentItemCopyWith<DocumentItem> get copyWith => _$DocumentItemCopyWithImpl<DocumentItem>(this as DocumentItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DocumentItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DocumentItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.relativePath, _this.relativePath) || other.relativePath == _this.relativePath)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.originalPath, _this.originalPath) || other.originalPath == _this.originalPath)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.serviceId, _this.serviceId) || other.serviceId == _this.serviceId)&&(identical(other.docType, _this.docType) || other.docType == _this.docType)&&(identical(other.contentHash, _this.contentHash) || other.contentHash == _this.contentHash)&&(identical(other.expiresOn, _this.expiresOn) || other.expiresOn == _this.expiresOn)&&(identical(other.lastOpenedAt, _this.lastOpenedAt) || other.lastOpenedAt == _this.lastOpenedAt)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.version, _this.version) || other.version == _this.version));
}


@override
int get hashCode {
  final _this = this as DocumentItem;
  return Object.hash(runtimeType,_this.id,_this.displayName,_this.relativePath,_this.mimeType,_this.sizeBytes,_this.source,_this.createdAt,_this.originalPath,_this.customerId,_this.serviceId,_this.docType,_this.contentHash,_this.expiresOn,_this.lastOpenedAt,_this.note,_this.version);
}

@override
String toString() {
  final _this = this as DocumentItem;
  return 'DocumentItem(id: ${_this.id}, displayName: ${_this.displayName}, relativePath: ${_this.relativePath}, mimeType: ${_this.mimeType}, sizeBytes: ${_this.sizeBytes}, source: ${_this.source}, createdAt: ${_this.createdAt}, originalPath: ${_this.originalPath}, customerId: ${_this.customerId}, serviceId: ${_this.serviceId}, docType: ${_this.docType}, contentHash: ${_this.contentHash}, expiresOn: ${_this.expiresOn}, lastOpenedAt: ${_this.lastOpenedAt}, note: ${_this.note}, version: ${_this.version})';
}


}

/// @nodoc
abstract mixin class $DocumentItemCopyWith<$Res>  {
  factory $DocumentItemCopyWith(DocumentItem value, $Res Function(DocumentItem) _then) = _$DocumentItemCopyWithImpl;
@useResult
$Res call({
 String id, String displayName, String relativePath, String mimeType, int sizeBytes, DocumentSource source, DateTime createdAt, String? originalPath, String? customerId, String? serviceId, DocType docType, String? contentHash, DateTime? expiresOn, DateTime? lastOpenedAt, String note, int version
});




}
/// @nodoc
class _$DocumentItemCopyWithImpl<$Res>
    implements $DocumentItemCopyWith<$Res> {
  _$DocumentItemCopyWithImpl(this._self, this._then);

  final DocumentItem _self;
  final $Res Function(DocumentItem) _then;

/// Create a copy of DocumentItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? displayName = null,Object? relativePath = null,Object? mimeType = null,Object? sizeBytes = null,Object? source = null,Object? createdAt = null,Object? originalPath = freezed,Object? customerId = freezed,Object? serviceId = freezed,Object? docType = null,Object? contentHash = freezed,Object? expiresOn = freezed,Object? lastOpenedAt = freezed,Object? note = null,Object? version = null,}) {
  return _then(DocumentItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,relativePath: null == relativePath ? _self.relativePath : relativePath // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as DocumentSource,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,originalPath: freezed == originalPath ? _self.originalPath : originalPath // ignore: cast_nullable_to_non_nullable
as String?,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String?,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,docType: null == docType ? _self.docType : docType // ignore: cast_nullable_to_non_nullable
as DocType,contentHash: freezed == contentHash ? _self.contentHash : contentHash // ignore: cast_nullable_to_non_nullable
as String?,expiresOn: freezed == expiresOn ? _self.expiresOn : expiresOn // ignore: cast_nullable_to_non_nullable
as DateTime?,lastOpenedAt: freezed == lastOpenedAt ? _self.lastOpenedAt : lastOpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DocumentItem].
extension DocumentItemPatterns on DocumentItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DocumentItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DocumentItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DocumentItem value)  $default,){
final _that = this;
switch (_that) {
case _DocumentItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DocumentItem value)?  $default,){
final _that = this;
switch (_that) {
case _DocumentItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String displayName,  String relativePath,  String mimeType,  int sizeBytes,  DocumentSource source,  DateTime createdAt,  String? originalPath,  String? customerId,  String? serviceId,  DocType docType,  String? contentHash,  DateTime? expiresOn,  DateTime? lastOpenedAt,  String note,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DocumentItem() when $default != null:
return $default(_that.id,_that.displayName,_that.relativePath,_that.mimeType,_that.sizeBytes,_that.source,_that.createdAt,_that.originalPath,_that.customerId,_that.serviceId,_that.docType,_that.contentHash,_that.expiresOn,_that.lastOpenedAt,_that.note,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String displayName,  String relativePath,  String mimeType,  int sizeBytes,  DocumentSource source,  DateTime createdAt,  String? originalPath,  String? customerId,  String? serviceId,  DocType docType,  String? contentHash,  DateTime? expiresOn,  DateTime? lastOpenedAt,  String note,  int version)  $default,) {final _that = this;
switch (_that) {
case _DocumentItem():
return $default(_that.id,_that.displayName,_that.relativePath,_that.mimeType,_that.sizeBytes,_that.source,_that.createdAt,_that.originalPath,_that.customerId,_that.serviceId,_that.docType,_that.contentHash,_that.expiresOn,_that.lastOpenedAt,_that.note,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String displayName,  String relativePath,  String mimeType,  int sizeBytes,  DocumentSource source,  DateTime createdAt,  String? originalPath,  String? customerId,  String? serviceId,  DocType docType,  String? contentHash,  DateTime? expiresOn,  DateTime? lastOpenedAt,  String note,  int version)?  $default,) {final _that = this;
switch (_that) {
case _DocumentItem() when $default != null:
return $default(_that.id,_that.displayName,_that.relativePath,_that.mimeType,_that.sizeBytes,_that.source,_that.createdAt,_that.originalPath,_that.customerId,_that.serviceId,_that.docType,_that.contentHash,_that.expiresOn,_that.lastOpenedAt,_that.note,_that.version);case _:
  return null;

}
}

}

/// @nodoc


class _DocumentItem extends DocumentItem {
  const _DocumentItem({required this.id, required this.displayName, required this.relativePath, required this.mimeType, required this.sizeBytes, required this.source, required this.createdAt, this.originalPath, this.customerId, this.serviceId, this.docType = DocType.other, this.contentHash, this.expiresOn, this.lastOpenedAt, this.note = '', this.version = 1}): super._();
  

@override final  String id;
@override final  String displayName;
@override final  String relativePath;
@override final  String mimeType;
@override final  int sizeBytes;
@override final  DocumentSource source;
@override final  DateTime createdAt;
@override final  String? originalPath;
@override final  String? customerId;
@override final  String? serviceId;
@override@JsonKey() final  DocType docType;
@override final  String? contentHash;
@override final  DateTime? expiresOn;
@override final  DateTime? lastOpenedAt;
@override@JsonKey() final  String note;
@override@JsonKey() final  int version;

/// Create a copy of DocumentItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DocumentItemCopyWith<_DocumentItem> get copyWith => __$DocumentItemCopyWithImpl<_DocumentItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DocumentItem&&(identical(other.id, id) || other.id == id)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.relativePath, relativePath) || other.relativePath == relativePath)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.source, source) || other.source == source)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.originalPath, originalPath) || other.originalPath == originalPath)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.serviceId, serviceId) || other.serviceId == serviceId)&&(identical(other.docType, docType) || other.docType == docType)&&(identical(other.contentHash, contentHash) || other.contentHash == contentHash)&&(identical(other.expiresOn, expiresOn) || other.expiresOn == expiresOn)&&(identical(other.lastOpenedAt, lastOpenedAt) || other.lastOpenedAt == lastOpenedAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.version, version) || other.version == version));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,displayName,relativePath,mimeType,sizeBytes,source,createdAt,originalPath,customerId,serviceId,docType,contentHash,expiresOn,lastOpenedAt,note,version);
}

@override
String toString() {
    return 'DocumentItem(id: $id, displayName: $displayName, relativePath: $relativePath, mimeType: $mimeType, sizeBytes: $sizeBytes, source: $source, createdAt: $createdAt, originalPath: $originalPath, customerId: $customerId, serviceId: $serviceId, docType: $docType, contentHash: $contentHash, expiresOn: $expiresOn, lastOpenedAt: $lastOpenedAt, note: $note, version: $version)';
}


}

/// @nodoc
abstract mixin class _$DocumentItemCopyWith<$Res> implements $DocumentItemCopyWith<$Res> {
  factory _$DocumentItemCopyWith(_DocumentItem value, $Res Function(_DocumentItem) _then) = __$DocumentItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String displayName, String relativePath, String mimeType, int sizeBytes, DocumentSource source, DateTime createdAt, String? originalPath, String? customerId, String? serviceId, DocType docType, String? contentHash, DateTime? expiresOn, DateTime? lastOpenedAt, String note, int version
});




}
/// @nodoc
class __$DocumentItemCopyWithImpl<$Res>
    implements _$DocumentItemCopyWith<$Res> {
  __$DocumentItemCopyWithImpl(this._self, this._then);

  final _DocumentItem _self;
  final $Res Function(_DocumentItem) _then;

/// Create a copy of DocumentItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? displayName = null,Object? relativePath = null,Object? mimeType = null,Object? sizeBytes = null,Object? source = null,Object? createdAt = null,Object? originalPath = freezed,Object? customerId = freezed,Object? serviceId = freezed,Object? docType = null,Object? contentHash = freezed,Object? expiresOn = freezed,Object? lastOpenedAt = freezed,Object? note = null,Object? version = null,}) {
  return _then(_DocumentItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,relativePath: null == relativePath ? _self.relativePath : relativePath // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as DocumentSource,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,originalPath: freezed == originalPath ? _self.originalPath : originalPath // ignore: cast_nullable_to_non_nullable
as String?,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String?,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,docType: null == docType ? _self.docType : docType // ignore: cast_nullable_to_non_nullable
as DocType,contentHash: freezed == contentHash ? _self.contentHash : contentHash // ignore: cast_nullable_to_non_nullable
as String?,expiresOn: freezed == expiresOn ? _self.expiresOn : expiresOn // ignore: cast_nullable_to_non_nullable
as DateTime?,lastOpenedAt: freezed == lastOpenedAt ? _self.lastOpenedAt : lastOpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
