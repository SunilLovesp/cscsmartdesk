import '../../customers/domain/customer_profile.dart';

/// A customer value a form field can be filled from.
enum FillSource {
  fullName('Full name', 'Name'),
  firstName('First name', 'Name'),
  middleName('Middle name', 'Name'),
  lastName('Last name', 'Name'),
  fatherOrSpouseName("Father's / spouse's name", 'Name'),
  gender('Gender', 'Personal'),
  dobDdMmYyyy('Date of birth (DD/MM/YYYY)', 'Personal', sensitive: true),
  dobDdMmYyyyDash('Date of birth (DD-MM-YYYY)', 'Personal', sensitive: true),
  dobIso('Date of birth (YYYY-MM-DD)', 'Personal', sensitive: true),
  age('Age (years)', 'Personal'),
  mobile('Mobile number', 'Contact', sensitive: true),
  email('Email', 'Contact', sensitive: true),
  addressLine1('Address line 1', 'Address', sensitive: true),
  addressLine2('Address line 2', 'Address', sensitive: true),
  cityOrVillage('City / village', 'Address'),
  district('District', 'Address'),
  state('State', 'Address'),
  pincode('PIN code', 'Address'),
  fullAddress('Full address (one line)', 'Address', sensitive: true),
  pan('PAN', 'Documents', sensitive: true),
  voterId('Voter ID', 'Documents', sensitive: true),
  rationCard('Ration card number', 'Documents', sensitive: true),
  drivingLicence('Driving licence number', 'Documents', sensitive: true),
  passport('Passport number', 'Documents', sensitive: true),
  custom('Custom field…', 'Other'),
  fixedText('Fixed text', 'Other');

  const FillSource(this.label, this.group, {this.sensitive = false});
  final String label;
  final String group;

  /// Masked on screen until revealed; clipboard cleared after copying.
  final bool sensitive;
}

enum FillTransform {
  none('As is'),
  upper('UPPERCASE'),
  title('Title Case'),
  digitsOnly('Digits only');

  const FillTransform(this.label);
  final String label;

  String apply(String v) => switch (this) {
    FillTransform.none => v,
    FillTransform.upper => v.toUpperCase(),
    FillTransform.title =>
      v.toLowerCase().split(RegExp(r'\s+')).map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' '),
    FillTransform.digitsOnly => v.replaceAll(RegExp(r'\D'), ''),
  };
}

String _two(int n) => n.toString().padLeft(2, '0');

/// The value of [source] for [p]. [customLabel] picks a custom field;
/// [fixed] is used for [FillSource.fixedText].
String resolveFill(CustomerProfile p, FillSource source, {String? customLabel, String? fixed, DateTime? today}) {
  final parts = p.fullName.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  final dob = p.dateOfBirth;
  return switch (source) {
    FillSource.fullName => p.fullName.trim(),
    FillSource.firstName => parts.isEmpty ? '' : parts.first,
    FillSource.middleName => parts.length > 2 ? parts.sublist(1, parts.length - 1).join(' ') : '',
    FillSource.lastName => parts.length > 1 ? parts.last : '',
    FillSource.fatherOrSpouseName => p.fatherOrSpouseName.trim(),
    FillSource.gender => p.gender == Gender.unspecified ? '' : p.gender.label,
    FillSource.dobDdMmYyyy => dob == null ? '' : '${_two(dob.day)}/${_two(dob.month)}/${dob.year}',
    FillSource.dobDdMmYyyyDash => dob == null ? '' : '${_two(dob.day)}-${_two(dob.month)}-${dob.year}',
    FillSource.dobIso => dob == null ? '' : '${dob.year}-${_two(dob.month)}-${_two(dob.day)}',
    FillSource.age => p.ageOn(today ?? DateTime.now())?.toString() ?? '',
    FillSource.mobile => p.mobile.trim(),
    FillSource.email => p.email.trim(),
    FillSource.addressLine1 => p.address.line1.trim(),
    FillSource.addressLine2 => p.address.line2.trim(),
    FillSource.cityOrVillage => p.address.cityOrVillage.trim(),
    FillSource.district => p.address.district.trim(),
    FillSource.state => p.address.state.trim(),
    FillSource.pincode => p.address.pincode.trim(),
    FillSource.fullAddress => p.address.singleLine,
    FillSource.pan => p.documentNumber(DocumentType.pan) ?? '',
    FillSource.voterId => p.documentNumber(DocumentType.voterId) ?? '',
    FillSource.rationCard => p.documentNumber(DocumentType.rationCard) ?? '',
    FillSource.drivingLicence => p.documentNumber(DocumentType.drivingLicence) ?? '',
    FillSource.passport => p.documentNumber(DocumentType.passport) ?? '',
    FillSource.custom => p.customFields.where((f) => f.label == customLabel).firstOrNull?.value ?? '',
    FillSource.fixedText => fixed ?? '',
  };
}
