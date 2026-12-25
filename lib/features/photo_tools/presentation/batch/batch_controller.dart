import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../../services/imaging/background_remover.dart';
import '../../../../services/imaging/photo_pipeline.dart';
import '../../../../services/imaging/subject_segmenter.dart';
import '../../../../utils/file_utils.dart';
import '../../domain/image_preset.dart';
import '../../domain/output_settings.dart';

enum BatchItemState { waiting, working, done, failed }

/// A photo in the batch: a file on disk, or an edited photo held in memory.
@immutable
class BatchItem {
  const BatchItem({
    required this.id,
    required this.name,
    this.path,
    this.bytes,
    this.state = BatchItemState.waiting,
    this.result,
    this.error,
  }) : assert(path != null || bytes != null);

  final String id;
  final String name;
  final String? path;
  final Uint8List? bytes;
  final BatchItemState state;
  final PhotoResult? result;
  final String? error;

  bool get isEdited => bytes != null;

  Future<Uint8List> read() async => bytes ?? await File(path!).readAsBytes();

  BatchItem copyWith({BatchItemState? state, PhotoResult? result, String? error, bool clear = false}) => BatchItem(
    id: id,
    name: name,
    path: path,
    bytes: bytes,
    state: state ?? this.state,
    result: clear ? null : (result ?? this.result),
    error: clear ? null : (error ?? this.error),
  );
}

@immutable
class BatchState {
  const BatchState({
    this.items = const [],
    this.preset,
    this.settings = const OutputSettings(maxKb: 100),
    this.replaceBackground = false,
    this.background = 0xFFFFFFFF,
    this.running = false,
  });

  final List<BatchItem> items;
  final ImagePreset? preset;
  final OutputSettings settings;
  final bool replaceBackground;
  final int background;
  final bool running;

  int count(BatchItemState s) => items.where((i) => i.state == s).length;
  Iterable<BatchItem> get finished => items.where((i) => i.result != null);

  String outputName(BatchItem i) {
    final tag = preset == null ? 'resized' : preset!.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    return '${p.basenameWithoutExtension(i.name)}_$tag.${settings.format.extension}';
  }

  BatchState copyWith({
    List<BatchItem>? items,
    ValueGetter<ImagePreset?>? preset,
    OutputSettings? settings,
    bool? replaceBackground,
    int? background,
    bool? running,
  }) => BatchState(
    items: items ?? this.items,
    preset: preset != null ? preset() : this.preset,
    settings: settings ?? this.settings,
    replaceBackground: replaceBackground ?? this.replaceBackground,
    background: background ?? this.background,
    running: running ?? this.running,
  );
}

/// Batch queue. Kept in a provider so it survives tab switches and the
/// editor can add edited photos to it.
class BatchController extends Notifier<BatchState> {
  static const _uuid = Uuid();

  @override
  BatchState build() => const BatchState();

  /// Adds image files; returns how many non-images were skipped.
  int addPaths(Iterable<String> paths) {
    final images = paths.where(FileUtils.isImage).toList();
    final known = {for (final i in state.items) ?i.path};
    state = state.copyWith(
      items: [
        ...state.items,
        for (final path in images)
          if (!known.contains(path)) BatchItem(id: _uuid.v4(), name: p.basename(path), path: path),
      ],
    );
    return paths.length - images.length;
  }

  void addBytes(Uint8List bytes, String name) => state = state.copyWith(
    items: [
      ...state.items,
      BatchItem(id: _uuid.v4(), name: name, bytes: bytes),
    ],
  );

  void remove(String id) => state = state.copyWith(items: state.items.where((i) => i.id != id).toList());

  void clear() => state = state.copyWith(items: const []);

  void setPreset(ImagePreset? preset) => state = state.copyWith(
    preset: () => preset,
    settings: preset == null ? null : OutputSettings.fromPreset(preset),
    background: preset?.backgroundColor,
  );

  void setSettings(OutputSettings s) => state = state.copyWith(settings: s);
  void setReplaceBackground(bool v) => state = state.copyWith(replaceBackground: v);
  void setBackground(int argb) => state = state.copyWith(background: argb);

  void _put(BatchItem item) => state = state.copyWith(items: [for (final i in state.items) i.id == item.id ? item : i]);

  Future<void> processAll() async {
    if (state.running) return;
    state = state.copyWith(
      running: true,
      items: [for (final i in state.items) i.copyWith(state: BatchItemState.waiting, clear: true)],
    );
    for (final snapshot in List.of(state.items)) {
      // The item may have been removed while earlier ones were processing.
      if (!state.items.any((i) => i.id == snapshot.id)) continue;
      _put(snapshot.copyWith(state: BatchItemState.working));
      final s = state;
      try {
        final source = await snapshot.read();
        final mask = s.replaceBackground ? await _subjectMask(source) : null;
        final r = await processAutoCropped(
          source: source,
          edits: PhotoEdits(
            targetWidth: s.settings.widthPx,
            targetHeight: s.settings.heightPx,
            replaceBackground: s.replaceBackground,
            backgroundRemoverId: mask == null ? PlainBackgroundRemover.kId : AiBackgroundRemover.kId,
            subjectMask: mask,
            backgroundColor: s.background,
          ),
          encode: s.settings.toEncodeSpec(),
          aspect: s.settings.aspect,
          position: s.preset?.cropPosition ?? CropPosition.center,
        );
        final ok = r.encoded.withinLimits;
        _put(
          snapshot.copyWith(
            state: ok ? BatchItemState.done : BatchItemState.failed,
            result: r,
            error: ok ? null : r.encoded.message,
          ),
        );
      } catch (e) {
        _put(snapshot.copyWith(state: BatchItemState.failed, error: '$e'));
      }
    }
    state = state.copyWith(running: false);
  }

  /// The person's mask by AI where available; null means use the plain
  /// background method (no AI here, or nobody was found).
  Future<SubjectMask?> _subjectMask(Uint8List source) async {
    final segmenter = ref.read(subjectSegmenterProvider);
    if (!segmenter.isAvailable) return null;
    try {
      return await segmenter.segment(source);
    } catch (_) {
      return null;
    }
  }
}

final batchProvider = NotifierProvider<BatchController, BatchState>(BatchController.new);
