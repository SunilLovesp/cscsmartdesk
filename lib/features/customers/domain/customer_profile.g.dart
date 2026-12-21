// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PostalAddress _$PostalAddressFromJson(Map<String, dynamic> json) => _PostalAddress(
  line1: json['line1'] as String? ?? '',
  line2: json['line2'] as String? ?? '',
  cityOrVillage: json['cityOrVillage'] as String? ?? '',
  district: json['district'] as String? ?? '',
  state: json['state'] as String? ?? '',
  pincode: json['pincode'] as String? ?? '',
);

Map<String, dynamic> _$PostalAddressToJson(_PostalAddress instance) => <String, dynamic>{
  'line1': instance.line1,
  'line2': instance.line2,
  'cityOrVillage': instance.cityOrVillage,
  'district': instance.district,
  'state': instance.state,
  'pincode': instance.pincode,
};

_DocumentRef _$DocumentRefFromJson(Map<String, dynamic> json) => _DocumentRef(
  type: $enumDecode(_$DocumentTypeEnumMap, json['type']),
  number: json['number'] as String? ?? '',
  note: json['note'] as String? ?? '',
);

Map<String, dynamic> _$DocumentRefToJson(_DocumentRef instance) => <String, dynamic>{
  'type': _$DocumentTypeEnumMap[instance.type]!,
  'number': instance.number,
  'note': instance.note,
};

const _$DocumentTypeEnumMap = {
  DocumentType.pan: 'pan',
  DocumentType.voterId: 'voterId',
  DocumentType.rationCard: 'rationCard',
  DocumentType.drivingLicence: 'drivingLicence',
  DocumentType.passport: 'passport',
  DocumentType.aadhaar: 'aadhaar',
  DocumentType.other: 'other',
};

_CustomField _$CustomFieldFromJson(Map<String, dynamic> json) => _CustomField(
  label: json['label'] as String,
  value: json['value'] as String? ?? '',
  sensitive: json['sensitive'] as bool? ?? false,
);

Map<String, dynamic> _$CustomFieldToJson(_CustomField instance) => <String, dynamic>{
  'label': instance.label,
  'value': instance.value,
  'sensitive': instance.sensitive,
};

_CustomerProfile _$CustomerProfileFromJson(Map<String, dynamic> json) => _CustomerProfile(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  fatherOrSpouseName: json['fatherOrSpouseName'] as String? ?? '',
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']) ?? Gender.unspecified,
  dateOfBirth: json['dateOfBirth'] == null ? null : DateTime.parse(json['dateOfBirth'] as String),
  mobile: json['mobile'] as String? ?? '',
  email: json['email'] as String? ?? '',
  address: json['address'] == null
      ? const PostalAddress()
      : PostalAddress.fromJson(json['address'] as Map<String, dynamic>),
  documents:
      (json['documents'] as List<dynamic>?)?.map((e) => DocumentRef.fromJson(e as Map<String, dynamic>)).toList() ??
      const [],
  customFields:
      (json['customFields'] as List<dynamic>?)?.map((e) => CustomField.fromJson(e as Map<String, dynamic>)).toList() ??
      const [],
  notes: json['notes'] as String? ?? '',
  temporary: json['temporary'] as bool? ?? false,
  expiresAt: json['expiresAt'] == null ? null : DateTime.parse(json['expiresAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
  lastUsedAt: json['lastUsedAt'] == null ? null : DateTime.parse(json['lastUsedAt'] as String),
);

Map<String, dynamic> _$CustomerProfileToJson(_CustomerProfile instance) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'fatherOrSpouseName': instance.fatherOrSpouseName,
  'gender': _$GenderEnumMap[instance.gender]!,
  'dateOfBirth': instance.dateOfBirth?.toIso8601String(),
  'mobile': instance.mobile,
  'email': instance.email,
  'address': instance.address.toJson(),
  'documents': instance.documents.map((e) => e.toJson()).toList(),
  'customFields': instance.customFields.map((e) => e.toJson()).toList(),
  'notes': instance.notes,
  'temporary': instance.temporary,
  'expiresAt': instance.expiresAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
  'lastUsedAt': instance.lastUsedAt?.toIso8601String(),
};

const _$GenderEnumMap = {
  Gender.male: 'male',
  Gender.female: 'female',
  Gender.transgender: 'transgender',
  Gender.unspecified: 'unspecified',
};
