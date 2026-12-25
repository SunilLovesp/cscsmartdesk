import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../services/pdf/pdf_combiner.dart';
import '../../../services/pdf/pdf_compressor.dart';
import '../../../services/pdf/pdf_engine.dart';
import '../../../services/pdf/stamp_geometry.dart';
import '../../../services/pdf/stamp_image.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/pdf_password_dialog.dart';
import '../../pdf_tools/presentation/pdf_tools_navigation.dart';
import '../../pdf_tools/presentation/pdf_workspace_controller.dart';
import '../data/drift_documents_repository.dart';
import '../domain/document_item.dart';
import '../domain/documents_repository.dart';
import 'documents_controller.dart';
import 'organizer.dart';

final _log = Logger('StudioPdf');

/// Size limits portals commonly set, in KB.
const sizeLimitsKb = [100, 200, 500, 1024, 2048];

String _kb(int kb) => kb >= 1024 ? '${kb ~/ 1024} MB' : '$kb KB';

/// What the Make PDF dialog asks for.
typedef MakePdfOptions = ({List<DocumentItem> order, String name, int? limitKb, bool grayscale});

/// Document Studio → one PDF: the selected PDFs and images, in the order
/// chosen, optionally under a portal's size limit. Saved in the Studio and
/// filed to the customer when all of them belong to one.
Future<void> makePdfFromDocuments(BuildContext context, WidgetRef ref, List<DocumentItem> selected) async {
  final usable = [
    for (final d in selected)
      if (d.isPdf || d.isImage) d,
  ];
  if (usable.isEmpty) {
    showAppMessage('Choose PDFs or images.');
    return;
  }
  final options = await showDialog<MakePdfOptions>(
    context: context,
    builder: (_) => _MakePdfDialog(docs: usable),
  );
  if (options == null || !context.mounted) return;

  final repo = ref.read(documentsRepositoryProvider);
  final engine = ref.read(pdfEngineProvider);
  final busy = _Busy(context, options.limitKb == null ? 'Combining…' : 'Combining and compressing…');
  try {
    final inputs = <CombineInput>[
      for (final d in options.order) (name: d.displayName, bytes: await repo.fileFor(d).readAsBytes(), isPdf: d.isPdf),
    ];
    var bytes = await combineDocuments(
      engine,
      inputs,
      askPassword: (name, {required wrong}) async {
        busy.hide();
        final p = context.mounted ? await askPdfPassword(context, name, wrong: wrong) : null;
        if (context.mounted) busy.show();
        return p;
      },
    );
    PdfCompressResult? compressed;
    if (options.limitKb != null) {
      compressed = await ref
          .read(pdfCompressorProvider)
          .compress(bytes, PdfCompressOptions(targetBytes: options.limitKb! * 1024, grayscale: options.grayscale));
      bytes = compressed.bytes;
    }
    final doc = await ref
        .read(documentsActionsProvider)
        .importBytes(bytes, '${options.name}.pdf', DocumentSource.photoTools);
    // All from one customer (and service): the new PDF is filed with them.
    final customers = {for (final d in options.order) d.customerId};
    final services = {for (final d in options.order) d.serviceId};
    if (customers.length == 1 && customers.single != null) {
      await repo.update(
        doc.id,
        DocumentChanges(customerId: customers.single, serviceId: services.length == 1 ? services.single : null),
      );
    }
    ref.read(docSelectionProvider.notifier).set({doc.id});
    final size = FileUtils.formatBytes(bytes.length);
    showAppMessage(switch (compressed?.status) {
      null || PdfCompressStatus.unchanged => 'Saved "${doc.displayName}" ($size) in Document Studio.',
      PdfCompressStatus.ok => 'Saved "${doc.displayName}" ($size, under ${_kb(options.limitKb!)}) in Document Studio.',
      PdfCompressStatus.aboveTarget =>
        'Saved "${doc.displayName}" ($size). ${_kb(options.limitKb!)} could not be reached: this is the smallest. '
            'Try black and white, or fewer pages.',
    });
  } on CombineCancelled {
    // Password prompt cancelled.
  } on AppException catch (e) {
    showAppMessage(e.message, error: true);
  } catch (e, st) {
    _log.warning('Making the PDF failed', e, st);
    showAppMessage('The PDF could not be made.', error: true);
  } finally {
    busy.hide();
  }
}

