import 'package:license_protocol/license_protocol.dart';

import '../../../core/navigation/app_sections.dart';

/// Feature levels. A plan grants one; each section needs one.
enum LicenseTier {
  /// No valid license: customer data, backups and settings stay usable.
  none('No license'),
  basic('Basic'),
  pro('Pro'),
  premium('Premium');

  const LicenseTier(this.label);
  final String label;

  bool covers(LicenseTier other) => index >= other.index;
}

/// What each plan grants. The trial shows everything.
LicenseTier tierOf(LicensePlan plan) => switch (plan) {
  LicensePlan.trial => LicenseTier.premium,
  LicensePlan.basic => LicenseTier.basic,
  LicensePlan.pro => LicenseTier.pro,
  LicensePlan.premium => LicenseTier.premium,
  LicensePlan.lifetime => LicenseTier.premium,
};

/// The level each section needs. Customer data, backups, security,
/// settings and the license page are never locked, so an expired license
/// never holds the centre's data hostage.
///
/// This is the business decision of what each plan sells; change it here.
const sectionTiers = <String, LicenseTier>{
  'dashboard': LicenseTier.none,
  'customers': LicenseTier.none,
  'backup': LicenseTier.none,
  'security': LicenseTier.none,
  'license': LicenseTier.none,
  'settings': LicenseTier.none,
  // Basic: the everyday counter work.
  'document-studio': LicenseTier.basic,
  'photo-resizer': LicenseTier.basic,
  'id-card-formatter': LicenseTier.basic,
  'pdf-tools': LicenseTier.basic,
  'scanner': LicenseTier.basic,
  'portals': LicenseTier.basic,
  'smart-browser': LicenseTier.basic,
  'whatsapp': LicenseTier.basic,
  'service-guide': LicenseTier.basic,
  'billing': LicenseTier.basic,
  'khata': LicenseTier.basic,
  'cashbook': LicenseTier.basic,
  'snippets': LicenseTier.basic,
  'age-calculator': LicenseTier.basic,
  'hindi-typing': LicenseTier.basic,
  'tools': LicenseTier.basic,
  // Pro: running the business.
  'auto-fill': LicenseTier.pro,
  'applications': LicenseTier.pro,
  'wallet': LicenseTier.pro,
  'reports': LicenseTier.pro,
};

/// Premium on top of Pro: filling forms through the browser extension.
const browserExtensionTier = LicenseTier.premium;

LicenseTier tierFor(AppSection s) => sectionTiers[s.id] ?? LicenseTier.basic;

/// One line per plan for the comparison on the License page.
const planHighlights = <LicensePlan, String>{
  LicensePlan.trial: 'Everything, free for 14 days on one computer',
  LicensePlan.basic: 'Documents, photos, ID cards, PDF, scanner, portals, billing, Khata, Cashbook, tools',
  LicensePlan.pro: 'Basic + Auto-Fill, Application Tracker, Wallet Reconciliation, Reports',
  LicensePlan.premium: 'Pro + browser-extension form filling, more computers',
  LicensePlan.lifetime: 'Premium, paid once, never expires',
};
