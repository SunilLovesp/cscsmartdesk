import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../../core/errors/app_exception.dart';
import '../../../../services/imaging/background_remover.dart';
import '../../../../services/imaging/crop_math.dart';
import '../../../../services/imaging/face_finder.dart';
import '../../../../services/imaging/face_geometry.dart';
import '../../../../services/imaging/photo_pipeline.dart';
import '../../../../services/imaging/subject_segmenter.dart';
import '../../../documents/data/drift_documents_repository.dart';
import '../../../documents/presentation/documents_controller.dart';
import '../../domain/image_preset.dart';
import '../../domain/output_settings.dart';

/// An edited photo handed to another tool: every edit applied, full
/// resolution, lossless. Each tool then sizes and compresses it as it needs.
@immutable
class EditedPhoto {
  const EditedPhoto({required this.bytes, required this.name, this.preset, this.sizeMm});
  final Uint8List bytes;
  final String name;
  final ImagePreset? preset;

  /// Physical print size of the editor's output, if known (for photo sheets).
  final (double, double)? sizeMm;
}

@immutable
class PhotoEditorState {
  const PhotoEditorState({
    this.fileName,
    this.source,
    this.preview,
    this.loading = false,
    this.loadError,
    this.preset,
    this.output = const OutputSettings(),
    this.orientation = PhotoOrientation.none,
    this.crop = NormRect.full,
    this.brightness = 0,
    this.contrast = 0,
    this.replaceBackground = false,
    this.removerId = 'plain',
    this.tolerance = 0.18,
    this.backgroundColor = 0xFFFFFFFF,
    this.result,
    this.exporting = false,
    this.sourceSize,
    this.faces,
    this.head,
    this.examBusy = false,
    this.examMessage,
  });

  /// The photo's size, upright (before the editor's turns and crop).
  final (int, int)? sourceSize;

  /// Faces found by "Make exam-ready", and the main head measured in pixels
  /// of the upright photo; null until then.
  final FaceScan? faces;
  final HeadPoints? head;
  final bool examBusy;

  /// Why "Make exam-ready" could not finish.
  final String? examMessage;

  HeadRule get headRule => headRuleFor(preset);

  /// The exam-photo checklist for the photo as it is set up now; null until
  /// "Make exam-ready" has looked for the face.
  List<ExamCheck>? get examChecks {
    final size = sourceSize;
    if (faces == null || size == null) return null;
    final encoded = result?.value?.encoded;
    return examChecklist(
      scan: faces,
      head: head,
      width: size.$1,
      height: size.$2,
      orientation: orientation,
      crop: crop,
      whiteBackground: replaceBackground,
      rule: headRule,
      withinSize: encoded?.withinLimits,
      sizeMessage: encoded?.message,
    );
  }

  /// True while an edited copy is being prepared for another tool.
  final bool exporting;

  final String? fileName;
  final Uint8List? source;
  final EditPreview? preview;
  final bool loading;
  final String? loadError;
  final ImagePreset? preset;
  final OutputSettings output;
  final PhotoOrientation orientation;
  final NormRect crop;
  final double brightness;
  final double contrast;
  final bool replaceBackground;
  final String removerId;
  final double tolerance;
  final int backgroundColor;

  /// Null until the first run; loading while a run is in progress.
  final AsyncValue<PhotoResult>? result;

  bool get hasImage => source != null && preview != null;

  PhotoEdits get edits => PhotoEdits(
    orientation: orientation,
    crop: crop,
    targetWidth: output.widthPx,
    targetHeight: output.heightPx,
    brightness: brightness,
    contrast: contrast,
    replaceBackground: replaceBackground,
    backgroundRemoverId: removerId,
    backgroundTolerance: tolerance,
    backgroundColor: backgroundColor,
  );

  /// Suggested name for the output file.
  String get outputName {
    final base = fileName == null ? 'photo' : p.basenameWithoutExtension(fileName!);
    final tag = preset == null ? 'resized' : preset!.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    return '${base}_$tag.${output.format.extension}';
  }

