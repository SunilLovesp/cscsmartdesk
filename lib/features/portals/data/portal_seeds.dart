import 'package:drift/drift.dart';

import '../../../database/app_database.dart';
import '../domain/portal.dart';

/// When the starter links below were last checked.
final starterCheckedOn = DateTime(2026, 12, 21);

const _checked = 'Link checked 21 Dec 2026: opens on the official site.';
const _notChecked =
    'Not yet verified: the site did not answer an automated check from outside India. Open it and mark it verified.';

/// Starter portals: official addresses only.
///
/// Every link was opened on 21 Dec 2026 and loaded from the domain shown,
/// except where noted. Government fees and service details are not shipped
/// (see the Service & Fee Guide). Operators can edit, delete or add portals;
/// "Restore starter portals" brings deleted ones back.
const starterPortals = <(String id, String name, String url, PortalCategory category, PortalIcon? icon, String note)>[
  ('p-digitalseva', 'CSC Digital Seva', 'https://digitalseva.csc.gov.in/', PortalCategory.digitalSeva, null, _checked),
  (
    'p-csc',
    'CSC (Common Services Centres)',
    'https://www.csc.gov.in/',
    PortalCategory.digitalSeva,
    PortalIcon.shop,
    _checked,
  ),
  ('p-saral', 'Saral Haryana', 'https://saralharyana.gov.in/', PortalCategory.haryanaSaral, null, _checked),
  (
    'p-haryana',
    'Haryana state portal',
    'https://www.haryana.gov.in/',
    PortalCategory.haryanaSaral,
    PortalIcon.globe,
    _checked,
  ),
  (
    'p-edisha',
    'e-Disha Haryana (e-District)',
    'https://edisha.gov.in/',
    PortalCategory.haryanaEDistrict,
    null,
    '$_checked Linked from Haryana district websites (e.g. kurukshetra.gov.in).',
  ),
  (
    'p-edisha-status',
    'e-Disha certificate / application status',
    'https://edisha.gov.in/eForms/Status.aspx',
    PortalCategory.haryanaEDistrict,
    PortalIcon.document,
    '$_checked Linked from Haryana district websites (e.g. kurukshetra.gov.in).',
  ),
  (
    'p-ppp',
    'Parivar Pehchan Patra (Meri Parivar)',
    'https://meraparivar.haryana.gov.in/',
    PortalCategory.parivarPehchan,
    null,
    _checked,
  ),
  ('p-pmkisan', 'PM-Kisan', 'https://pmkisan.gov.in/', PortalCategory.pmKisan, null, _checked),
  (
    'p-digipay',
    'CSC DigiPay (download & updates)',
    'https://digipay.csccloud.in/',
    PortalCategory.digiPay,
    null,
    '$_checked CSC\'s DigiPay application download page; DigiPay itself runs as a desktop application.',
  ),
  (
    'p-nha-beneficiary',
    'Ayushman Bharat beneficiary portal',
    'https://beneficiary.nha.gov.in/',
    PortalCategory.ayushman,
    null,
    _checked,
  ),
  (
    'p-nha-pmjay',
    'PM-JAY (National Health Authority)',
    'https://nha.gov.in/PM-JAY',
    PortalCategory.ayushman,
    PortalIcon.health,
    _checked,
  ),
  ('p-eshram', 'e-Shram', 'https://eshram.gov.in/', PortalCategory.eShram, null, _checked),
  (
    'p-itd',
    'Income Tax e-filing (PAN & Aadhaar link)',
    'https://www.incometax.gov.in/iec/foportal/',
    PortalCategory.pan,
    null,
    _checked,
  ),
  (
    'p-protean',
    'Protean (NSDL) PAN services',
    'https://www.protean-tinpan.com/',
    PortalCategory.pan,
    PortalIcon.id,
    '$_checked PAN service provider authorised by the Income Tax Department (not a gov.in domain).',
  ),
  (
    'p-utiitsl',
    'UTIITSL PAN services',
    'https://www.pan.utiitsl.com/',
    PortalCategory.pan,
    PortalIcon.id,
    '$_checked PAN service provider authorised by the Income Tax Department (not a gov.in domain).',
  ),
  ('p-passport', 'Passport Seva', 'https://www.passportindia.gov.in/', PortalCategory.passport, null, _checked),
  ('p-pmjdy', 'PM Jan Dhan Yojana', 'https://pmjdy.gov.in/', PortalCategory.banking, null, _checked),
  (
    'p-jansuraksha',
    'Jan Suraksha (PMJJBY / PMSBY / APY)',
    'https://jansuraksha.gov.in/',
    PortalCategory.banking,
    PortalIcon.health,
    _checked,
  ),
  ('p-nsp', 'National Scholarship Portal', 'https://scholarships.gov.in/', PortalCategory.education, null, _checked),
  ('p-ncs', 'National Career Service', 'https://www.ncs.gov.in/', PortalCategory.employment, null, _checked),
  ('p-hrex', 'Haryana Employment (HREX)', 'https://hrex.gov.in/', PortalCategory.employment, PortalIcon.job, _checked),
  ('p-digilocker', 'DigiLocker', 'https://www.digilocker.gov.in/', PortalCategory.other, PortalIcon.locker, _checked),
  ('p-uidai', 'UIDAI (Aadhaar)', 'https://uidai.gov.in/', PortalCategory.other, PortalIcon.fingerprint, _notChecked),
  (
    'p-myaadhaar',
    'myAadhaar',
    'https://myaadhaar.uidai.gov.in/',
    PortalCategory.other,
    PortalIcon.fingerprint,
    _notChecked,
  ),
  (
    'p-voters',
    'Voters\' Service Portal',
    'https://voters.eci.gov.in/',
    PortalCategory.other,
    PortalIcon.vote,
    _checked,
  ),
  ('p-parivahan', 'Parivahan', 'https://parivahan.gov.in/', PortalCategory.other, PortalIcon.car, _checked),
  (
    'p-sarathi',
    'Sarathi (driving licence)',
    'https://sarathi.parivahan.gov.in/',
    PortalCategory.other,
    PortalIcon.car,
    _checked,
  ),
  (
    'p-haryanafood',
    'Haryana Food, Civil Supplies & Consumer Affairs',
    'https://haryanafood.gov.in/',
    PortalCategory.other,
    PortalIcon.food,
    _checked,
  ),
  (
    'p-epds',
    'Haryana ePDS (ration card)',
    'https://epds.haryanafood.gov.in/',
    PortalCategory.other,
    PortalIcon.food,
    _checked,
  ),
  (
    'p-india',
    'National Portal of India',
    'https://www.india.gov.in/',
    PortalCategory.other,
    PortalIcon.globe,
    _checked,
  ),
];

List<PortalsCompanion> portalSeedRows() => [
  for (final (id, name, url, category, icon, note) in starterPortals)
    PortalsCompanion.insert(
      id: id,
      name: name,
      url: url,
      category: category.name,
      icon: Value(icon?.name ?? ''),
      builtIn: const Value(true),
      lastVerifiedOn: Value(note == _notChecked ? null : starterCheckedOn),
      verifiedNote: Value(note),
      updatedAt: starterCheckedOn,
    ),
];
