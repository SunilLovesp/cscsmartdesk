// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'crm_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ServiceApplication {

 String get id; String get customerId;/// e.g. "PAN card – new", "Income certificate".
 String get service; String get portal;/// Application / acknowledgement / URN number from the portal.
 String get referenceNumber;@ApplicationStatusConverter() ApplicationStatus get status; DateTime? get submittedOn;/// Expected delivery date.
 DateTime? get expectedOn; int get serviceChargePaise; int get governmentFeePaise; String get notes; DateTime get createdAt; DateTime get updatedAt;/// When it became approved, delivered, rejected or cancelled.
 DateTime? get closedOn;
/// Create a copy of ServiceApplication
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceApplicationCopyWith<ServiceApplication> get copyWith => _$ServiceApplicationCopyWithImpl<ServiceApplication>(this as ServiceApplication, _$identity);

  /// Serializes this ServiceApplication to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ServiceApplication;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceApplication&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.service, _this.service) || other.service == _this.service)&&(identical(other.portal, _this.portal) || other.portal == _this.portal)&&(identical(other.referenceNumber, _this.referenceNumber) || other.referenceNumber == _this.referenceNumber)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.submittedOn, _this.submittedOn) || other.submittedOn == _this.submittedOn)&&(identical(other.expectedOn, _this.expectedOn) || other.expectedOn == _this.expectedOn)&&(identical(other.serviceChargePaise, _this.serviceChargePaise) || other.serviceChargePaise == _this.serviceChargePaise)&&(identical(other.governmentFeePaise, _this.governmentFeePaise) || other.governmentFeePaise == _this.governmentFeePaise)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.closedOn, _this.closedOn) || other.closedOn == _this.closedOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServiceApplication;
  return Object.hash(runtimeType,_this.id,_this.customerId,_this.service,_this.portal,_this.referenceNumber,_this.status,_this.submittedOn,_this.expectedOn,_this.serviceChargePaise,_this.governmentFeePaise,_this.notes,_this.createdAt,_this.updatedAt,_this.closedOn);
}

@override
String toString() {
  final _this = this as ServiceApplication;
  return 'ServiceApplication(id: ${_this.id}, customerId: ${_this.customerId}, service: ${_this.service}, portal: ${_this.portal}, referenceNumber: ${_this.referenceNumber}, status: ${_this.status}, submittedOn: ${_this.submittedOn}, expectedOn: ${_this.expectedOn}, serviceChargePaise: ${_this.serviceChargePaise}, governmentFeePaise: ${_this.governmentFeePaise}, notes: ${_this.notes}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, closedOn: ${_this.closedOn})';
}


}

/// @nodoc
abstract mixin class $ServiceApplicationCopyWith<$Res>  {
  factory $ServiceApplicationCopyWith(ServiceApplication value, $Res Function(ServiceApplication) _then) = _$ServiceApplicationCopyWithImpl;
@useResult
$Res call({
 String id, String customerId, String service, String portal, String referenceNumber,@ApplicationStatusConverter() ApplicationStatus status, DateTime? submittedOn, DateTime? expectedOn, int serviceChargePaise, int governmentFeePaise, String notes, DateTime createdAt, DateTime updatedAt, DateTime? closedOn
});




}
/// @nodoc
class _$ServiceApplicationCopyWithImpl<$Res>
    implements $ServiceApplicationCopyWith<$Res> {
  _$ServiceApplicationCopyWithImpl(this._self, this._then);

  final ServiceApplication _self;
  final $Res Function(ServiceApplication) _then;

/// Create a copy of ServiceApplication
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? customerId = null,Object? service = null,Object? portal = null,Object? referenceNumber = null,Object? status = null,Object? submittedOn = freezed,Object? expectedOn = freezed,Object? serviceChargePaise = null,Object? governmentFeePaise = null,Object? notes = null,Object? createdAt = null,Object? updatedAt = null,Object? closedOn = freezed,}) {
  return _then(ServiceApplication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as String,portal: null == portal ? _self.portal : portal // ignore: cast_nullable_to_non_nullable
as String,referenceNumber: null == referenceNumber ? _self.referenceNumber : referenceNumber // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ApplicationStatus,submittedOn: freezed == submittedOn ? _self.submittedOn : submittedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,expectedOn: freezed == expectedOn ? _self.expectedOn : expectedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,serviceChargePaise: null == serviceChargePaise ? _self.serviceChargePaise : serviceChargePaise // ignore: cast_nullable_to_non_nullable
as int,governmentFeePaise: null == governmentFeePaise ? _self.governmentFeePaise : governmentFeePaise // ignore: cast_nullable_to_non_nullable
as int,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,closedOn: freezed == closedOn ? _self.closedOn : closedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceApplication].
extension ServiceApplicationPatterns on ServiceApplication {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceApplication value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceApplication() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceApplication value)  $default,){
final _that = this;
switch (_that) {
case _ServiceApplication():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceApplication value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceApplication() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String customerId,  String service,  String portal,  String referenceNumber, @ApplicationStatusConverter()  ApplicationStatus status,  DateTime? submittedOn,  DateTime? expectedOn,  int serviceChargePaise,  int governmentFeePaise,  String notes,  DateTime createdAt,  DateTime updatedAt,  DateTime? closedOn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceApplication() when $default != null:
return $default(_that.id,_that.customerId,_that.service,_that.portal,_that.referenceNumber,_that.status,_that.submittedOn,_that.expectedOn,_that.serviceChargePaise,_that.governmentFeePaise,_that.notes,_that.createdAt,_that.updatedAt,_that.closedOn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String customerId,  String service,  String portal,  String referenceNumber, @ApplicationStatusConverter()  ApplicationStatus status,  DateTime? submittedOn,  DateTime? expectedOn,  int serviceChargePaise,  int governmentFeePaise,  String notes,  DateTime createdAt,  DateTime updatedAt,  DateTime? closedOn)  $default,) {final _that = this;
switch (_that) {
case _ServiceApplication():
return $default(_that.id,_that.customerId,_that.service,_that.portal,_that.referenceNumber,_that.status,_that.submittedOn,_that.expectedOn,_that.serviceChargePaise,_that.governmentFeePaise,_that.notes,_that.createdAt,_that.updatedAt,_that.closedOn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String customerId,  String service,  String portal,  String referenceNumber, @ApplicationStatusConverter()  ApplicationStatus status,  DateTime? submittedOn,  DateTime? expectedOn,  int serviceChargePaise,  int governmentFeePaise,  String notes,  DateTime createdAt,  DateTime updatedAt,  DateTime? closedOn)?  $default,) {final _that = this;
switch (_that) {
case _ServiceApplication() when $default != null:
return $default(_that.id,_that.customerId,_that.service,_that.portal,_that.referenceNumber,_that.status,_that.submittedOn,_that.expectedOn,_that.serviceChargePaise,_that.governmentFeePaise,_that.notes,_that.createdAt,_that.updatedAt,_that.closedOn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServiceApplication extends ServiceApplication {
  const _ServiceApplication({required this.id, required this.customerId, required this.service, this.portal = '', this.referenceNumber = '', @ApplicationStatusConverter() this.status = ApplicationStatus.draft, this.submittedOn, this.expectedOn, this.serviceChargePaise = 0, this.governmentFeePaise = 0, this.notes = '', required this.createdAt, required this.updatedAt, this.closedOn}): super._();
  factory _ServiceApplication.fromJson(Map<String, dynamic> json) => _$ServiceApplicationFromJson(json);

@override final  String id;
@override final  String customerId;
/// e.g. "PAN card – new", "Income certificate".
@override final  String service;
@override@JsonKey() final  String portal;
/// Application / acknowledgement / URN number from the portal.
@override@JsonKey() final  String referenceNumber;
@override@JsonKey()@ApplicationStatusConverter() final  ApplicationStatus status;
@override final  DateTime? submittedOn;
/// Expected delivery date.
@override final  DateTime? expectedOn;
@override@JsonKey() final  int serviceChargePaise;
@override@JsonKey() final  int governmentFeePaise;
@override@JsonKey() final  String notes;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
/// When it became approved, delivered, rejected or cancelled.
@override final  DateTime? closedOn;

/// Create a copy of ServiceApplication
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceApplicationCopyWith<_ServiceApplication> get copyWith => __$ServiceApplicationCopyWithImpl<_ServiceApplication>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServiceApplicationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceApplication&&(identical(other.id, id) || other.id == id)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.service, service) || other.service == service)&&(identical(other.portal, portal) || other.portal == portal)&&(identical(other.referenceNumber, referenceNumber) || other.referenceNumber == referenceNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.submittedOn, submittedOn) || other.submittedOn == submittedOn)&&(identical(other.expectedOn, expectedOn) || other.expectedOn == expectedOn)&&(identical(other.serviceChargePaise, serviceChargePaise) || other.serviceChargePaise == serviceChargePaise)&&(identical(other.governmentFeePaise, governmentFeePaise) || other.governmentFeePaise == governmentFeePaise)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.closedOn, closedOn) || other.closedOn == closedOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,customerId,service,portal,referenceNumber,status,submittedOn,expectedOn,serviceChargePaise,governmentFeePaise,notes,createdAt,updatedAt,closedOn);
}

