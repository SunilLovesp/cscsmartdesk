import 'package:flutter/material.dart';

/// Sidebar groups, in display order.
enum SectionGroup {
  overview('Overview'),
  documents('Documents & Printing'),
  customers('Customers & Services'),
  accounts('Accounts'),
  tools('Productivity Tools'),
  system('System');

  const SectionGroup(this.label);
  final String label;
}

/// One entry in the main navigation.
///
/// This list is the single source for the sidebar, the router, search
/// and keyboard shortcuts. To add a section, add it here. To build out a
/// planned section, set [available] and register its screen in the router.
@immutable
class AppSection {
  const AppSection({
    required this.id,
    required this.label,
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.group,
    required this.description,
    this.available = false,
    this.planned = const [],
    this.keywords = const [],
  });

  final String id;
  final String label;
  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final SectionGroup group;

  /// One line shown in search results, the dashboard and the page header.
  final String description;

  /// False for sections planned for a later phase. They show a
  /// placeholder page and a "Soon" badge.
  final bool available;

  /// Capabilities listed on the placeholder page.
  final List<String> planned;

  /// Extra search terms (Hindi/colloquial terms operators use).
  final List<String> keywords;

  bool matches(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return true;
    return label.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q) ||
        keywords.any((k) => k.toLowerCase().contains(q));
  }
}

abstract final class AppSections {
  static const dashboard = AppSection(
    id: 'dashboard',
    label: 'Dashboard',
    path: '/dashboard',
    icon: Icons.space_dashboard_outlined,
    selectedIcon: Icons.space_dashboard_rounded,
    group: SectionGroup.overview,
    description: "Today's overview, quick tools and system status",
    available: true,
    keywords: ['home', 'overview'],
  );

  static const documentStudio = AppSection(
    id: 'document-studio',
    label: 'Smart Document Studio',
    path: '/document-studio',
    icon: Icons.auto_awesome_mosaic_outlined,
    selectedIcon: Icons.auto_awesome_mosaic_rounded,
    group: SectionGroup.documents,
    description: 'Customer and service folders, search, duplicates, expiry reminders, versions and USB export',
    available: true,
    keywords: [
      'documents',
      'files',
      'import',
      'print',
      'aadhaar',
      'pan',
      'folder',
      'organise',
      'organize',
      'duplicate',
      'expiry',
      'version',
      'usb',
      'export',
      'rename',
    ],
  );

  static const photoResizer = AppSection(
    id: 'photo-resizer',
    label: 'Photo & Signature Resizer',
    path: '/photo-resizer',
    icon: Icons.photo_size_select_large_outlined,
    selectedIcon: Icons.photo_size_select_large_rounded,
    group: SectionGroup.documents,
    description: 'Portal presets, target-KB compression, background, batch resize and photo sheets',
    available: true,
    keywords: ['photo', 'signature', 'resize', 'compress', 'kb', 'passport', 'background', 'sheet', 'preset', 'dpi'],
  );

  static const idCardFormatter = AppSection(
    id: 'id-card-formatter',
    label: 'ID Card Print Formatter',
    path: '/id-card-formatter',
    icon: Icons.badge_outlined,
    selectedIcon: Icons.badge_rounded,
    group: SectionGroup.documents,
    description: 'Crop ID cards from scans or PDFs and print them on A4 or PVC at true size',
    available: true,
    keywords: ['id', 'card', 'aadhaar', 'pan', 'voter', 'pvc', 'cr80', 'abha', 'ayushman', 'e-shram', 'ration'],
  );

  static const pdfTools = AppSection(
    id: 'pdf-tools',
    label: 'PDF Tools',
    path: '/pdf-tools',
    icon: Icons.picture_as_pdf_outlined,
    selectedIcon: Icons.picture_as_pdf_rounded,
    group: SectionGroup.documents,
    description: 'Merge, split, reorder, rotate, crop, compress, convert and unlock PDFs',
    available: true,
    keywords: ['pdf', 'merge', 'split', 'compress', 'convert', 'password', 'unlock', 'jpg', 'png', 'rotate', 'extract'],
  );

  static const scanner = AppSection(
    id: 'scanner',
    label: 'Scanner',
    path: '/scanner',
    icon: Icons.document_scanner_outlined,
    selectedIcon: Icons.document_scanner_rounded,
    group: SectionGroup.documents,
    description: 'Scan single or multi-page documents, straighten and crop them, and save as PDF, JPG or PNG',
    available: true,
    keywords: ['scan', 'wia', 'twain', 'image capture', 'adf', 'feeder', 'multi-page'],
  );

  static const customers = AppSection(
    id: 'customers',
    label: 'Customer Management',
    path: '/customers',
    icon: Icons.people_alt_outlined,
    selectedIcon: Icons.people_alt_rounded,
    group: SectionGroup.customers,
    description: 'Customers, their applications, bills, dues, documents and history',
    available: true,
    keywords: ['customer', 'client', 'profile', 'mobile', 'address', 'crm', 'dues', 'pending', 'history', 'notes'],
  );

