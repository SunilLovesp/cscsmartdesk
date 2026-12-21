import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../../../services/imaging/crop_math.dart';
import '../../../services/pdf/pdf_engine.dart';
import '../../../utils/file_utils.dart';

typedef PasswordPrompt = Future<String?> Function(String fileName, {required bool wrong});

/// A page in the workspace: a page of one of the open source documents.
@immutable
class WorkPage {
  const WorkPage({
    required this.id,
    required this.docId,
    required this.pageIndex,
    required this.sourceName,
    this.extraTurns = 0,
    this.crop,
    this.thumbnail,
  });

  final String id;
  final String docId;
  final int pageIndex;
  final String sourceName;
  final int extraTurns;

  /// Normalised to the page as displayed (after rotation).
  final NormRect? crop;

  /// Rendered without [extraTurns]; the UI rotates it for display.
  final Uint8List? thumbnail;

  WorkPage copyWith({int? extraTurns, ValueGetter<NormRect?>? crop, ValueGetter<Uint8List?>? thumbnail}) => WorkPage(
    id: id,
    docId: docId,
    pageIndex: pageIndex,
    sourceName: sourceName,
    extraTurns: extraTurns ?? this.extraTurns,
    crop: crop != null ? crop() : this.crop,
    thumbnail: thumbnail != null ? thumbnail() : this.thumbnail,
  );
}

@immutable
class PdfWorkspaceState {
  const PdfWorkspaceState({this.pages = const [], this.selected = const {}, this.sources = const {}, this.busy});

  final List<WorkPage> pages;
  final Set<String> selected;

  /// docId → file name.
  final Map<String, String> sources;
  final String? busy;

  List<WorkPage> get selectedPages => [
    for (final p in pages)
      if (selected.contains(p.id)) p,
  ];

  PdfWorkspaceState copyWith({
    List<WorkPage>? pages,
    Set<String>? selected,
    Map<String, String>? sources,
    ValueGetter<String?>? busy,
  }) => PdfWorkspaceState(
    pages: pages ?? this.pages,
    selected: selected ?? this.selected,
    sources: sources ?? this.sources,
    busy: busy != null ? busy() : this.busy,
  );
}

/// One workspace for merging, splitting, reordering, rotating, cropping,
/// extracting and exporting pages. Source PDFs stay open (in PDFium) until
/// the workspace is cleared, because output is assembled from their pages.
class PdfWorkspaceController extends Notifier<PdfWorkspaceState> {
  static const _uuid = Uuid();
  static final _log = Logger('PdfWorkspace');
  final _docs = <String, PdfDocument>{};

  @override
  PdfWorkspaceState build() {
    ref.onDispose(_disposeDocs);
    return const PdfWorkspaceState();
  }

  PdfEngine get _engine => ref.read(pdfEngineProvider);

  void _disposeDocs() {
    for (final d in _docs.values) {
      unawaited(d.dispose());
    }
    _docs.clear();
  }

  PdfPage pageOf(WorkPage w) => _docs[w.docId]!.pages[w.pageIndex];

  // ---- Adding ----

  /// Adds PDFs (all pages) and images (one page each, fitted on A4).
  Future<int> addFiles(List<String> paths, {PasswordPrompt? askPassword}) async {
    var added = 0;
    try {
      final images = <String>[];
      for (final path in paths) {
        if (FileUtils.isPdf(path)) {
          state = state.copyWith(busy: () => 'Opening ${p.basename(path)}…');
          added += await addPdf(await File(path).readAsBytes(), p.basename(path), askPassword: askPassword);
        } else if (FileUtils.isImage(path)) {
          images.add(path);
        }
      }
      if (images.isNotEmpty) {
        state = state.copyWith(busy: () => 'Converting ${images.length} image${images.length == 1 ? '' : 's'}…');
        final pdf = await _engine.imagesToPdf(
          [for (final i in images) await File(i).readAsBytes()],
          fitA4: true,
          marginMm: 8,
        );
        added += await addPdf(pdf, images.length == 1 ? p.basename(images.first) : '${images.length} images');
      }
    } finally {
      state = state.copyWith(busy: () => null);
    }
    return added;
  }

  Future<int> addPdf(Uint8List bytes, String name, {PasswordPrompt? askPassword}) async {
    String? password;
    while (true) {
      try {
        final doc = await _engine.open(bytes, name: name, password: password);
        final docId = _uuid.v4();
        _docs[docId] = doc;
        final newPages = [
          for (var i = 0; i < doc.pages.length; i++)
            WorkPage(id: _uuid.v4(), docId: docId, pageIndex: i, sourceName: name),
        ];
        state = state.copyWith(pages: [...state.pages, ...newPages], sources: {...state.sources, docId: name});
        unawaited(_renderThumbs(newPages));
        return newPages.length;
      } on PdfPasswordRequired catch (e) {
        if (askPassword == null) rethrow;
        password = await askPassword(name, wrong: e.wrongPassword);
        if (password == null) return 0;
      }
    }
  }

  Future<void> _renderThumbs(List<WorkPage> pages) async {
    for (final w in pages) {
      try {
        final thumb = await _engine.thumbnail(pageOf(w), width: 200);
        _update(w.id, (x) => x.copyWith(thumbnail: () => thumb));
      } catch (e) {
        _log.info('Thumbnail failed: $e');
      }
    }
  }

  // ---- Selection and edits ----

  void toggle(String id, {bool additive = true}) {
    final next = additive ? {...state.selected} : <String>{};
    if (!next.remove(id)) next.add(id);
    state = state.copyWith(selected: next);
  }

  void selectAll() => state = state.copyWith(selected: {for (final p in state.pages) p.id});
  void selectNone() => state = state.copyWith(selected: {});

