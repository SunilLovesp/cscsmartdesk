import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Icons, IconData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../../../services/imaging/card_detector.dart';
import '../../../services/imaging/crop_math.dart';
import '../../../services/imaging/photo_pipeline.dart';
import '../../../services/imaging/target_size_encoder.dart';
import '../../../services/pdf/pdf_engine.dart';
import '../../../services/pdf/pdf_rasterizer.dart';
import '../../../utils/file_utils.dart';
import '../../photo_tools/domain/image_preset.dart';
import '../data/card_pdf.dart';
import '../domain/card_layout.dart';
import '../domain/card_type.dart';

/// Resolution card images are rendered at.
const cardDpi = 300;

enum CardFace { front, back }

enum IdCardsTab {
  cards('Cards', Icons.badge_outlined),
  sheet('A4 sheet', Icons.grid_view),
  pvc('PVC card', Icons.credit_card),
  calibration('Calibration', Icons.straighten);

  const IdCardsTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// One side of a card being prepared.
@immutable
class CardSide {
  const CardSide({
    this.source,
    this.sourceName,
    this.pages = const [],
    this.pageIndex = 0,
    this.preview,
    this.orientation = PhotoOrientation.none,
    this.crop = NormRect.full,
    this.brightness = 0,
    this.contrast = 0,
    this.detected = const [],
    this.detectionRan = false,
    this.rendered,
    this.busy = false,
    this.error,
  });

  final Uint8List? source;
  final String? sourceName;

  /// Rendered pages when the source was a PDF.
  final List<RasterPage> pages;
  final int pageIndex;
  final EditPreview? preview;
  final PhotoOrientation orientation;
  final NormRect crop;
  final double brightness;
  final double contrast;
  final List<DetectedCard> detected;
  final bool detectionRan;

  /// The finished card side (JPEG at [cardDpi]).
  final Uint8List? rendered;
  final bool busy;
  final String? error;

  bool get hasImage => source != null && preview != null;

  CardSide copyWith({
    ValueGetter<Uint8List?>? source,
    ValueGetter<String?>? sourceName,
    List<RasterPage>? pages,
    int? pageIndex,
    ValueGetter<EditPreview?>? preview,
    PhotoOrientation? orientation,
    NormRect? crop,
    double? brightness,
    double? contrast,
    List<DetectedCard>? detected,
    bool? detectionRan,
    ValueGetter<Uint8List?>? rendered,
    bool? busy,
    ValueGetter<String?>? error,
  }) => CardSide(
    source: source != null ? source() : this.source,
    sourceName: sourceName != null ? sourceName() : this.sourceName,
    pages: pages ?? this.pages,
    pageIndex: pageIndex ?? this.pageIndex,
    preview: preview != null ? preview() : this.preview,
    orientation: orientation ?? this.orientation,
    crop: crop ?? this.crop,
    brightness: brightness ?? this.brightness,
    contrast: contrast ?? this.contrast,
    detected: detected ?? this.detected,
    detectionRan: detectionRan ?? this.detectionRan,
    rendered: rendered != null ? rendered() : this.rendered,
    busy: busy ?? this.busy,
    error: error != null ? error() : this.error,
  );
}

@immutable
class CardItem {
  const CardItem({
    required this.id,
    required this.type,
    this.hasBack = true,
    this.copies = 1,
    this.front = const CardSide(),
    this.back = const CardSide(),
  });

  final String id;
  final CardType type;
  final bool hasBack;
  final int copies;
  final CardSide front;
  final CardSide back;

  CardSide side(CardFace f) => f == CardFace.front ? front : back;
  bool get ready => front.rendered != null && (!hasBack || back.rendered != null);

  CardItem copyWith({CardType? type, bool? hasBack, int? copies, CardSide? front, CardSide? back}) => CardItem(
    id: id,
    type: type ?? this.type,
    hasBack: hasBack ?? this.hasBack,
    copies: copies ?? this.copies,
    front: front ?? this.front,
    back: back ?? this.back,
  );

