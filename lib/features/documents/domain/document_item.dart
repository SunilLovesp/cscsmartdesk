import 'package:freezed_annotation/freezed_annotation.dart';

part 'document_item.freezed.dart';

/// Where a document came from. `browser`: downloaded in the Smart Browser.
enum DocumentSource { picker, drop, scanner, photoTools, browser }

/// What a document is, for filing and naming.
enum DocType {
  aadhaar('Aadhaar', ['aadhaar', 'aadhar', 'adhar', 'uidai', 'e-aadhaar', 'eaadhaar']),
  pan('PAN card', ['pan', 'pancard', 'e-pan', 'epan']),
  voterId('Voter ID', ['voter', 'epic', 'election']),
  rationCard('Ration card', ['ration']),
  drivingLicence('Driving licence', ['licence', 'license', 'driving', 'dl']),
  passport('Passport', ['passport']),
  photo('Photo', ['photo', 'img', 'image', 'selfie', 'pic']),
  signature('Signature', ['sign', 'signature', 'sig']),
  birthCertificate('Birth certificate', ['birth']),
  casteCertificate('Caste certificate', ['caste', 'sc', 'st', 'obc', 'bc']),
  incomeCertificate('Income certificate', ['income']),
  residenceCertificate('Residence / domicile', ['domicile', 'residence', 'niwas', 'nivas']),
  marksheet('Marksheet / certificate', ['marksheet', 'mark', 'result', 'certificate', 'degree', 'diploma']),
  bankDocument('Bank passbook / statement', ['bank', 'passbook', 'statement', 'cheque']),
  familyId('Family ID / PPP', ['ppp', 'family', 'parivar']),
  receipt('Receipt / acknowledgement', ['receipt', 'ack', 'acknowledgement', 'acknowledgment', 'challan']),
  form('Application form', ['form', 'application']),
  other('Other', []);

  const DocType(this.label, this.keywords);
  final String label;
  final List<String> keywords;

  static DocType parse(String? name) => values.where((t) => t.name == name).firstOrNull ?? other;

  /// A guess from the file name ("Ramesh_Aadhaar_front.pdf" → aadhaar).
  /// Keywords must start a word, so "company.pdf" is not a PAN card.
  static DocType guess(String fileName) {
    final words = fileName.toLowerCase().replaceAll(RegExp(r'\.[a-z0-9]+$'), '').split(RegExp(r'[^a-z0-9]+'));
    for (final t in values) {
      if (t == other) continue;
      for (final k in t.keywords) {
        if (k.contains('-')
            ? fileName.toLowerCase().contains(k)
            : words.any((w) => w == k || (k.length > 3 && w.startsWith(k)))) {
          return t;
        }
      }
    }
    return other;
  }
}

@freezed
abstract class DocumentItem with _$DocumentItem {
  const DocumentItem._();

  const factory DocumentItem({
    required String id,
    required String displayName,
    required String relativePath,
    required String mimeType,
    required int sizeBytes,
    required DocumentSource source,
    required DateTime createdAt,
    String? originalPath,
    String? customerId,
    String? serviceId,
    @Default(DocType.other) DocType docType,
    String? contentHash,
    DateTime? expiresOn,
    DateTime? lastOpenedAt,
    @Default('') String note,
    @Default(1) int version,
  }) = _DocumentItem;

  bool get isPdf => mimeType == 'application/pdf';
  bool get isImage => mimeType.startsWith('image/');

  /// Expired, or expiring within [days].
  bool expiresWithin(DateTime now, int days) =>
      expiresOn != null && expiresOn!.isBefore(DateTime(now.year, now.month, now.day + days + 1));

  bool expiredAt(DateTime now) => expiresOn != null && expiresOn!.isBefore(DateTime(now.year, now.month, now.day));
}