@override
String toString() {
    return 'ServiceApplication(id: $id, customerId: $customerId, service: $service, portal: $portal, referenceNumber: $referenceNumber, status: $status, submittedOn: $submittedOn, expectedOn: $expectedOn, serviceChargePaise: $serviceChargePaise, governmentFeePaise: $governmentFeePaise, notes: $notes, createdAt: $createdAt, updatedAt: $updatedAt, closedOn: $closedOn)';
}


}

/// @nodoc
abstract mixin class _$ServiceApplicationCopyWith<$Res> implements $ServiceApplicationCopyWith<$Res> {
  factory _$ServiceApplicationCopyWith(_ServiceApplication value, $Res Function(_ServiceApplication) _then) = __$ServiceApplicationCopyWithImpl;
@override @useResult
$Res call({
 String id, String customerId, String service, String portal, String referenceNumber,@ApplicationStatusConverter() ApplicationStatus status, DateTime? submittedOn, DateTime? expectedOn, int serviceChargePaise, int governmentFeePaise, String notes, DateTime createdAt, DateTime updatedAt, DateTime? closedOn
});




}
/// @nodoc
class __$ServiceApplicationCopyWithImpl<$Res>
    implements _$ServiceApplicationCopyWith<$Res> {
  __$ServiceApplicationCopyWithImpl(this._self, this._then);

  final _ServiceApplication _self;
  final $Res Function(_ServiceApplication) _then;

/// Create a copy of ServiceApplication
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? customerId = null,Object? service = null,Object? portal = null,Object? referenceNumber = null,Object? status = null,Object? submittedOn = freezed,Object? expectedOn = freezed,Object? serviceChargePaise = null,Object? governmentFeePaise = null,Object? notes = null,Object? createdAt = null,Object? updatedAt = null,Object? closedOn = freezed,}) {
  return _then(_ServiceApplication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as String,portal: null == portal ? _self.portal : portal // ignore: cast_nullable_to_non_nullable
as String,referenceNumber: null == referenceNumber ? _self.referenceNumber : referenceNumber // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ApplicationStatus,submittedOn: freezed == submittedOn ? _self.submittedOn : submittedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,expectedOn: freezed == expectedOn ? _self.expectedOn : expectedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,serviceChargePaise: null == serviceChargePaise ? _self.serviceChargePaise : serviceChargePaise // ignore: cast_nullable_to_non_nullable
as int,governmentFeePaise: null == governmentFeePaise ? _self.governmentFeePaise : governmentFeePaise // ignore: cast_nullable_to_non_nullable
as int,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,closedOn: freezed == closedOn ? _self.closedOn : closedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CustomerReminder {

 String get id; String get customerId; String? get applicationId; DateTime get dueAt; String get note; DateTime? get doneAt; DateTime? get notifiedAt; DateTime get createdAt;
/// Create a copy of CustomerReminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerReminderCopyWith<CustomerReminder> get copyWith => _$CustomerReminderCopyWithImpl<CustomerReminder>(this as CustomerReminder, _$identity);

  /// Serializes this CustomerReminder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerReminder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerReminder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.applicationId, _this.applicationId) || other.applicationId == _this.applicationId)&&(identical(other.dueAt, _this.dueAt) || other.dueAt == _this.dueAt)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.doneAt, _this.doneAt) || other.doneAt == _this.doneAt)&&(identical(other.notifiedAt, _this.notifiedAt) || other.notifiedAt == _this.notifiedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerReminder;
  return Object.hash(runtimeType,_this.id,_this.customerId,_this.applicationId,_this.dueAt,_this.note,_this.doneAt,_this.notifiedAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as CustomerReminder;
  return 'CustomerReminder(id: ${_this.id}, customerId: ${_this.customerId}, applicationId: ${_this.applicationId}, dueAt: ${_this.dueAt}, note: ${_this.note}, doneAt: ${_this.doneAt}, notifiedAt: ${_this.notifiedAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CustomerReminderCopyWith<$Res>  {
  factory $CustomerReminderCopyWith(CustomerReminder value, $Res Function(CustomerReminder) _then) = _$CustomerReminderCopyWithImpl;
@useResult
$Res call({
 String id, String customerId, String? applicationId, DateTime dueAt, String note, DateTime? doneAt, DateTime? notifiedAt, DateTime createdAt
});




}
/// @nodoc
class _$CustomerReminderCopyWithImpl<$Res>
    implements $CustomerReminderCopyWith<$Res> {
  _$CustomerReminderCopyWithImpl(this._self, this._then);

  final CustomerReminder _self;
  final $Res Function(CustomerReminder) _then;

/// Create a copy of CustomerReminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? customerId = null,Object? applicationId = freezed,Object? dueAt = null,Object? note = null,Object? doneAt = freezed,Object? notifiedAt = freezed,Object? createdAt = null,}) {
  return _then(CustomerReminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,applicationId: freezed == applicationId ? _self.applicationId : applicationId // ignore: cast_nullable_to_non_nullable
as String?,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,doneAt: freezed == doneAt ? _self.doneAt : doneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,notifiedAt: freezed == notifiedAt ? _self.notifiedAt : notifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerReminder].
extension CustomerReminderPatterns on CustomerReminder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerReminder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerReminder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerReminder value)  $default,){
final _that = this;
switch (_that) {
case _CustomerReminder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerReminder value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerReminder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String customerId,  String? applicationId,  DateTime dueAt,  String note,  DateTime? doneAt,  DateTime? notifiedAt,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerReminder() when $default != null:
return $default(_that.id,_that.customerId,_that.applicationId,_that.dueAt,_that.note,_that.doneAt,_that.notifiedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String customerId,  String? applicationId,  DateTime dueAt,  String note,  DateTime? doneAt,  DateTime? notifiedAt,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _CustomerReminder():
return $default(_that.id,_that.customerId,_that.applicationId,_that.dueAt,_that.note,_that.doneAt,_that.notifiedAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String customerId,  String? applicationId,  DateTime dueAt,  String note,  DateTime? doneAt,  DateTime? notifiedAt,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CustomerReminder() when $default != null:
return $default(_that.id,_that.customerId,_that.applicationId,_that.dueAt,_that.note,_that.doneAt,_that.notifiedAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerReminder extends CustomerReminder {
  const _CustomerReminder({required this.id, required this.customerId, this.applicationId, required this.dueAt, this.note = '', this.doneAt, this.notifiedAt, required this.createdAt}): super._();
  factory _CustomerReminder.fromJson(Map<String, dynamic> json) => _$CustomerReminderFromJson(json);

@override final  String id;
@override final  String customerId;
@override final  String? applicationId;
@override final  DateTime dueAt;
@override@JsonKey() final  String note;
@override final  DateTime? doneAt;
@override final  DateTime? notifiedAt;
@override final  DateTime createdAt;

/// Create a copy of CustomerReminder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerReminderCopyWith<_CustomerReminder> get copyWith => __$CustomerReminderCopyWithImpl<_CustomerReminder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerReminderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerReminder&&(identical(other.id, id) || other.id == id)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.applicationId, applicationId) || other.applicationId == applicationId)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.doneAt, doneAt) || other.doneAt == doneAt)&&(identical(other.notifiedAt, notifiedAt) || other.notifiedAt == notifiedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,customerId,applicationId,dueAt,note,doneAt,notifiedAt,createdAt);
}

@override
String toString() {
    return 'CustomerReminder(id: $id, customerId: $customerId, applicationId: $applicationId, dueAt: $dueAt, note: $note, doneAt: $doneAt, notifiedAt: $notifiedAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CustomerReminderCopyWith<$Res> implements $CustomerReminderCopyWith<$Res> {
  factory _$CustomerReminderCopyWith(_CustomerReminder value, $Res Function(_CustomerReminder) _then) = __$CustomerReminderCopyWithImpl;
@override @useResult
$Res call({
 String id, String customerId, String? applicationId, DateTime dueAt, String note, DateTime? doneAt, DateTime? notifiedAt, DateTime createdAt
});




}
/// @nodoc
class __$CustomerReminderCopyWithImpl<$Res>
    implements _$CustomerReminderCopyWith<$Res> {
  __$CustomerReminderCopyWithImpl(this._self, this._then);

  final _CustomerReminder _self;
  final $Res Function(_CustomerReminder) _then;

/// Create a copy of CustomerReminder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? customerId = null,Object? applicationId = freezed,Object? dueAt = null,Object? note = null,Object? doneAt = freezed,Object? notifiedAt = freezed,Object? createdAt = null,}) {
  return _then(_CustomerReminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,applicationId: freezed == applicationId ? _self.applicationId : applicationId // ignore: cast_nullable_to_non_nullable
as String?,dueAt: null == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,doneAt: freezed == doneAt ? _self.doneAt : doneAt // ignore: cast_nullable_to_non_nullable
as DateTime?,notifiedAt: freezed == notifiedAt ? _self.notifiedAt : notifiedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$CatalogService {

 String get id; String get name;/// Portal name as shown on applications (copied from the linked portal).
 String get portal; String? get portalId; int get serviceChargePaise; int get governmentFeePaise; int? get typicalDays; bool get archived;/// 'application' (tracked applications) or 'counter' (billed at the desk:
/// printing, photocopy…).
 String get serviceKind;/// What the price is per, e.g. "page".
 String get unit;/// One document per line.
 String get requiredDocuments; String get eligibility; String get instructions; String get feeNotes; String get officialUrl; String get sourceUrl; DateTime? get lastVerifiedOn;
/// Create a copy of CatalogService
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogServiceCopyWith<CatalogService> get copyWith => _$CatalogServiceCopyWithImpl<CatalogService>(this as CatalogService, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogService;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogService&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.portal, _this.portal) || other.portal == _this.portal)&&(identical(other.portalId, _this.portalId) || other.portalId == _this.portalId)&&(identical(other.serviceChargePaise, _this.serviceChargePaise) || other.serviceChargePaise == _this.serviceChargePaise)&&(identical(other.governmentFeePaise, _this.governmentFeePaise) || other.governmentFeePaise == _this.governmentFeePaise)&&(identical(other.typicalDays, _this.typicalDays) || other.typicalDays == _this.typicalDays)&&(identical(other.archived, _this.archived) || other.archived == _this.archived)&&(identical(other.serviceKind, _this.serviceKind) || other.serviceKind == _this.serviceKind)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.requiredDocuments, _this.requiredDocuments) || other.requiredDocuments == _this.requiredDocuments)&&(identical(other.eligibility, _this.eligibility) || other.eligibility == _this.eligibility)&&(identical(other.instructions, _this.instructions) || other.instructions == _this.instructions)&&(identical(other.feeNotes, _this.feeNotes) || other.feeNotes == _this.feeNotes)&&(identical(other.officialUrl, _this.officialUrl) || other.officialUrl == _this.officialUrl)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl)&&(identical(other.lastVerifiedOn, _this.lastVerifiedOn) || other.lastVerifiedOn == _this.lastVerifiedOn));
}


@override
int get hashCode {
  final _this = this as CatalogService;
  return Object.hash(runtimeType,_this.id,_this.name,_this.portal,_this.portalId,_this.serviceChargePaise,_this.governmentFeePaise,_this.typicalDays,_this.archived,_this.serviceKind,_this.unit,_this.requiredDocuments,_this.eligibility,_this.instructions,_this.feeNotes,_this.officialUrl,_this.sourceUrl,_this.lastVerifiedOn);
}

@override
String toString() {
  final _this = this as CatalogService;
  return 'CatalogService(id: ${_this.id}, name: ${_this.name}, portal: ${_this.portal}, portalId: ${_this.portalId}, serviceChargePaise: ${_this.serviceChargePaise}, governmentFeePaise: ${_this.governmentFeePaise}, typicalDays: ${_this.typicalDays}, archived: ${_this.archived}, serviceKind: ${_this.serviceKind}, unit: ${_this.unit}, requiredDocuments: ${_this.requiredDocuments}, eligibility: ${_this.eligibility}, instructions: ${_this.instructions}, feeNotes: ${_this.feeNotes}, officialUrl: ${_this.officialUrl}, sourceUrl: ${_this.sourceUrl}, lastVerifiedOn: ${_this.lastVerifiedOn})';
}


}

/// @nodoc
abstract mixin class $CatalogServiceCopyWith<$Res>  {
  factory $CatalogServiceCopyWith(CatalogService value, $Res Function(CatalogService) _then) = _$CatalogServiceCopyWithImpl;
@useResult
$Res call({
 String id, String name, String portal, String? portalId, int serviceChargePaise, int governmentFeePaise, int? typicalDays, bool archived, String serviceKind, String unit, String requiredDocuments, String eligibility, String instructions, String feeNotes, String officialUrl, String sourceUrl, DateTime? lastVerifiedOn
});




}
/// @nodoc
class _$CatalogServiceCopyWithImpl<$Res>
    implements $CatalogServiceCopyWith<$Res> {
  _$CatalogServiceCopyWithImpl(this._self, this._then);

  final CatalogService _self;
  final $Res Function(CatalogService) _then;

/// Create a copy of CatalogService
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? portal = null,Object? portalId = freezed,Object? serviceChargePaise = null,Object? governmentFeePaise = null,Object? typicalDays = freezed,Object? archived = null,Object? serviceKind = null,Object? unit = null,Object? requiredDocuments = null,Object? eligibility = null,Object? instructions = null,Object? feeNotes = null,Object? officialUrl = null,Object? sourceUrl = null,Object? lastVerifiedOn = freezed,}) {
  return _then(CatalogService(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,portal: null == portal ? _self.portal : portal // ignore: cast_nullable_to_non_nullable
as String,portalId: freezed == portalId ? _self.portalId : portalId // ignore: cast_nullable_to_non_nullable
as String?,serviceChargePaise: null == serviceChargePaise ? _self.serviceChargePaise : serviceChargePaise // ignore: cast_nullable_to_non_nullable
as int,governmentFeePaise: null == governmentFeePaise ? _self.governmentFeePaise : governmentFeePaise // ignore: cast_nullable_to_non_nullable
as int,typicalDays: freezed == typicalDays ? _self.typicalDays : typicalDays // ignore: cast_nullable_to_non_nullable
as int?,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,serviceKind: null == serviceKind ? _self.serviceKind : serviceKind // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,requiredDocuments: null == requiredDocuments ? _self.requiredDocuments : requiredDocuments // ignore: cast_nullable_to_non_nullable
as String,eligibility: null == eligibility ? _self.eligibility : eligibility // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,feeNotes: null == feeNotes ? _self.feeNotes : feeNotes // ignore: cast_nullable_to_non_nullable
as String,officialUrl: null == officialUrl ? _self.officialUrl : officialUrl // ignore: cast_nullable_to_non_nullable
as String,sourceUrl: null == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String,lastVerifiedOn: freezed == lastVerifiedOn ? _self.lastVerifiedOn : lastVerifiedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogService].
extension CatalogServicePatterns on CatalogService {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogService value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogService() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogService value)  $default,){
final _that = this;
switch (_that) {
case _CatalogService():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogService value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogService() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String portal,  String? portalId,  int serviceChargePaise,  int governmentFeePaise,  int? typicalDays,  bool archived,  String serviceKind,  String unit,  String requiredDocuments,  String eligibility,  String instructions,  String feeNotes,  String officialUrl,  String sourceUrl,  DateTime? lastVerifiedOn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogService() when $default != null:
return $default(_that.id,_that.name,_that.portal,_that.portalId,_that.serviceChargePaise,_that.governmentFeePaise,_that.typicalDays,_that.archived,_that.serviceKind,_that.unit,_that.requiredDocuments,_that.eligibility,_that.instructions,_that.feeNotes,_that.officialUrl,_that.sourceUrl,_that.lastVerifiedOn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String portal,  String? portalId,  int serviceChargePaise,  int governmentFeePaise,  int? typicalDays,  bool archived,  String serviceKind,  String unit,  String requiredDocuments,  String eligibility,  String instructions,  String feeNotes,  String officialUrl,  String sourceUrl,  DateTime? lastVerifiedOn)  $default,) {final _that = this;
switch (_that) {
case _CatalogService():
return $default(_that.id,_that.name,_that.portal,_that.portalId,_that.serviceChargePaise,_that.governmentFeePaise,_that.typicalDays,_that.archived,_that.serviceKind,_that.unit,_that.requiredDocuments,_that.eligibility,_that.instructions,_that.feeNotes,_that.officialUrl,_that.sourceUrl,_that.lastVerifiedOn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String portal,  String? portalId,  int serviceChargePaise,  int governmentFeePaise,  int? typicalDays,  bool archived,  String serviceKind,  String unit,  String requiredDocuments,  String eligibility,  String instructions,  String feeNotes,  String officialUrl,  String sourceUrl,  DateTime? lastVerifiedOn)?  $default,) {final _that = this;
switch (_that) {
case _CatalogService() when $default != null:
return $default(_that.id,_that.name,_that.portal,_that.portalId,_that.serviceChargePaise,_that.governmentFeePaise,_that.typicalDays,_that.archived,_that.serviceKind,_that.unit,_that.requiredDocuments,_that.eligibility,_that.instructions,_that.feeNotes,_that.officialUrl,_that.sourceUrl,_that.lastVerifiedOn);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogService extends CatalogService {
  const _CatalogService({required this.id, required this.name, this.portal = '', this.portalId, this.serviceChargePaise = 0, this.governmentFeePaise = 0, this.typicalDays, this.archived = false, this.serviceKind = 'application', this.unit = '', this.requiredDocuments = '', this.eligibility = '', this.instructions = '', this.feeNotes = '', this.officialUrl = '', this.sourceUrl = '', this.lastVerifiedOn}): super._();
  

@override final  String id;
@override final  String name;
/// Portal name as shown on applications (copied from the linked portal).
@override@JsonKey() final  String portal;
@override final  String? portalId;
@override@JsonKey() final  int serviceChargePaise;
@override@JsonKey() final  int governmentFeePaise;
@override final  int? typicalDays;
@override@JsonKey() final  bool archived;
/// 'application' (tracked applications) or 'counter' (billed at the desk:
/// printing, photocopy…).
@override@JsonKey() final  String serviceKind;
/// What the price is per, e.g. "page".
@override@JsonKey() final  String unit;
/// One document per line.
@override@JsonKey() final  String requiredDocuments;
@override@JsonKey() final  String eligibility;
@override@JsonKey() final  String instructions;
@override@JsonKey() final  String feeNotes;
@override@JsonKey() final  String officialUrl;
@override@JsonKey() final  String sourceUrl;
@override final  DateTime? lastVerifiedOn;

/// Create a copy of CatalogService
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogServiceCopyWith<_CatalogService> get copyWith => __$CatalogServiceCopyWithImpl<_CatalogService>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogService&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.portal, portal) || other.portal == portal)&&(identical(other.portalId, portalId) || other.portalId == portalId)&&(identical(other.serviceChargePaise, serviceChargePaise) || other.serviceChargePaise == serviceChargePaise)&&(identical(other.governmentFeePaise, governmentFeePaise) || other.governmentFeePaise == governmentFeePaise)&&(identical(other.typicalDays, typicalDays) || other.typicalDays == typicalDays)&&(identical(other.archived, archived) || other.archived == archived)&&(identical(other.serviceKind, serviceKind) || other.serviceKind == serviceKind)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.requiredDocuments, requiredDocuments) || other.requiredDocuments == requiredDocuments)&&(identical(other.eligibility, eligibility) || other.eligibility == eligibility)&&(identical(other.instructions, instructions) || other.instructions == instructions)&&(identical(other.feeNotes, feeNotes) || other.feeNotes == feeNotes)&&(identical(other.officialUrl, officialUrl) || other.officialUrl == officialUrl)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl)&&(identical(other.lastVerifiedOn, lastVerifiedOn) || other.lastVerifiedOn == lastVerifiedOn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,portal,portalId,serviceChargePaise,governmentFeePaise,typicalDays,archived,serviceKind,unit,requiredDocuments,eligibility,instructions,feeNotes,officialUrl,sourceUrl,lastVerifiedOn);
}

@override
String toString() {
    return 'CatalogService(id: $id, name: $name, portal: $portal, portalId: $portalId, serviceChargePaise: $serviceChargePaise, governmentFeePaise: $governmentFeePaise, typicalDays: $typicalDays, archived: $archived, serviceKind: $serviceKind, unit: $unit, requiredDocuments: $requiredDocuments, eligibility: $eligibility, instructions: $instructions, feeNotes: $feeNotes, officialUrl: $officialUrl, sourceUrl: $sourceUrl, lastVerifiedOn: $lastVerifiedOn)';
}


}

/// @nodoc
abstract mixin class _$CatalogServiceCopyWith<$Res> implements $CatalogServiceCopyWith<$Res> {
  factory _$CatalogServiceCopyWith(_CatalogService value, $Res Function(_CatalogService) _then) = __$CatalogServiceCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String portal, String? portalId, int serviceChargePaise, int governmentFeePaise, int? typicalDays, bool archived, String serviceKind, String unit, String requiredDocuments, String eligibility, String instructions, String feeNotes, String officialUrl, String sourceUrl, DateTime? lastVerifiedOn
});




}
/// @nodoc
class __$CatalogServiceCopyWithImpl<$Res>
    implements _$CatalogServiceCopyWith<$Res> {
  __$CatalogServiceCopyWithImpl(this._self, this._then);

  final _CatalogService _self;
  final $Res Function(_CatalogService) _then;

/// Create a copy of CatalogService
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? portal = null,Object? portalId = freezed,Object? serviceChargePaise = null,Object? governmentFeePaise = null,Object? typicalDays = freezed,Object? archived = null,Object? serviceKind = null,Object? unit = null,Object? requiredDocuments = null,Object? eligibility = null,Object? instructions = null,Object? feeNotes = null,Object? officialUrl = null,Object? sourceUrl = null,Object? lastVerifiedOn = freezed,}) {
  return _then(_CatalogService(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,portal: null == portal ? _self.portal : portal // ignore: cast_nullable_to_non_nullable
as String,portalId: freezed == portalId ? _self.portalId : portalId // ignore: cast_nullable_to_non_nullable
as String?,serviceChargePaise: null == serviceChargePaise ? _self.serviceChargePaise : serviceChargePaise // ignore: cast_nullable_to_non_nullable
as int,governmentFeePaise: null == governmentFeePaise ? _self.governmentFeePaise : governmentFeePaise // ignore: cast_nullable_to_non_nullable
as int,typicalDays: freezed == typicalDays ? _self.typicalDays : typicalDays // ignore: cast_nullable_to_non_nullable
as int?,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,serviceKind: null == serviceKind ? _self.serviceKind : serviceKind // ignore: cast_nullable_to_non_nullable
as String,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,requiredDocuments: null == requiredDocuments ? _self.requiredDocuments : requiredDocuments // ignore: cast_nullable_to_non_nullable
as String,eligibility: null == eligibility ? _self.eligibility : eligibility // ignore: cast_nullable_to_non_nullable
as String,instructions: null == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String,feeNotes: null == feeNotes ? _self.feeNotes : feeNotes // ignore: cast_nullable_to_non_nullable
as String,officialUrl: null == officialUrl ? _self.officialUrl : officialUrl // ignore: cast_nullable_to_non_nullable
as String,sourceUrl: null == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String,lastVerifiedOn: freezed == lastVerifiedOn ? _self.lastVerifiedOn : lastVerifiedOn // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$BillItem {

 String get description;/// Line total: quantity × unit price.
 int get amountPaise; int get quantity;/// Price per unit; null on lines from before v8 (one unit = the total).
 int? get unitPaise;@JsonKey(readValue: _readKind) BillLineKind get kind;/// Catalogue service the line came from, if any.
 String? get serviceId;
/// Create a copy of BillItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BillItemCopyWith<BillItem> get copyWith => _$BillItemCopyWithImpl<BillItem>(this as BillItem, _$identity);

  /// Serializes this BillItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BillItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BillItem&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.amountPaise, _this.amountPaise) || other.amountPaise == _this.amountPaise)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.unitPaise, _this.unitPaise) || other.unitPaise == _this.unitPaise)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.serviceId, _this.serviceId) || other.serviceId == _this.serviceId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BillItem;
  return Object.hash(runtimeType,_this.description,_this.amountPaise,_this.quantity,_this.unitPaise,_this.kind,_this.serviceId);
}

@override
String toString() {
  final _this = this as BillItem;
  return 'BillItem(description: ${_this.description}, amountPaise: ${_this.amountPaise}, quantity: ${_this.quantity}, unitPaise: ${_this.unitPaise}, kind: ${_this.kind}, serviceId: ${_this.serviceId})';
}


}

/// @nodoc
abstract mixin class $BillItemCopyWith<$Res>  {
  factory $BillItemCopyWith(BillItem value, $Res Function(BillItem) _then) = _$BillItemCopyWithImpl;
@useResult
$Res call({
 String description, int amountPaise, int quantity, int? unitPaise,@JsonKey(readValue: _readKind) BillLineKind kind, String? serviceId
});




}
/// @nodoc
class _$BillItemCopyWithImpl<$Res>
    implements $BillItemCopyWith<$Res> {
  _$BillItemCopyWithImpl(this._self, this._then);

  final BillItem _self;
  final $Res Function(BillItem) _then;

/// Create a copy of BillItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? description = null,Object? amountPaise = null,Object? quantity = null,Object? unitPaise = freezed,Object? kind = null,Object? serviceId = freezed,}) {
  return _then(BillItem(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPaise: freezed == unitPaise ? _self.unitPaise : unitPaise // ignore: cast_nullable_to_non_nullable
as int?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as BillLineKind,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BillItem].
extension BillItemPatterns on BillItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BillItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BillItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BillItem value)  $default,){
final _that = this;
switch (_that) {
case _BillItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BillItem value)?  $default,){
final _that = this;
switch (_that) {
case _BillItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String description,  int amountPaise,  int quantity,  int? unitPaise, @JsonKey(readValue: _readKind)  BillLineKind kind,  String? serviceId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BillItem() when $default != null:
return $default(_that.description,_that.amountPaise,_that.quantity,_that.unitPaise,_that.kind,_that.serviceId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String description,  int amountPaise,  int quantity,  int? unitPaise, @JsonKey(readValue: _readKind)  BillLineKind kind,  String? serviceId)  $default,) {final _that = this;
switch (_that) {
case _BillItem():
return $default(_that.description,_that.amountPaise,_that.quantity,_that.unitPaise,_that.kind,_that.serviceId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String description,  int amountPaise,  int quantity,  int? unitPaise, @JsonKey(readValue: _readKind)  BillLineKind kind,  String? serviceId)?  $default,) {final _that = this;
switch (_that) {
case _BillItem() when $default != null:
return $default(_that.description,_that.amountPaise,_that.quantity,_that.unitPaise,_that.kind,_that.serviceId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BillItem extends BillItem {
  const _BillItem({required this.description, required this.amountPaise, this.quantity = 1, this.unitPaise, @JsonKey(readValue: _readKind) this.kind = BillLineKind.service, this.serviceId}): super._();
  factory _BillItem.fromJson(Map<String, dynamic> json) => _$BillItemFromJson(json);

@override final  String description;
/// Line total: quantity × unit price.
@override final  int amountPaise;
@override@JsonKey() final  int quantity;
/// Price per unit; null on lines from before v8 (one unit = the total).
@override final  int? unitPaise;
@override@JsonKey(readValue: _readKind) final  BillLineKind kind;
/// Catalogue service the line came from, if any.
@override final  String? serviceId;

/// Create a copy of BillItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BillItemCopyWith<_BillItem> get copyWith => __$BillItemCopyWithImpl<_BillItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BillItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BillItem&&(identical(other.description, description) || other.description == description)&&(identical(other.amountPaise, amountPaise) || other.amountPaise == amountPaise)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPaise, unitPaise) || other.unitPaise == unitPaise)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.serviceId, serviceId) || other.serviceId == serviceId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,description,amountPaise,quantity,unitPaise,kind,serviceId);
}

@override
String toString() {
    return 'BillItem(description: $description, amountPaise: $amountPaise, quantity: $quantity, unitPaise: $unitPaise, kind: $kind, serviceId: $serviceId)';
}


}

/// @nodoc
abstract mixin class _$BillItemCopyWith<$Res> implements $BillItemCopyWith<$Res> {
  factory _$BillItemCopyWith(_BillItem value, $Res Function(_BillItem) _then) = __$BillItemCopyWithImpl;
@override @useResult
$Res call({
 String description, int amountPaise, int quantity, int? unitPaise,@JsonKey(readValue: _readKind) BillLineKind kind, String? serviceId
});




}
/// @nodoc
class __$BillItemCopyWithImpl<$Res>
    implements _$BillItemCopyWith<$Res> {
  __$BillItemCopyWithImpl(this._self, this._then);

  final _BillItem _self;
  final $Res Function(_BillItem) _then;

/// Create a copy of BillItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? description = null,Object? amountPaise = null,Object? quantity = null,Object? unitPaise = freezed,Object? kind = null,Object? serviceId = freezed,}) {
  return _then(_BillItem(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPaise: freezed == unitPaise ? _self.unitPaise : unitPaise // ignore: cast_nullable_to_non_nullable
as int?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as BillLineKind,serviceId: freezed == serviceId ? _self.serviceId : serviceId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CustomerBill {

 String get id;/// Null for a walk-in customer (see [walkInName]).
 String? get customerId; String? get applicationId; int get number; List<BillItem> get items; DateTime get billedOn; String get note; DateTime get createdAt;/// Raised automatically from an application's service charge and
/// government fee; kept in step when those change.
 bool get fromApplicationFees;/// Name printed on the receipt for walk-in customers (optional).
 String get walkInName;/// Discount on the centre's own charges (never on government fees).
 int get discountPaise;
/// Create a copy of CustomerBill
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerBillCopyWith<CustomerBill> get copyWith => _$CustomerBillCopyWithImpl<CustomerBill>(this as CustomerBill, _$identity);

  /// Serializes this CustomerBill to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerBill;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerBill&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.applicationId, _this.applicationId) || other.applicationId == _this.applicationId)&&(identical(other.number, _this.number) || other.number == _this.number)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.billedOn, _this.billedOn) || other.billedOn == _this.billedOn)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.fromApplicationFees, _this.fromApplicationFees) || other.fromApplicationFees == _this.fromApplicationFees)&&(identical(other.walkInName, _this.walkInName) || other.walkInName == _this.walkInName)&&(identical(other.discountPaise, _this.discountPaise) || other.discountPaise == _this.discountPaise));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerBill;
  return Object.hash(runtimeType,_this.id,_this.customerId,_this.applicationId,_this.number,const DeepCollectionEquality().hash(_this.items),_this.billedOn,_this.note,_this.createdAt,_this.fromApplicationFees,_this.walkInName,_this.discountPaise);
}

@override
String toString() {
  final _this = this as CustomerBill;
  return 'CustomerBill(id: ${_this.id}, customerId: ${_this.customerId}, applicationId: ${_this.applicationId}, number: ${_this.number}, items: ${_this.items}, billedOn: ${_this.billedOn}, note: ${_this.note}, createdAt: ${_this.createdAt}, fromApplicationFees: ${_this.fromApplicationFees}, walkInName: ${_this.walkInName}, discountPaise: ${_this.discountPaise})';
}


}

/// @nodoc
abstract mixin class $CustomerBillCopyWith<$Res>  {
  factory $CustomerBillCopyWith(CustomerBill value, $Res Function(CustomerBill) _then) = _$CustomerBillCopyWithImpl;
@useResult
$Res call({
 String id, String? customerId, String? applicationId, int number, List<BillItem> items, DateTime billedOn, String note, DateTime createdAt, bool fromApplicationFees, String walkInName, int discountPaise
});




}
/// @nodoc
class _$CustomerBillCopyWithImpl<$Res>
    implements $CustomerBillCopyWith<$Res> {
  _$CustomerBillCopyWithImpl(this._self, this._then);

  final CustomerBill _self;
  final $Res Function(CustomerBill) _then;

/// Create a copy of CustomerBill
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? customerId = freezed,Object? applicationId = freezed,Object? number = null,Object? items = null,Object? billedOn = null,Object? note = null,Object? createdAt = null,Object? fromApplicationFees = null,Object? walkInName = null,Object? discountPaise = null,}) {
  return _then(CustomerBill(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String?,applicationId: freezed == applicationId ? _self.applicationId : applicationId // ignore: cast_nullable_to_non_nullable
as String?,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<BillItem>,billedOn: null == billedOn ? _self.billedOn : billedOn // ignore: cast_nullable_to_non_nullable
as DateTime,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,fromApplicationFees: null == fromApplicationFees ? _self.fromApplicationFees : fromApplicationFees // ignore: cast_nullable_to_non_nullable
as bool,walkInName: null == walkInName ? _self.walkInName : walkInName // ignore: cast_nullable_to_non_nullable
as String,discountPaise: null == discountPaise ? _self.discountPaise : discountPaise // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerBill].
extension CustomerBillPatterns on CustomerBill {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerBill value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerBill() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerBill value)  $default,){
final _that = this;
switch (_that) {
case _CustomerBill():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerBill value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerBill() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? customerId,  String? applicationId,  int number,  List<BillItem> items,  DateTime billedOn,  String note,  DateTime createdAt,  bool fromApplicationFees,  String walkInName,  int discountPaise)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerBill() when $default != null:
return $default(_that.id,_that.customerId,_that.applicationId,_that.number,_that.items,_that.billedOn,_that.note,_that.createdAt,_that.fromApplicationFees,_that.walkInName,_that.discountPaise);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? customerId,  String? applicationId,  int number,  List<BillItem> items,  DateTime billedOn,  String note,  DateTime createdAt,  bool fromApplicationFees,  String walkInName,  int discountPaise)  $default,) {final _that = this;
switch (_that) {
case _CustomerBill():
return $default(_that.id,_that.customerId,_that.applicationId,_that.number,_that.items,_that.billedOn,_that.note,_that.createdAt,_that.fromApplicationFees,_that.walkInName,_that.discountPaise);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? customerId,  String? applicationId,  int number,  List<BillItem> items,  DateTime billedOn,  String note,  DateTime createdAt,  bool fromApplicationFees,  String walkInName,  int discountPaise)?  $default,) {final _that = this;
switch (_that) {
case _CustomerBill() when $default != null:
return $default(_that.id,_that.customerId,_that.applicationId,_that.number,_that.items,_that.billedOn,_that.note,_that.createdAt,_that.fromApplicationFees,_that.walkInName,_that.discountPaise);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerBill extends CustomerBill {
  const _CustomerBill({required this.id, this.customerId, this.applicationId, required this.number, required  List<BillItem> items, required this.billedOn, this.note = '', required this.createdAt, this.fromApplicationFees = false, this.walkInName = '', this.discountPaise = 0}): _items = items,super._();
  factory _CustomerBill.fromJson(Map<String, dynamic> json) => _$CustomerBillFromJson(json);

@override final  String id;
/// Null for a walk-in customer (see [walkInName]).
@override final  String? customerId;
@override final  String? applicationId;
@override final  int number;
 final  List<BillItem> _items;
@override List<BillItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  DateTime billedOn;
@override@JsonKey() final  String note;
@override final  DateTime createdAt;
/// Raised automatically from an application's service charge and
/// government fee; kept in step when those change.
@override@JsonKey() final  bool fromApplicationFees;
/// Name printed on the receipt for walk-in customers (optional).
@override@JsonKey() final  String walkInName;
/// Discount on the centre's own charges (never on government fees).
@override@JsonKey() final  int discountPaise;

/// Create a copy of CustomerBill
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerBillCopyWith<_CustomerBill> get copyWith => __$CustomerBillCopyWithImpl<_CustomerBill>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerBillToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerBill&&(identical(other.id, id) || other.id == id)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.applicationId, applicationId) || other.applicationId == applicationId)&&(identical(other.number, number) || other.number == number)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.billedOn, billedOn) || other.billedOn == billedOn)&&(identical(other.note, note) || other.note == note)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.fromApplicationFees, fromApplicationFees) || other.fromApplicationFees == fromApplicationFees)&&(identical(other.walkInName, walkInName) || other.walkInName == walkInName)&&(identical(other.discountPaise, discountPaise) || other.discountPaise == discountPaise));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,customerId,applicationId,number,const DeepCollectionEquality().hash(_items),billedOn,note,createdAt,fromApplicationFees,walkInName,discountPaise);
}

@override
String toString() {
    return 'CustomerBill(id: $id, customerId: $customerId, applicationId: $applicationId, number: $number, items: $items, billedOn: $billedOn, note: $note, createdAt: $createdAt, fromApplicationFees: $fromApplicationFees, walkInName: $walkInName, discountPaise: $discountPaise)';
}


}