  CardItem withSide(CardFace f, CardSide s) => f == CardFace.front ? copyWith(front: s) : copyWith(back: s);
}

@immutable
class IdCardsState {
  const IdCardsState({
    this.cards = const [],
    this.selectedId,
    this.face = CardFace.front,
    this.cardWidthMm = cr80WidthMm,
    this.cardHeightMm = cr80HeightMm,
    this.sheet = const CardSheetSettings(),
    this.pvc = const PvcSettings(),
    this.sheetPrinter,
    this.pvcPrinter,
    this.tab = IdCardsTab.cards,
  });

  final List<CardItem> cards;
  final String? selectedId;
  final CardFace face;
  final double cardWidthMm;
  final double cardHeightMm;
  final CardSheetSettings sheet;
  final PvcSettings pvc;
  final String? sheetPrinter;
  final String? pvcPrinter;
  final IdCardsTab tab;

  double get aspect => cardWidthMm / cardHeightMm;
  int get pixelWidth => SizeUnit.mm.toPixels(cardWidthMm, cardDpi).round();
  int get pixelHeight => SizeUnit.mm.toPixels(cardHeightMm, cardDpi).round();

  CardItem? get selected => cards.where((c) => c.id == selectedId).firstOrNull;

  /// Finished cards, copies expanded, in order. Sides not ready are skipped
  /// (a card without a finished front is left out entirely).
  List<CardImages> get printable => [
    for (final c in cards)
      if (c.front.rendered != null)
        for (var i = 0; i < c.copies; i++) CardImages(c.front.rendered!, c.hasBack ? c.back.rendered : null),
  ];

  int get notReady => cards.where((c) => !c.ready).length;

  IdCardsState copyWith({
    List<CardItem>? cards,
    ValueGetter<String?>? selectedId,
    CardFace? face,
    double? cardWidthMm,
    double? cardHeightMm,
    CardSheetSettings? sheet,
    PvcSettings? pvc,
    ValueGetter<String?>? sheetPrinter,
    ValueGetter<String?>? pvcPrinter,
    IdCardsTab? tab,
  }) => IdCardsState(
    cards: cards ?? this.cards,
    selectedId: selectedId != null ? selectedId() : this.selectedId,
    face: face ?? this.face,
    cardWidthMm: cardWidthMm ?? this.cardWidthMm,
    cardHeightMm: cardHeightMm ?? this.cardHeightMm,
    sheet: sheet ?? this.sheet,
    pvc: pvc ?? this.pvc,
    sheetPrinter: sheetPrinter != null ? sheetPrinter() : this.sheetPrinter,
    pvcPrinter: pvcPrinter != null ? pvcPrinter() : this.pvcPrinter,
    tab: tab ?? this.tab,
  );
}

/// The ID card job. Card images stay in memory for this session only.
class IdCardsController extends Notifier<IdCardsState> {
  static const _uuid = Uuid();
  static const renderDelay = Duration(milliseconds: 300);
  final _timers = <String, Timer>{};
  final _jobs = <String, int>{};

  @override
  IdCardsState build() {
    ref.onDispose(() {
      for (final t in _timers.values) {
        t.cancel();
      }
    });
    return const IdCardsState();
  }

  // ---- Cards ----

  void showTab(IdCardsTab tab) => state = state.copyWith(tab: tab);

  void addCard(CardType type) {
    final item = CardItem(id: _uuid.v4(), type: type, hasBack: type.hasBack);
    final first = state.cards.isEmpty;
    state = state.copyWith(
      cards: [...state.cards, item],
      selectedId: () => item.id,
      face: CardFace.front,
      cardWidthMm: first ? type.widthMm : null,
      cardHeightMm: first ? type.heightMm : null,
    );
  }

  void removeCard(String id) {
    final rest = state.cards.where((c) => c.id != id).toList();
    state = state.copyWith(
      cards: rest,
      selectedId: () => state.selectedId == id ? rest.lastOrNull?.id : state.selectedId,
    );
  }

