import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;

import '../../../core/errors/app_exception.dart';
import '../../../core/navigation/app_sections.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../services/files/file_service.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/empty_state.dart';
import '../../documents/presentation/widgets/file_drop_zone.dart';
import '../../photo_tools/presentation/editor/photo_editor_controller.dart';
import '../../photo_tools/presentation/photo_tools_navigation.dart';
import '../data/file_ops.dart';
import '../data/image_convert.dart';
import '../domain/file_plans.dart';

Future<String?> _pickFolder(String title) async {
  final uri = await FilePicker.pickDirectory(dialogTitle: title);
  return uri?.toFilePath();
}

String _size(int bytes) => FileUtils.formatBytes(bytes);

Widget _sectionLabel(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
  child: Text(text, style: Theme.of(context).textTheme.labelLarge),
);

// ---------------------------------------------------------------- renamer

class FileRenamerTab extends StatefulWidget {
  const FileRenamerTab({super.key});

  @override
  State<FileRenamerTab> createState() => _FileRenamerTabState();
}

class _FileRenamerTabState extends State<FileRenamerTab> {
  String? _folder;
  var _files = <FileEntry>[];
  final _excluded = <String>{};
  var _byDate = false;
  final _newName = TextEditingController();
  final _find = TextEditingController();
  final _replace = TextEditingController();
  final _prefix = TextEditingController();
  final _suffix = TextEditingController();
  final _start = TextEditingController(text: '1');
  var _numbering = NumberPosition.none;
  var _digits = 2;
  var _case = NameCase.keep;
  var _underscores = false;
  var _special = false;
  var _lowerExt = true;
  var _busy = false;
  FileJournal? _last;

