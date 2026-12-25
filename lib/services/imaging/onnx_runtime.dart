import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

/// Just enough of Microsoft's ONNX Runtime C API to run one image model on
/// the CPU: a float tensor in, float tensors out.
///
/// The runtime (onnxruntime.dll on Windows) ships next to the app. Functions
/// are taken from its `OrtApi` table by position, as listed in
/// onnxruntime_c_api.h; the table only ever grows at the end, so these stay
/// valid in later versions.
class OnnxRuntime {
  OnnxRuntime._(this._api);

  /// Loads the runtime library at [libraryPath].
  factory OnnxRuntime.open(String libraryPath) {
    final lib = DynamicLibrary.open(libraryPath);
    final getApiBase = lib.lookupFunction<Pointer<_OrtApiBase> Function(), Pointer<_OrtApiBase> Function()>(
      'OrtGetApiBase',
    );
    final base = getApiBase();
    final getApi = base.ref.getApi.asFunction<Pointer<Pointer<Void>> Function(int)>();
    final api = getApi(_apiVersion);
    if (api == nullptr) throw StateError('This ONNX Runtime is too old (needs API $_apiVersion).');
    return OnnxRuntime._(api);
  }

  /// ONNX Runtime 1.11 or later.
  static const _apiVersion = 11;

  final Pointer<Pointer<Void>> _api;

  Pointer<NativeFunction<T>> _fn<T extends Function>(int index) => _api[index].cast<NativeFunction<T>>();

  late final _getErrorMessage = _fn<Pointer<Utf8> Function(Pointer<Void>)>(2)
      .asFunction<Pointer<Utf8> Function(Pointer<Void>)>();
  late final _createEnv = _fn<Pointer<Void> Function(Int32, Pointer<Utf8>, Pointer<Pointer<Void>>)>(3)
      .asFunction<Pointer<Void> Function(int, Pointer<Utf8>, Pointer<Pointer<Void>>)>();
  late final _createSessionFromArray =
      _fn<Pointer<Void> Function(Pointer<Void>, Pointer<Void>, Size, Pointer<Void>, Pointer<Pointer<Void>>)>(
        8,
      ).asFunction<Pointer<Void> Function(Pointer<Void>, Pointer<Void>, int, Pointer<Void>, Pointer<Pointer<Void>>)>();
  late final _run =
      _fn<
            Pointer<Void> Function(
              Pointer<Void>,
              Pointer<Void>,
              Pointer<Pointer<Utf8>>,
              Pointer<Pointer<Void>>,
              Size,
              Pointer<Pointer<Utf8>>,
              Size,
              Pointer<Pointer<Void>>,
            )
          >(9)
          .asFunction<
            Pointer<Void> Function(
              Pointer<Void>,
              Pointer<Void>,
              Pointer<Pointer<Utf8>>,
              Pointer<Pointer<Void>>,
              int,
              Pointer<Pointer<Utf8>>,
              int,
              Pointer<Pointer<Void>>,
            )
          >();
  late final _createSessionOptions = _fn<Pointer<Void> Function(Pointer<Pointer<Void>>)>(10)
      .asFunction<Pointer<Void> Function(Pointer<Pointer<Void>>)>();
  late final _setGraphOptimizationLevel = _fn<Pointer<Void> Function(Pointer<Void>, Int32)>(23)
      .asFunction<Pointer<Void> Function(Pointer<Void>, int)>();
  late final _setIntraOpNumThreads = _fn<Pointer<Void> Function(Pointer<Void>, Int32)>(24)
      .asFunction<Pointer<Void> Function(Pointer<Void>, int)>();
  late final _sessionGetInputName =
      _fn<Pointer<Void> Function(Pointer<Void>, Size, Pointer<Void>, Pointer<Pointer<Utf8>>)>(36)
          .asFunction<Pointer<Void> Function(Pointer<Void>, int, Pointer<Void>, Pointer<Pointer<Utf8>>)>();
  late final _sessionGetOutputName =
      _fn<Pointer<Void> Function(Pointer<Void>, Size, Pointer<Void>, Pointer<Pointer<Utf8>>)>(37)
          .asFunction<Pointer<Void> Function(Pointer<Void>, int, Pointer<Void>, Pointer<Pointer<Utf8>>)>();
  late final _createTensorWithData =
      _fn<
            Pointer<Void> Function(
              Pointer<Void>,
              Pointer<Void>,
              Size,
              Pointer<Int64>,
              Size,
              Int32,
              Pointer<Pointer<Void>>,
            )
          >(49)
          .asFunction<
            Pointer<Void> Function(Pointer<Void>, Pointer<Void>, int, Pointer<Int64>, int, int, Pointer<Pointer<Void>>)
          >();
  late final _getTensorMutableData = _fn<Pointer<Void> Function(Pointer<Void>, Pointer<Pointer<Void>>)>(51)
      .asFunction<Pointer<Void> Function(Pointer<Void>, Pointer<Pointer<Void>>)>();
  late final _getDimensionsCount = _fn<Pointer<Void> Function(Pointer<Void>, Pointer<Size>)>(61)
      .asFunction<Pointer<Void> Function(Pointer<Void>, Pointer<Size>)>();
  late final _getDimensions = _fn<Pointer<Void> Function(Pointer<Void>, Pointer<Int64>, Size)>(62)
      .asFunction<Pointer<Void> Function(Pointer<Void>, Pointer<Int64>, int)>();
  late final _getTensorTypeAndShape = _fn<Pointer<Void> Function(Pointer<Void>, Pointer<Pointer<Void>>)>(65)
      .asFunction<Pointer<Void> Function(Pointer<Void>, Pointer<Pointer<Void>>)>();
  late final _createCpuMemoryInfo = _fn<Pointer<Void> Function(Int32, Int32, Pointer<Pointer<Void>>)>(69)
      .asFunction<Pointer<Void> Function(int, int, Pointer<Pointer<Void>>)>();
  late final _allocatorFree = _fn<Pointer<Void> Function(Pointer<Void>, Pointer<Void>)>(76)
      .asFunction<Pointer<Void> Function(Pointer<Void>, Pointer<Void>)>();
  late final _getDefaultAllocator = _fn<Pointer<Void> Function(Pointer<Pointer<Void>>)>(78)
      .asFunction<Pointer<Void> Function(Pointer<Pointer<Void>>)>();