  void select(String id, [CardFace face = CardFace.front]) => state = state.copyWith(selectedId: () => id, face: face);
  void selectFace(CardFace face) => state = state.copyWith(face: face);

  void updateCard(String id, CardItem Function(CardItem) change) =>
      state = state.copyWith(cards: [for (final c in state.cards) c.id == id ? change(c) : c]);

  void setCopies(String id, int copies) => updateCard(id, (c) => c.copyWith(copies: copies.clamp(1, 50)));
  void setHasBack(String id, bool v) {
    updateCard(id, (c) => c.copyWith(hasBack: v));
    if (!v && state.face == CardFace.back) state = state.copyWith(face: CardFace.front);
  }

  void setType(String id, CardType t) => updateCard(id, (c) => c.copyWith(type: t));

  /// Changes the card size for the whole job, refitting every crop.
  void setCardSize(double w, double h) {
    if (w <= 10 || h <= 10 || w > 300 || h > 300) return;
    state = state.copyWith(cardWidthMm: w, cardHeightMm: h);
    for (final c in state.cards) {
      for (final f in CardFace.values) {
        final s = c.side(f);
        if (s.preview != null) {
          _putSide(c.id, f, s.copyWith(crop: _refit(s.crop, s.preview!), rendered: () => null));
          _scheduleRender(c.id, f);
        }
      }
    }
  }

  NormRect _refit(NormRect crop, EditPreview preview) {
    final aspect = state.aspect;
    final px = crop.width * preview.fullWidth, py = crop.height * preview.fullHeight;
    var w = px, h = py;
    if (w / h > aspect) {
      w = h * aspect;
    } else {
      h = w / aspect;
    }
    final cx = crop.left + crop.width / 2, cy = crop.top + crop.height / 2;
    final nw = w / preview.fullWidth, nh = h / preview.fullHeight;
    return NormRect(cx - nw / 2, cy - nh / 2, nw, nh).clampToUnit();
  }

  CardSide _side(String id, CardFace f) => state.cards.firstWhere((c) => c.id == id).side(f);

  void _putSide(String id, CardFace f, CardSide side) {
    if (!state.cards.any((c) => c.id == id)) return;
    updateCard(id, (c) => c.withSide(f, side));
  }

  // ---- Loading ----

  /// Loads an image or PDF. For password-protected PDFs (e-Aadhaar),
  /// [askPassword] is called until the right password is given or it
  /// returns null.
  Future<void> loadPath(
    String id,
    CardFace f,
    String path, {
    Future<String?> Function(String fileName, {required bool wrong})? askPassword,
  }) async {
    final bytes = await File(path).readAsBytes();
    final name = p.basename(path);
    if (FileUtils.isPdf(path)) {
      _putSide(id, f, CardSide(sourceName: name, busy: true));
      String? password;
      while (true) {
        try {
          final pages = await ref.read(pdfRasterizerProvider).rasterize(bytes, password: password, name: name);
          await _loadImage(id, f, pages.first.jpeg, name, pages: pages);
          return;
        } on PdfPasswordRequired catch (e) {
          password = askPassword == null ? null : await askPassword(name, wrong: e.wrongPassword);
          if (password == null) {
            _putSide(
              id,
              f,
              CardSide(
                sourceName: name,
                error: 'This PDF is password-protected. Import it again and enter the password.',
              ),
            );
            return;
          }
        } on AppException catch (e) {
          _putSide(id, f, CardSide(sourceName: name, error: e.message));
          return;
        }
      }
    } else if (FileUtils.isImage(path)) {
      await _loadImage(id, f, bytes, name);
    } else {
      _putSide(id, f, const CardSide(error: 'Choose an image or a PDF'));
    }
  }

  Future<void> selectPdfPage(String id, CardFace f, int index) async {
    final s = _side(id, f);
    if (index < 0 || index >= s.pages.length) return;
    await _loadImage(id, f, s.pages[index].jpeg, s.sourceName ?? 'page', pages: s.pages, pageIndex: index);
  }

