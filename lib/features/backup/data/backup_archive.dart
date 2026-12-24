import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../../core/errors/app_exception.dart';

// SmartDesk backup file (.sdbackup):
//
//   "SDBK" | u8 format | u32 header length | header JSON (no customer data:
//   format, created at, key-derivation settings)
//   then frames: u32 length | 12-byte nonce | AES-256-GCM ciphertext + tag
//
// The key comes from the backup password (PBKDF2-HMAC-SHA256, random salt).
// Each frame's associated data is its index, so frames cannot be dropped,
// reordered or swapped between files undetected. Frame 0 is the manifest
// (what is inside, plus the keys needed to read the data); then the files in
// 1 MiB chunks; the last frame states the frame count, so a cut-off file is
// detected.

const backupExtension = 'sdbackup';
const _magic = [0x53, 0x44, 0x42, 0x4B]; // SDBK
const _format = 1;
const _chunk = 1 << 20;
const kdfIterations = 210000;

enum _Frame { manifest, chunk, end }

class BackupError extends AppException {
  const BackupError(super.message);
}

class WrongBackupPassword extends BackupError {
  const WrongBackupPassword() : super('Wrong password, or the file was changed.');
}

/// One file in a backup: its path inside the backup and its size.
@immutable
class BackupFile {
  const BackupFile(this.path, this.size);
  final String path;
  final int size;
  Map<String, Object> toJson() => {'path': path, 'size': size};
  static BackupFile fromJson(Map<String, dynamic> j) => BackupFile(j['path'] as String, j['size'] as int);
}

/// What a backup holds. [secrets] are the keys that unlock the data; they
/// only ever exist inside the encrypted part.
@immutable
class BackupManifest {
  const BackupManifest({
    required this.createdAt,
    required this.appVersion,
    required this.schemaVersion,
    required this.counts,
    required this.files,
    this.secrets = const {},
    this.settingsJson,
    this.automatic = false,
  });

  final DateTime createdAt;
  final String appVersion;
  final int schemaVersion;

  /// Record counts for the preview (customers, bills, documents…).
  final Map<String, int> counts;
  final List<BackupFile> files;
  final Map<String, String> secrets;
  final String? settingsJson;
  final bool automatic;

  int get totalBytes => files.fold(0, (s, f) => s + f.size);

  Map<String, Object?> toJson() => {
    'createdAt': createdAt.toUtc().toIso8601String(),
    'appVersion': appVersion,
    'schemaVersion': schemaVersion,
    'counts': counts,
    'files': [for (final f in files) f.toJson()],
    'secrets': secrets,
    'settings': settingsJson,
    'automatic': automatic,
  };

  static BackupManifest fromJson(Map<String, dynamic> j) => BackupManifest(
    createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
    appVersion: j['appVersion'] as String,
    schemaVersion: j['schemaVersion'] as int,
    counts: (j['counts'] as Map).map((k, v) => MapEntry(k as String, v as int)),
    files: [for (final f in j['files'] as List) BackupFile.fromJson(f as Map<String, dynamic>)],
    secrets: (j['secrets'] as Map).map((k, v) => MapEntry(k as String, v as String)),
    settingsJson: j['settings'] as String?,
    automatic: j['automatic'] as bool? ?? false,
  );
}

/// The unencrypted header.
@immutable
class BackupHeader {
  const BackupHeader({required this.createdAt, required this.salt, required this.iterations});
  final DateTime createdAt;
  final List<int> salt;
  final int iterations;
}

final _aes = AesGcm.with256bits();

Future<SecretKey> _deriveKey(String password, List<int> salt, int iterations) => compute(
  (args) => Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: args.$3,
    bits: 256,
  ).deriveKey(secretKey: SecretKey(utf8.encode(args.$1)), nonce: args.$2),
  (password, salt, iterations),
);

List<int> _aad(int index) => [..._magic, (index >> 24) & 0xFF, (index >> 16) & 0xFF, (index >> 8) & 0xFF, index & 0xFF];

Uint8List _u32(int v) => Uint8List(4)..buffer.asByteData().setUint32(0, v);