  PhotoEditorState copyWith({
    ValueGetter<String?>? fileName,
    ValueGetter<Uint8List?>? source,
    ValueGetter<EditPreview?>? preview,
    bool? loading,
    ValueGetter<String?>? loadError,
    ValueGetter<ImagePreset?>? preset,
    OutputSettings? output,
    PhotoOrientation? orientation,
    NormRect? crop,
    double? brightness,
    double? contrast,
    bool? replaceBackground,
    String? removerId,
    double? tolerance,
    int? backgroundColor,
    ValueGetter<AsyncValue<PhotoResult>?>? result,
    bool? exporting,
    ValueGetter<(int, int)?>? sourceSize,
    ValueGetter<FaceScan?>? faces,
    ValueGetter<HeadPoints?>? head,
    bool? examBusy,
    ValueGetter<String?>? examMessage,
  }) => PhotoEditorState(
    exporting: exporting ?? this.exporting,
    sourceSize: sourceSize != null ? sourceSize() : this.sourceSize,
    faces: faces != null ? faces() : this.faces,
    head: head != null ? head() : this.head,
    examBusy: examBusy ?? this.examBusy,
    examMessage: examMessage != null ? examMessage() : this.examMessage,
    fileName: fileName != null ? fileName() : this.fileName,
    source: source != null ? source() : this.source,
    preview: preview != null ? preview() : this.preview,
    loading: loading ?? this.loading,
    loadError: loadError != null ? loadError() : this.loadError,
    preset: preset != null ? preset() : this.preset,
    output: output ?? this.output,
    orientation: orientation ?? this.orientation,
    crop: crop ?? this.crop,
    brightness: brightness ?? this.brightness,
    contrast: contrast ?? this.contrast,
    replaceBackground: replaceBackground ?? this.replaceBackground,
    removerId: removerId ?? this.removerId,
    tolerance: tolerance ?? this.tolerance,
    backgroundColor: backgroundColor ?? this.backgroundColor,
    result: result != null ? result() : this.result,
  );
}

/// Single-photo editor. Every change re-runs the pipeline in a background
/// isolate after a short pause; results from superseded runs are dropped.
class PhotoEditorController extends Notifier<PhotoEditorState> {
  static const debounce = Duration(milliseconds: 350);
  Timer? _timer;
  int _job = 0;
  late SubjectMaskCache _masks;

  @override
  PhotoEditorState build() {
    ref.onDispose(() => _timer?.cancel());
    final segmenter = ref.watch(subjectSegmenterProvider);
    _masks = SubjectMaskCache(segmenter);
    return PhotoEditorState(removerId: defaultRemoverId(segmenter));
  }

  /// Smart (AI) where it runs, otherwise plain.
  static String defaultRemoverId(SubjectSegmenter segmenter) =>
      segmenter.isAvailable ? AiBackgroundRemover.kId : PlainBackgroundRemover.kId;

  /// The edits, with the subject's mask found first when AI removal is on.
  Future<PhotoEdits> _editsFor(PhotoEditorState s, Uint8List source) async {
    final edits = s.edits;
    if (!edits.usesSubjectMask) return edits;
    final mask = await _masks.maskFor(source);
    if (mask == null) throw const AppException(noSubjectFound);
    return edits.withSubjectMask(mask);
  }

  // ---- Loading ----

  Future<void> loadPath(String path) async {
    try {
      await loadBytes(await File(path).readAsBytes(), p.basename(path));
    } on FileSystemException catch (e) {
      state = state.copyWith(loadError: () => 'Could not read ${p.basename(path)}: ${e.message}');
    }
  }

  Future<void> loadDocument(String documentId) async {
    final docs = await ref.read(documentsListProvider.future);
    final doc = docs.where((d) => d.id == documentId).firstOrNull;
    if (doc == null) return;
    final file = ref.read(documentsRepositoryProvider).fileFor(doc);
    await loadBytes(await file.readAsBytes(), doc.displayName);
  }