/// Opens the selected PDFs and images in PDF Tools → Organise (to reorder,
/// rotate, crop, split or merge pages).
Future<void> openInPdfTools(BuildContext context, WidgetRef ref, List<DocumentItem> selected) async {
  final repo = ref.read(documentsRepositoryProvider);
  final paths = [
    for (final d in selected)
      if (d.isPdf || d.isImage) repo.fileFor(d).path,
  ];
  if (paths.isEmpty) {
    showAppMessage('Choose PDFs or images.');
    return;
  }
  ref.read(pdfToolsNavProvider.notifier).show(PdfToolsTab.organize);
  context.go(AppSections.pdfTools.path);
  await ref
      .read(pdfWorkspaceProvider.notifier)
      .addFiles(paths, askPassword: (name, {required wrong}) => askPdfPassword(context, name, wrong: wrong));
}

/// Opens one PDF in PDF Tools → Compress.
Future<void> compressInPdfTools(BuildContext context, WidgetRef ref, DocumentItem doc) async {
  final bytes = await ref.read(documentsRepositoryProvider).fileFor(doc).readAsBytes();
  ref.read(pdfToolsNavProvider.notifier).compress(bytes, doc.displayName);
  if (context.mounted) context.go(AppSections.pdfTools.path);
}

/// A "working…" dialog that can step aside for a password prompt.
class _Busy {
  _Busy(this._context, this._label) {
    show();
  }
  final BuildContext _context;
  final String _label;
  var _shown = false;

  void show() {
    if (_shown) return;
    _shown = true;
    showDialog<void>(
      context: _context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const SizedBox.square(dimension: 24, child: CircularProgressIndicator()),
              const SizedBox(width: AppSpacing.lg),
              Text(_label),
            ],
          ),
        ),
      ),
    );
  }

  void hide() {
    if (!_shown) return;
    _shown = false;
    if (_context.mounted) Navigator.of(_context, rootNavigator: true).pop();
  }
}

class _MakePdfDialog extends StatefulWidget {
  const _MakePdfDialog({required this.docs});
  final List<DocumentItem> docs;

  @override
  State<_MakePdfDialog> createState() => _MakePdfDialogState();
}

class _MakePdfDialogState extends State<_MakePdfDialog> {
  late final List<DocumentItem> _order = [...widget.docs];
  late final _name = TextEditingController(text: _defaultName());
  final _customKb = TextEditingController();
  int? _limitKb;
  var _custom = false;
  var _grayscale = false;
  String? _error;

  String _defaultName() {
    if (widget.docs.length == 1) return _stem(widget.docs.single.displayName);
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'Documents ${now.year}-${two(now.month)}-${two(now.day)}';
  }

