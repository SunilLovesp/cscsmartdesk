import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/file_plans.dart';

/// Files directly inside [folder] (no subfolders, no hidden files).
Future<List<FileEntry>> listFolder(String folder) async {
  final out = <FileEntry>[];
  await for (final e in Directory(folder).list(followLinks: false)) {
    if (e is! File) continue;
    final name = p.basename(e.path);
    if (name.startsWith('.') || name.toLowerCase() == 'desktop.ini' || name.toLowerCase() == 'thumbs.db') continue;
    final stat = await e.stat();
    out.add(FileEntry(path: e.path, size: stat.size, modified: stat.modified));
  }
  out.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return out;
}

/// What was done, to undo it: (moved to, came from), and folders created.
class FileJournal {
  const FileJournal(this.moves, this.createdFolders);
  final List<(String, String)> moves;
  final List<String> createdFolders;
  int get count => moves.length;
}

/// Renames or moves files as planned. Renames go through temporary names
/// first, so swaps (a→b, b→a) and case-only changes work. Stops at the
/// first failure after putting back what was already done.
Future<FileJournal> applyMoves(List<PlannedMove> plan) async {
  final todo = [
    for (final m in plan)
      if (m.changes) m,
  ];
  if (todo.any((m) => m.problem != null)) throw const AppException('Fix the marked names first.');
  final tag = const Uuid().v4().substring(0, 8);
  final staged = <(String temp, PlannedMove move)>[];
  final created = <String>[];
  final done = <(String, String)>[];
  try {
    for (final m in todo) {
      final temp = p.join(p.dirname(m.from), '.smartdesk-$tag-${staged.length}');
      await File(m.from).rename(temp);
      staged.add((temp, m));
    }
    for (final (temp, m) in staged) {
      final dir = Directory(p.dirname(m.to));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
        created.add(dir.path);
      }
      if (await File(m.to).exists()) throw AppException('${p.basename(m.to)} already exists');
      await File(temp).rename(m.to);
      done.add((m.to, m.from));
    }
    return FileJournal(done, created);
  } on FileSystemException catch (e) {
    await _rollback(staged, done, created);
    throw AppException('Could not rename ${p.basename(e.path ?? '')}: ${e.osError?.message ?? e.message}', cause: e);
  } on AppException {
    await _rollback(staged, done, created);
    rethrow;
  }
}

Future<void> _rollback(List<(String, PlannedMove)> staged, List<(String, String)> done, List<String> created) async {
  for (final (temp, m) in staged) {
    try {
      final finished = done.any((d) => d.$2 == m.from);
      await File(finished ? m.to : temp).rename(m.from);
    } on FileSystemException {
      // Leave it; the operator is told the batch failed.
    }
  }
  for (final d in created.reversed) {
    try {
      await Directory(d).delete();
    } on FileSystemException {
      // Not empty: keep it.
    }
  }
}

/// Puts files back where they were and removes folders it created, if empty.
Future<void> undoMoves(FileJournal j) async {
  await applyMoves([for (final (now, before) in j.moves.reversed) PlannedMove(now, before)]);
  for (final d in j.createdFolders.reversed) {
    try {
      if (await Directory(d).list().isEmpty) await Directory(d).delete();
    } on FileSystemException {
      // Keep folders that are in use or not empty.
    }
  }
}