  void Function(Pointer<Void>) _release(int index) =>
      _fn<Void Function(Pointer<Void>)>(index).asFunction<void Function(Pointer<Void>)>();
  late final _releaseEnv = _release(92);
  late final _releaseStatus = _release(93);
  late final _releaseMemoryInfo = _release(94);
  late final _releaseSession = _release(95);
  late final _releaseValue = _release(96);
  late final _releaseTensorInfo = _release(99);
  late final _releaseSessionOptions = _release(100);

  /// Throws with the runtime's message if [status] is an error.
  void _check(Pointer<Void> status) {
    if (status == nullptr) return;
    final message = _getErrorMessage(status).toDartString();
    _releaseStatus(status);
    throw OnnxException(message);
  }

  /// Runs [model] once on [input] (float32, shape [shape]) and returns the
  /// first output with its shape.
  ({Float32List data, List<int> shape}) runOnce(Uint8List model, Float32List input, List<int> shape) {
    return using((arena) {
      final out = arena<Pointer<Void>>();

      _check(_createEnv(_warning, 'cscsmartdesk'.toNativeUtf8(allocator: arena), out));
      final env = out.value;
      try {
        _check(_createSessionOptions(out));
        final options = out.value;
        try {
          _check(_setGraphOptimizationLevel(options, _optimizeAll));
          _check(_setIntraOpNumThreads(options, 0)); // 0 = the runtime's choice
          final modelData = arena<Uint8>(model.length)..asTypedList(model.length).setAll(0, model);
          _check(_createSessionFromArray(env, modelData.cast(), model.length, options, out));
        } finally {
          _releaseSessionOptions(options);
        }
        final session = out.value;
        try {
          return _run1(session, input, shape, arena);
        } finally {
          _releaseSession(session);
        }
      } finally {
        _releaseEnv(env);
      }
    });
  }

  ({Float32List data, List<int> shape}) _run1(Pointer<Void> session, Float32List input, List<int> shape, Arena arena) {
    final out = arena<Pointer<Void>>();
    _check(_getDefaultAllocator(out));
    final allocator = out.value;
    final names = arena<Pointer<Utf8>>(2);
    _check(_sessionGetInputName(session, 0, allocator, names));
    _check(_sessionGetOutputName(session, 0, allocator, names + 1));
    try {
      _check(_createCpuMemoryInfo(_arenaAllocator, _memTypeDefault, out));
      final memory = out.value;
      try {
        final data = arena<Float>(input.length)..asTypedList(input.length).setAll(0, input);
        final dims = arena<Int64>(shape.length)..asTypedList(shape.length).setAll(0, shape);
        _check(_createTensorWithData(memory, data.cast(), input.length * 4, dims, shape.length, _float, out));
        final inputValue = out.value;
        final inputs = arena<Pointer<Void>>()..value = inputValue;
        final outputs = arena<Pointer<Void>>()..value = nullptr;
        try {
          _check(_run(session, nullptr, names, inputs, 1, names + 1, 1, outputs));
          final result = outputs.value;
          try {
            _check(_getTensorTypeAndShape(result, out));
            final info = out.value;
            final List<int> outShape;
            try {
              final count = arena<Size>();
              _check(_getDimensionsCount(info, count));
              final outDims = arena<Int64>(count.value);
              _check(_getDimensions(info, outDims, count.value));
              outShape = List.of(outDims.asTypedList(count.value));
            } finally {
              _releaseTensorInfo(info);
            }
            _check(_getTensorMutableData(result, out));
            final length = outShape.fold(1, (a, b) => a * b);
            return (data: Float32List.fromList(out.value.cast<Float>().asTypedList(length)), shape: outShape);
          } finally {
            _releaseValue(result);
          }
        } finally {
          _releaseValue(inputValue);
        }
      } finally {
        _releaseMemoryInfo(memory);
      }
    } finally {
      _check(_allocatorFree(allocator, names[0].cast()));
      _check(_allocatorFree(allocator, names[1].cast()));
    }
  }

  static const _warning = 2; // ORT_LOGGING_LEVEL_WARNING
  static const _optimizeAll = 99; // ORT_ENABLE_ALL
  static const _arenaAllocator = 1; // OrtArenaAllocator
  static const _memTypeDefault = 0; // OrtMemTypeDefault
  static const _float = 1; // ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT
}

final class _OrtApiBase extends Struct {
  external Pointer<NativeFunction<Pointer<Pointer<Void>> Function(Uint32)>> getApi;
  external Pointer<NativeFunction<Pointer<Utf8> Function()>> getVersionString;
}

class OnnxException implements Exception {
  const OnnxException(this.message);
  final String message;
  @override
  String toString() => 'ONNX Runtime: $message';
}
