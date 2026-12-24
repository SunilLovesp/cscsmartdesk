# CSC SmartDesk

Desktop app for Windows and macOS, built with Flutter.

## Getting started

```sh
flutter pub get
dart run build_runner build      # generates Drift, Freezed and JSON code
flutter run -d macos              # or: flutter run -d windows
```

Optional build configuration (Firebase etc.):

```sh
cp config/example.json config/dev.json   # fill in values; config/*.json is git-ignored
flutter run -d windows --dart-define-from-file=config/dev.json
```

When `FIREBASE_ENABLED` is false or the options are incomplete, the app runs fully offline.

Run `dart run build_runner watch` while you edit models or tables.

## Checks

```sh
flutter analyze
flutter test                      # includes a real-Chrome extension test; skipped if node or Chrome is missing
flutter test --exclude-tags e2e   # without the browser test (it also skips itself while a running
                                  # SmartDesk has the browser link on, since that owns port 47615)
flutter test test/drift           # database migrations against schema snapshots

# Browser extension unit tests (jsdom)
cd tool/extension_tests && npm install && npm test
```

## Architecture

```
lib/
  main.dart               Calls bootstrap(). Nothing else.
  app/                    bootstrap (async setup + provider overrides), root widget
  core/
    config/               Build-time config (--dart-define)
    constants/            App constants, secure-storage and prefs keys
    errors/               AppException hierarchy (user-facing messages)
    logging/              package:logging setup
    navigation/           AppSections: the 20 sidebar sections (single source for sidebar, router, search, shortcuts)
    platform/             AppPlatform: the single place that decides Windows vs macOS
    providers/            App-wide providers (DB, prefs, directories)
    router/               GoRouter config, route paths, lock redirect
    shortcuts/            AppCommand: one list → Ctrl shortcuts (Windows) / ⌘ menu bar (macOS)
    theme/                Palette, AppColors (semantic colours), tokens (spacing/radius/durations), ThemeData
  database/               Drift database, tables, DAOs
  security/               Secure storage, PIN hashing (PBKDF2), Touch ID / Windows Hello, app lock
  services/               Platform services, each behind a Riverpod provider
    files/                Native file picker + copying into app-managed storage
    printing/             System print dialog + direct printing to a saved printer
    scanner/              ScannerService interface + windows_/macos_/unsupported_ implementations
    imaging/              Image resizing (background isolate)
    pdf/                  PDF generation
    device/               Device and install ID (support, licensing)
    cloud/                Optional Firebase init; offline-first
    storage/              App directories
    system/               Shell integration (reveal in Finder/Explorer, Windows desktop shortcut)
  features/<feature>/
    domain/               Models (Freezed) and repository interfaces
    data/                 Repository implementations
    presentation/         Screens, controllers (Riverpod), feature widgets
  models/                 Models shared across features
  widgets/                Shared UI: AppCard, StatTile, StatusPill, Kbd, ResponsiveGrid, PageScaffold
    shell/                Sidebar, top bar, command list (shortcuts + menu bar + search)
  utils/                  Pure helpers (no I/O)
```

Each feature (`dashboard`, `documents`, `scanner`, `settings`, `lock`, `security_privacy`, `notifications`, `search`, `sections`) has its own `domain`, `data` and `presentation` folders where it needs them. Dependencies point inward: presentation → domain ← data. Screens never touch Drift or plugins directly.

### Platform rules

- Shared code never checks `Platform.isWindows`. It asks `AppPlatform` or a service capability (for example `ScannerService.capability`).
- OS-specific code lives in its own file (`windows_scanner_service.dart`, `windows_powershell.dart`), chosen by a provider.
- Shortcuts are defined once in `AppShell`. They use ⌘ and the native menu bar on macOS, and Ctrl elsewhere.