/// Minimum length and a little variety: the password is the only thing
/// standing between a copied backup file and the customer data in it.
String? backupPasswordProblem(String password) {
  if (password.length < 8) return 'Use at least 8 characters.';
  if (RegExp(r'^\d+$').hasMatch(password)) return 'Use letters as well as numbers.';
  return null;
}

/// Writes a backup to [out]: [manifest] first, then each of [sources]
/// (paths inside the backup → files on disk, in the manifest's order).
/// Writes to a temporary name and renames at the end, so a failed backup
/// never leaves a half-written file under the final name.
Future<int> writeBackup({
  required File out,
  required String password,
  required BackupManifest manifest,
  required Map<String, File> sources,
  void Function(int done, int total)? onProgress,
}) async {
  final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));
  final key = await _deriveKey(password, salt, kdfIterations);
  final header = utf8.encode(
    jsonEncode({
      'format': _format,
      'app': 'CSC SmartDesk',
      'createdAt': manifest.createdAt.toUtc().toIso8601String(),
      'kdf': 'pbkdf2-hmac-sha256',
      'iterations': kdfIterations,
      'salt': base64Encode(salt),
      'cipher': 'aes-256-gcm',
    }),
  );
  final tmp = File('${out.path}.part');
  final sink = tmp.openWrite();
  var index = 0;
  Future<void> frame(_Frame type, List<int> payload, {List<int> prefix = const []}) async {
    final clear = Uint8List(1 + prefix.length + payload.length)
      ..[0] = type.index
      ..setRange(1, 1 + prefix.length, prefix)
      ..setRange(1 + prefix.length, 1 + prefix.length + payload.length, payload);
    final box = await _aes.encrypt(clear, secretKey: key, aad: _aad(index++));
    sink
      ..add(_u32(box.nonce.length + box.cipherText.length + box.mac.bytes.length))
      ..add(box.nonce)
      ..add(box.cipherText)
      ..add(box.mac.bytes);
  }

  try {
    sink
      ..add(_magic)
      ..add([_format])
      ..add(_u32(header.length))
      ..add(header);
    await frame(_Frame.manifest, utf8.encode(jsonEncode(manifest.toJson())));
    final total = manifest.totalBytes;
    var done = 0;
    for (final (i, f) in manifest.files.indexed) {
      final source = sources[f.path];
      if (source == null) throw BackupError('Missing file for ${f.path}');
      final raf = await source.open();
      try {
        var left = f.size;
        do {
          final bytes = await raf.read(min(_chunk, left));
          if (bytes.length != min(_chunk, left)) throw BackupError('${p.basename(source.path)} changed during backup');
          left -= bytes.length;
          await frame(_Frame.chunk, bytes, prefix: _u32(i));
          done += bytes.length;
          onProgress?.call(done, total);
        } while (left > 0);
      } finally {
        await raf.close();
      }
    }
    await frame(_Frame.end, _u32(index + 1));
    await sink.flush();
    await sink.close();
    if (await out.exists()) await out.delete();
    await tmp.rename(out.path);
    return await out.length();
  } catch (_) {
    await sink.close().catchError((_) {});
    if (await tmp.exists()) await tmp.delete();
    rethrow;
  }
}

/// Reads the plain header; throws [BackupError] for files that are not
/// SmartDesk backups.
Future<(BackupHeader, int)> readBackupHeader(File file) async {
  final raf = await file.open();
  try {
    final head = await raf.read(9);
    if (head.length < 9 || !listEquals(head.sublist(0, 4), _magic)) {
      throw const BackupError('This is not a SmartDesk backup file.');
    }
    if (head[4] != _format) throw const BackupError('This backup was made by a newer SmartDesk. Update first.');
    final len = ByteData.sublistView(head, 5, 9).getUint32(0);
    if (len > 64 * 1024) throw const BackupError('The backup file is damaged.');
    final json = jsonDecode(utf8.decode(await raf.read(len))) as Map<String, dynamic>;
    return (
      BackupHeader(
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
        salt: base64Decode(json['salt'] as String),
        iterations: json['iterations'] as int,
      ),
      9 + len,
    );
  } on FormatException {
    throw const BackupError('The backup file is damaged.');
  } finally {
    await raf.close();
  }
}