  Future<void> loadBytes(Uint8List bytes, String name) async {
    state = state.copyWith(
      loading: true,
      loadError: () => null,
      fileName: () => name,
      source: () => bytes,
      preview: () => null,
      result: () => null,
      orientation: PhotoOrientation.none,
      sourceSize: () => null,
      faces: () => null,
      head: () => null,
      examBusy: false,
      examMessage: () => null,
    );
    try {
      final preview = await buildEditPreview(bytes, PhotoOrientation.none);
      state = state.copyWith(
        loading: false,
        preview: () => preview,
        crop: _autoCrop(preview, state),
        sourceSize: () => (preview.fullWidth, preview.fullHeight),
      );
      _schedule();
    } catch (e) {
      state = state.copyWith(loading: false, source: () => null, loadError: () => '$e');
    }
  }

  void clear() {
    _timer?.cancel();
    _job++;
    state = PhotoEditorState(
      preset: state.preset,
      output: state.output,
      backgroundColor: state.backgroundColor,
      removerId: state.removerId,
      tolerance: state.tolerance,
    );
  }

  // ---- Presets and output ----

  void applyPreset(ImagePreset? preset) {
    final output = preset == null ? state.output.copyWith(aspect: () => null) : OutputSettings.fromPreset(preset);
    final next = state.copyWith(
      preset: () => preset,
      output: output,
      backgroundColor: preset?.backgroundColor ?? state.backgroundColor,
    );
    state = next.copyWith(crop: next.preview == null ? NormRect.full : _autoCrop(next.preview!, next));
    _schedule();
  }

  void updateOutput(OutputSettings output) {
    final aspectChanged = output.aspect != state.output.aspect;
    final next = state.copyWith(output: output);
    state = aspectChanged && next.preview != null ? next.copyWith(crop: _autoCrop(next.preview!, next)) : next;
    _schedule();
  }

  // ---- Geometry ----

  Future<void> rotate(int quarterTurns) => _reorient(
    state.orientation.copyWith(quarterTurns: state.orientation.quarterTurns + quarterTurns),
    resetCrop: true,
  );

  Future<void> flip() =>
      _reorient(state.orientation.copyWith(flipHorizontal: !state.orientation.flipHorizontal), resetCrop: false);

  Future<void> setFineRotation(double degrees) =>
      _reorient(state.orientation.copyWith(fineRotation: degrees), resetCrop: false);

  Future<void> _reorient(PhotoOrientation o, {required bool resetCrop}) async {
    final source = state.source;
    if (source == null) return;
    state = state.copyWith(orientation: o, loading: true);
    final preview = await buildEditPreview(source, o);
    if (!identical(state.source, source)) return; // a new image was loaded meanwhile
    final next = state.copyWith(preview: () => preview, loading: false);
    state = resetCrop ? next.copyWith(crop: _autoCrop(preview, next)) : next;
    _schedule();
  }

  void setCrop(NormRect crop) {
    state = state.copyWith(crop: crop.clampToUnit());
    _schedule();
  }

  void resetCrop() {
    if (state.preview == null) return;
    setCrop(_autoCrop(state.preview!, state));
  }

  // ---- Appearance ----

  void setAdjustments({double? brightness, double? contrast}) {
    state = state.copyWith(brightness: brightness, contrast: contrast);
    _schedule();
  }

  void setBackground({bool? replace, String? removerId, double? tolerance, int? color}) {
    state = state.copyWith(
      replaceBackground: replace,
      removerId: removerId,
      tolerance: tolerance,
      backgroundColor: color,
    );
    _schedule();
  }

  // ---- Exam-ready ----