  Future<void> loadBytes(String id, CardFace f, Uint8List bytes, String name) => _loadImage(id, f, bytes, name);

  Future<void> _loadImage(
    String id,
    CardFace f,
    Uint8List bytes,
    String name, {
    List<RasterPage> pages = const [],
    int pageIndex = 0,
  }) async {
    _putSide(id, f, CardSide(source: bytes, sourceName: name, pages: pages, pageIndex: pageIndex, busy: true));
    try {
      final preview = await buildEditPreview(bytes, PhotoOrientation.none);
      _putSide(id, f, _side(id, f).copyWith(preview: () => preview));
      await detect(id, f);
    } catch (e) {
      _putSide(id, f, CardSide(sourceName: name, error: e is AppException ? e.message : '$e'));
    }
  }

  // ---- Detection ----

  /// Finds cards in the side's image and crops to the best one. Turns the
  /// image upright first if the card stands on its side.
  Future<void> detect(String id, CardFace f) async {
    var s = _side(id, f);
    final preview = s.preview;
    if (preview == null) return;
    _putSide(id, f, s.copyWith(busy: true));
    var found = await detectCardsInBytes(preview.png, aspect: state.aspect);
    if (found.isNotEmpty && found.first.portrait) {
      final o = s.orientation.copyWith(quarterTurns: s.orientation.quarterTurns + 1);
      final rotated = await buildEditPreview(s.source!, o);
      s = _side(id, f).copyWith(orientation: o, preview: () => rotated);
      found = await detectCardsInBytes(rotated.png, aspect: state.aspect);
    } else {
      s = _side(id, f);
    }
    // With a front/back pair on one image (e-Aadhaar), take the card that
    // belongs to this side; otherwise the strongest match.
    final pair = frontBackPair(found);
    final pick = pair == null ? found.firstOrNull : (f == CardFace.front ? pair.$1 : pair.$2);
    final crop =
        pick?.rect ?? autoCrop(imageW: s.preview!.fullWidth, imageH: s.preview!.fullHeight, aspect: state.aspect);
    _putSide(id, f, s.copyWith(detected: found, detectionRan: true, crop: crop, busy: false));
    _scheduleRender(id, f, immediately: true);
  }

  void useDetected(String id, CardFace f, int index) {
    final s = _side(id, f);
    if (index >= s.detected.length) return;
    setCrop(id, f, s.detected[index].rect);
  }

  /// When one image holds both sides (e-Aadhaar), uses the first card as the
  /// front and the second as the back.
  void useDetectedPair(String id) {
    final card = state.cards.firstWhere((c) => c.id == id);
    final s = card.side(state.face);
    final pair = frontBackPair(s.detected);
    if (pair == null) return;
    final front = s.copyWith(crop: pair.$1.rect, rendered: () => null);
    final back = s.copyWith(crop: pair.$2.rect, rendered: () => null);
    updateCard(id, (c) => c.copyWith(front: front, back: back, hasBack: true));
    _scheduleRender(id, CardFace.front, immediately: true);
    _scheduleRender(id, CardFace.back, immediately: true);
  }

  /// Copies one side's image to the other (when both are on one scan).
  void copySourceToOtherSide(String id, CardFace from) {
    final card = state.cards.firstWhere((c) => c.id == id);
    final s = card.side(from);
    final other = from == CardFace.front ? CardFace.back : CardFace.front;
    _putSide(id, other, s.copyWith(rendered: () => null));
    state = state.copyWith(face: other);
    _scheduleRender(id, other, immediately: true);
  }

  // ---- Edits ----

  void setCrop(String id, CardFace f, NormRect crop) {
    _putSide(id, f, _side(id, f).copyWith(crop: crop.clampToUnit()));
    _scheduleRender(id, f);
  }

  Future<void> rotate(String id, CardFace f, int turns) => _reorient(
    id,
    f,
    _side(id, f).orientation.copyWith(quarterTurns: _side(id, f).orientation.quarterTurns + turns),
    redetect: true,
  );

