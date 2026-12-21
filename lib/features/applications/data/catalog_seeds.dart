import 'package:drift/drift.dart';

import '../../../database/app_database.dart';

/// Starter services for the catalogue: names and the portal they are
/// applied on (Haryana). No charges, government fees, documents or
/// processing times are shipped: they change and must come from the official
/// source, so the operator enters them in the Service & Fee Guide.
const starterServices = <(String name, String? portalId, String portalName, String v6Portal)>[
  ('PAN card – new', 'p-protean', 'Protean (NSDL) PAN services', 'Protean (NSDL) PAN'),
  ('PAN card – correction', 'p-protean', 'Protean (NSDL) PAN services', 'Protean (NSDL) PAN'),
  ('Income certificate', 'p-edisha', 'e-Disha Haryana (e-District)', 'State e-District'),
  ('Caste certificate', 'p-edisha', 'e-Disha Haryana (e-District)', 'State e-District'),
  ('Domicile / residence certificate', 'p-edisha', 'e-Disha Haryana (e-District)', 'State e-District'),
  ('Birth certificate', null, '', 'State e-District'),
  ('Passport application', 'p-passport', 'Passport Seva', 'Passport Seva'),
  ('Driving licence', 'p-sarathi', 'Sarathi (driving licence)', 'Parivahan (Sarathi / Vahan)'),
  ('Voter ID', 'p-voters', "Voters' Service Portal", "Voters' Service Portal"),
  ('Ration card', 'p-epds', 'Haryana ePDS (ration card)', 'State food & civil supplies (ration card)'),
  ('Ayushman card', 'p-nha-beneficiary', 'Ayushman Bharat beneficiary portal', 'Ayushman Bharat (BIS)'),
  ('e-Shram card', 'p-eshram', 'e-Shram', 'e-Shram'),
  ('PM-KISAN registration', 'p-pmkisan', 'PM-Kisan', 'PM-KISAN'),
  ('Scholarship application', 'p-nsp', 'National Scholarship Portal', 'Scholarship portal (NSP)'),
];

/// Counter services billed at the desk (v8). Prices are the centre's own
/// and are set in Billing → Price list; none are shipped.
const counterServices = <(String id, String name, String unit)>[
  ('counter-pan-assist', 'PAN application assistance', 'application'),
  ('counter-print', 'Printing', 'page'),
  ('counter-photocopy', 'Photocopy', 'page'),
  ('counter-scan', 'Scanning', 'page'),
  ('counter-passport-photo', 'Passport photo', 'set'),
  ('counter-lamination', 'Lamination', 'card'),
  ('counter-pdf', 'PDF processing', 'file'),
  ('counter-online-assist', 'Online application assistance', 'application'),
  ('counter-other', 'Other services', ''),
];

List<ServiceCatalogCompanion> catalogSeedRows() => [
  for (final (i, (name, portalId, portalName, _)) in starterServices.indexed)
    ServiceCatalogCompanion.insert(
      id: 'starter-$i',
      name: name,
      portal: Value(portalName),
      portalId: Value(portalId),
      updatedAt: DateTime(2026, 12, 21),
    ),
  for (final (id, name, unit) in counterServices)
    ServiceCatalogCompanion.insert(
      id: id,
      name: name,
      serviceKind: const Value('counter'),
      unit: Value(unit),
      updatedAt: DateTime(2026, 12, 21),
    ),
];

/// v6 → v7: links the starter services to the new portal records, unless
/// the operator already changed the portal name.
List<(String id, String? portalId, String portalName, String v6Portal)> starterPortalLinks() => [
  for (final (i, (_, portalId, portalName, v6)) in starterServices.indexed) ('starter-$i', portalId, portalName, v6),
];