/// @nodoc
abstract mixin class _$CustomerBillCopyWith<$Res> implements $CustomerBillCopyWith<$Res> {
  factory _$CustomerBillCopyWith(_CustomerBill value, $Res Function(_CustomerBill) _then) = __$CustomerBillCopyWithImpl;
@override @useResult
$Res call({
 String id, String? customerId, String? applicationId, int number, List<BillItem> items, DateTime billedOn, String note, DateTime createdAt, bool fromApplicationFees, String walkInName, int discountPaise
});




}
/// @nodoc
class __$CustomerBillCopyWithImpl<$Res>
    implements _$CustomerBillCopyWith<$Res> {
  __$CustomerBillCopyWithImpl(this._self, this._then);

  final _CustomerBill _self;
  final $Res Function(_CustomerBill) _then;

/// Create a copy of CustomerBill
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? customerId = freezed,Object? applicationId = freezed,Object? number = null,Object? items = null,Object? billedOn = null,Object? note = null,Object? createdAt = null,Object? fromApplicationFees = null,Object? walkInName = null,Object? discountPaise = null,}) {
  return _then(_CustomerBill(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String?,applicationId: freezed == applicationId ? _self.applicationId : applicationId // ignore: cast_nullable_to_non_nullable
as String?,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<BillItem>,billedOn: null == billedOn ? _self.billedOn : billedOn // ignore: cast_nullable_to_non_nullable
as DateTime,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,fromApplicationFees: null == fromApplicationFees ? _self.fromApplicationFees : fromApplicationFees // ignore: cast_nullable_to_non_nullable
as bool,walkInName: null == walkInName ? _self.walkInName : walkInName // ignore: cast_nullable_to_non_nullable
as String,discountPaise: null == discountPaise ? _self.discountPaise : discountPaise // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CustomerPayment {

 String get id;/// Null for walk-in bills.
 String? get customerId; String get billId; int get amountPaise; PaymentMethod get method;/// UPI transaction id, cheque number …
 String get reference; String get note; DateTime get receivedAt;
/// Create a copy of CustomerPayment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerPaymentCopyWith<CustomerPayment> get copyWith => _$CustomerPaymentCopyWithImpl<CustomerPayment>(this as CustomerPayment, _$identity);

  /// Serializes this CustomerPayment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerPayment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerPayment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.billId, _this.billId) || other.billId == _this.billId)&&(identical(other.amountPaise, _this.amountPaise) || other.amountPaise == _this.amountPaise)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.reference, _this.reference) || other.reference == _this.reference)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.receivedAt, _this.receivedAt) || other.receivedAt == _this.receivedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerPayment;
  return Object.hash(runtimeType,_this.id,_this.customerId,_this.billId,_this.amountPaise,_this.method,_this.reference,_this.note,_this.receivedAt);
}

@override
String toString() {
  final _this = this as CustomerPayment;
  return 'CustomerPayment(id: ${_this.id}, customerId: ${_this.customerId}, billId: ${_this.billId}, amountPaise: ${_this.amountPaise}, method: ${_this.method}, reference: ${_this.reference}, note: ${_this.note}, receivedAt: ${_this.receivedAt})';
}


}

/// @nodoc
abstract mixin class $CustomerPaymentCopyWith<$Res>  {
  factory $CustomerPaymentCopyWith(CustomerPayment value, $Res Function(CustomerPayment) _then) = _$CustomerPaymentCopyWithImpl;
@useResult
$Res call({
 String id, String? customerId, String billId, int amountPaise, PaymentMethod method, String reference, String note, DateTime receivedAt
});




}
/// @nodoc
class _$CustomerPaymentCopyWithImpl<$Res>
    implements $CustomerPaymentCopyWith<$Res> {
  _$CustomerPaymentCopyWithImpl(this._self, this._then);

  final CustomerPayment _self;
  final $Res Function(CustomerPayment) _then;

/// Create a copy of CustomerPayment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? customerId = freezed,Object? billId = null,Object? amountPaise = null,Object? method = null,Object? reference = null,Object? note = null,Object? receivedAt = null,}) {
  return _then(CustomerPayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String?,billId: null == billId ? _self.billId : billId // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethod,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,receivedAt: null == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerPayment].
extension CustomerPaymentPatterns on CustomerPayment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerPayment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerPayment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerPayment value)  $default,){
final _that = this;
switch (_that) {
case _CustomerPayment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerPayment value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerPayment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? customerId,  String billId,  int amountPaise,  PaymentMethod method,  String reference,  String note,  DateTime receivedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerPayment() when $default != null:
return $default(_that.id,_that.customerId,_that.billId,_that.amountPaise,_that.method,_that.reference,_that.note,_that.receivedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? customerId,  String billId,  int amountPaise,  PaymentMethod method,  String reference,  String note,  DateTime receivedAt)  $default,) {final _that = this;
switch (_that) {
case _CustomerPayment():
return $default(_that.id,_that.customerId,_that.billId,_that.amountPaise,_that.method,_that.reference,_that.note,_that.receivedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? customerId,  String billId,  int amountPaise,  PaymentMethod method,  String reference,  String note,  DateTime receivedAt)?  $default,) {final _that = this;
switch (_that) {
case _CustomerPayment() when $default != null:
return $default(_that.id,_that.customerId,_that.billId,_that.amountPaise,_that.method,_that.reference,_that.note,_that.receivedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerPayment implements CustomerPayment {
  const _CustomerPayment({required this.id, this.customerId, required this.billId, required this.amountPaise, this.method = PaymentMethod.cash, this.reference = '', this.note = '', required this.receivedAt});
  factory _CustomerPayment.fromJson(Map<String, dynamic> json) => _$CustomerPaymentFromJson(json);

@override final  String id;
/// Null for walk-in bills.
@override final  String? customerId;
@override final  String billId;
@override final  int amountPaise;
@override@JsonKey() final  PaymentMethod method;
/// UPI transaction id, cheque number …
@override@JsonKey() final  String reference;
@override@JsonKey() final  String note;
@override final  DateTime receivedAt;

/// Create a copy of CustomerPayment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerPaymentCopyWith<_CustomerPayment> get copyWith => __$CustomerPaymentCopyWithImpl<_CustomerPayment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerPaymentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerPayment&&(identical(other.id, id) || other.id == id)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.billId, billId) || other.billId == billId)&&(identical(other.amountPaise, amountPaise) || other.amountPaise == amountPaise)&&(identical(other.method, method) || other.method == method)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.note, note) || other.note == note)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,customerId,billId,amountPaise,method,reference,note,receivedAt);
}

@override
String toString() {
    return 'CustomerPayment(id: $id, customerId: $customerId, billId: $billId, amountPaise: $amountPaise, method: $method, reference: $reference, note: $note, receivedAt: $receivedAt)';
}


}

/// @nodoc
abstract mixin class _$CustomerPaymentCopyWith<$Res> implements $CustomerPaymentCopyWith<$Res> {
  factory _$CustomerPaymentCopyWith(_CustomerPayment value, $Res Function(_CustomerPayment) _then) = __$CustomerPaymentCopyWithImpl;
@override @useResult
$Res call({
 String id, String? customerId, String billId, int amountPaise, PaymentMethod method, String reference, String note, DateTime receivedAt
});




}
/// @nodoc
class __$CustomerPaymentCopyWithImpl<$Res>
    implements _$CustomerPaymentCopyWith<$Res> {
  __$CustomerPaymentCopyWithImpl(this._self, this._then);

  final _CustomerPayment _self;
  final $Res Function(_CustomerPayment) _then;

/// Create a copy of CustomerPayment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? customerId = freezed,Object? billId = null,Object? amountPaise = null,Object? method = null,Object? reference = null,Object? note = null,Object? receivedAt = null,}) {
  return _then(_CustomerPayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String?,billId: null == billId ? _self.billId : billId // ignore: cast_nullable_to_non_nullable
as String,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethod,reference: null == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,receivedAt: null == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$CustomerNote {

 String get id; String get customerId; String get text; bool get pinned; DateTime get createdAt; DateTime get updatedAt;
/// Create a copy of CustomerNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerNoteCopyWith<CustomerNote> get copyWith => _$CustomerNoteCopyWithImpl<CustomerNote>(this as CustomerNote, _$identity);

  /// Serializes this CustomerNote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerNote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerNote&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.pinned, _this.pinned) || other.pinned == _this.pinned)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerNote;
  return Object.hash(runtimeType,_this.id,_this.customerId,_this.text,_this.pinned,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as CustomerNote;
  return 'CustomerNote(id: ${_this.id}, customerId: ${_this.customerId}, text: ${_this.text}, pinned: ${_this.pinned}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $CustomerNoteCopyWith<$Res>  {
  factory $CustomerNoteCopyWith(CustomerNote value, $Res Function(CustomerNote) _then) = _$CustomerNoteCopyWithImpl;
@useResult
$Res call({
 String id, String customerId, String text, bool pinned, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class _$CustomerNoteCopyWithImpl<$Res>
    implements $CustomerNoteCopyWith<$Res> {
  _$CustomerNoteCopyWithImpl(this._self, this._then);

  final CustomerNote _self;
  final $Res Function(CustomerNote) _then;

/// Create a copy of CustomerNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? customerId = null,Object? text = null,Object? pinned = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(CustomerNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerNote].
extension CustomerNotePatterns on CustomerNote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerNote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerNote value)  $default,){
final _that = this;
switch (_that) {
case _CustomerNote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerNote value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerNote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String customerId,  String text,  bool pinned,  DateTime createdAt,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerNote() when $default != null:
return $default(_that.id,_that.customerId,_that.text,_that.pinned,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String customerId,  String text,  bool pinned,  DateTime createdAt,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CustomerNote():
return $default(_that.id,_that.customerId,_that.text,_that.pinned,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String customerId,  String text,  bool pinned,  DateTime createdAt,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CustomerNote() when $default != null:
return $default(_that.id,_that.customerId,_that.text,_that.pinned,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerNote implements CustomerNote {
  const _CustomerNote({required this.id, required this.customerId, required this.text, this.pinned = false, required this.createdAt, required this.updatedAt});
  factory _CustomerNote.fromJson(Map<String, dynamic> json) => _$CustomerNoteFromJson(json);

@override final  String id;
@override final  String customerId;
@override final  String text;
@override@JsonKey() final  bool pinned;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;

/// Create a copy of CustomerNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerNoteCopyWith<_CustomerNote> get copyWith => __$CustomerNoteCopyWithImpl<_CustomerNote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerNoteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerNote&&(identical(other.id, id) || other.id == id)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.text, text) || other.text == text)&&(identical(other.pinned, pinned) || other.pinned == pinned)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,customerId,text,pinned,createdAt,updatedAt);
}

@override
String toString() {
    return 'CustomerNote(id: $id, customerId: $customerId, text: $text, pinned: $pinned, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CustomerNoteCopyWith<$Res> implements $CustomerNoteCopyWith<$Res> {
  factory _$CustomerNoteCopyWith(_CustomerNote value, $Res Function(_CustomerNote) _then) = __$CustomerNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String customerId, String text, bool pinned, DateTime createdAt, DateTime updatedAt
});




}
/// @nodoc
class __$CustomerNoteCopyWithImpl<$Res>
    implements _$CustomerNoteCopyWith<$Res> {
  __$CustomerNoteCopyWithImpl(this._self, this._then);

  final _CustomerNote _self;
  final $Res Function(_CustomerNote) _then;

/// Create a copy of CustomerNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? customerId = null,Object? text = null,Object? pinned = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_CustomerNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$CustomerFile {

 String get id; String get customerId; String get fileName;/// What the document is, e.g. "PAN card", "Photo", "Ration card".
 String get title; String get note; CustomerFileKind get kind; int get sizeBytes; DateTime get addedAt; DateTime? get expiresAt;
/// Create a copy of CustomerFile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerFileCopyWith<CustomerFile> get copyWith => _$CustomerFileCopyWithImpl<CustomerFile>(this as CustomerFile, _$identity);

  /// Serializes this CustomerFile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerFile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerFile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerFile;
  return Object.hash(runtimeType,_this.id,_this.customerId,_this.fileName,_this.title,_this.note,_this.kind,_this.sizeBytes,_this.addedAt,_this.expiresAt);
}

@override
String toString() {
  final _this = this as CustomerFile;
  return 'CustomerFile(id: ${_this.id}, customerId: ${_this.customerId}, fileName: ${_this.fileName}, title: ${_this.title}, note: ${_this.note}, kind: ${_this.kind}, sizeBytes: ${_this.sizeBytes}, addedAt: ${_this.addedAt}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $CustomerFileCopyWith<$Res>  {
  factory $CustomerFileCopyWith(CustomerFile value, $Res Function(CustomerFile) _then) = _$CustomerFileCopyWithImpl;
@useResult
$Res call({
 String id, String customerId, String fileName, String title, String note, CustomerFileKind kind, int sizeBytes, DateTime addedAt, DateTime? expiresAt
});




}
/// @nodoc
class _$CustomerFileCopyWithImpl<$Res>
    implements $CustomerFileCopyWith<$Res> {
  _$CustomerFileCopyWithImpl(this._self, this._then);

  final CustomerFile _self;
  final $Res Function(CustomerFile) _then;

/// Create a copy of CustomerFile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? customerId = null,Object? fileName = null,Object? title = null,Object? note = null,Object? kind = null,Object? sizeBytes = null,Object? addedAt = null,Object? expiresAt = freezed,}) {
  return _then(CustomerFile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CustomerFileKind,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerFile].
extension CustomerFilePatterns on CustomerFile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerFile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerFile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerFile value)  $default,){
final _that = this;
switch (_that) {
case _CustomerFile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerFile value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerFile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String customerId,  String fileName,  String title,  String note,  CustomerFileKind kind,  int sizeBytes,  DateTime addedAt,  DateTime? expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerFile() when $default != null:
return $default(_that.id,_that.customerId,_that.fileName,_that.title,_that.note,_that.kind,_that.sizeBytes,_that.addedAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String customerId,  String fileName,  String title,  String note,  CustomerFileKind kind,  int sizeBytes,  DateTime addedAt,  DateTime? expiresAt)  $default,) {final _that = this;
switch (_that) {
case _CustomerFile():
return $default(_that.id,_that.customerId,_that.fileName,_that.title,_that.note,_that.kind,_that.sizeBytes,_that.addedAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String customerId,  String fileName,  String title,  String note,  CustomerFileKind kind,  int sizeBytes,  DateTime addedAt,  DateTime? expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _CustomerFile() when $default != null:
return $default(_that.id,_that.customerId,_that.fileName,_that.title,_that.note,_that.kind,_that.sizeBytes,_that.addedAt,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerFile implements CustomerFile {
  const _CustomerFile({required this.id, required this.customerId, required this.fileName, this.title = '', this.note = '', this.kind = CustomerFileKind.other, required this.sizeBytes, required this.addedAt, this.expiresAt});
  factory _CustomerFile.fromJson(Map<String, dynamic> json) => _$CustomerFileFromJson(json);

@override final  String id;
@override final  String customerId;
@override final  String fileName;
/// What the document is, e.g. "PAN card", "Photo", "Ration card".
@override@JsonKey() final  String title;
@override@JsonKey() final  String note;
@override@JsonKey() final  CustomerFileKind kind;
@override final  int sizeBytes;
@override final  DateTime addedAt;
@override final  DateTime? expiresAt;

/// Create a copy of CustomerFile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerFileCopyWith<_CustomerFile> get copyWith => __$CustomerFileCopyWithImpl<_CustomerFile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerFileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerFile&&(identical(other.id, id) || other.id == id)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.title, title) || other.title == title)&&(identical(other.note, note) || other.note == note)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,customerId,fileName,title,note,kind,sizeBytes,addedAt,expiresAt);
}

@override
String toString() {
    return 'CustomerFile(id: $id, customerId: $customerId, fileName: $fileName, title: $title, note: $note, kind: $kind, sizeBytes: $sizeBytes, addedAt: $addedAt, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$CustomerFileCopyWith<$Res> implements $CustomerFileCopyWith<$Res> {
  factory _$CustomerFileCopyWith(_CustomerFile value, $Res Function(_CustomerFile) _then) = __$CustomerFileCopyWithImpl;
@override @useResult
$Res call({
 String id, String customerId, String fileName, String title, String note, CustomerFileKind kind, int sizeBytes, DateTime addedAt, DateTime? expiresAt
});




}
/// @nodoc
class __$CustomerFileCopyWithImpl<$Res>
    implements _$CustomerFileCopyWith<$Res> {
  __$CustomerFileCopyWithImpl(this._self, this._then);

  final _CustomerFile _self;
  final $Res Function(_CustomerFile) _then;

/// Create a copy of CustomerFile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? customerId = null,Object? fileName = null,Object? title = null,Object? note = null,Object? kind = null,Object? sizeBytes = null,Object? addedAt = null,Object? expiresAt = freezed,}) {
  return _then(_CustomerFile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CustomerFileKind,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$CustomerEvent {

 String get id; String get customerId; CustomerEventKind get kind; String get text; DateTime get at;
/// Create a copy of CustomerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CustomerEventCopyWith<CustomerEvent> get copyWith => _$CustomerEventCopyWithImpl<CustomerEvent>(this as CustomerEvent, _$identity);

  /// Serializes this CustomerEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CustomerEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CustomerEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.at, _this.at) || other.at == _this.at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CustomerEvent;
  return Object.hash(runtimeType,_this.id,_this.customerId,_this.kind,_this.text,_this.at);
}

@override
String toString() {
  final _this = this as CustomerEvent;
  return 'CustomerEvent(id: ${_this.id}, customerId: ${_this.customerId}, kind: ${_this.kind}, text: ${_this.text}, at: ${_this.at})';
}


}

/// @nodoc
abstract mixin class $CustomerEventCopyWith<$Res>  {
  factory $CustomerEventCopyWith(CustomerEvent value, $Res Function(CustomerEvent) _then) = _$CustomerEventCopyWithImpl;
@useResult
$Res call({
 String id, String customerId, CustomerEventKind kind, String text, DateTime at
});




}
/// @nodoc
class _$CustomerEventCopyWithImpl<$Res>
    implements $CustomerEventCopyWith<$Res> {
  _$CustomerEventCopyWithImpl(this._self, this._then);

  final CustomerEvent _self;
  final $Res Function(CustomerEvent) _then;

/// Create a copy of CustomerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? customerId = null,Object? kind = null,Object? text = null,Object? at = null,}) {
  return _then(CustomerEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CustomerEventKind,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CustomerEvent].
extension CustomerEventPatterns on CustomerEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CustomerEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CustomerEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CustomerEvent value)  $default,){
final _that = this;
switch (_that) {
case _CustomerEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CustomerEvent value)?  $default,){
final _that = this;
switch (_that) {
case _CustomerEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String customerId,  CustomerEventKind kind,  String text,  DateTime at)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CustomerEvent() when $default != null:
return $default(_that.id,_that.customerId,_that.kind,_that.text,_that.at);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String customerId,  CustomerEventKind kind,  String text,  DateTime at)  $default,) {final _that = this;
switch (_that) {
case _CustomerEvent():
return $default(_that.id,_that.customerId,_that.kind,_that.text,_that.at);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String customerId,  CustomerEventKind kind,  String text,  DateTime at)?  $default,) {final _that = this;
switch (_that) {
case _CustomerEvent() when $default != null:
return $default(_that.id,_that.customerId,_that.kind,_that.text,_that.at);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CustomerEvent implements CustomerEvent {
  const _CustomerEvent({required this.id, required this.customerId, required this.kind, required this.text, required this.at});
  factory _CustomerEvent.fromJson(Map<String, dynamic> json) => _$CustomerEventFromJson(json);

@override final  String id;
@override final  String customerId;
@override final  CustomerEventKind kind;
@override final  String text;
@override final  DateTime at;

/// Create a copy of CustomerEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CustomerEventCopyWith<_CustomerEvent> get copyWith => __$CustomerEventCopyWithImpl<_CustomerEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CustomerEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CustomerEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.text, text) || other.text == text)&&(identical(other.at, at) || other.at == at));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,customerId,kind,text,at);
}

@override
String toString() {
    return 'CustomerEvent(id: $id, customerId: $customerId, kind: $kind, text: $text, at: $at)';
}


}

/// @nodoc
abstract mixin class _$CustomerEventCopyWith<$Res> implements $CustomerEventCopyWith<$Res> {
  factory _$CustomerEventCopyWith(_CustomerEvent value, $Res Function(_CustomerEvent) _then) = __$CustomerEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String customerId, CustomerEventKind kind, String text, DateTime at
});




}
/// @nodoc
class __$CustomerEventCopyWithImpl<$Res>
    implements _$CustomerEventCopyWith<$Res> {
  __$CustomerEventCopyWithImpl(this._self, this._then);

  final _CustomerEvent _self;
  final $Res Function(_CustomerEvent) _then;

/// Create a copy of CustomerEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? customerId = null,Object? kind = null,Object? text = null,Object? at = null,}) {
  return _then(_CustomerEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CustomerEventKind,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$Expense {

 String get id; DateTime get spentOn; int get amountPaise; PaymentMethod get method; ExpenseCategory get category; String get note;/// Wallet top-ups and bank deposits: the wallet account credited.
 String? get toAccountId;
/// Create a copy of Expense
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseCopyWith<Expense> get copyWith => _$ExpenseCopyWithImpl<Expense>(this as Expense, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Expense;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Expense&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.spentOn, _this.spentOn) || other.spentOn == _this.spentOn)&&(identical(other.amountPaise, _this.amountPaise) || other.amountPaise == _this.amountPaise)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.toAccountId, _this.toAccountId) || other.toAccountId == _this.toAccountId));
}


@override
int get hashCode {
  final _this = this as Expense;
  return Object.hash(runtimeType,_this.id,_this.spentOn,_this.amountPaise,_this.method,_this.category,_this.note,_this.toAccountId);
}

@override
String toString() {
  final _this = this as Expense;
  return 'Expense(id: ${_this.id}, spentOn: ${_this.spentOn}, amountPaise: ${_this.amountPaise}, method: ${_this.method}, category: ${_this.category}, note: ${_this.note}, toAccountId: ${_this.toAccountId})';
}


}

/// @nodoc
abstract mixin class $ExpenseCopyWith<$Res>  {
  factory $ExpenseCopyWith(Expense value, $Res Function(Expense) _then) = _$ExpenseCopyWithImpl;
@useResult
$Res call({
 String id, DateTime spentOn, int amountPaise, PaymentMethod method, ExpenseCategory category, String note, String? toAccountId
});




}
/// @nodoc
class _$ExpenseCopyWithImpl<$Res>
    implements $ExpenseCopyWith<$Res> {
  _$ExpenseCopyWithImpl(this._self, this._then);

  final Expense _self;
  final $Res Function(Expense) _then;

/// Create a copy of Expense
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? spentOn = null,Object? amountPaise = null,Object? method = null,Object? category = null,Object? note = null,Object? toAccountId = freezed,}) {
  return _then(Expense(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,spentOn: null == spentOn ? _self.spentOn : spentOn // ignore: cast_nullable_to_non_nullable
as DateTime,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethod,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ExpenseCategory,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Expense].
extension ExpensePatterns on Expense {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Expense value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Expense() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Expense value)  $default,){
final _that = this;
switch (_that) {
case _Expense():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Expense value)?  $default,){
final _that = this;
switch (_that) {
case _Expense() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime spentOn,  int amountPaise,  PaymentMethod method,  ExpenseCategory category,  String note,  String? toAccountId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Expense() when $default != null:
return $default(_that.id,_that.spentOn,_that.amountPaise,_that.method,_that.category,_that.note,_that.toAccountId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime spentOn,  int amountPaise,  PaymentMethod method,  ExpenseCategory category,  String note,  String? toAccountId)  $default,) {final _that = this;
switch (_that) {
case _Expense():
return $default(_that.id,_that.spentOn,_that.amountPaise,_that.method,_that.category,_that.note,_that.toAccountId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime spentOn,  int amountPaise,  PaymentMethod method,  ExpenseCategory category,  String note,  String? toAccountId)?  $default,) {final _that = this;
switch (_that) {
case _Expense() when $default != null:
return $default(_that.id,_that.spentOn,_that.amountPaise,_that.method,_that.category,_that.note,_that.toAccountId);case _:
  return null;

}
}

}

/// @nodoc


class _Expense implements Expense {
  const _Expense({required this.id, required this.spentOn, required this.amountPaise, this.method = PaymentMethod.cash, this.category = ExpenseCategory.otherBusiness, this.note = '', this.toAccountId});
  

@override final  String id;
@override final  DateTime spentOn;
@override final  int amountPaise;
@override@JsonKey() final  PaymentMethod method;
@override@JsonKey() final  ExpenseCategory category;
@override@JsonKey() final  String note;
/// Wallet top-ups and bank deposits: the wallet account credited.
@override final  String? toAccountId;

/// Create a copy of Expense
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseCopyWith<_Expense> get copyWith => __$ExpenseCopyWithImpl<_Expense>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Expense&&(identical(other.id, id) || other.id == id)&&(identical(other.spentOn, spentOn) || other.spentOn == spentOn)&&(identical(other.amountPaise, amountPaise) || other.amountPaise == amountPaise)&&(identical(other.method, method) || other.method == method)&&(identical(other.category, category) || other.category == category)&&(identical(other.note, note) || other.note == note)&&(identical(other.toAccountId, toAccountId) || other.toAccountId == toAccountId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,spentOn,amountPaise,method,category,note,toAccountId);
}

@override
String toString() {
    return 'Expense(id: $id, spentOn: $spentOn, amountPaise: $amountPaise, method: $method, category: $category, note: $note, toAccountId: $toAccountId)';
}


}

/// @nodoc
abstract mixin class _$ExpenseCopyWith<$Res> implements $ExpenseCopyWith<$Res> {
  factory _$ExpenseCopyWith(_Expense value, $Res Function(_Expense) _then) = __$ExpenseCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime spentOn, int amountPaise, PaymentMethod method, ExpenseCategory category, String note, String? toAccountId
});




}
/// @nodoc
class __$ExpenseCopyWithImpl<$Res>
    implements _$ExpenseCopyWith<$Res> {
  __$ExpenseCopyWithImpl(this._self, this._then);

  final _Expense _self;
  final $Res Function(_Expense) _then;

/// Create a copy of Expense
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? spentOn = null,Object? amountPaise = null,Object? method = null,Object? category = null,Object? note = null,Object? toAccountId = freezed,}) {
  return _then(_Expense(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,spentOn: null == spentOn ? _self.spentOn : spentOn // ignore: cast_nullable_to_non_nullable
as DateTime,amountPaise: null == amountPaise ? _self.amountPaise : amountPaise // ignore: cast_nullable_to_non_nullable
as int,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethod,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ExpenseCategory,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