  Future<void> straighten(String id, CardFace f, double degrees) =>
      _reorient(id, f, _side(id, f).orientation.copyWith(fineRotation: degrees), redetect: false);

  Future<void> _reorient(String id, CardFace f, PhotoOrientation o, {required bool redetect}) async {
    final s = _side(id, f);
    if (s.source == null) return;
    _putSide(id, f, s.copyWith(orientation: o, busy: true));
    final preview = await buildEditPreview(s.source!, o);
    final next = _side(id, f).copyWith(preview: () => preview, busy: false);
    _putSide(id, f, next);
    if (redetect) {
      await detect(id, f);
    } else {
      _scheduleRender(id, f);
    }
  }

  void resetCrop(String id, CardFace f) {
    final s = _side(id, f);
    if (s.preview == null) return;
    setCrop(
      id,
      f,
      s.detected.isNotEmpty
          ? s.detected.first.rect
          : autoCrop(imageW: s.preview!.fullWidth, imageH: s.preview!.fullHeight, aspect: state.aspect),
    );
  }

  void setAdjustments(String id, CardFace f, {double? brightness, double? contrast}) {
    _putSide(id, f, _side(id, f).copyWith(brightness: brightness, contrast: contrast));
    _scheduleRender(id, f);
  }

  void clearSide(String id, CardFace f) => _putSide(id, f, const CardSide());

  // ---- Rendering ----

  void _scheduleRender(String id, CardFace f, {bool immediately = false}) {
    final key = '$id/${f.name}';
    _timers[key]?.cancel();
    _timers[key] = Timer(immediately ? Duration.zero : renderDelay, () => _render(id, f));
  }

  Future<void> _render(String id, CardFace f) async {
    final key = '$id/${f.name}';
    final job = (_jobs[key] ?? 0) + 1;
    _jobs[key] = job;
    final s = _side(id, f);
    if (s.source == null) return;
    try {
      final r = await processPhoto(
        PhotoJob(
          source: s.source!,
          edits: PhotoEdits(
            orientation: s.orientation,
            crop: s.crop,
            targetWidth: state.pixelWidth,
            targetHeight: state.pixelHeight,
            brightness: s.brightness,
            contrast: s.contrast,
          ),
          encode: const EncodeSpec(quality: 95, dpi: cardDpi),
        ),
      );
      if (_jobs[key] == job && state.cards.any((c) => c.id == id)) {
        _putSide(id, f, _side(id, f).copyWith(rendered: () => r.encoded.bytes, error: () => null));
      }
    } catch (e) {
      if (_jobs[key] == job) _putSide(id, f, _side(id, f).copyWith(error: () => '$e'));
    }
  }

  // ---- Output settings ----

  void setSheet(CardSheetSettings s) => state = state.copyWith(sheet: s);
  void setPvc(PvcSettings s) => state = state.copyWith(pvc: s);
  void setSheetPrinter(String? name) => state = state.copyWith(sheetPrinter: () => name);
  void setPvcPrinter(String? name) => state = state.copyWith(pvcPrinter: () => name);

  void applyLayout(CardLayout l) {
    if (l.cardWidthMm != state.cardWidthMm || l.cardHeightMm != state.cardHeightMm) {
      setCardSize(l.cardWidthMm, l.cardHeightMm);
    }
    state = l.target == LayoutTarget.a4 ? state.copyWith(sheet: l.sheet) : state.copyWith(pvc: l.pvc);
  }

  CardLayout layoutFromCurrent(String name, LayoutTarget target, {String? id}) => CardLayout(
    id: id ?? _uuid.v4(),
    name: name,
    target: target,
    cardWidthMm: state.cardWidthMm,
    cardHeightMm: state.cardHeightMm,
    sheet: state.sheet,
    pvc: state.pvc,
  );
}

final idCardsProvider = NotifierProvider<IdCardsController, IdCardsState>(IdCardsController.new);