  @override
  void dispose() {
    for (final c in [_newName, _find, _replace, _prefix, _suffix, _start]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _open(String folder) async {
    try {
      final files = await listFolder(folder);
      setState(() {
        _folder = folder;
        _files = files;
        _excluded.clear();
        _last = null;
      });
    } on FileSystemException catch (e) {
      showAppMessage('Could not open the folder: ${e.osError?.message ?? e.message}', error: true);
    }
  }

  List<FileEntry> get _ordered {
    final list = [..._files];
    if (_byDate) list.sort((a, b) => a.modified.compareTo(b.modified));
    return list;
  }

  RenameOptions get _options => RenameOptions(
    newName: _newName.text,
    find: _find.text,
    replace: _replace.text,
    prefix: _prefix.text,
    suffix: _suffix.text,
    numbering: _numbering,
    startAt: int.tryParse(_start.text) ?? 1,
    digits: _digits,
    nameCase: _case,
    spacesToUnderscore: _underscores,
    removeSpecial: _special,
    lowerExtension: _lowerExt,
  );

  Future<void> _apply(List<PlannedMove> plan) async {
    setState(() => _busy = true);
    try {
      final j = await applyMoves(plan);
      showAppMessage('Renamed ${j.count} file${j.count == 1 ? '' : 's'}');
      _last = j;
      await _open(_folder!);
      setState(() => _last = j);
    } on AppException catch (e) {
      showAppMessage(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _undo() async {
    final j = _last;
    if (j == null) return;
    setState(() => _busy = true);
    try {
      await undoMoves(j);
      showAppMessage('Put back ${j.count} original name${j.count == 1 ? '' : 's'}');
      await _open(_folder!);
    } on AppException catch (e) {
      showAppMessage(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ordered = _ordered;
    final chosen = [
      for (final f in ordered)
        if (!_excluded.contains(f.path)) f,
    ];
    final plan = planRename(chosen, _options, {for (final f in _files) f.name.toLowerCase()});
    final byPath = {for (final m in plan) m.from: m};
    final changing = plan.where((m) => m.changes).length;
    final problems = plan.where((m) => m.problem != null).length;

    TextField field(TextEditingController c, String label, {String? hint}) => TextField(
      controller: c,
      decoration: InputDecoration(labelText: label, hintText: hint, isDense: true),
      onChanged: (_) => setState(() {}),
    );

    final options = ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        FilledButton.tonalIcon(
          onPressed: () async {
            final f = await _pickFolder('Choose the folder with the files to rename');
            if (f != null) await _open(f);
          },
          icon: const Icon(Icons.folder_open, size: 18),
          label: Text(_folder == null ? 'Choose folder…' : p.basename(_folder!)),
        ),
        _sectionLabel(context, 'New name'),
        field(_newName, 'Replace the whole name with', hint: 'e.g. Ramesh_Documents (leave empty to keep)'),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: field(_find, 'Find')),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: field(_replace, 'Replace with')),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: field(_prefix, 'Add before')),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: field(_suffix, 'Add after')),
          ],
        ),
        _sectionLabel(context, 'Numbering'),
        SegmentedButton<NumberPosition>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: NumberPosition.none, label: Text('None')),
            ButtonSegment(value: NumberPosition.start, label: Text('At start')),
            ButtonSegment(value: NumberPosition.end, label: Text('At end')),
          ],
          selected: {_numbering},
          onSelectionChanged: (s) => setState(() => _numbering = s.first),
        ),
        if (_numbering != NumberPosition.none) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(child: field(_start, 'Start at')),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: DropdownButtonFormField<int>(
                  isExpanded: true,
                  initialValue: _digits,
                  decoration: const InputDecoration(labelText: 'Digits', isDense: true),
                  items: [
                    for (final d in [1, 2, 3, 4])
                      DropdownMenuItem(value: d, child: Text('$d (${'1'.padLeft(d, '0')})')),
                  ],
                  onChanged: (d) => setState(() => _digits = d!),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: _byDate,
            onChanged: (v) => setState(() => _byDate = v),
            title: const Text('Number in date order (oldest first)'),
          ),
        ],
        _sectionLabel(context, 'Clean up'),
        DropdownButtonFormField<NameCase>(
          isExpanded: true,
          initialValue: _case,
          decoration: const InputDecoration(labelText: 'Letters', isDense: true),
          items: [for (final c in NameCase.values) DropdownMenuItem(value: c, child: Text(c.label))],
          onChanged: (c) => setState(() => _case = c!),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: _underscores,
          onChanged: (v) => setState(() => _underscores = v!),
          title: const Text('Spaces → underscores'),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: _special,
          onChanged: (v) => setState(() => _special = v!),
          title: const Text('Remove special characters'),
          subtitle: const Text('Some portals reject names with & # % @ and similar'),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: _lowerExt,
          onChanged: (v) => setState(() => _lowerExt = v!),
          title: const Text('Lower-case extension (.JPG → .jpg)'),
        ),
      ],
    );

    final preview = _folder == null
        ? const EmptyState(
            icon: Icons.drive_file_rename_outline,
            title: 'Choose a folder',
            message:
                'Pick the folder with the files, untick the ones to leave alone, and see the new names before '
                'renaming. You can undo the last rename.',
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${chosen.length} of ${_files.length} files · $changing will change'
                        '${problems > 0 ? ' · $problems to fix' : ''}',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        if (_excluded.isEmpty) {
                          _excluded.addAll(_files.map((f) => f.path));
                        } else {
                          _excluded.clear();
                        }
                      }),
                      child: Text(_excluded.isEmpty ? 'Untick all' : 'Tick all'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: ordered.length,
                  itemBuilder: (context, i) {
                    final f = ordered[i];
                    final m = byPath[f.path];
                    final on = m != null;
                    return CheckboxListTile(
                      dense: true,
                      value: on,
                      onChanged: (v) => setState(() => v! ? _excluded.remove(f.path) : _excluded.add(f.path)),
                      title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: !on
                          ? Text('Not renamed', style: theme.textTheme.bodySmall)
                          : Text(
                              m.problem != null
                                  ? '→ ${p.basename(m.to)}  ·  ${m.problem}'
                                  : (m.changes ? '→ ${p.basename(m.to)}' : 'No change'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: m.problem != null
                                    ? theme.colorScheme.error
                                    : (m.changes ? theme.colorScheme.primary : null),
                                fontWeight: m.changes ? FontWeight.w600 : null,
                              ),
                            ),
                      secondary: Text(_size(f.size), style: theme.textTheme.bodySmall),
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    if (_last != null)
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _undo,
                        icon: const Icon(Icons.undo, size: 18),
                        label: Text('Undo last rename (${_last!.count})'),
                      ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _busy || changing == 0 || problems > 0 ? null : () => _apply(plan),
                      icon: const Icon(Icons.drive_file_rename_outline, size: 18),
                      label: Text('Rename $changing file${changing == 1 ? '' : 's'}'),
                    ),
                  ],
                ),
              ),
            ],
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: 360, child: options),
        const VerticalDivider(width: 1),
        Expanded(
          child: FileDropZone(
            dropId: 'renamer',
            label: 'Drop a folder, or the files to rename',
            onFiles: _dropped,
            child: preview,
          ),
        ),
      ],
    );
  }

  /// A folder opens it; files open their folder with only them ticked.
  Future<void> _dropped(List<String> paths) async {
    final first = paths.first;
    if (FileSystemEntity.isDirectorySync(first)) return _open(first);
    await _open(p.dirname(first));
    final chosen = {for (final x in paths) p.normalize(x)};
    setState(() => _excluded.addAll(_files.map((f) => f.path).where((x) => !chosen.contains(p.normalize(x)))));
  }
}

