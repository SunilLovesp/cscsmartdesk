import 'package:freezed_annotation/freezed_annotation.dart';

part 'customer_profile.freezed.dart';
part 'customer_profile.g.dart';

enum Gender {
  male('Male'),
  female('Female'),
  transgender('Transgender'),
  unspecified('Not specified');

  const Gender(this.label);
  final String label;
}

enum DocumentType {
  pan('PAN'),
  voterId('Voter ID (EPIC)'),
  rationCard('Ration card'),
  drivingLicence('Driving licence'),
  passport('Passport'),

  /// Only the last 4 digits are kept, as a reference to the card. The full
  /// number is never stored.
  aadhaar('Aadhaar (last 4 digits only)'),
  other('Other');

  const DocumentType(this.label);
  final String label;
}

@freezed
abstract class PostalAddress with _$PostalAddress {
  const PostalAddress._();

  const factory PostalAddress({
    @Default('') String line1,
    @Default('') String line2,
    @Default('') String cityOrVillage,
    @Default('') String district,
    @Default('') String state,
    @Default('') String pincode,
  }) = _PostalAddress;

  factory PostalAddress.fromJson(Map<String, dynamic> json) => _$PostalAddressFromJson(json);

  String get singleLine =>
      [line1, line2, cityOrVillage, district, state, pincode].where((s) => s.trim().isNotEmpty).join(', ');
}

@freezed
abstract class DocumentRef with _$DocumentRef {
  const factory DocumentRef({required DocumentType type, @Default('') String number, @Default('') String note}) =
      _DocumentRef;

  factory DocumentRef.fromJson(Map<String, dynamic> json) => _$DocumentRefFromJson(json);
}

@freezed
abstract class CustomField with _$CustomField {
  const factory CustomField({required String label, @Default('') String value, @Default(false) bool sensitive}) =
      _CustomField;

  factory CustomField.fromJson(Map<String, dynamic> json) => _$CustomFieldFromJson(json);
}

/// A customer's reusable details for filling application forms.
///
/// Stored encrypted (see CustomerRepository). Deliberately has no fields for
/// passwords, OTPs or full Aadhaar numbers.
@freezed
abstract class CustomerProfile with _$CustomerProfile {
  const CustomerProfile._();

  const factory CustomerProfile({
    required String id,
    required String fullName,
    @Default('') String fatherOrSpouseName,
    @Default(Gender.unspecified) Gender gender,
    DateTime? dateOfBirth,
    @Default('') String mobile,
    @Default('') String email,
    @Default(PostalAddress()) PostalAddress address,
    @Default([]) List<DocumentRef> documents,
    @Default([]) List<CustomField> customFields,
    @Default('') String notes,

    /// Temporary profiles are deleted automatically at [expiresAt].
    @Default(false) bool temporary,
    DateTime? expiresAt,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? lastUsedAt,
  }) = _CustomerProfile;

  factory CustomerProfile.fromJson(Map<String, dynamic> json) => _$CustomerProfileFromJson(json);

  String? documentNumber(DocumentType type) =>
      documents.where((d) => d.type == type && d.number.trim().isNotEmpty).firstOrNull?.number;

  /// Masked mobile for lists: ******3210.
  String get maskedMobile => maskValue(mobile);

  int? ageOn(DateTime day) {
    final dob = dateOfBirth;
    if (dob == null) return null;
    var age = day.year - dob.year;
    if (day.month < dob.month || (day.month == dob.month && day.day < dob.day)) age--;
    return age;
  }
}

/// Shows only the last 4 characters: "9876543210" → "••••••3210".
String maskValue(String value, {int visible = 4}) {
  final v = value.trim();
  if (v.isEmpty) return '';
  if (v.length <= visible) return '•' * v.length;
  return '${'•' * (v.length - visible)}${v.substring(v.length - visible)}';
}