  static const autoFill = AppSection(
    id: 'auto-fill',
    label: 'Auto-Fill Assistant',
    path: '/auto-fill',
    icon: Icons.edit_note_outlined,
    selectedIcon: Icons.edit_note_rounded,
    group: SectionGroup.customers,
    description: 'Copy or fill saved customer details into portal forms — you always submit yourself',
    available: true,
    keywords: ['form', 'fill', 'autofill', 'copy', 'browser', 'extension', 'chrome', 'edge'],
  );

  static const applicationTracker = AppSection(
    id: 'applications',
    label: 'Application Tracker',
    path: '/applications',
    icon: Icons.track_changes_outlined,
    selectedIcon: Icons.track_changes_rounded,
    group: SectionGroup.customers,
    description: 'Every application with its status, dates, charges and follow-ups',
    available: true,
    keywords: [
      'application',
      'status',
      'tracking',
      'acknowledgement',
      'overdue',
      'follow up',
      'reminder',
      'pending',
      'rejected',
      'delivered',
    ],
  );

  static const portals = AppSection(
    id: 'portals',
    label: 'Portal Dashboard',
    path: '/portals',
    icon: Icons.language_outlined,
    selectedIcon: Icons.language_rounded,
    group: SectionGroup.customers,
    description: 'Open official government and service portals in one click',
    available: true,
    keywords: [
      'portal',
      'website',
      'links',
      'government',
      'saral',
      'e-disha',
      'ppp',
      'parivar',
      'kisan',
      'digipay',
      'ayushman',
      'eshram',
      'pan',
      'passport',
      'digital seva',
    ],
  );

  static const smartBrowser = AppSection(
    id: 'smart-browser',
    label: 'Smart Browser',
    path: '/smart-browser',
    icon: Icons.public_outlined,
    selectedIcon: Icons.public_rounded,
    group: SectionGroup.customers,
    description: 'Browse websites and government portals without leaving SmartDesk',
    available: true,
    keywords: ['browser', 'web', 'internet', 'website', 'google', 'search', 'chrome', 'edge', 'url', 'online'],
  );

  static const whatsapp = AppSection(
    id: 'whatsapp',
    label: 'WhatsApp Web',
    path: '/whatsapp',
    icon: Icons.chat_outlined,
    selectedIcon: Icons.chat_rounded,
    group: SectionGroup.customers,
    description: 'Message customers on WhatsApp Web without leaving SmartDesk',
    available: true,
    keywords: ['whatsapp', 'message', 'chat', 'customer', 'send', 'document', 'status update'],
  );

  static const serviceGuide = AppSection(
    id: 'service-guide',
    label: 'Service & Fee Guide',
    path: '/service-guide',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
    group: SectionGroup.customers,
    description: 'Documents, eligibility, steps and verified fees for each service',
    available: true,
    keywords: ['service', 'fee', 'rate', 'price', 'charges', 'checklist', 'documents', 'eligibility'],
  );

  static const billing = AppSection(
    id: 'billing',
    label: 'Billing & Receipts',
    path: '/billing',
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long_rounded,
    group: SectionGroup.accounts,
    description: 'Bills with quantity, discount and payment modes; thermal and A4 receipts',
    available: true,
    keywords: ['bill', 'invoice', 'receipt', 'payment', 'print', 'thermal', 'upi', 'cash', 'price list'],
  );

  static const khata = AppSection(
    id: 'khata',
    label: 'Daily Khata',
    path: '/khata',
    icon: Icons.auto_stories_outlined,
    selectedIcon: Icons.auto_stories_rounded,
    group: SectionGroup.accounts,
    description: 'Who owes what, and payments against dues',
    available: true,
    keywords: ['khata', 'ledger', 'udhaar', 'credit', 'dues', 'pending', 'outstanding'],
  );

  static const cashbook = AppSection(
    id: 'cashbook',
    label: 'Cashbook',
    path: '/cashbook',
    icon: Icons.payments_outlined,
    selectedIcon: Icons.payments_rounded,
    group: SectionGroup.accounts,
    description: 'Opening and closing cash, money in by mode, and expenses',
    available: true,
    keywords: ['cash', 'expense', 'balance', 'income', 'opening', 'closing', 'upi', 'bank'],
  );

  static const wallet = AppSection(
    id: 'wallet',
    label: 'Wallet Reconciliation',
    path: '/wallet',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet_rounded,
    group: SectionGroup.accounts,
    description: 'Wallet, bank, cash and UPI balances from your records, checked against the real balance',
    available: true,
    keywords: [
      'wallet',
      'reconcile',
      'balance',
      'topup',
      'top-up',
      'digital seva',
      'digipay',
      'aeps',
      'bank',
      'deposit',
      'withdrawal',
      'transfer',
      'difference',
    ],
  );

