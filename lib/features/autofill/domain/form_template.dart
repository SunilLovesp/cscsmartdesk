import 'package:freezed_annotation/freezed_annotation.dart';

import '../../customers/domain/customer_profile.dart';
import 'fill_fields.dart';

part 'form_template.freezed.dart';
part 'form_template.g.dart';

/// One field of a portal form, mapped to a customer value.
@freezed
abstract class TemplateField with _$TemplateField {
  const TemplateField._();

  const factory TemplateField({
    required String id,

    /// The label as it appears on the portal, e.g. "Applicant Name".
    required String label,
    required FillSource source,
    @Default(FillTransform.none) FillTransform transform,

    /// For [FillSource.custom]: which custom field.
    String? customLabel,

    /// For [FillSource.fixedText].
    String? fixedText,

    /// Fields with the same group can be copied together (e.g. "Address").
    @Default('') String group,

    /// Optional CSS selector of the input on the portal, for the browser
    /// extension's "Fill matching fields". Leave empty to fill by hand.
    @Default('') String selector,
  }) = _TemplateField;

  factory TemplateField.fromJson(Map<String, dynamic> json) => _$TemplateFieldFromJson(json);

  String valueFor(CustomerProfile p) =>
      transform.apply(resolveFill(p, source, customLabel: customLabel, fixed: fixedText));

  bool get sensitive => source.sensitive;
}

@freezed
abstract class FormTemplate with _$FormTemplate {
  const factory FormTemplate({
    required String id,
    required String name,
    @Default('') String portal,
    @Default([]) List<TemplateField> fields,
    @Default(false) bool builtIn,
  }) = _FormTemplate;

  factory FormTemplate.fromJson(Map<String, dynamic> json) => _$FormTemplateFromJson(json);
}

/// Generic starting templates. They contain no portal-specific selectors:
/// field layouts differ per portal and change, so operators add those.
List<FormTemplate> starterTemplates() => [
  const FormTemplate(
    id: 'starter-personal',
    name: 'Personal details',
    portal: 'Any portal',
    builtIn: true,
    fields: [
      TemplateField(id: 'p1', label: 'Applicant name', source: FillSource.fullName, group: 'Personal'),
      TemplateField(
        id: 'p2',
        label: "Father's / spouse's name",
        source: FillSource.fatherOrSpouseName,
        group: 'Personal',
      ),
      TemplateField(id: 'p3', label: 'Gender', source: FillSource.gender, group: 'Personal'),
      TemplateField(id: 'p4', label: 'Date of birth', source: FillSource.dobDdMmYyyy, group: 'Personal'),
      TemplateField(id: 'p5', label: 'Mobile number', source: FillSource.mobile, group: 'Contact'),
      TemplateField(id: 'p6', label: 'Email', source: FillSource.email, group: 'Contact'),
    ],
  ),
  const FormTemplate(
    id: 'starter-address',
    name: 'Address',
    portal: 'Any portal',
    builtIn: true,
    fields: [
      TemplateField(id: 'a1', label: 'House / street', source: FillSource.addressLine1, group: 'Address'),
      TemplateField(id: 'a2', label: 'Locality', source: FillSource.addressLine2, group: 'Address'),
      TemplateField(id: 'a3', label: 'Village / town / city', source: FillSource.cityOrVillage, group: 'Address'),
      TemplateField(id: 'a4', label: 'District', source: FillSource.district, group: 'Address'),
      TemplateField(id: 'a5', label: 'State', source: FillSource.state, group: 'Address'),
      TemplateField(id: 'a6', label: 'PIN code', source: FillSource.pincode, group: 'Address'),
    ],
  ),
  const FormTemplate(
    id: 'starter-name-upper',
    name: 'Name in capitals (PAN-style)',
    portal: 'Any portal',
    builtIn: true,
    fields: [
      TemplateField(
        id: 'n1',
        label: 'Last name / surname',
        source: FillSource.lastName,
        transform: FillTransform.upper,
      ),
      TemplateField(id: 'n2', label: 'First name', source: FillSource.firstName, transform: FillTransform.upper),
      TemplateField(id: 'n3', label: 'Middle name', source: FillSource.middleName, transform: FillTransform.upper),
      TemplateField(id: 'n4', label: 'Date of birth', source: FillSource.dobDdMmYyyy),
    ],
  ),
];