| Capability | Windows | macOS |
|---|---|---|
| File selection | IFileOpenDialog (`file_picker`) | NSOpenPanel; sandbox `files.user-selected.read-write` |
| Drag and drop | `desktop_drop` | `desktop_drop` |
| Printing | Win32 print dialog; direct print to a saved printer | NSPrintPanel; `com.apple.security.print` entitlement |
| Scanning | WIA dialog through PowerShell COM; Windows Fax and Scan for multi-page | Opens Image Capture, then you import the file (direct ImageCaptureCore: later phase) |
| Device auth | Windows Hello | Touch ID |
| Secrets | Credential Manager (DPAPI) | Keychain (legacy keychain, so no provisioning profile is needed) |
| Shortcuts | Ctrl+K search, Ctrl+1–9 sections, Ctrl+, settings, Ctrl+O import, Ctrl+L lock, Ctrl+B sidebar, Ctrl+Shift+D theme, Ctrl+Shift+N notifications, Ctrl+/ help, Ctrl+P print | Same keys with ⌘ (⇧⌘ for Shift combinations), shown in the native menu bar |
| Desktop shortcut | Settings → "Create" (.lnk in the user's Desktop folder) | Handled by the installer or DMG |

### UI

- **Sections.** All 20 sections are listed in `core/navigation/app_sections.dart`. A section with `available: false` gets a "Soon" tag and a placeholder page listing its planned features. It never shows mock data. To build one, set `available: true`, then add its screen to `_screenFor` in `core/router/app_router.dart`.
- **Design tokens.** Use `AppSpacing`, `AppRadius` and `AppDurations` from `core/theme/app_tokens.dart`, not literal numbers. For status colours, use `context.appColors`.
- **Fonts.** The app uses the native font: Segoe UI on Windows, SF Pro on macOS. No fonts are bundled.
- **Layout.** The sidebar collapses automatically below 1180 px until the user picks a setting (Settings → Appearance or Ctrl/⌘+B). Card grids reflow with the window width (`ResponsiveGrid`).
- **Notifications.** Imports, scans and system checks (no PIN set, backup off) post to the notification center. Notifications last only for the current session.

### Drag and drop from the computer

- Every place that takes files accepts them dragged in from Explorer / Finder: Document Studio (files and whole
  folders), the document details panel (as a new version), photo editor, Target KB, batch resize, photo sheet, ID card
  formatter, all PDF tools, scanner import, image converter, file renamer and document organiser (folders, or just
  the files to rename), a customer's documents tab, and Backup & Restore (`.sdbackup`).
- Dropped anywhere else (or on the Dashboard), SmartDesk asks **what to do with the files** and offers only what
  fits: photos → edit, KB resize, batch, photo sheet, ID card, images to PDF, convert; PDFs → compress, unlock, to
  images, merge/arrange, ID card; folders → import, rename, organise; a backup → restore; any file → Document Studio
  or a customer's encrypted record. The files are handed to the chosen tool and its page opens.
- With drop areas inside drop areas, only the innermost one takes a drop (`DropZoneRegistry`).

### Smart Document Studio (folders and file organiser)

- **Folders without moving files:** all documents, recently used, not filed, expiring soon, duplicates; a folder per
  **customer** (created automatically when a document is filed for them; names shown while customer data is
  unlocked), per **service** and per **document type** (Aadhaar, PAN, voter ID, ration card, photo, signature,
  certificates… guessed from the file name on import).
- **Import:** files, or whole folders (*Import folder* or drag a folder in; subfolders are searched, hidden files
  skipped). Importing while a customer's or service's folder is open files the documents there.
- **Duplicates:** each file's SHA-256 is stored; the same file is not imported twice (reported), and older
  duplicates are listed in *Duplicates*.
- **Filing and renaming:** *File to customer* (optionally renaming to "Customer - Type - Date"), *Details* (type,
  service, expiry for many at once), *Rename* with a pattern (`{customer} {type} {service} {date} {n} {name}`) and a
  preview.
- **Expiry reminders:** a "valid until" date per document; *Expiring soon* lists those expired or ending within 30
  days, and a notification appears once a day.
- **Thumbnails:** grid with the first page of PDFs and image previews; the details panel shows every PDF page.
- **Search** by file name, customer name, service, type or note.
- **Version history:** *New version…* keeps the current file as a version; any version can be restored (the current
  one is kept too) or deleted. Cleanup never treats version files as leftovers.
- **Export to USB:** selected documents or a customer's whole folder are copied into a dated folder on a drive,
  in customer/service folders or flat; clashing names are numbered, nothing is overwritten; exports of customer
  documents are recorded in the access log.
- Customer pages have a *Document folder* button. Data: schema v12 adds filing columns to `documents` and the
  `document_versions` table.

### Photo & Signature Resizer

- **Engine.** The pipeline is pure Dart and runs in background isolates. It lives in `lib/services/imaging/`: `photo_pipeline.dart` (orient → crop → resize → background → adjust → encode), `target_size_encoder.dart` (fits files to KB limits) and `image_metadata.dart` (writes DPI into JPEG and PNG). Saved files have their EXIF data removed, including GPS location.
- **Target size.** JPEG quality is binary-searched for the largest file within the limit. Dimensions are reduced only when "Allow reducing dimensions" is on. File size moves in steps, so the UI reports the closest size achieved and never promises an exact one.
- **Presets.** Presets are data, not code. They are stored in the `image_presets` table as JSON (added in schema v2 with a migration). Built-in presets ship *unverified*, and the starter values for several portals are placeholders. An administrator verifies a preset by recording its source and date. Changing a requirement without re-verifying clears the old verification. When an app PIN is set, editing presets requires it. Export and import JSON to share verified presets between counters.
- **Background removal.** Implementations sit behind `BackgroundRemover` in `background_remover.dart`. "Plain background" works now (edge flood-fill with feathering). "AI (offline)" is a stub marked unavailable until a model and runtime are bundled. Face detection (`FaceDetector`) is a stub too. "Face-centred" crops fall back to an upper-centred crop, and the editor shows an oval face guide.
- **Photo sheets.** Photos are laid out at true size on A4 or 4×6 in, oriented to fit the most. With 3 mm margins, 4×6 holds 8 passport photos (35×45 mm); with 5 mm it holds 6. To keep the size correct, print at 100% (actual size).

### ID Card & PVC Print Formatter

- **Input.** Cards come in as images or PDFs. PDFs are rendered with PDFium (see PDF Tools below). For password-protected PDFs such as e-Aadhaar, the operator is asked for the password.
- **Detection.** `lib/services/imaging/card_detector.dart` finds card-shaped regions (CR80 aspect, either orientation) on plain backgrounds. On e-Aadhaar pages it pairs the side-by-side cards as front and back. It does not correct perspective or fine tilt; the operator adjusts those with the crop frame and the Straighten slider.
- **Layout.** `card_sheet_plan.dart` is pure layout maths, tested. Cards fit 1, 2, 4 or 5 per A4, or a custom grid, arranged front | back, front over back, fronts only, or double-sided (backs mirrored for a long-edge flip). Picking 5 per sheet switches to tighter spacing, because 5 rows don't fit with roomy margins.
- **PVC.** Output is either CR80 pages (85.6 × 54 mm, one per side) for card printers, or the card placed on an A4 page for inkjet PVC trays. Options cover rotating the back 180° and bleed. "Print" uses direct printing when a printer is chosen and the system supports it.
- **Calibration.** Print the ruler page, measure it, and the app stores scale and offset corrections per printer and medium, with separate offsets for the back side. The maths is in `print_calibration.dart` and tested against a simulated printer. Saved layouts and calibrations are kept in the `card_layouts` and `print_calibrations` tables (schema v3). Customer card images stay in memory only, for the current session.

### PDF Tools & Scanner

- **Engine.** All PDF work runs on PDFium through `pdfrx` (`lib/services/pdf/pdf_engine.dart`). The native library is fetched and bundled at build time. Unit tests use the same PDFium through its build hook, so the PDF tests run against the real engine.
- **Page operations.** Merge, split, extract, reorder, rotate and crop copy pages as they are, so text stays selectable and vector content stays sharp. Output is always built into a new document: in this `pdfrx` version, reordering pages inside the source document saves them in the wrong order (covered by a test). Crop sets each page's crop box through PDFium's C API, mapped back through any page rotation.
- **Passwords.** Protected PDFs open with a password prompt everywhere, including the ID card tool. Unlock saves a copy with the security removed (checked with macOS PDFKit). Adding a password to a PDF is not supported.
- **Compression** (`pdf_compressor.dart`). Pages are re-rendered as JPEG at falling resolutions, with quality binary-searched against the target. Quality is estimated on sample pages, then confirmed with a full build. This loses selectable text, so a PDF already under the target is left unchanged, and the UI shows a close-up of original and compressed text side by side.
- **Scanning on Windows.** WIA, scripted through PowerShell (`windows_scanner_service.dart`). It lists scanners and scans the flatbed, or loops the document feeder until `WIA_ERROR_PAPER_EMPTY`. The Windows scan dialog is the fallback. TWAIN was considered; it would need a native data-source manager and FFI bridge, while WIA reaches the same devices. **Not yet tested with real scanner hardware.**
- **Scanning on macOS.** ImageCaptureCore, through a Swift bridge in `macos/Runner/MainFlutterWindow.swift` (channel `cscsmartdesk/scanner`): discovery, flatbed or feeder, resolution, colour/grey. Verified to build and respond, but **not yet tested with a scanner attached**. Image Capture remains the fallback.
- **Fallback.** Scanned images and PDFs can always be imported or dropped into the scan session.
- **Scan fixes.** Tilt is estimated by projection profile (`deskew.dart`, accurate to about ±0.4° in tests), and sideways pages can be turned upright automatically. Upside-down pages need a manual 180° turn; detecting them would need OCR.

### Customer management (CRM)

- **Screens.** Customer Management opens on dashboard tiles: total customers, new today, pending applications (with follow-ups due), pending payments and collected today. *Today's work* lists pending applications, pending payments and recently served customers. *All customers* has search, filters (dues, open applications, follow-up due, temporary) and sorting. Search covers name, mobile, email, address, document numbers and application service, portal and acknowledgement number. Each customer has a page (`/customers/<id>?tab=…`) with History, Applications, Billing, Documents, Notes and Profile tabs. The main dashboard shows the same counts.
- **Data** (`lib/database/tables/crm_tables.dart`, `lib/features/crm/`). The tables are `customer_applications`, `customer_bills`, `customer_payments` (amounts in paise), `customer_notes`, `customer_files`, `customer_events` (history) and `access_log`.
  - Every piece of text is sealed with AES-256-GCM in `nonce` + `cipher_text`, bound to `<table>:<row id>`. This covers service names, reference numbers, bill items, notes, file names and history lines.
  - Only ids, amounts, statuses and dates are plain, so counts and totals work while customer data is locked and nothing personal is readable.
  - A test scans the raw database file for every value typed in.
- **Integrity.**
  - Foreign keys are enforced with `ON DELETE CASCADE`, so deleting a customer removes everything linked to them, including their encrypted document files.
  - SQL `CHECK` constraints reject non-positive amounts.
  - A payment cannot exceed what is due on its bill.
  - Bills are numbered sequentially inside a transaction.
- **Documents.**
  - Files up to 25 MB are encrypted into `customer_files/<id>.bin` in the app's support folder.
  - They open in an in-app viewer and are never decrypted to disk.
  - *Save a copy* asks for the PIN and is logged.
  - Each file can have a keep-until date, after which cleanup deletes it.
  - Naming a file as Aadhaar shows a warning that recommends the masked Aadhaar and a short keep period.
- **Guards.** Free text (notes, references, bill items, payment notes) goes through `freeTextProblem` in the repository. It refuses full Aadhaar numbers and written-down OTPs, passwords, MPINs and UPI or ATM PINs. A bare "PIN 124001" is allowed, because that is a postal code.
- **Access control.**
  - Customer data has to be unlocked (with the PIN, when one is set), and decrypted data is dropped from memory when it locks.
  - Deleting a customer, bill, payment, application or document, saving a document outside the app, and *Erase all* ask for the PIN again.
  - The access log in Security & Privacy records unlocks, wrong PINs, deletions, exports and cleanups. It holds counts only, never names.
- **Cleanup.** Expiring temporary customers, *Close the day* and *Delete unused after N days* skip customers who still owe money or have an open application, and report how many were kept.
- **Not included yet** (later phases): receipts and printing (Billing & Receipts), the Khata ledger and reports. They are meant to build on these tables.

### Application Tracker

- **Screen** (`lib/features/applications/`).
  - Dashboard tiles: pending (draft, pending, submitted, under review), completed (approved, delivered), rejected, submitted today, overdue (still active after the expected delivery date) and follow-ups due. Tapping a tile filters the list. The counts come from plain columns, so they show while customer data is locked.
  - Tabs: **Applications** (search, quick filters, status / portal / service / payment / period filters, sorting), **Follow-ups** (overdue, today, upcoming, done) and **Services & portals** (the catalogue).
  - Links: `/applications?tab=follow-ups`. The customer page's Applications tab shows the same tiles and that customer's reminders.
- **Application record.**
  - Customer (picker with search, or add a new one), service and portal (from the catalogue or free text), application number, status, submission and expected delivery dates, service charge, government fee, payment received now, optional follow-up reminder, and notes.
  - Picking a catalogue service fills in its portal and charges, and suggests the expected date from its typical days.
- **Statuses.** Draft, Pending, Submitted, Under review, Approved, Rejected, Delivered and Cancelled.
  - *Active* (draft → approved) applications can be overdue and protect the customer from automatic cleanup.
  - `closed_on` is set when an application is approved, delivered, rejected or cancelled.
- **Charges and payment status.** Service charge and government fee are kept on one bill linked to the application, and that bill is updated when the charges change. Charges cannot drop below what has been received, and payments cannot exceed what is due. Payment status (No charge / Unpaid / Part paid / Paid) is worked out from the linked bills, so it always matches Billing and pending payments.
- **Follow-up reminders** (`customer_reminders`).
  - Each has a day and time and an optional link to an application. The note is encrypted.
  - Reminders can be done, snoozed or edited.
  - A check every minute raises one in-app notification per newly due reminder, without the customer's name. Changing the date re-arms it.
  - *Message customer* suggests a status message, editable and signed with the centre name. It can be copied, or opened in WhatsApp (`wa.me`) for the operator to send. SmartDesk never sends messages itself.
- **Catalogue** (`service_catalog`). Holds service names and usual portals only. No charges, government fees or processing times are shipped, because they change and differ by state; the operator enters them.
- **Migration v5 → v6.**
  - Statuses are renamed: In process → Under review, Action needed → Pending, Completed → Approved.
  - Follow-up dates on open applications become reminders.
  - `follow_up_on` is dropped in a table rebuild, and charges, expected date and closed date are added.
  - Old encrypted payloads still read: the plain columns are authoritative and old status names are mapped.
  - Tested against the snapshot with data.

### Billing, Daily Khata, Cashbook & Reports

- **Billing & Receipts** (`lib/features/billing/`).
  - Bills can be for walk-ins (optional name on the receipt) or saved customers.
  - Lines come from the price list (counter services such as printing, photocopy and passport photos, plus application services with a price) or are typed in, each with quantity × unit price.
  - A line is either the centre's charge or a **government fee**. A price-list service with a government fee adds it as its own line.
  - Discounts can be given in ₹ or %, and apply to the centre's charges only, never to government fees.
  - Payment: paid in full, part payment or pending, by cash, UPI, bank, card, wallet or other, with a reference.
  - *Save & print receipt* (Ctrl+Enter).
  - The composer is also used for bills from the customer page and the Application Tracker.
- **Receipts** (`receipt_pdf.dart`).
  - Formats: 58 mm and 80 mm thermal rolls (page as long as the content), A4, or a custom width (40–210 mm). Printed through the OS driver, with a dialog or quick print to the preferred printer, or saved as PDF.
  - Contents: centre name, address, phone and CSC ID, operator, receipt no. (`<prefix>-000123`), date and time, customer, lines, discount, government fees included, total, each payment with its mode, balance due, footer.
  - Optional QR code: a UPI link for the balance due (`upi://pay`, only when something is due and a UPI ID is set), or the receipt details.
  - Amounts print as "Rs.", because the built-in PDF fonts have no ₹ sign.
  - Tests check each format's page width and text with PDFium.
- **Daily Khata.** Shows customers with dues (oldest bill, over-30-days flag, message, open customer) and unpaid walk-in bills. *Receive* takes one payment against a customer's dues and settles the oldest bills first.
- **Cashbook.**
  - Per day: opening cash (entered, or carried from the last counted or entered day), cash, UPI and bank received, cash paid out, expected closing.
  - *Count cash & close the day* records the counted cash and shows short or excess; the next day opens with it.
  - The day also shows service charges received, government fees in the day's receipts, bills raised and all pending payments.
  - Money out is recorded with a category: business expense, government fees / portal wallet paid (pass-through), cash deposited in bank (transfer) or owner withdrawal.
- **Reports** (daily, weekly from Monday, monthly, Indian financial year April–March; CSV export).
  - Profit and loss on money received:
    - **Gross receipts**
    - − **government fees collected** (each payment split in its bill's proportion of fees to total)
    - = **service revenue**
    - − **business expenses**
    - = **net profit**
  - Government fees paid out, bank deposits and owner withdrawals are listed apart, with government fees collected but not yet paid out.
  - Bills raised in the period show charges, discounts, government fees and what is still unpaid.
  - Also: earnings by payment mode; by service (from `bill_lines`, billed basis); expenses by category; and a day-by-day or month-by-month trend.
- **Data (schema v8).**
  - Bills gain `service_paise`, `discount_paise`, `govt_fee_paise` and `split_known`.
  - New tables: `bill_lines` (service id, kind, quantity, unit, amount; no text), `expenses` and `cashbook_days`.
  - Cashbook and reports read only these plain columns, so they work without unlocking customer data.
  - Bills from before v8 are split from their sealed items the first time customer data is unlocked; until then they count as service revenue.
  - Bills and payments now outlive their customer: deleting a customer clears the link (`ON DELETE SET NULL`) and keeps the money in the accounts. *Erase all customer data* deletes bills too, because their sealed details become unreadable.
- **Prices.** Counter services ship without prices, because they are the centre's own. Set them in Billing → Price list.

### Wallet Reconciliation

- **Accounts** (`lib/features/wallet/`, tables `wallet_accounts`, `wallet_entries`, `wallet_checks`). Starter accounts: Digital Seva wallet, DigiPay wallet, AEPS wallet, Bank account, Cash in hand, UPI balance. All of them can be renamed, added, archived or deleted.
- **Balances come from the centre's own records only.** There is no authorised API for Digital Seva, DigiPay, AEPS providers or banks, so nothing is fetched. The screen says so, and a portal-linked account has a button that opens the portal in the browser so the operator can look.
- **Balance** = opening balance (as of a start date) + deposits − withdrawals ± transfers ± adjustments, plus, for an account linked to billing modes, payments received by those modes minus expenses paid by them.
  - An account can take several modes (schema v10, `linked_methods`). The starter *Bank account* takes bank transfers **and UPI**, because UPI money lands in the bank. *UPI balance* is unlinked and kept for UPI wallets entered by hand. Each mode belongs to one active account; cash stands alone.
  - *Cash in hand* (linked to cash) follows the Cashbook: its opening cash and daily counts. Wallet transfers in and out of cash show in the Cashbook's Money in / Money out, and its closing includes them.
  - Cashbook expenses for wallet top-ups and bank deposits have an *Into account* choice that credits the wallet.
- **Entries**: deposit (top-up, commission, refund, settlement), withdrawal (service / government fee, charges, cash to a customer), transfer (e.g. Bank → Digital Seva, Cash → AEPS for an AEPS cash withdrawal), each with a transaction ID / UTR and note. Entries before an account's start date are refused, and Aadhaar numbers, passwords and OTPs are refused in notes.
- **Statements** per day, week or month: opening, deposits, withdrawals, transfers in and out, adjustments, closing, and every line with a running balance. For cash, a Cashbook count or entered opening that differs from the expected cash shows as a line.
- **Reconciliation**: enter the actual balance (portal, statement, counted) for one account or for all at once in the *Reconcile* tab. The difference (short / excess) is saved with the check. Optionally an adjustment is posted so the records match; it is off by default, so the operator can look for the missing entry first.
- **Reports**: transfers into portal wallets count as government fees paid out (not expenses).

### Productivity tools

- **Clipboard & Snippets** (`lib/features/snippets/`, table `snippets`).
  - Saved text in groups: centre & operator, customer templates, common remarks, Hindi phrases, general. Pin, search (Enter copies the first match), one-click copy, use counts, and *Restore starter snippets*.
  - Placeholders: `{centre}`, `{centre_address}`, `{centre_phone}`, `{csc_id}`, `{operator}`, `{upi_id}`, `{today}`, `{time}` come from Settings → Centre & receipts and the clock. `{name}`, `{father}`, `{dob}`, `{mobile}`, `{address}` and the other customer placeholders ask for a customer when copying (customer data must be unlocked) and are filled from the encrypted profile.
  - Customer details are never stored in snippets. Snippet text refuses Aadhaar numbers, passwords and OTPs, and copied mobile, date of birth or address clears from the clipboard after the Settings delay.
  - **Quick copy** anywhere: ⇧⌘C / Ctrl+Shift+C. There is no clipboard history, on purpose (it would capture OTPs and passwords).
- **Age & Date Calculator** (`lib/features/tools/domain/date_math.dart`).
  - Age in years, months and days on any date (dates typed as DD/MM/YYYY or picked), with total days, weekday and next birthday.
  - Eligibility: minimum and maximum age on a cut-off date, plus relaxation years. "Maximum 40" means eligible until the day before the 41st birthday. Shows the eligible birth-date window. No exam or scheme limits are shipped.
  - Date difference (optionally counting the end date; also without Sundays), and adding or subtracting days, weeks, months or years. Month arithmetic clamps to the month's end; 29 February birthdays fall on 28 February in other years.
- **Hindi Typing** (`lib/features/hindi/`). Offline English-letter → Devanagari transliteration: nothing typed leaves the computer.
  - Each word converts when a space or punctuation follows. 1–9 picks another spelling, Esc keeps the word in English, clicking a converted word shows its other spellings, Ctrl+G switches Hindi/English.
  - Spelling comes from the operator's own earlier choices (table `hindi_words`, manageable and erasable), then a built-in dictionary of about 550 common spellings (relations, addresses, forms, offices, months, names), then phonetic rules (joined consonants, silent *a*, anusvara), with ranked alternatives.
  - Hindi digits (०–९) and "।" for a full stop are optional. Also: common phrases (the Hindi snippets), a letters and signs palette, *Convert English words*, copy, paste, save as phrase. The text is plain Unicode.
- **Office Tools** (`lib/features/tools/`).
  - **Calculator** with brackets, desk-calculator percent (200 + 18% = 236), Indian grouping, amount in words (lakh/crore) and history; also as a dialog anywhere with ⇧⌘M / Ctrl+Shift+M.
  - **File renamer**: pick a folder, untick files to skip, and set a new name, find/replace, prefix/suffix, numbering (by name or date order), letter case, spaces → underscores, special-character removal and lower-case extensions. Every new name is previewed; clashes (case-insensitive) block the run. Renames go through temporary names, so swaps work. A failure puts everything back, and the last run can be undone.
  - **Document organiser**: sorts the files in a folder (e.g. Downloads) into subfolders by type, month or keyword rules (`aadhaar, uid = Aadhaar`, editable), previewed first, never overwriting, with undo. Customer documents inside SmartDesk stay in the Document Studio.
  - **Image converter**: JPG / PNG / WebP / BMP / GIF / TIFF in; JPG (quality), PNG, BMP or TIFF out, with optional resizing and DPI. Transparency becomes white for JPG/BMP. The originals are untouched. HEIC and RAW are not supported.
  - **Photo editor**: opens the existing editor in Photo & Signature Resizer, optionally with a chosen photo.
- **Data (schema v9, v10).** Adds `wallet_accounts`, `wallet_entries`, `wallet_checks`, `snippets` and `hindi_words`, plus `expenses.to_account_id`. Starter accounts and snippets are added once, when upgrading to v9 (deleted ones do not come back). Digital Seva and DigiPay are linked to their portal records when those exist. v10 replaces `linked_method` with the comma-separated `linked_methods` and moves UPI to the starter Bank account, unless the operator had changed either account.

### Licensing (License & Subscription)

- **Plans:** Free Trial (14 days, everything, once per computer), Basic, Pro, Premium, Lifetime. What each unlocks is
  one table, `lib/features/license/domain/entitlements.dart`: Basic = counter work (documents, photos, ID cards, PDF,
  scanner, portals, billing, Khata, Cashbook, tools); Pro adds Auto-Fill, Application Tracker, Wallet, Reports;
  Premium adds browser-extension form filling; Lifetime = Premium without an end date. Customers, backups, security,
  settings and the license page are never locked, so an expired license never holds data hostage.
- **Server-side validation with signed tokens.** The license server (`server/`, see `server/README.md`) activates
  keys, starts trials, enforces device limits, renews and revokes. It answers with Ed25519-signed tokens; the app
  verifies them with the public key compiled in (`--dart-define=LICENSE_PUBLIC_KEY`). Protocol in
  `packages/license_protocol`, shared by both.
- **Device binding** with a per-installation Ed25519 key in the credential store (not MAC address or hardware
  serials): tokens name the device key and every request is signed with it, so copied tokens do not work elsewhere.
- **Offline grace period:** the app re-checks every day (and every 6 hours while open); without contact the token
  works until its `offlineUntil` (7 days), then sections lock until it is online again. A clock set back by more than
  2 hours is detected.
- **License page:** status, plan, licensee, key hint, end date and days left, computers allowed, last online check,
  offline-until; activate a key, start the trial, check now, buy/renew (`LICENSE_PURCHASE_URL`), deactivate this
  computer. A banner warns 5 days before the end, after expiry, and when an online check is due.
- **Builds without `LICENSE_SERVER_URL`/`LICENSE_PUBLIC_KEY` are not connected to a license server** and lock
  nothing (development). Release builds get them from repository secrets in the Windows workflow.

### Portal Dashboard & Service & Fee Guide

- **Portal Dashboard** (`lib/features/portals/`, table `portals`).
  - Clicking a portal opens it in the default browser (`url_launcher`, external application) and records it for *Recently opened*.
  - Search covers name, address, category and notes; Enter opens the first match.
  - Portals can be favourited, are grouped into the 14 categories, and each can have its own icon.
  - Portals can be added, edited and deleted; *Restore starter portals* brings back deleted ones.
  - Only `http(s)` addresses are accepted: no `javascript:` or `file:` links, and no credentials in the URL. Government domains (`gov.in`, `nic.in`) are marked; other domains are flagged to check.
  - SmartDesk never signs in, fills or automates anything on a portal.
- **Starter portals** (`portal_seeds.dart`). Official addresses only, and every link was checked on 21 Dec 2026. Each portal records when and how it was checked:
  - Most loaded from their own government domain.
  - e-Disha is also linked from Haryana district sites.
  - The PAN agencies are the providers authorised by the Income Tax Department.
  - UIDAI and myAadhaar did not answer the automated check, so they ship *not verified*.
  - Operators mark portals verified with a note on how they checked. Checks older than six months are flagged.
- **Service & Fee Guide** (`lib/features/guide/`, guide columns on `service_catalog`). For each service:
  - required documents (one per line, *Copy checklist* for the customer), eligibility and how to apply
  - official fee and fee details, and the centre's own service charge (used by new applications)
  - typical days, the linked portal, the official service page, and where the details were checked
  - last verified date
- **Nothing is shipped as fact.**
  - No government fees, documents or eligibility rules come with the app.
  - Saving an official fee requires an official link.
  - Changing the fee clears the verified date unless the operator confirms they checked it again.
  - Starter services only carry their name and portal link.
- **Migration v6 → v7.**
  - Adds `portals` (seeded) and the guide columns.
  - Links the starter services to the new portal records, unless the operator had renamed the portal.
  - Deleting a portal unlinks its services but keeps their portal name (`ON DELETE SET NULL`).

### CSC Smart Browser

A built-in browser (sidebar → Smart Browser) on the system web engine: **WKWebView** on macOS, **Microsoft Edge
WebView2** on Windows, through `flutter_inappwebview` (pinned to 6.2.0-beta.3: the first release with Swift Package
Manager support on macOS and with downloads, favicons and certificate events on Windows).

- **Browsing:** Chrome-style tabs (own history each; kept while other modules are open; restored at start unless turned
  off), address bar (site names get `https://`, words become a Google search), back / forward / reload / stop / home,
  HTTPS sign, favicon and title, SmartDesk error pages (offline, not found, timeout, bad certificate). Certificate
  checks are never disabled.
- **Safety:** `file:`, `javascript:` and other apps' links are refused; mail/phone links ask first; typed scripts are
  only searched for. Passwords and form entries are never saved by the browser.
- **Portals:** Portal Dashboard links, the Service Guide and Wallet open portals in a new tab; a Portals menu in the
  toolbar; a badge in the address bar on Portal Dashboard sites (look-alike hosts don't match); "Add this site to
  Portal Dashboard". Each portal's ⋮ menu can still open it in the default browser.
- **Bookmarks** (schema v14): ☆ in the address bar, bookmarks bar, folders, search, edit/move, import/export in the
  standard bookmarks file format (Chrome, Edge, Firefox, Safari).
- **History** (schema v14): grouped by day, search, reopen, delete, clear, kept for a chosen period. Addresses are
  stored without anything that looks like a password, OTP, token, session or ID number.
- **Downloads** (schema v15): saved in Downloads (or "ask where to save"); PDFs and images also go into Smart Document
  Studio. Progress, pause/resume (when SmartDesk fetches the file), open, show in Finder/Explorer, history.
  **Save file** keeps a PDF/image the site opened in the browser (e-Aadhaar).
  - macOS: the web view hands downloads to SmartDesk, which fetches them with the page's cookies (falling back to a
    fetch inside the page; `blob:`/`data:` files are read from the page). Downloads made by submitting a form (POST)
    may fail.
  - Windows: WebView2 saves the file itself (sign-in, forms and page-made files work); it cannot be paused.
- **Uploads:** sites' Choose file buttons open the system file dialog. Dropping files onto a page works on macOS; on
  Windows (WebView2 is drawn by Flutter) a hint says to use the Choose file button.
- **Privacy:** private tabs (nothing recorded; sign-ins dropped when the tab closes — macOS keeps each private tab
  apart, Windows InPrivate tabs share one session); temporary session for serving a customer; Clear browsing data
  (on Windows, site storage is wiped at the next start); end-of-day cleanup items for browser history, tabs and
  cookies/cache; camera/microphone asked per site and optionally remembered; location always refused.
- **Shortcuts** (Browser menu on macOS): ⌘/Ctrl+E address bar (⌘L stays Lock), T new tab, W close tab, ⇧T reopen,
  ⌥←/→ previous/next tab, R reload, `.` stop, [ ] back/forward, ⇧H home, D bookmark, ⇧B bookmarks bar, Y history,
  ⇧O bookmarks, ⌥N private tab, ⇧⌫ clear data. Windows also: F5, F6 / Alt+D, Alt+←/→, Alt+Home, Ctrl+Tab. While the
  cursor is inside a page on Windows, WebView2's own keys work (F5, Ctrl+R, Alt+←/→, Ctrl+F) but SmartDesk's Ctrl
  shortcuts do not (use the toolbar).
- **Platform setup:** macOS: Info.plist `NSAllowsArbitraryLoadsInWebContent` (http-only portals; web content only),
  camera/microphone entitlements with usage text; macOS also asks once. Copy/paste reach web pages through
  `MainFlutterWindow.swift` (Flutter's menu bar replaces the Edit menu). Windows: WebView2 data lives in the app data
  folder (not Program Files); the installer installs the WebView2 Runtime when missing; CI sets up NuGet for the
  plugin's build.
- **Tests:** unit and widget tests under `test/smart_browser/`; `integration_test/smart_browser_test.dart` drives the
  real web view (needs internet; run with the app closed: `flutter test integration_test/smart_browser_test.dart -d
  macos`).

### Customers & Auto-Fill

- **Profiles** (`lib/features/customers/`). Name, father/spouse name, gender, date of birth, mobile, email, address, document numbers, custom fields and notes. Profiles are reusable. A profile can be marked *temporary*.
- **Encryption.** Every profile is sealed with AES-256-GCM before it reaches SQLite (`lib/security/data_cipher.dart`). The profile id is bound in as associated data. The 32-byte key is random and is kept in the OS credential store (macOS Keychain, Windows Credential Manager). The `customer_records` table holds only nonce + ciphertext and the timestamps needed for cleanup. A test scans the raw database file for plaintext.
- **What is refused** (`data_guards.dart`). Aadhaar: only the last 4 digits are kept. A full 12-digit number (Verhoeff-checked) anywhere else in the profile blocks the save. Custom fields named like password, OTP, PIN, MPIN, CVV, CAPTCHA or secret are refused.
- **Privacy.** Customer data stays locked until opened. It locks again after a set idle time or when the app locks, and asks for the PIN if one is set. Mobile, DOB, email and document numbers are masked unless revealed. Sensitive values copied to the clipboard are cleared after a set number of seconds. Temporary profiles are deleted when they expire (1 h, 4 h, end of day or 24 h). Profiles not used for N days can be deleted automatically. *Close the day* deletes all temporary profiles. *Erase all* deletes every profile and destroys the key. Settings are under Security & Privacy.
- **Form templates.** Map profile fields (with formats such as DD/MM/YYYY, upper case, digits only) to the labels a portal uses, in groups. Three starter templates ship. There are no portal-specific selectors, because portals change.
- **Fill session.** Pick a customer and a template. *Copy next* (Enter) walks the fields in order. Alt+1…9 copies a field and each group can be copied in one go. Nothing is typed into other apps automatically.
- **Browser extension** (`assets/browser_extension/`, MV3, Chrome and Edge). Export it from Auto-Fill → Browser and load it unpacked. It talks to the app over a loopback HTTP bridge (`lib/services/browser_bridge/bridge_server.dart`):
  - Off by default. It binds to 127.0.0.1 only, on the first free port of 47615–47619.
  - The Host header must be the loopback address (blocks DNS rebinding). A web-page Origin is refused. CORS is answered only for `chrome-extension://` and `extension://` origins. Chrome sends no Origin on extension GETs, so those are allowed. Requests without an Origin are allowed only as GETs, and they still need the token.
  - Pairing uses a 6-digit code shown in the app. The code is single-use, expires after 5 minutes and allows 5 attempts. The extension receives a random token. The app stores only its SHA-256 hash, and paired browsers can be revoked.
  - Field values are exposed only while a fill session is running with *share with browser* on.
  - The extension fills the focused field (Alt+Shift+F) or fields whose labels match. It **never submits**. It refuses password, hidden, file and one-time-code inputs, and any field whose name, label or placeholder mentions OTP, password, PIN, CAPTCHA or similar. It does not touch read-only or disabled fields.
  - Native messaging was not used, because it needs a per-browser host manifest and registry/filesystem install.
  - Tested in real Chrome (`test/autofill/browser_extension_e2e_test.dart`). Not yet tested in Edge or on Windows.

### Data

- SQLite (Drift) and imported files live in the app support directory, not in Documents.
- Imported files are **copied** into `managed_files/`. On macOS, sandbox access to a file the user picked does not survive a restart.
- The DB stores paths relative to `managed_files/`, so the data folder can be backed up and restored as a unit.
- Schema changes go through drift's versioned migrations:
  1. Edit the tables and bump `schemaVersion`.
  2. Run `dart run drift_dev make-migrations`. It snapshots the schema into `drift_schemas/` and regenerates `app_database.steps.dart` and the test helpers.
  3. Add the `fromNToM` step.
  4. Extend `test/drift/app_database/migration_test.dart`. It checks every upgrade against the snapshots, plus data tests (v4→v5 keeps rows and backfills `customer_records.created_at`).
- Snapshots start at v4. Upgrades from v1–v3 use the older hand-written steps.
- After any upgrade, `PRAGMA foreign_key_check` must pass before the database opens.

### Security

- The unlock PIN is stored as a salted PBKDF2-SHA256 hash (120k iterations) in the OS credential store. The PIN itself is never written anywhere.
- 5 wrong attempts → 30 s lockout.
- The PIN gates the UI on shared counter PCs. Customer profiles are additionally sealed with AES-256-GCM (see Customers & Auto-Fill).
- **Encrypted database (v11+).** `package:sqlite3` is built as SQLite3 Multiple Ciphers (`hooks: user_defines: sqlite3: source: sqlite3mc` in `pubspec.yaml`), so the whole database file is encrypted (ChaCha20-Poly1305) with a random 256-bit key kept in the OS credential store (`database.key.v1`). `lib/database/encrypted_database.dart` refuses to open the database on a build without encryption (fail closed).
  - At start-up (`lib/app/storage_startup.dart`, before anything opens the database) an existing unencrypted database is encrypted in place. A copy is kept until the encrypted file opens with the key and matches (schema version, tables, `integrity_check`), and put back on any failure.
  - If the key is missing or wrong, a recovery screen offers *Restore a backup* or *Start with an empty database* (the unreadable file is renamed, never deleted).
  - Document Studio files (`managed_files/`) are normal files in the app's private folder, not encrypted; the Security screen says so.
- **Automatic lock (session timeout).** After 2–30 minutes (default 10) without keyboard or mouse use the app locks; needs a PIN. Separate from the customer-data lock (default 5 minutes).
- **Access control.** Backing up all data, restoring, and cleanup that deletes documents or browser pairings ask for the PIN again (`confirmSensitive`). The access log records backups, restores and cleanups (counts only).
- **End-of-day cleanup** (Security & Privacy, or *End-of-day cleanup…* in the File menu / search). Choose: scans and imports in staging, leftover working files, the app's temp folder (macOS sandbox only; the Windows temp folder is shared and left alone), files no document uses, Document Studio documents (before today / older than 7 days / all), temporary customers, the auto-fill session, browser pairings, the clipboard. Shows a preview, then a report (files, images, PDFs, size, failures). It never claims secure erasure: files are removed with the normal delete, which SSDs, backups and synced folders may not erase.

### Backup & Restore

- **One encrypted file** (`.sdbackup`, `lib/features/backup/data/backup_archive.dart`): a database snapshot (`VACUUM INTO`, still encrypted), customer files, Document Studio files, settings, and the keys and PIN hash needed to read them. AES-256-GCM in 1 MiB frames with the frame number as associated data and a final frame count, so tampering, reordering and cut-off files are detected; the key comes from the backup password (PBKDF2-HMAC-SHA256, 210,000 rounds, random salt). Only the format and creation time are readable without the password.
- **Destinations.** This computer (`Backups/` in the data folder), a folder or external drive, or a cloud-synced folder. SmartDesk has no cloud account of its own: a cloud backup is saved into a folder that OneDrive, Google Drive, iCloud Drive or Dropbox syncs, after explicit consent every time. Folders that look cloud-synced also ask for consent when picked as a plain folder.
- **Automatic backups** (optional): daily to this computer with a password remembered in the credential store; the newest 7 are kept.
- **Restore**: choose a file, enter its password, see what is in it next to what is there now, confirm with the PIN. The backup is unpacked and checked, then applied when SmartDesk next starts, before the database opens: current data moves to `before_restore/` (with its data key kept in the credential store), the restored database is re-encrypted with this computer's key, and the backup's data key, PIN and settings are applied. Works on another computer too.
- **History**: every backup and restore (table `backup_history`, v11), with destination, size and outcome.
