import 'customer_profile.dart';

/// Rules that keep data the app must not hold out of customer profiles.

/// True for a 12-digit number that passes the Verhoeff checksum Aadhaar uses
/// (spaces and dashes ignored). Such values must not be stored.
bool looksLikeAadhaar(String value) {
  final digits = value.replaceAll(RegExp(r'[\s-]'), '');
  if (!RegExp(r'^[2-9]\d{11}$').hasMatch(digits)) return false;
  return _verhoeffValid(digits);
}

/// Finds 12-digit Aadhaar-like numbers anywhere in free text.
bool containsAadhaar(String text) =>
    RegExp(r'(?<!\d)\d{4}[\s-]?\d{4}[\s-]?\d{4}(?!\d)').allMatches(text).any((m) => looksLikeAadhaar(m.group(0)!));

/// Labels that indicate a secret the app must never keep.
bool isSecretLabel(String label) => RegExp(
  r'pass\s*word|passcode|\botp\b|one[\s-]*time|\bpin\b|mpin|cvv|captcha|secret|security\s*code',
  caseSensitive: false,
).hasMatch(label);

/// Last 4 digits of an Aadhaar-like number, or null.
/// Why free text kept about a customer (notes, reference numbers, bill
/// items) cannot be saved, or null when it is fine: no Aadhaar numbers, and
/// nothing that looks like a password, PIN or OTP being written down. A
/// bare "PIN" is allowed: in India it usually means the postal code.
String? freeTextProblem(String text) {
  if (containsAadhaar(text)) return 'An Aadhaar number cannot be saved here. Keep only the last 4 digits.';
  if (RegExp(
    r'\b(otp|password|passcode|passwd|mpin|upi\s*pin|atm\s*pin)\b\s*(is|:|=|-)?\s*\S*\d',
    caseSensitive: false,
  ).hasMatch(text)) {
    return 'Passwords, PINs and OTPs must not be saved.';
  }
  return null;
}

String? aadhaarLast4(String value) {
  final digits = value.replaceAll(RegExp(r'\D'), '');
  return digits.length >= 4 ? digits.substring(digits.length - 4) : null;
}

class GuardResult {
  const GuardResult(this.profile, this.problems, this.changes);

  /// The profile with disallowed data removed or reduced.
  final CustomerProfile profile;

  /// Blocking problems the operator must fix.
  final List<String> problems;

  /// What was changed automatically (e.g. Aadhaar reduced to last 4).
  final List<String> changes;

  bool get ok => problems.isEmpty;
}

/// Checks a profile before saving: reduces Aadhaar numbers to their last 4
/// digits and refuses fields that hold secrets.
GuardResult guardProfile(CustomerProfile p) {
  final problems = <String>[];
  final changes = <String>[];

  final docs = <DocumentRef>[];
  for (final d in p.documents) {
    if (d.type == DocumentType.aadhaar) {
      final last4 = aadhaarLast4(d.number);
      if (d.number.replaceAll(RegExp(r'\D'), '').length > 4) changes.add('Aadhaar number reduced to its last 4 digits');
      docs.add(d.copyWith(number: last4 ?? ''));
    } else if (looksLikeAadhaar(d.number)) {
      problems.add('${d.type.label}: this looks like an Aadhaar number. Use the Aadhaar entry (last 4 digits only).');
      docs.add(d);
    } else {
      docs.add(d);
    }
  }

  for (final f in p.customFields) {
    if (isSecretLabel(f.label)) {
      problems.add('"${f.label}" looks like a password, PIN or OTP. These must not be saved.');
    }
    if (looksLikeAadhaar(f.value) || containsAadhaar(f.value)) {
      problems.add('"${f.label}" contains an Aadhaar number. Only the last 4 digits may be kept, under Documents.');
    }
  }
  for (final (label, text) in [('Notes', p.notes), ('Address', p.address.singleLine), ('Name', p.fullName)]) {
    if (containsAadhaar(text)) problems.add('$label contains an Aadhaar number. Remove it.');
  }

  return GuardResult(p.copyWith(documents: docs), problems, changes);
}

// Verhoeff checksum tables.
const _d = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
  [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
  [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
  [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
  [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
  [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
  [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
  [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
  [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
  [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
];
const _p = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
  [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
  [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
  [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
  [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
  [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
  [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
  [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
];

bool _verhoeffValid(String digits) {
  var c = 0;
  final reversed = digits.split('').reversed.map(int.parse).toList();
  for (var i = 0; i < reversed.length; i++) {
    c = _d[c][_p[i % 8][reversed[i]]];
  }
  return c == 0;
}