  void _update(String id, WorkPage Function(WorkPage) change) =>
      state = state.copyWith(pages: [for (final p in state.pages) p.id == id ? change(p) : p]);

  Iterable<String> _targets(String? id) => id != null ? [id] : state.selected;

  /// Rotates [id], or the selection. Rotating clears a crop (its shape changes).
  void rotate(int turns, {String? id}) {
    for (final t in _targets(id).toList()) {
      _update(t, (p) => p.copyWith(extraTurns: (p.extraTurns + turns) % 4, crop: () => null));
    }
  }

  void setCrop(String id, NormRect? crop) =>
      _update(id, (p) => p.copyWith(crop: () => crop == null || crop == NormRect.full ? null : crop));

  void delete({String? id}) {
    final gone = _targets(id).toSet();
    state = state.copyWith(
      pages: [
        for (final p in state.pages)
          if (!gone.contains(p.id)) p,
      ],
      selected: {...state.selected}..removeAll(gone),
    );
  }

  void move(int from, int to) {
    if (from == to) return;
    final list = [...state.pages];
    final page = list.removeAt(from);
    list.insert(to.clamp(0, list.length), page);
    state = state.copyWith(pages: list);
  }

  void clear() {
    _disposeDocs();
    state = const PdfWorkspaceState();
  }

  /// The page as it will appear (rotation applied, crop not applied), PNG.
  Future<Uint8List> renderDisplayed(WorkPage w, {double dpi = 100}) async {
    final png = await _engine.renderPage(pageOf(w), dpi: dpi, format: ImageFormat.png);
    if (w.extraTurns % 4 == 0) return png;
    final turns = w.extraTurns;
    return Isolate.run(() => img.encodePng(img.copyRotate(img.decodePng(png)!, angle: 90 * turns), level: 1));
  }

  // ---- Output ----

  PageRef _ref(WorkPage w) => PageRef(pageOf(w), extraQuarterTurns: w.extraTurns, crop: w.crop);

  /// The whole workspace, or [only] these pages, as one PDF.
  Future<Uint8List> buildPdf({List<WorkPage>? only}) async {
    final pages = only ?? state.pages;
    if (pages.isEmpty) throw const AppException('There are no pages to save.');
    state = state.copyWith(busy: () => 'Building PDF…');
    try {
      return await _engine.assemble([for (final w in pages) _ref(w)]);
    } finally {
      state = state.copyWith(busy: () => null);
    }
  }

  /// Splits into several PDFs: one per page, every [n] pages, or by
  /// [ranges] such as "1-3, 4, 7-9" (1-based).
  Future<List<(String, Uint8List)>> split({int? n, String? ranges}) async {
    final groups = ranges != null ? parseRanges(ranges, state.pages.length) : chunk(state.pages.length, n ?? 1);
    if (groups.isEmpty) throw const AppException('Enter page ranges such as 1-3, 4, 7-9.');
    final out = <(String, Uint8List)>[];
    try {
      for (final (i, g) in groups.indexed) {
        state = state.copyWith(busy: () => 'Creating part ${i + 1} of ${groups.length}…');
        final label = g.length == 1 ? 'p${g.first + 1}' : 'p${g.first + 1}-${g.last + 1}';
        out.add((label, await _engine.assemble([for (final idx in g) _ref(state.pages[idx])])));
      }
    } finally {
      state = state.copyWith(busy: () => null);
    }
    return out;
  }

  /// Renders pages to images, with rotation and crop applied.
  Future<List<Uint8List>> exportImages({required ImageFormat format, double dpi = 150, List<WorkPage>? only}) async {
    final pages = only ?? state.pages;
    if (pages.isEmpty) throw const AppException('There are no pages to export.');
    try {
      // Assemble first so rotation and crop are applied exactly as in a saved PDF.
      state = state.copyWith(busy: () => 'Preparing pages…');
      final pdf = await _engine.assemble([for (final w in pages) _ref(w)]);
      final doc = await _engine.open(pdf, name: 'export');
      try {
        final images = <Uint8List>[];
        for (final (i, page) in doc.pages.indexed) {
          state = state.copyWith(busy: () => 'Rendering page ${i + 1} of ${doc.pages.length}…');
          images.add(await _engine.renderPage(page, dpi: dpi, format: format, quality: 92));
        }
        return images;
      } finally {
        await doc.dispose();
      }
    } finally {
      state = state.copyWith(busy: () => null);
    }
  }
}

/// 0-based page groups of [size] pages.
List<List<int>> chunk(int count, int size) => [
  for (var start = 0; start < count; start += size) [for (var i = start; i < start + size && i < count; i++) i],
];

/// Parses "1-3, 5, 8-6" into 0-based groups, clamped to [count]. Invalid
/// parts are ignored.
List<List<int>> parseRanges(String text, int count) {
  final groups = <List<int>>[];
  for (final raw in text.split(RegExp(r'[,;]'))) {
    final part = raw.trim();
    if (part.isEmpty) continue;
    final m = RegExp(r'^(\d+)\s*(?:-\s*(\d+))?$').firstMatch(part);
    if (m == null) continue;
    final a = int.parse(m.group(1)!), b = int.parse(m.group(2) ?? m.group(1)!);
    final lo = a < b ? a : b, hi = a < b ? b : a;
    final pages = [
      for (var i = lo; i <= hi; i++)
        if (i >= 1 && i <= count) i - 1,
    ];
    if (pages.isNotEmpty) groups.add(a <= b ? pages : pages.reversed.toList());
  }
  return groups;
}

final pdfWorkspaceProvider = NotifierProvider<PdfWorkspaceController, PdfWorkspaceState>(PdfWorkspaceController.new);
