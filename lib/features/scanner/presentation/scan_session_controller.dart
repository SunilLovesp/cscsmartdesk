import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../../../services/imaging/crop_math.dart';
import '../../../services/imaging/deskew.dart';
import '../../../services/imaging/photo_pipeline.dart';
import '../../../services/imaging/target_size_encoder.dart';
import '../../../services/pdf/pdf_engine.dart';
import '../../../services/scanner/scanner_service.dart';
import '../../../utils/file_utils.dart';
import '../../photo_tools/domain/image_preset.dart' show OutputFormat;
import '../../settings/presentation/settings_controller.dart';

/// Asks the operator for a PDF password; null cancels.
typedef PasswordPrompt = Future<String?> Function(String fileName, {required bool wrong});

@immutable
class ScanPage {
  const ScanPage({
    required this.id,
    required this.name,
    required this.source,
    this.orientation = PhotoOrientation.none,
    this.crop = NormRect.full,
    this.brightness = 0,
    this.contrast = 0,
    this.thumbnail,
    this.detectedSkew,
  });

  final String id;
  final String name;
  final Uint8List source;
  final PhotoOrientation orientation;
  final NormRect crop;
  final double brightness;
  final double contrast;

  /// Small JPEG with every edit applied.
  final Uint8List? thumbnail;

  /// Tilt found by auto-straighten (degrees), if it ran.
  final double? detectedSkew;

  PhotoEdits get edits => PhotoEdits(orientation: orientation, crop: crop, brightness: brightness, contrast: contrast);

  ScanPage copyWith({
    PhotoOrientation? orientation,
    NormRect? crop,
    double? brightness,
    double? contrast,
    ValueGetter<Uint8List?>? thumbnail,
    double? detectedSkew,
  }) => ScanPage(
    id: id,
    name: name,
    source: source,
    orientation: orientation ?? this.orientation,
    crop: crop ?? this.crop,
    brightness: brightness ?? this.brightness,
    contrast: contrast ?? this.contrast,
    thumbnail: thumbnail != null ? thumbnail() : this.thumbnail,
    detectedSkew: detectedSkew ?? this.detectedSkew,
  );
}

@immutable
class ScanSessionState {
  const ScanSessionState({
    this.pages = const [],
    this.selectedId,
    this.devices = const AsyncValue.loading(),
    this.deviceId,
    this.source = ScanSource.flatbed,
    this.mode = ScanColorMode.color,
    this.dpi = 300,
    this.autoStraighten = true,
    this.autoPortrait = false,
    this.busy,
  });

  final List<ScanPage> pages;
  final String? selectedId;
  final AsyncValue<List<ScannerDevice>> devices;

  /// Null = use the operating system's scan dialog (Windows).
  final String? deviceId;
  final ScanSource source;
  final ScanColorMode mode;
  final int dpi;
  final bool autoStraighten;

  /// Turn landscape pages upright (sideways scans of portrait documents).
  final bool autoPortrait;

  /// What is happening right now ("Scanning…"), or null when idle.
  final String? busy;

  ScanPage? get selected => pages.where((p) => p.id == selectedId).firstOrNull;

  ScanSessionState copyWith({
    List<ScanPage>? pages,
    ValueGetter<String?>? selectedId,
    AsyncValue<List<ScannerDevice>>? devices,
    ValueGetter<String?>? deviceId,
    ScanSource? source,
    ScanColorMode? mode,
    int? dpi,
    bool? autoStraighten,
    bool? autoPortrait,
    ValueGetter<String?>? busy,
  }) => ScanSessionState(
    pages: pages ?? this.pages,
    selectedId: selectedId != null ? selectedId() : this.selectedId,
    devices: devices ?? this.devices,
    deviceId: deviceId != null ? deviceId() : this.deviceId,
    source: source ?? this.source,
    mode: mode ?? this.mode,
    dpi: dpi ?? this.dpi,
    autoStraighten: autoStraighten ?? this.autoStraighten,
    autoPortrait: autoPortrait ?? this.autoPortrait,
    busy: busy != null ? busy() : this.busy,
  );
}

/// Multi-page scanning session: scan or import pages, fix them, reorder,
/// then save as PDF / JPG / PNG.
class ScanSessionController extends Notifier<ScanSessionState> {
  static const _uuid = Uuid();
  static final _log = Logger('ScanSession');
  final _thumbTimers = <String, Timer>{};

  @override
  ScanSessionState build() {
    ref.onDispose(() {
      for (final t in _thumbTimers.values) {
        t.cancel();
      }
    });
    final mode = ref.read(settingsControllerProvider).scanColorMode;
    Future.microtask(refreshDevices);
    return ScanSessionState(mode: mode);
  }

  ScannerService get _scanner => ref.read(scannerServiceProvider);

