import 'package:flutter/material.dart';

/// Portal categories, in the order shown.
enum PortalCategory {
  digitalSeva('Digital Seva', Icons.storefront_outlined, Color(0xFF1E5BD8)),
  haryanaSaral('Haryana Saral', Icons.account_balance_outlined, Color(0xFF0F766E)),
  haryanaEDistrict('Haryana e-District', Icons.location_city_outlined, Color(0xFF0E7490)),
  parivarPehchan('Parivar Pehchan Patra', Icons.family_restroom_outlined, Color(0xFF7C3AED)),
  pmKisan('PM-Kisan', Icons.agriculture_outlined, Color(0xFF15803D)),
  digiPay('DigiPay', Icons.fingerprint, Color(0xFFB45309)),
  ayushman('Ayushman Bharat', Icons.health_and_safety_outlined, Color(0xFFDC2626)),
  eShram('E-Shram', Icons.engineering_outlined, Color(0xFFEA580C)),
  pan('PAN services', Icons.badge_outlined, Color(0xFF2563EB)),
  passport('Passport services', Icons.flight_takeoff, Color(0xFF1D4ED8)),
  banking('Banking services', Icons.account_balance_wallet_outlined, Color(0xFF047857)),
  education('Education services', Icons.school_outlined, Color(0xFF9333EA)),
  employment('Employment services', Icons.work_outline, Color(0xFF0369A1)),
  other('Other government portals', Icons.public, Color(0xFF475569));

  const PortalCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static PortalCategory parse(String name) => values.firstWhere((c) => c.name == name, orElse: () => other);
}

/// Icons the operator can choose for a portal. Stored by name, so the set
/// can grow without a migration.
enum PortalIcon {
  bank(Icons.account_balance_outlined),
  wallet(Icons.account_balance_wallet_outlined),
  id(Icons.badge_outlined),
  card(Icons.credit_card),
  family(Icons.family_restroom_outlined),
  farm(Icons.agriculture_outlined),
  health(Icons.health_and_safety_outlined),
  work(Icons.engineering_outlined),
  school(Icons.school_outlined),
  job(Icons.work_outline),
  flight(Icons.flight_takeoff),
  car(Icons.directions_car_outlined),
  vote(Icons.how_to_vote_outlined),
  food(Icons.rice_bowl_outlined),
  bolt(Icons.bolt_outlined),
  document(Icons.description_outlined),
  locker(Icons.folder_shared_outlined),
  fingerprint(Icons.fingerprint),
  city(Icons.location_city_outlined),
  shop(Icons.storefront_outlined),
  globe(Icons.public),
  link(Icons.link);

  const PortalIcon(this.icon);
  final IconData icon;

  static PortalIcon? parse(String name) => values.where((i) => i.name == name).firstOrNull;
}

class Portal {
  const Portal({
    required this.id,
    required this.name,
    required this.url,
    required this.category,
    this.icon,
    this.notes = '',
    this.favorite = false,
    this.openCount = 0,
    this.lastOpenedAt,
    this.lastVerifiedOn,
    this.verifiedNote = '',
    this.builtIn = false,
  });

  final String id;
  final String name;
  final String url;
  final PortalCategory category;
  final PortalIcon? icon;
  final String notes;
  final bool favorite;
  final int openCount;
  final DateTime? lastOpenedAt;
  final DateTime? lastVerifiedOn;
  final String verifiedNote;
  final bool builtIn;

  IconData get iconData => icon?.icon ?? category.icon;

  String get host => Uri.tryParse(url)?.host ?? '';

  /// Indian government domains (gov.in, nic.in). Other domains may still be
  /// official agencies (e.g. PAN service providers), but deserve a check.
  bool get governmentDomain => isGovernmentHost(host);

  Portal copyWith({
    String? name,
    String? url,
    PortalCategory? category,
    PortalIcon? icon,
    bool clearIcon = false,
    String? notes,
    bool? favorite,
    DateTime? lastVerifiedOn,
    String? verifiedNote,
  }) => Portal(
    id: id,
    name: name ?? this.name,
    url: url ?? this.url,
    category: category ?? this.category,
    icon: clearIcon ? null : (icon ?? this.icon),
    notes: notes ?? this.notes,
    favorite: favorite ?? this.favorite,
    openCount: openCount,
    lastOpenedAt: lastOpenedAt,
    lastVerifiedOn: lastVerifiedOn ?? this.lastVerifiedOn,
    verifiedNote: verifiedNote ?? this.verifiedNote,
    builtIn: builtIn,
  );
}

bool isGovernmentHost(String host) {
  final h = host.toLowerCase();
  return h == 'gov.in' || h.endsWith('.gov.in') || h == 'nic.in' || h.endsWith('.nic.in');
}

/// Why [input] is not a usable portal address, or null. Only web addresses
/// (https, or http with a warning elsewhere) are allowed: no file:, javascript:
/// or app links.
String? portalUrlProblem(String input) {
  final uri = Uri.tryParse(input.trim());
  if (uri == null || !uri.hasScheme) return 'Enter the full address, starting with https://';
  if (uri.scheme != 'https' && uri.scheme != 'http') return 'Only web addresses (https://) can be opened.';
  if (uri.host.isEmpty || !uri.host.contains('.')) return 'That address has no website name.';
  if (uri.userInfo.isNotEmpty) return 'Addresses with a user name or password in them are not allowed.';
  return null;
}

/// Verification older than this is flagged as due for a re-check.
const verificationMaxAge = Duration(days: 180);

bool verificationStale(DateTime? on, DateTime now) => on == null || now.difference(on) > verificationMaxAge;

/// The portal [url] belongs to: same site (with or without "www.", or a
/// part of it such as login.example.gov.in), preferring the portal whose
/// address matches the most of the page's path. A page made by the site
/// (`blob:https://…`) counts as the site. Null for other sites.
Portal? portalForUrl(Iterable<Portal> portals, Uri url) {
  final page = url.scheme == 'blob' ? Uri.tryParse(url.path) : url;
  if (page == null || page.host.isEmpty) return null;
  String bare(String host) =>
      host.toLowerCase().startsWith('www.') ? host.substring(4).toLowerCase() : host.toLowerCase();
  final host = bare(page.host);
  Portal? best;
  var bestScore = -1;
  for (final portal in portals) {
    final target = Uri.tryParse(portal.url.trim());
    if (target == null || target.host.isEmpty) continue;
    final portalHost = bare(target.host);
    if (host != portalHost && !host.endsWith('.$portalHost')) continue;
    final path = target.path.toLowerCase();
    final onPath = path.isEmpty || path == '/' || page.path.toLowerCase().startsWith(path);
    // Same site first, then the longest matching path.
    final score = (host == portalHost ? 10000 : 0) + (onPath ? path.length : -1);
    if (score > bestScore) {
      best = portal;
      bestScore = score;
    }
  }
  return best;
}