  static const reports = AppSection(
    id: 'reports',
    label: 'Reports & Analytics',
    path: '/reports',
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights_rounded,
    group: SectionGroup.accounts,
    description: 'Profit and loss, service-wise and payment-wise earnings',
    available: true,
    keywords: ['report', 'analytics', 'earnings', 'profit', 'loss', 'daily', 'monthly', 'yearly', 'export'],
  );

  static const snippets = AppSection(
    id: 'snippets',
    label: 'Clipboard & Snippets',
    path: '/snippets',
    icon: Icons.content_paste_outlined,
    selectedIcon: Icons.content_paste_rounded,
    group: SectionGroup.tools,
    description: 'Saved text, centre details, remarks and customer templates, copied in one click',
    available: true,
    keywords: ['clipboard', 'copy', 'snippet', 'text', 'address', 'remarks', 'template', 'quick copy', 'centre'],
  );

  static const ageCalculator = AppSection(
    id: 'age-calculator',
    label: 'Age & Date Calculator',
    path: '/age-calculator',
    icon: Icons.cake_outlined,
    selectedIcon: Icons.cake_rounded,
    group: SectionGroup.tools,
    description: 'Age on any date, eligibility by age limits, date differences and adding days',
    available: true,
    keywords: ['age', 'dob', 'birth', 'eligibility', 'cutoff', 'date', 'difference', 'days', 'umar', 'aayu'],
  );

  static const hindiTyping = AppSection(
    id: 'hindi-typing',
    label: 'Hindi Typing',
    path: '/hindi-typing',
    icon: Icons.translate_outlined,
    selectedIcon: Icons.translate_rounded,
    group: SectionGroup.tools,
    description: 'Type Hindi by writing it in English letters; edit, copy and reuse common phrases',
    available: true,
    keywords: ['hindi', 'transliteration', 'devanagari', 'unicode', 'typing', 'phrases', 'हिंदी'],
  );

  static const officeTools = AppSection(
    id: 'tools',
    label: 'Office Tools',
    path: '/tools',
    icon: Icons.handyman_outlined,
    selectedIcon: Icons.handyman_rounded,
    group: SectionGroup.tools,
    description: 'Calculator, file renamer, document organiser, image converter and photo editor',
    available: true,
    keywords: [
      'calculator',
      'rename',
      'files',
      'organise',
      'organize',
      'folder',
      'convert',
      'jpg',
      'png',
      'image',
      'photo',
    ],
  );

  static const backup = AppSection(
    id: 'backup',
    label: 'Backup & Restore',
    path: '/backup',
    icon: Icons.backup_outlined,
    selectedIcon: Icons.backup_rounded,
    group: SectionGroup.system,
    description: 'Encrypted backups to this computer, a USB drive or a cloud folder, and restore',
    available: true,
    keywords: ['backup', 'restore', 'export', 'cloud', 'usb', 'external drive', 'pen drive', 'history'],
  );

  static const security = AppSection(
    id: 'security',
    label: 'Security & Privacy',
    path: '/security',
    icon: Icons.shield_outlined,
    selectedIcon: Icons.shield_rounded,
    group: SectionGroup.system,
    description: 'PIN, automatic lock, encryption, end-of-day cleanup and data privacy',
    available: true,
    keywords: ['pin', 'lock', 'password', 'privacy', 'touch id', 'hello', 'encryption', 'cleanup', 'timeout', 'delete'],
  );

  static const license = AppSection(
    id: 'license',
    label: 'License & Subscription',
    path: '/license',
    icon: Icons.workspace_premium_outlined,
    selectedIcon: Icons.workspace_premium_rounded,
    group: SectionGroup.system,
    description: 'Your plan, trial, activation, renewal and computers',
    available: true,
    keywords: ['license', 'subscription', 'plan', 'activate', 'renew'],
  );

  static const settings = AppSection(
    id: 'settings',
    label: 'Settings',
    path: '/settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
    group: SectionGroup.system,
    description: 'Appearance, printing and app preferences',
    available: true,
    keywords: ['preferences', 'theme', 'printer', 'dark mode'],
  );

  /// In sidebar order.
  static const all = <AppSection>[
    dashboard,
    documentStudio,
    photoResizer,
    idCardFormatter,
    pdfTools,
    scanner,
    customers,
    autoFill,
    applicationTracker,
    portals,
    smartBrowser,
    whatsapp,
    serviceGuide,
    billing,
    khata,
    cashbook,
    wallet,
    reports,
    snippets,
    ageCalculator,
    hindiTyping,
    officeTools,
    backup,
    security,
    license,
    settings,
  ];

  static AppSection? forLocation(String location) {
    for (final s in all) {
      if (location == s.path || location.startsWith('${s.path}/')) return s;
    }
    return null;
  }

  static Map<SectionGroup, List<AppSection>> get grouped => {
    for (final g in SectionGroup.values)
      g: [
        for (final s in all)
          if (s.group == g) s,
      ],
  };
}