  // ---- Devices and settings ----

  Future<void> refreshDevices() async {
    state = state.copyWith(devices: const AsyncValue.loading());
    try {
      final list = await _scanner.devices();
      state = state.copyWith(
        devices: AsyncData(list),
        deviceId: () => list.any((d) => d.id == state.deviceId) ? state.deviceId : list.firstOrNull?.id,
      );
    } catch (e, st) {
      state = state.copyWith(devices: AsyncError(e, st));
    }
  }

  void setDevice(String? id) => state = state.copyWith(deviceId: () => id);
  void setSource(ScanSource s) => state = state.copyWith(source: s);
  void setDpi(int dpi) => state = state.copyWith(dpi: dpi);
  void setAutoStraighten(bool v) => state = state.copyWith(autoStraighten: v);
  void setAutoPortrait(bool v) => state = state.copyWith(autoPortrait: v);
  void setMode(ScanColorMode m) {
    state = state.copyWith(mode: m);
    ref.read(settingsControllerProvider.notifier).setScanColorMode(m);
  }

  // ---- Acquiring pages ----

  /// Scans with the current settings and appends the pages.
  Future<int> scan() async {
    state = state.copyWith(
      busy: () => state.source == ScanSource.feeder ? 'Scanning all pages in the feeder…' : 'Scanning…',
    );
    try {
      final paths = await _scanner.scan(
        ScanRequest(deviceId: state.deviceId, source: state.source, mode: state.mode, dpi: state.dpi),
      );
      for (final path in paths) {
        await _addImage(await File(path).readAsBytes(), 'Scan ${state.pages.length + 1}');
        await File(path).delete().catchError((_) => File(path));
      }
      return paths.length;
    } finally {
      state = state.copyWith(busy: () => null);
    }
  }

  /// Adds image files and PDF pages (fallback when scanning directly is not
  /// possible, or for pages scanned elsewhere).
  Future<int> importFiles(List<String> paths, {PasswordPrompt? askPassword}) async {
    var added = 0;
    state = state.copyWith(busy: () => 'Importing…');
    try {
      for (final path in paths) {
        if (FileUtils.isImage(path)) {
          await _addImage(await File(path).readAsBytes(), p.basename(path));
          added++;
        } else if (FileUtils.isPdf(path)) {
          added += await _importPdf(await File(path).readAsBytes(), p.basename(path), askPassword);
        }
      }
    } finally {
      state = state.copyWith(busy: () => null);
    }
    return added;
  }

  Future<int> _importPdf(Uint8List bytes, String name, PasswordPrompt? askPassword) async {
    final engine = ref.read(pdfEngineProvider);
    String? password;
    var wrong = false;
    while (true) {
      try {
        final doc = await engine.open(bytes, name: name, password: password);
        try {
          for (final (i, page) in doc.pages.indexed) {
            state = state.copyWith(busy: () => 'Importing $name, page ${i + 1} of ${doc.pages.length}…');
            await _addImage(await engine.renderPage(page, dpi: state.dpi.toDouble(), quality: 92), '$name p${i + 1}');
          }
          return doc.pages.length;
        } finally {
          await doc.dispose();
        }
      } on PdfPasswordRequired catch (e) {
        if (askPassword == null) rethrow;
        wrong = e.wrongPassword;
        password = await askPassword(name, wrong: wrong);
        if (password == null) return 0;
      }
    }
  }

  Future<void> addBytes(Uint8List bytes, String name) => _addImage(bytes, name);

  Future<void> _addImage(Uint8List bytes, String name) async {
    var page = ScanPage(id: _uuid.v4(), name: name, source: bytes);
    page = await _autoFix(page, straighten: state.autoStraighten, portrait: state.autoPortrait);
    state = state.copyWith(pages: [...state.pages, page], selectedId: () => state.selectedId ?? page.id);
    _scheduleThumb(page.id, immediately: true);
  }

  /// Straightens a slight tilt and/or turns a sideways page upright.
  Future<ScanPage> _autoFix(ScanPage page, {required bool straighten, required bool portrait}) async {
    var o = page.orientation;
    double? skew;
    try {
      if (portrait) {
        final preview = await buildEditPreview(
          page.source,
          PhotoOrientation(quarterTurns: o.quarterTurns),
          maxSide: 400,
        );
        if (preview.fullWidth > preview.fullHeight * 1.1) o = o.copyWith(quarterTurns: o.quarterTurns + 1);
      }
      if (straighten) {
        final preview = await buildEditPreview(
          page.source,
          PhotoOrientation(quarterTurns: o.quarterTurns),
          maxSide: 1200,
        );
        skew = await estimateSkewInBytes(preview.png);
        o = o.copyWith(fineRotation: skew.abs() >= 0.3 ? -skew : 0);
      }
    } catch (e) {
      _log.info('Auto-fix skipped: $e');
    }
    return page.copyWith(orientation: o, detectedSkew: skew);
  }