  static String _stem(String name) {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  @override
  void dispose() {
    _name.dispose();
    _customKb.dispose();
    super.dispose();
  }

  void _done() {
    final name = FileUtils.sanitizeFileName(_name.text.trim());
    int? limit = _limitKb;
    if (_custom) {
      limit = int.tryParse(_customKb.text.trim());
      if (limit == null || limit < 20) {
        setState(() => _error = 'Enter a size in KB (at least 20).');
        return;
      }
    }
    Navigator.pop<MakePdfOptions>(context, (order: _order, name: name, limitKb: limit, grayscale: _grayscale));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Make one PDF'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order (drag to change)', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ReorderableListView.builder(
                shrinkWrap: true,
                buildDefaultDragHandles: false,
                itemCount: _order.length,
                onReorderItem: (from, to) => setState(() => _order.insert(to, _order.removeAt(from))),
                itemBuilder: (_, i) => ListTile(
                  key: ValueKey(_order[i].id),
                  dense: true,
                  leading: ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_indicator_rounded)),
                  title: Text(_order[i].displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Icon(_order[i].isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined, size: 18),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name of the new PDF', suffixText: '.pdf'),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Size limit (as the portal asks)', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: const Text('No limit'),
                  selected: _limitKb == null && !_custom,
                  onSelected: (_) => setState(() {
                    _limitKb = null;
                    _custom = false;
                  }),
                ),
                for (final kb in sizeLimitsKb)
                  ChoiceChip(
                    label: Text('Under ${_kb(kb)}'),
                    selected: _limitKb == kb && !_custom,
                    onSelected: (_) => setState(() {
                      _limitKb = kb;
                      _custom = false;
                    }),
                  ),
                ChoiceChip(
                  label: const Text('Other…'),
                  selected: _custom,
                  onSelected: (_) => setState(() => _custom = true),
                ),
              ],
            ),
            if (_custom)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: SizedBox(
                  width: 180,
                  child: TextField(
                    controller: _customKb,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(labelText: 'Under', suffixText: 'KB', errorText: _error),
                  ),
                ),
              ),
            if (_limitKb != null || _custom) ...[
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _grayscale,
                onChanged: (v) => setState(() => _grayscale = v ?? false),
                title: const Text('Black and white'),
                subtitle: const Text('Much smaller for scanned documents'),
              ),
              Text(
                'To fit the limit, pages become images: text can no longer be selected. A PDF already under '
                'the limit is kept as it is.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _done, child: const Text('Make PDF')),
      ],
    );
  }
}

/// What the Self-attest dialog asks for.
typedef AttestOptions = ({DocumentItem? signature, List<String> lines, bool allPages, StampCorner corner, double size});

/// Self-attestation: the customer's signature with "Self-attested", the
/// date and an optional purpose, on the document's pages. Saved as a new
/// PDF "name (self-attested)" filed with the original; the original is
/// kept as it is.
Future<void> selfAttest(BuildContext context, WidgetRef ref, DocumentItem doc) async {
  if (!doc.isPdf && !doc.isImage) {
    showAppMessage('Choose a PDF or an image.');
    return;
  }
  final all = ref.read(documentsListProvider).value ?? const <DocumentItem>[];
  // Signatures of this customer first, then other signatures, then other images.
  int rank(DocumentItem d) => switch ((d.docType == DocType.signature, d.customerId == doc.customerId)) {
    (true, true) => 0,
    (true, false) => 1,
    (false, true) => 2,
    _ => 3,
  };
  final candidates = [
    for (final d in all)
      if (d.isImage && d.id != doc.id) d,
  ]..sort((a, b) => rank(a).compareTo(rank(b)));
  final options = await showDialog<AttestOptions>(
    context: context,
    builder: (_) => _AttestDialog(signatures: candidates),
  );
  if (options == null || !context.mounted) return;

  final repo = ref.read(documentsRepositoryProvider);
  final engine = ref.read(pdfEngineProvider);
  final busy = _Busy(context, 'Adding the stamp…');
  try {
    final source = await repo.fileFor(doc).readAsBytes();
    var pdf = doc.isPdf ? source : await engine.imagesToPdf([source], fitA4: true, marginMm: 8);
    final signature = options.signature == null ? null : await repo.fileFor(options.signature!).readAsBytes();
    final stampPng = await Isolate.run(() => composeStamp(signature: signature, lines: options.lines));
    // Pages to stamp; a protected PDF asks for its password.
    String? password;
    var wrong = false;
    while (true) {
      try {
        final opened = await engine.open(pdf, name: doc.displayName, password: password);
        final count = opened.pages.length;
        await opened.dispose();
        pdf = await engine.stamp(
          pdf,
          stampPng: stampPng,
          pages: options.allPages ? {for (var i = 0; i < count; i++) i} : {0},
          corner: options.corner,
          widthFraction: options.size,
          password: password,
        );
        break;
      } on PdfPasswordRequired catch (e) {
        busy.hide();
        password = context.mounted
            ? await askPdfPassword(context, doc.displayName, wrong: wrong || e.wrongPassword)
            : null;
        if (password == null) return;
        if (context.mounted) busy.show();
        wrong = true;
      }
    }
    final stem = doc.displayName.contains('.')
        ? doc.displayName.substring(0, doc.displayName.lastIndexOf('.'))
        : doc.displayName;
    final made = await ref
        .read(documentsActionsProvider)
        .importBytes(pdf, '$stem (self-attested).pdf', DocumentSource.photoTools);
    if (doc.customerId != null) {
      await repo.update(
        made.id,
        DocumentChanges(customerId: doc.customerId, serviceId: doc.serviceId, docType: doc.docType),
      );
    }
    ref.read(docSelectionProvider.notifier).set({made.id});
    showAppMessage('Saved "${made.displayName}" in Document Studio. The original is unchanged.');
  } on AppException catch (e) {
    showAppMessage(e.message, error: true);
  } catch (e, st) {
    _log.warning('Self-attesting failed', e, st);
    showAppMessage('The stamp could not be added.', error: true);
  } finally {
    busy.hide();
  }
}

