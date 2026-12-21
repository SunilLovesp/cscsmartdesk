/// ISO/IEC 7810 ID-1 ("CR80"), the size of bank cards and most Indian ID cards.
const cr80WidthMm = 85.6;
const cr80HeightMm = 54.0;

/// CR80 corner radius.
const cr80CornerRadiusMm = 3.18;

/// A kind of ID card. Sizes default to CR80; formats that vary (e.g. ration
/// cards differ by state) say so, and any card can use a custom size.
class CardType {
  const CardType({
    required this.id,
    required this.name,
    this.widthMm = cr80WidthMm,
    this.heightMm = cr80HeightMm,
    this.hasBack = true,
    this.hint,
  });

  final String id;
  final String name;
  final double widthMm;
  final double heightMm;

  /// Default for new cards; can be switched off per card.
  final bool hasBack;
  final String? hint;

  static const aadhaar = CardType(
    id: 'aadhaar',
    name: 'Aadhaar Card',
    hint:
        'e-Aadhaar PDFs show the front and back side by side near the bottom of the page. '
        'Import the page once and use "Use for front & back".',
  );
  static const pan = CardType(id: 'pan', name: 'PAN Card');
  static const ayushman = CardType(id: 'ayushman', name: 'Ayushman Bharat Card');
  static const eShram = CardType(id: 'e-shram', name: 'E-Shram Card');
  static const voterId = CardType(id: 'voter-id', name: 'Voter ID (EPIC)');
  static const abha = CardType(id: 'abha', name: 'ABHA Health Card');
  static const ration = CardType(
    id: 'ration',
    name: 'Ration Card',
    hint: 'Ration card formats differ by state. If yours is not card-sized, set a custom size.',
  );
  static const custom = CardType(id: 'custom', name: 'Custom ID card');

  static const all = [aadhaar, pan, ayushman, eShram, voterId, abha, ration, custom];

  static CardType byId(String id) => all.firstWhere((t) => t.id == id, orElse: () => custom);
}
