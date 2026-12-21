import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../../core/errors/app_exception.dart';
import '../../../../services/imaging/photo_pipeline.dart';
import '../../../../utils/file_utils.dart';
import '../../domain/output_settings.dart';

@immutable
class CompressorState {
  const CompressorState({
    this.source,
    this.name,
    this.settings = const OutputSettings(targetKb: 50, dpi: 200, allowDownscale: true),
    this.result,
  });

  final Uint8List? source;
  final String? name;
  final OutputSettings settings;
  final AsyncValue<PhotoResult>? result;

  String get outputName => '${p.basenameWithoutExtension(name ?? 'image')}_compressed.${settings.format.extension}';
}

/// Target KB compressor. Kept in a provider so the image survives tab
/// switches and other tools can hand it a photo.
class CompressorController extends Notifier<CompressorState> {
  Timer? _debounce;
  int _job = 0;

  @override
  CompressorState build() {
    ref.onDispose(() => _debounce?.cancel());
    return const CompressorState();
  }

  Future<void> loadPath(String path) async {
    if (!FileUtils.isImage(path)) throw const AppException('Choose an image file (JPG, PNG…)');
    loadBytes(await File(path).readAsBytes(), p.basename(path));
  }

  void loadBytes(Uint8List bytes, String name) {
    state = CompressorState(source: bytes, name: name, settings: state.settings);
    _schedule(immediately: true);
  }

  void update(OutputSettings settings) {
    state = CompressorState(source: state.source, name: state.name, settings: settings, result: state.result);
    _schedule();
  }

  void _schedule({bool immediately = false}) {
    _debounce?.cancel();
    _debounce = Timer(immediately ? Duration.zero : const Duration(milliseconds: 400), _run);
  }

  Future<void> _run() async {
    final s = state;
    final source = s.source;
    if (source == null || s.settings.validationError != null) return;
    final job = ++_job;
    state = CompressorState(source: source, name: s.name, settings: s.settings, result: const AsyncLoading());
    AsyncValue<PhotoResult> outcome;
    try {
      outcome = AsyncData(
        await processPhoto(
          PhotoJob(
            source: source,
            edits: PhotoEdits(targetWidth: s.settings.widthPx, targetHeight: s.settings.heightPx),
            encode: s.settings.toEncodeSpec(),
          ),
        ),
      );
    } catch (e, st) {
      outcome = AsyncError(e, st);
    }
    if (job == _job) {
      state = CompressorState(source: state.source, name: state.name, settings: state.settings, result: outcome);
    }
  }
}

final compressorProvider = NotifierProvider<CompressorController, CompressorState>(CompressorController.new);