  Future<void> autoFixAll() async {
    state = state.copyWith(busy: () => 'Straightening pages…');
    try {
      for (final page in List.of(state.pages)) {
        final fixed = await _autoFix(
          page.copyWith(orientation: PhotoOrientation(quarterTurns: page.orientation.quarterTurns)),
          straighten: true,
          portrait: state.autoPortrait,
        );
        _put(fixed);
        _scheduleThumb(fixed.id);
      }
    } finally {
      state = state.copyWith(busy: () => null);
    }
  }

  // ---- Page edits ----

  void select(String id) => state = state.copyWith(selectedId: () => id);

  void _put(ScanPage page) => state = state.copyWith(pages: [for (final p in state.pages) p.id == page.id ? page : p]);

  ScanPage? _page(String id) => state.pages.where((p) => p.id == id).firstOrNull;

  void _edit(String id, ScanPage Function(ScanPage) change) {
    final page = _page(id);
    if (page == null) return;
    _put(change(page));
    _scheduleThumb(id);
  }

  /// Rotating changes the image's shape, so the crop is reset.
  void rotate(String id, int turns) => _edit(
    id,
    (p) => p.copyWith(
      orientation: p.orientation.copyWith(quarterTurns: p.orientation.quarterTurns + turns),
      crop: NormRect.full,
    ),
  );

  void straighten(String id, double degrees) =>
      _edit(id, (p) => p.copyWith(orientation: p.orientation.copyWith(fineRotation: degrees)));

  void setCrop(String id, NormRect crop) => _edit(id, (p) => p.copyWith(crop: crop.clampToUnit()));

  void setAdjustments(String id, {double? brightness, double? contrast}) =>
      _edit(id, (p) => p.copyWith(brightness: brightness, contrast: contrast));

  void remove(String id) {
    final rest = state.pages.where((p) => p.id != id).toList();
    final index = state.pages.indexWhere((p) => p.id == id);
    state = state.copyWith(
      pages: rest,
      selectedId: () =>
          state.selectedId == id ? (rest.isEmpty ? null : rest[index.clamp(0, rest.length - 1)].id) : state.selectedId,
    );
  }

  void move(int from, int to) {
    if (from == to || from < 0 || from >= state.pages.length) return;
    final list = [...state.pages];
    final page = list.removeAt(from);
    list.insert(to.clamp(0, list.length), page);
    state = state.copyWith(pages: list);
  }

  void clear() => state = state.copyWith(pages: const [], selectedId: () => null);

  void _scheduleThumb(String id, {bool immediately = false}) {
    _thumbTimers[id]?.cancel();
    _thumbTimers[id] = Timer(immediately ? Duration.zero : const Duration(milliseconds: 300), () async {
      final page = _page(id);
      if (page == null) return;
      try {
        final r = await processPhoto(
          PhotoJob(
            source: page.source,
            edits: PhotoEdits(
              orientation: page.orientation,
              crop: page.crop,
              brightness: page.brightness,
              contrast: page.contrast,
              targetWidth: 300,
            ),
            encode: const EncodeSpec(quality: 80),
          ),
        );
        final latest = _page(id);
        if (latest != null) _put(latest.copyWith(thumbnail: () => r.encoded.bytes));
      } catch (e) {
        _log.info('Thumbnail failed: $e');
      }
    });
  }

  // ---- Output ----

  /// Every page with its edits, at full resolution.
  Future<List<Uint8List>> renderPages({OutputFormat format = OutputFormat.jpeg, int quality = 88}) async {
    if (state.pages.isEmpty) throw const AppException('There are no pages yet.');
    final out = <Uint8List>[];
    for (final (i, page) in state.pages.indexed) {
      state = state.copyWith(busy: () => 'Preparing page ${i + 1} of ${state.pages.length}…');
      final r = await processPhoto(
        PhotoJob(
          source: page.source,
          edits: page.edits,
          encode: EncodeSpec(format: format, quality: quality, dpi: state.dpi),
        ),
      );
      out.add(r.encoded.bytes);
    }
    state = state.copyWith(busy: () => null);
    return out;
  }

  Future<Uint8List> buildPdf({bool fitA4 = false, int quality = 85}) async {
    try {
      final pages = await renderPages(quality: quality);
      state = state.copyWith(busy: () => 'Building PDF…');
      return await ref.read(pdfEngineProvider).imagesToPdf(pages, dpi: state.dpi.toDouble(), fitA4: fitA4);
    } finally {
      state = state.copyWith(busy: () => null);
    }
  }
}

final scanSessionProvider = NotifierProvider<ScanSessionController, ScanSessionState>(ScanSessionController.new);
