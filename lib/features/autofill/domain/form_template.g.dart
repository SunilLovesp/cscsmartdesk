// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'form_template.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TemplateField _$TemplateFieldFromJson(Map<String, dynamic> json) => _TemplateField(
  id: json['id'] as String,
  label: json['label'] as String,
  source: $enumDecode(_$FillSourceEnumMap, json['source']),
  transform: $enumDecodeNullable(_$FillTransformEnumMap, json['transform']) ?? FillTransform.none,
  customLabel: json['customLabel'] as String?,
  fixedText: json['fixedText'] as String?,
  group: json['group'] as String? ?? '',
  selector: json['selector'] as String? ?? '',
);

Map<String, dynamic> _$TemplateFieldToJson(_TemplateField instance) => <String, dynamic>{
  'id': instance.id,
  'label': instance.label,
  'source': _$FillSourceEnumMap[instance.source]!,
  'transform': _$FillTransformEnumMap[instance.transform]!,
  'customLabel': instance.customLabel,
  'fixedText': instance.fixedText,
  'group': instance.group,
  'selector': instance.selector,
};

const _$FillSourceEnumMap = {
  FillSource.fullName: 'fullName',
  FillSource.firstName: 'firstName',
  FillSource.middleName: 'middleName',
  FillSource.lastName: 'lastName',
  FillSource.fatherOrSpouseName: 'fatherOrSpouseName',
  FillSource.gender: 'gender',
  FillSource.dobDdMmYyyy: 'dobDdMmYyyy',
  FillSource.dobDdMmYyyyDash: 'dobDdMmYyyyDash',
  FillSource.dobIso: 'dobIso',
  FillSource.age: 'age',
  FillSource.mobile: 'mobile',
  FillSource.email: 'email',
  FillSource.addressLine1: 'addressLine1',
  FillSource.addressLine2: 'addressLine2',
  FillSource.cityOrVillage: 'cityOrVillage',
  FillSource.district: 'district',
  FillSource.state: 'state',
  FillSource.pincode: 'pincode',
  FillSource.fullAddress: 'fullAddress',
  FillSource.pan: 'pan',
  FillSource.voterId: 'voterId',
  FillSource.rationCard: 'rationCard',
  FillSource.drivingLicence: 'drivingLicence',
  FillSource.passport: 'passport',
  FillSource.custom: 'custom',
  FillSource.fixedText: 'fixedText',
};

const _$FillTransformEnumMap = {
  FillTransform.none: 'none',
  FillTransform.upper: 'upper',
  FillTransform.title: 'title',
  FillTransform.digitsOnly: 'digitsOnly',
};

_FormTemplate _$FormTemplateFromJson(Map<String, dynamic> json) => _FormTemplate(
  id: json['id'] as String,
  name: json['name'] as String,
  portal: json['portal'] as String? ?? '',
  fields:
      (json['fields'] as List<dynamic>?)?.map((e) => TemplateField.fromJson(e as Map<String, dynamic>)).toList() ??
      const [],
  builtIn: json['builtIn'] as bool? ?? false,
);

Map<String, dynamic> _$FormTemplateToJson(_FormTemplate instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'portal': instance.portal,
  'fields': instance.fields.map((e) => e.toJson()).toList(),
  'builtIn': instance.builtIn,
};