// -------------------------------------------------------------- organiser

class FolderOrganiserTab extends StatefulWidget {
  const FolderOrganiserTab({super.key});

  @override
  State<FolderOrganiserTab> createState() => _FolderOrganiserTabState();
}

class _FolderOrganiserTabState extends State<FolderOrganiserTab> {
  String? _folder;
  var _files = <FileEntry>[];
  var _taken = <String>{};
  var _by = OrganiseBy.type;
  var _others = true;
  final _rules = TextEditingController(text: defaultKeywordRules);
  var _busy = false;
  FileJournal? _last;

  @override
  void dispose() {
    _rules.dispose();
    super.dispose();
  }

  Future<void> _open(String folder) async {
    try {
      final files = await listFolder(folder);
      // Names already inside existing subfolders, so moves never overwrite.
      final taken = <String>{};
      await for (final e in Directory(folder).list(recursive: true, followLinks: false)) {
        taken.add(e.path.toLowerCase());
      }
      setState(() {
        _folder = folder;
        _files = files;
        _taken = taken;
      });
    } on FileSystemException catch (e) {
      showAppMessage('Could not open the folder: ${e.osError?.message ?? e.message}', error: true);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      await _open(_folder!);
    } on AppException catch (e) {
      showAppMessage(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final folder = _folder;
    final plan = folder == null
        ? const <PlannedMove>[]
        : planOrganise(folder, _files, _by, rules: parseKeywordRules(_rules.text), others: _others, taken: _taken);
    final groups = <String, List<PlannedMove>>{};
    for (final m in plan) {
      groups.putIfAbsent(p.basename(p.dirname(m.to)), () => []).add(m);
    }
    final staying = _files.length - plan.length;

    final options = ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        FilledButton.tonalIcon(
          onPressed: () async {
            final f = await _pickFolder('Choose the folder to organise');
            if (f != null) await _open(f);
          },
          icon: const Icon(Icons.folder_open, size: 18),
          label: Text(folder == null ? 'Choose folder…' : p.basename(folder)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Sorts the files directly in this folder into subfolders, e.g. a cluttered Downloads folder. '
          'Files inside subfolders are not touched. For customer documents inside SmartDesk, use the Document Studio.',
          style: theme.textTheme.bodySmall,
        ),
        _sectionLabel(context, 'Sort by'),
        SegmentedButton<OrganiseBy>(
          showSelectedIcon: false,
          segments: [for (final b in OrganiseBy.values) ButtonSegment(value: b, label: Text(b.label))],
          selected: {_by},
          onSelectionChanged: (s) => setState(() => _by = s.first),
        ),
        if (_by == OrganiseBy.keyword) ...[
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _rules,
            minLines: 6,
            maxLines: 12,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: const InputDecoration(
              labelText: 'Rules: words = folder (one per line)',
              alignLabelWithHint: true,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
        if (_by != OrganiseBy.month)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: _others,
            onChanged: (v) => setState(() => _others = v!),
            title: const Text('Put files that match nothing in "Other files"'),
          ),
        if (_by == OrganiseBy.month) Text('Uses each file\'s last modified date.', style: theme.textTheme.bodySmall),
      ],
    );

    final preview = folder == null
        ? const EmptyState(
            icon: Icons.folder_copy_outlined,
            title: 'Choose a folder',
            message: 'See where each file will go before anything moves. You can undo the last run.',
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
                child: Text(
                  '${plan.length} file${plan.length == 1 ? '' : 's'} into ${groups.length} folder${groups.length == 1 ? '' : 's'}'
                  '${staying > 0 ? ' · $staying stay where they are' : ''}',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: plan.isEmpty
                    ? const Center(child: Text('Nothing to move.'))
                    : ListView(
                        children: [
                          for (final e in (groups.entries.toList()..sort((a, b) => a.key.compareTo(b.key))))
                            ExpansionTile(
                              leading: const Icon(Icons.folder_outlined),
                              title: Text(e.key),
                              subtitle: Text('${e.value.length} file${e.value.length == 1 ? '' : 's'}'),
                              children: [
                                for (final m in e.value)
                                  ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.only(left: 72, right: AppSpacing.lg),
                                    title: Text(p.basename(m.from)),
                                    subtitle: p.basename(m.from) == p.basename(m.to)
                                        ? null
                                        : Text('as ${p.basename(m.to)} (name taken)'),
                                  ),
                              ],
                            ),
                        ],
                      ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    if (_last != null)
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _run(() async {
                                await undoMoves(_last!);
                                showAppMessage('Moved ${_last!.count} files back');
                                _last = null;
                              }),
                        icon: const Icon(Icons.undo, size: 18),
                        label: Text('Undo (${_last!.count})'),
                      ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _busy || plan.isEmpty
                          ? null
                          : () => _run(() async {
                              final j = await applyMoves(plan);
                              _last = j;
                              showAppMessage('Moved ${j.count} files into ${groups.length} folders');
                            }),
                      icon: const Icon(Icons.drive_file_move_outline, size: 18),
                      label: Text('Move ${plan.length} file${plan.length == 1 ? '' : 's'}'),
                    ),
                  ],
                ),
              ),
            ],
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: 360, child: options),
        const VerticalDivider(width: 1),
        Expanded(
          child: FileDropZone(
            dropId: 'organiser',
            label: 'Drop the folder to organise',
            onFiles: (paths) =>
                _open(FileSystemEntity.isDirectorySync(paths.first) ? paths.first : p.dirname(paths.first)),
            child: preview,
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------- image converter

class ImageConverterTab extends ConsumerStatefulWidget {
  const ImageConverterTab({super.key});

  @override
  ConsumerState<ImageConverterTab> createState() => _ImageConverterTabState();
}

class _ImageConverterTabState extends ConsumerState<ImageConverterTab> {
  final _paths = <String>[];
  var _format = ConvertFormat.jpg;
  var _quality = 90.0;
  int? _maxSide;
  int? _dpi;
  var _busy = false;
  var _done = 0;
  final _results = <String, String>{};

  void _add(List<String> paths) {
    final ok = [
      for (final x in paths)
        if (convertibleExtensions.contains(p.extension(x).replaceFirst('.', '').toLowerCase()) && !_paths.contains(x))
          x,
    ];
    if (ok.length < paths.length) showAppMessage('Some files were skipped: only JPG, PNG, WebP, BMP, GIF and TIFF');
    setState(() => _paths.addAll(ok));
  }

  Future<void> _convert() async {
    setState(() {
      _busy = true;
      _done = 0;
      _results.clear();
    });
    final out = <(String, Uint8List)>[];
    for (final path in _paths) {
      try {
        final bytes = await File(path).readAsBytes();
        final r = await convertImage(
          ConvertRequest(bytes: bytes, format: _format, quality: _quality.round(), maxSide: _maxSide, dpi: _dpi),
        );
        out.add(('${p.basenameWithoutExtension(path)}.${_format.extension}', r.bytes));
        _results[path] = '${_size(bytes.length)} → ${_size(r.bytes.length)} · ${r.width}×${r.height}';
      } on AppException catch (e) {
        _results[path] = e.message;
      } on FileSystemException catch (e) {
        _results[path] = 'Could not read: ${e.osError?.message ?? e.message}';
      }
      if (mounted) setState(() => _done++);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (out.isEmpty) return showAppMessage('Nothing could be converted', error: true);
    final dir = await ref
        .read(fileServiceProvider)
        .saveAllToFolder(out, title: 'Choose where to save the converted images');
    if (dir != null) showAppMessage('Saved ${out.length} image${out.length == 1 ? '' : 's'} in ${p.basename(dir)}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final options = ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        FilledButton.tonalIcon(
          onPressed: () async {
            final files = await FilePicker.pickFiles(
              dialogTitle: 'Choose images to convert',
              type: FileType.custom,
              allowedExtensions: convertibleExtensions,
            );
            _add([for (final f in files) ?f.path]);
          },
          icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
          label: const Text('Add images…'),
        ),
        _sectionLabel(context, 'Convert to'),
        SegmentedButton<ConvertFormat>(
          showSelectedIcon: false,
          segments: [for (final f in ConvertFormat.values) ButtonSegment(value: f, label: Text(f.label))],
          selected: {_format},
          onSelectionChanged: (s) => setState(() => _format = s.first),
        ),
        if (_format == ConvertFormat.jpg) ...[
          _sectionLabel(context, 'JPG quality: ${_quality.round()}'),
          Slider(min: 40, max: 100, divisions: 12, value: _quality, onChanged: (v) => setState(() => _quality = v)),
          Text(
            'Lower quality = smaller file. For an exact KB limit use Photo & Signature Resizer.',
            style: theme.textTheme.bodySmall,
          ),
        ],
        _sectionLabel(context, 'Size'),
        DropdownButtonFormField<int?>(
          isExpanded: true,
          initialValue: _maxSide,
          decoration: const InputDecoration(labelText: 'Longest side', isDense: true),
          items: [
            const DropdownMenuItem(value: null, child: Text('Keep the original size')),
            for (final s in [600, 1000, 1600, 2400]) DropdownMenuItem(value: s, child: Text('At most $s pixels')),
          ],
          onChanged: (v) => setState(() => _maxSide = v),
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<int?>(
          isExpanded: true,
          initialValue: _dpi,
          decoration: const InputDecoration(labelText: 'DPI written in the file', isDense: true),
          items: [
            const DropdownMenuItem(value: null, child: Text('Leave unset')),
            for (final d in [72, 150, 200, 300]) DropdownMenuItem(value: d, child: Text('$d DPI')),
          ],
          onChanged: _format == ConvertFormat.jpg || _format == ConvertFormat.png
              ? (v) => setState(() => _dpi = v)
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Transparent areas become white in JPG and BMP. WebP can be read but not written; HEIC (iPhone) photos are '
          'not supported: export them as JPG on the phone.',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );

    final list = FileDropZone(
      dropId: 'image-converter',
      label: 'Drop images to convert',
      onFiles: _add,
      child: _paths.isEmpty
          ? const EmptyState(
              icon: Icons.transform,
              title: 'Add or drop images',
              message: 'Convert between JPG, PNG, BMP and TIFF, optionally resizing. The originals are not changed.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _busy
                              ? 'Converting $_done of ${_paths.length}…'
                              : '${_paths.length} image${_paths.length == 1 ? '' : 's'}',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _paths.clear();
                                _results.clear();
                              }),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ),
                if (_busy) LinearProgressIndicator(value: _paths.isEmpty ? null : _done / _paths.length),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    children: [
                      for (final path in _paths)
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.image_outlined),
                          title: Text(p.basename(path)),
                          subtitle: _results[path] == null ? null : Text(_results[path]!),
                          trailing: IconButton(
                            tooltip: 'Remove',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: _busy ? null : () => setState(() => _paths.remove(path)),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _convert,
                      icon: const Icon(Icons.transform, size: 18),
                      label: Text('Convert to ${_format.label} and save…'),
                    ),
                  ),
                ),
              ],
            ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: 360, child: options),
        const VerticalDivider(width: 1),
        Expanded(child: list),
      ],
    );
  }
}

