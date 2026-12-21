import 'package:drift/drift.dart';

import '../../../database/app_database.dart';
import '../domain/snippet.dart';

/// Starter snippets: (id, category, title, body). Editable and deletable.
/// Placeholders such as {centre} or {name} are filled when copying.
const starterSnippets = <(String, SnippetCategory, String, String)>[
  // Centre & operator: filled from Settings → Centre & receipts.
  (
    'snip-centre',
    SnippetCategory.centre,
    'Centre name and address',
    '{centre}\n{centre_address}\nPhone: {centre_phone}',
  ),
  ('snip-operator-address', SnippetCategory.centre, 'Operator address', '{operator}\n{centre}\n{centre_address}'),
  (
    'snip-operator',
    SnippetCategory.centre,
    'Operator details',
    '{operator}, CSC ID {csc_id}, {centre}, Ph. {centre_phone}',
  ),
  ('snip-upi', SnippetCategory.centre, 'Pay by UPI', 'Please pay by UPI to {upi_id} ({centre}).'),

  // Customer templates: filled from the chosen customer's profile.
  ('snip-cust-name-mobile', SnippetCategory.customer, 'Name and mobile', '{name}, Mobile {mobile}'),
  ('snip-cust-address', SnippetCategory.customer, 'Name and address', '{name}\n{address}'),
  (
    'snip-cust-details',
    SnippetCategory.customer,
    'Customer details',
    'Name: {name}\nFather / spouse: {father}\nDate of birth: {dob}\nMobile: {mobile}\nAddress: {address}',
  ),

  // Common remarks.
  (
    'snip-docs-received',
    SnippetCategory.remarks,
    'Documents received',
    'Documents received. Your application will be submitted today.',
  ),
  (
    'snip-submitted',
    SnippetCategory.remarks,
    'Application submitted',
    'Your application was submitted on {today}. Please keep the acknowledgement slip safe.',
  ),
  (
    'snip-originals',
    SnippetCategory.remarks,
    'Bring originals',
    'Please bring the original documents for verification.',
  ),
  (
    'snip-in-process',
    SnippetCategory.remarks,
    'Under process',
    'Your application is being processed by the department. We will inform you when there is an update.',
  ),
  (
    'snip-ready',
    SnippetCategory.remarks,
    'Ready to collect',
    'Your document is ready. Please collect it from {centre}.',
  ),
  (
    'snip-portal-down',
    SnippetCategory.remarks,
    'Portal not working',
    'The portal is not working at the moment. Please come back later; we will call you when it is working.',
  ),

  // Hindi phrases (also listed in Hindi Typing).
  (
    'snip-hi-submitted',
    SnippetCategory.hindi,
    'आवेदन जमा',
    'आपका आवेदन जमा हो गया है। कृपया पावती पर्ची संभाल कर रखें।',
  ),
  ('snip-hi-originals', SnippetCategory.hindi, 'मूल दस्तावेज़', 'कृपया सत्यापन के लिए मूल दस्तावेज़ साथ लाएँ।'),
  ('snip-hi-ready', SnippetCategory.hindi, 'दस्तावेज़ तैयार', 'आपका दस्तावेज़ तैयार है। कृपया केंद्र से प्राप्त करें।'),
  ('snip-hi-portal-down', SnippetCategory.hindi, 'पोर्टल बंद', 'पोर्टल अभी काम नहीं कर रहा है। कृपया बाद में आएँ।'),
  ('snip-hi-son-of', SnippetCategory.hindi, 'पुत्र श्री', 'पुत्र श्री '),
  ('snip-hi-daughter-of', SnippetCategory.hindi, 'पुत्री श्री', 'पुत्री श्री '),
  ('snip-hi-wife-of', SnippetCategory.hindi, 'पत्नी श्री', 'पत्नी श्री '),
  ('snip-hi-resident', SnippetCategory.hindi, 'निवासी ग्राम', 'निवासी ग्राम '),
  ('snip-hi-address', SnippetCategory.hindi, 'पता', 'ग्राम/मोहल्ला: \nडाकघर: \nतहसील: \nजिला: \nराज्य: \nपिन कोड: '),
  (
    'snip-hi-letter',
    SnippetCategory.hindi,
    'प्रार्थना पत्र का प्रारूप',
    'सेवा में,\nश्रीमान \n\n\nविषय: \n\nमहोदय,\n\nसविनय निवेदन है कि \n\n'
        'अतः आपसे निवेदन है कि \n\nसधन्यवाद\n\nभवदीय\n{name}\n{address}\nमोबाइल: {mobile}\nदिनांक: {today}',
  ),
  ('snip-hi-request', SnippetCategory.hindi, 'सविनय निवेदन', 'सविनय निवेदन है कि '),
  ('snip-hi-thanks', SnippetCategory.hindi, 'सधन्यवाद', 'सधन्यवाद'),
];

List<SnippetsCompanion> snippetSeedRows({DateTime? now}) {
  final at = now ?? DateTime.now();
  return [
    for (final (i, (id, category, title, body)) in starterSnippets.indexed)
      SnippetsCompanion.insert(
        id: id,
        title: title,
        body: body,
        category: category.name,
        sortOrder: Value(i),
        builtIn: const Value(true),
        createdAt: at,
        updatedAt: at,
      ),
  ];
}