class _AttestDialog extends StatefulWidget {
  const _AttestDialog({required this.signatures});
  final List<DocumentItem> signatures;

  @override
  State<_AttestDialog> createState() => _AttestDialogState();
}

class _AttestDialogState extends State<_AttestDialog> {
  late DocumentItem? _signature = widget.signatures.where((d) => d.docType == DocType.signature).firstOrNull;
  var _selfAttested = true;
  var _date = true;
  final _purpose = TextEditingController();
  var _allPages = true;
  var _corner = StampCorner.bottomRight;
  var _size = 0.3;

  @override
  void dispose() {
    _purpose.dispose();
    super.dispose();
  }

  String get _today {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(n.day)}-${two(n.month)}-${n.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final purpose = _purpose.text.trim();
    final lines = [if (_selfAttested) 'Self-attested', if (_date) _today, if (purpose.isNotEmpty) 'For $purpose only'];
    return AlertDialog(
      title: const Text('Self-attest'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<DocumentItem?>(
                initialValue: _signature,
                isExpanded: true,
                decoration: const InputDecoration(labelText: "Customer's signature (from Document Studio)"),
                items: [
                  const DropdownMenuItem(value: null, child: Text('No signature (text only)')),
                  for (final d in widget.signatures)
                    DropdownMenuItem(
                      value: d,
                      child: Text(
                        '${d.displayName}${d.docType == DocType.signature ? '  (signature)' : ''}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (d) => setState(() => _signature = d),
              ),
              const SizedBox(height: AppSpacing.sm),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _selfAttested,
                onChanged: (v) => setState(() => _selfAttested = v ?? false),
                title: const Text('"Self-attested"'),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _date,
                onChanged: (v) => setState(() => _date = v ?? false),
                title: Text("Today's date ($_today)"),
              ),
              TextField(
                controller: _purpose,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Purpose (optional)',
                  hintText: 'e.g. passport application',
                  helperText: 'Adds "For … only", so the copy cannot be reused elsewhere',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('All pages')),
                      ButtonSegment(value: false, label: Text('First page')),
                    ],
                    selected: {_allPages},
                    onSelectionChanged: (s) => setState(() => _allPages = s.first),
                  ),
                  SegmentedButton<StampCorner>(
                    segments: const [
                      ButtonSegment(value: StampCorner.bottomLeft, label: Text('Bottom left')),
                      ButtonSegment(value: StampCorner.bottomRight, label: Text('Bottom right')),
                    ],
                    selected: {_corner},
                    onSelectionChanged: (s) => setState(() => _corner = s.first),
                  ),
                  SegmentedButton<double>(
                    segments: const [
                      ButtonSegment(value: 0.22, label: Text('Small')),
                      ButtonSegment(value: 0.3, label: Text('Medium')),
                      ButtonSegment(value: 0.4, label: Text('Large')),
                    ],
                    selected: {_size},
                    onSelectionChanged: (s) => setState(() => _size = s.first),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'A new PDF is saved next to the original (which is not changed). The page text stays as it is.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: lines.isEmpty && _signature == null
              ? null
              : () => Navigator.pop<AttestOptions>(context, (
                  signature: _signature,
                  lines: lines,
                  allPages: _allPages,
                  corner: _corner,
                  size: _size,
                )),
          child: const Text('Add stamp'),
        ),
      ],
    );
  }
}