/// An opened (password-checked) backup.
class OpenedBackup {
  OpenedBackup._(this.file, this.manifest, this._key, this._firstFrameEnd);
  final File file;
  final BackupManifest manifest;
  final SecretKey _key;
  final int _firstFrameEnd;

  /// Checks the password by decrypting the manifest.
  static Future<OpenedBackup> open(File file, String password) async {
    final (header, offset) = await readBackupHeader(file);
    final key = await _deriveKey(password, header.salt, header.iterations);
    final raf = await file.open();
    try {
      await raf.setPosition(offset);
      final (type, payload) = await _readFrame(raf, key, 0);
      if (type != _Frame.manifest) throw const BackupError('The backup file is damaged.');
      final manifest = BackupManifest.fromJson(jsonDecode(utf8.decode(payload)) as Map<String, dynamic>);
      return OpenedBackup._(file, manifest, key, await raf.position());
    } finally {
      await raf.close();
    }
  }

  /// Writes every file into [dir] (paths as in the manifest), checking each
  /// frame and that nothing is missing at the end.
  Future<void> extractTo(Directory dir, {void Function(int done, int total)? onProgress}) async {
    final raf = await file.open();
    final sinks = <int, IOSink>{};
    final written = <int, int>{};
    try {
      await raf.setPosition(_firstFrameEnd);
      var index = 1;
      var done = 0;
      while (true) {
        final (type, payload) = await _readFrame(raf, _key, index);
        if (type == _Frame.end) {
          if (ByteData.sublistView(Uint8List.fromList(payload)).getUint32(0) != index + 1) {
            throw const BackupError('The backup file is incomplete.');
          }
          break;
        }
        final fileIndex = ByteData.sublistView(Uint8List.fromList(payload), 0, 4).getUint32(0);
        if (fileIndex >= manifest.files.length) throw const BackupError('The backup file is damaged.');
        final f = manifest.files[fileIndex];
        final target = File(p.joinAll([dir.path, ...p.posix.split(_safe(f.path))]));
        final sink = sinks.putIfAbsent(fileIndex, () {
          target.parent.createSync(recursive: true);
          return target.openWrite();
        });
        sink.add(payload.sublist(4));
        written[fileIndex] = (written[fileIndex] ?? 0) + payload.length - 4;
        done += payload.length - 4;
        onProgress?.call(done, manifest.totalBytes);
        index++;
      }
      for (final (i, f) in manifest.files.indexed) {
        if ((written[i] ?? 0) != f.size) throw BackupError('${f.path} is incomplete in the backup.');
      }
    } finally {
      for (final s in sinks.values) {
        await s.close();
      }
      await raf.close();
    }
  }

  /// Paths stay inside the target folder.
  static String _safe(String path) {
    final norm = p.posix.normalize(path);
    if (p.posix.isAbsolute(norm) || norm.startsWith('..') || norm.contains('\\')) {
      throw const BackupError('The backup file is damaged.');
    }
    return norm;
  }

  static Future<(_Frame, List<int>)> _readFrame(RandomAccessFile raf, SecretKey key, int index) async {
    final lenBytes = await raf.read(4);
    if (lenBytes.length < 4) throw const BackupError('The backup file is incomplete.');
    final len = ByteData.sublistView(lenBytes).getUint32(0);
    if (len < 12 + 16 + 1 || len > _chunk + 64) throw const BackupError('The backup file is damaged.');
    final data = await raf.read(len);
    if (data.length != len) throw const BackupError('The backup file is incomplete.');
    final box = SecretBox(data.sublist(12, len - 16), nonce: data.sublist(0, 12), mac: Mac(data.sublist(len - 16)));
    final List<int> clear;
    try {
      clear = await _aes.decrypt(box, secretKey: key, aad: _aad(index));
    } on SecretBoxAuthenticationError {
      if (index == 0) throw const WrongBackupPassword();
      throw const BackupError('The backup file is damaged or was changed.');
    }
    if (clear.isEmpty || clear[0] >= _Frame.values.length) throw const BackupError('The backup file is damaged.');
    return (_Frame.values[clear[0]], clear.sublist(1));
  }
}
