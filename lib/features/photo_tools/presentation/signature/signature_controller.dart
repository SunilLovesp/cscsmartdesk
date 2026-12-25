import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../../core/errors/app_exception.dart';
import '../../../../services/imaging/photo_pipeline.dart';
import '../../../../services/imaging/signature_cleaner.dart';
import '../../../../utils/file_utils.dart';
import '../../domain/image_preset.dart';
import '../../domain/output_settings.dart';

@immutable
class SignatureState {
  const SignatureState({
    this.source,
    this.name,
    this.preset,
    this.settings = const OutputSettings(dpi: 200, maxKb: 20),
    this.strength = 0.5,
    this.ink = InkColour.black,
    this.transparent = false,
    this.result,
  });

  final Uint8List? source;
  final String? name;
  final ImagePreset? preset;
  final OutputSettings settings;
  final double strength;
  final InkColour ink;

  /// PNG with a transparent background instead of white.
  final bool transparent;
  final AsyncValue<PhotoResult>? result;

  /// The file format actually written: transparency needs PNG.
  OutputSettings get effectiveSettings =>
      transparent && settings.format != OutputFormat.png ? settings.copyWith(format: OutputFormat.png) : settings;

  String get outputName =>
      '${p.basenameWithoutExtension(name ?? 'signature')}_clean.${effectiveSettings.format.extension}';

  SignatureState copyWith({
    ValueGetter<Uint8List?>? source,
    ValueGetter<String?>? name,
    ValueGetter<ImagePreset?>? preset,
    OutputSettings? settings,
    double? strength,
    InkColour? ink,
    bool? transparent,
    ValueGetter<AsyncValue<PhotoResult>?>? result,
  }) => SignatureState(
    source: source != null ? source() : this.source,
    name: name != null ? name() : this.name,
    preset: preset != null ? preset() : this.preset,
    settings: settings ?? this.settings,
    strength: strength ?? this.strength,
    ink: ink ?? this.ink,
    transparent: transparent ?? this.transparent,
    result: result != null ? result() : this.result,
  );
}

/// Signature cleaner: a phone photo of a signature becomes clean ink on
/// white (or transparent), sized for the portal.
class SignatureController extends Notifier<SignatureState> {
  Timer? _debounce;
  int _job = 0;

  @override
  SignatureState build() {
    ref.onDispose(() => _debounce?.cancel());
    return const SignatureState();
  }

  Future<void> loadPath(String path) async {
    if (!FileUtils.isImage(path)) throw const AppException('Choose a photo of the signature (JPG, PNG…)');
    loadBytes(await File(path).readAsBytes(), p.basename(path));
  }

  void loadBytes(Uint8List bytes, String name) {
    state = state.copyWith(source: () => bytes, name: () => name, result: () => null);
    _schedule(immediately: true);
  }

  void clear() {
    _job++;
    state = state.copyWith(source: () => null, name: () => null, result: () => null);
  }

  void applyPreset(ImagePreset? preset) {
    state = state.copyWith(
      preset: () => preset,
      settings: preset == null ? state.settings : OutputSettings.fromPreset(preset),
    );
    _schedule();
  }

  void updateSettings(OutputSettings settings) {
    state = state.copyWith(settings: settings);
    _schedule();
  }

  void setStrength(double v) {
    state = state.copyWith(strength: v);
    _schedule();
  }

  void setInk(InkColour ink) {
    state = state.copyWith(ink: ink);
    _schedule();
  }

  void setTransparent(bool v) {
    state = state.copyWith(transparent: v);
    _schedule();
  }

  void _schedule({bool immediately = false}) {
    _debounce?.cancel();
    if (state.source == null) return;
    state = state.copyWith(result: () => const AsyncLoading<PhotoResult>());
    _debounce = Timer(immediately ? Duration.zero : const Duration(milliseconds: 300), _run);
  }

  Future<void> _run() async {
    final s = state;
    final source = s.source;
    if (source == null) return;
    final settings = s.effectiveSettings;
    if (settings.validationError != null) {
      state = state.copyWith(result: () => AsyncError(AppException(settings.validationError!), StackTrace.current));
      return;
    }
    final job = ++_job;
    AsyncValue<PhotoResult> outcome;
    try {
      outcome = AsyncData(
        await processSignature(
          SignatureJob(
            source: source,
            encode: settings.toEncodeSpec(),
            strength: s.strength,
            ink: s.ink,
            transparent: s.transparent,
            width: settings.widthPx,
            height: settings.heightPx,
          ),
        ),
      );
    } catch (e, st) {
      outcome = AsyncError(e, st);
    }
    if (job == _job) state = state.copyWith(result: () => outcome);
  }
}

final signatureProvider = NotifierProvider<SignatureController, SignatureState>(SignatureController.new);