  /// Sets the photo up for an exam or passport form: finds the face,
  /// straightens it, replaces the background, and crops so the head has the
  /// preset's size (see [examFraming]). The operator can still adjust it.
  Future<void> makeExamReady() async {
    final s = state;
    final source = s.source, size = s.sourceSize;
    if (source == null || size == null || s.examBusy) return;
    state = state.copyWith(examBusy: true, examMessage: () => null);
    try {
      final finder = ref.read(faceFinderProvider);
      if (!finder.isAvailable) throw const AppException('Face finding is not available on this computer.');
      final scan = await finder.find(source);
      if (!identical(state.source, source)) return;
      final face = scan.main;
      if (face == null) {
        state = state.copyWith(
          faces: () => scan,
          head: () => null,
          examBusy: false,
          examMessage: () => 'No face found. Use a clear photo with the face looking at the camera.',
        );
        return;
      }
      // The person's outline gives the top of the hair and the new background.
      final segmenter = ref.read(subjectSegmenterProvider);
      SubjectMask? mask;
      if (segmenter.isAvailable) {
        try {
          mask = await _masks.maskFor(source);
        } catch (_) {
          mask = null;
        }
      }
      if (!identical(state.source, source)) return;
      final head = HeadPoints.measure(face, size.$1, size.$2, mask: mask);
      final now = state;
      final framing = examFraming(
        head: head,
        width: size.$1,
        height: size.$2,
        aspect: now.output.aspect ?? 35 / 45,
        rule: now.headRule,
        quarterTurns: now.orientation.quarterTurns,
        flip: now.orientation.flipHorizontal,
      );
      state = now.copyWith(
        faces: () => scan,
        head: () => head,
        replaceBackground: true,
        removerId: mask != null ? AiBackgroundRemover.kId : PlainBackgroundRemover.kId,
        backgroundColor: now.preset?.backgroundColor ?? 0xFFFFFFFF,
        crop: framing.crop,
        examBusy: false,
      );
      await _reorient(framing.orientation, resetCrop: false);
    } catch (e) {
      if (identical(state.source, source)) {
        state = state.copyWith(examBusy: false, examMessage: () => e is AppException ? e.message : '$e');
      }
    }
  }

  // ---- Hand-over to other tools ----

  /// Renders the current photo with all edits, for Target KB, batch or the
  /// photo sheet. Returns null if no photo is open.
  Future<EditedPhoto?> exportEdited() async {
    final s = state;
    final source = s.source;
    if (source == null) return null;
    state = state.copyWith(exporting: true);
    try {
      final rendered = await renderEdited(source, await _editsFor(s, source), dpi: s.output.dpi);
      final base = s.fileName == null ? 'photo' : p.basenameWithoutExtension(s.fileName!);
      return EditedPhoto(
        bytes: rendered.encoded.bytes,
        name: '${base}_edited.png',
        preset: s.preset,
        sizeMm: s.preset?.sizeMm ?? _outputSizeMm(s.output),
      );
    } finally {
      state = state.copyWith(exporting: false);
    }
  }

  static (double, double)? _outputSizeMm(OutputSettings o) {
    final w = o.widthPx, h = o.heightPx;
    if (w == null || h == null) return null;
    return (SizeUnit.pixelsToMm(w.toDouble(), o.dpi), SizeUnit.pixelsToMm(h.toDouble(), o.dpi));
  }

  // ---- Processing ----

  void _schedule() {
    _timer?.cancel();
    if (!state.hasImage || state.output.validationError != null) return;
    state = state.copyWith(result: () => const AsyncLoading<PhotoResult>());
    _timer = Timer(debounce, _run);
  }

  Future<void> _run() async {
    final job = ++_job;
    final s = state;
    final source = s.source;
    if (source == null) return;
    try {
      final edits = await _editsFor(s, source);
      if (job != _job) return;
      final result = await processPhoto(PhotoJob(source: source, edits: edits, encode: s.output.toEncodeSpec()));
      if (job == _job) state = state.copyWith(result: () => AsyncData(result));
    } catch (e, st) {
      if (job == _job) state = state.copyWith(result: () => AsyncError(e, st));
    }
  }

  static NormRect _autoCrop(EditPreview preview, PhotoEditorState s) => autoCrop(
    imageW: preview.fullWidth,
    imageH: preview.fullHeight,
    aspect: s.output.aspect,
    position: s.preset?.cropPosition ?? CropPosition.center,
  );
}

/// The preset's head-size rule, or general guidance.
HeadRule headRuleFor(ImagePreset? preset) {
  final min = preset?.headMinPercent, max = preset?.headMaxPercent;
  return min != null && max != null ? HeadRule(min / 100, max / 100) : HeadRule.general;
}

final photoEditorProvider = NotifierProvider<PhotoEditorController, PhotoEditorState>(PhotoEditorController.new);