// ----------------------------------------------------------- photo editor

/// The photo editor lives in Photo & Signature Resizer; this opens it.
class PhotoEditorLinkTab extends ConsumerWidget {
  const PhotoEditorLinkTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void openEditor() {
      ref.read(photoToolsTabProvider.notifier).show(PhotoToolsTab.editor);
      context.go(AppSections.photoResizer.path);
    }

    Future<void> edit(String path) async {
      openEditor();
      await ref.read(photoEditorProvider.notifier).loadPath(path);
    }

    return FileDropZone(
      dropId: 'office-photo-editor',
      label: 'Drop a photo to edit it',
      onFiles: (paths) {
        final img = paths.where(FileUtils.isImage).firstOrNull;
        img == null ? showAppMessage('Drop a photo (JPG, PNG…)', error: true) : edit(img);
      },
      child: EmptyState(
        icon: Icons.tune,
        title: 'Photo editor',
        message:
            'Crop, rotate, straighten, adjust brightness and contrast, replace the background, and save to an exact '
            'size in KB for portals. Edited photos can go straight to Target KB, Batch resize and Photo sheets.',
        action: Wrap(
          spacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () async {
                final files = await FilePicker.pickFiles(
                  dialogTitle: 'Choose a photo to edit',
                  type: FileType.custom,
                  allowedExtensions: convertibleExtensions,
                );
                final path = files.isEmpty ? null : files.first.path;
                if (path == null) return;
                openEditor();
                await ref.read(photoEditorProvider.notifier).loadPath(path);
              },
              icon: const Icon(Icons.photo_outlined, size: 18),
              label: const Text('Open a photo…'),
            ),
            OutlinedButton(onPressed: openEditor, child: const Text('Go to the photo editor')),
          ],
        ),
      ),
    );
  }
}
