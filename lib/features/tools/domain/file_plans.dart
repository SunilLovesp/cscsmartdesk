import 'package:path/path.dart' as p;

/// A file in a folder chosen for renaming or organising.
class FileEntry {
  const FileEntry({required this.path, required this.size, required this.modified});
  final String path;
  final int size;
  final DateTime modified;

  String get name => p.basename(path);
  String get base => p.basenameWithoutExtension(path);

  /// Without the dot, as typed (".JPG" stays "JPG").
  String get extension => p.extension(path).replaceFirst('.', '');
}

/// One planned rename or move. [problem] blocks the whole batch.
class PlannedMove {
  const PlannedMove(this.from, this.to, {this.problem});
  final String from;
  final String to;
  final String? problem;

  bool get changes => from != to;
}

// ---------------------------------------------------------------- rename

enum NameCase {
  keep('As is'),
  lower('lower case'),
  upper('UPPER CASE'),
  title('Title Case');

  const NameCase(this.label);
  final String label;
}

enum NumberPosition { none, start, end }

class RenameOptions {
  const RenameOptions({
    this.newName = '',
    this.find = '',
    this.replace = '',
    this.prefix = '',
    this.suffix = '',
    this.numbering = NumberPosition.none,
    this.startAt = 1,
    this.digits = 2,
    this.separator = '_',
    this.nameCase = NameCase.keep,
    this.spacesToUnderscore = false,
    this.removeSpecial = false,
    this.lowerExtension = false,
  });

  /// Replaces the whole name when set (usually with numbering on).
  final String newName;
  final String find;
  final String replace;
  final String prefix;
  final String suffix;
  final NumberPosition numbering;
  final int startAt;
  final int digits;
  final String separator;
  final NameCase nameCase;
  final bool spacesToUnderscore;

  /// Keep only letters, digits, space, - _ . ( ): portals often reject
  /// other characters.
  final bool removeSpecial;
  final bool lowerExtension;
}

final _illegal = RegExp(r'[\\/:*?"<>|\x00-\x1F]');

String _applyCase(String s, NameCase c) => switch (c) {
  NameCase.keep => s,
  NameCase.lower => s.toLowerCase(),
  NameCase.upper => s.toUpperCase(),
  NameCase.title =>
    s
        .toLowerCase()
        .split(RegExp(r'(?<=[\s_\-.])'))
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(),
};

/// The new file name for the [index]th file (0-based) of the batch.
String renamed(FileEntry f, int index, RenameOptions o) {
  var base = o.newName.trim().isNotEmpty ? o.newName.trim() : f.base;
  if (o.find.isNotEmpty) {
    base = base.replaceAll(RegExp(RegExp.escape(o.find), caseSensitive: false), o.replace);
  }
  base = '${o.prefix}$base${o.suffix}';
  if (o.numbering != NumberPosition.none) {
    final n = (o.startAt + index).toString().padLeft(o.digits.clamp(1, 6), '0');
    base = o.numbering == NumberPosition.start ? '$n${o.separator}$base' : '$base${o.separator}$n';
  }
  base = _applyCase(base, o.nameCase);
  if (o.spacesToUnderscore) base = base.replaceAll(RegExp(r'\s+'), '_');
  if (o.removeSpecial) base = base.replaceAll(RegExp(r'[^\p{L}\p{N}\s\-_.()]', unicode: true), '');
  base = base.replaceAll(_illegal, '').trim();
  final ext = o.lowerExtension ? f.extension.toLowerCase() : f.extension;
  return ext.isEmpty ? base : '$base.$ext';
}

/// Plans renaming [files] (in this order) within their folders. Flags empty
/// or too-long names, two files getting the same name, and names already
/// taken by other files in the folder ([existing]: lower-case names of all
/// files there). Names are compared case-insensitively (Windows and macOS
/// treat "A.pdf" and "a.pdf" as the same file).
List<PlannedMove> planRename(List<FileEntry> files, RenameOptions o, Set<String> existing) {
  final moving = {for (final f in files) f.path.toLowerCase()};
  final seen = <String, int>{};
  final plans = <PlannedMove>[];
  for (final (i, f) in files.indexed) {
    final name = renamed(f, i, o);
    final to = p.join(p.dirname(f.path), name);
    final key = to.toLowerCase();
    seen[key] = (seen[key] ?? 0) + 1;
    String? problem;
    if (p.basenameWithoutExtension(name).isEmpty) {
      problem = 'Empty name';
    } else if (name.length > 200) {
      problem = 'Name too long';
    } else if (existing.contains(name.toLowerCase()) && !moving.contains(key) && key != f.path.toLowerCase()) {
      problem = 'Another file already has this name';
    }
    plans.add(PlannedMove(f.path, to, problem: problem));
  }
  return [
    for (final m in plans)
      if (m.problem == null && (seen[m.to.toLowerCase()] ?? 0) > 1)
        PlannedMove(m.from, m.to, problem: 'Two files would get this name')
      else
        m,
  ];
}

// -------------------------------------------------------------- organise

enum OrganiseBy {
  type('File type'),
  month('Month'),
  keyword('Words in the name');

  const OrganiseBy(this.label);
  final String label;
}

const typeFolders = <String, List<String>>{
  'PDFs': ['pdf'],
  'Images': ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'tif', 'tiff', 'heic', 'heif'],
  'Documents': ['doc', 'docx', 'odt', 'rtf', 'txt'],
  'Spreadsheets': ['xls', 'xlsx', 'csv', 'ods'],
  'Presentations': ['ppt', 'pptx', 'odp'],
  'Archives': ['zip', 'rar', '7z', 'tar', 'gz'],
};

/// Starter keyword rules, one per line: `word, word = Folder`.
const defaultKeywordRules = '''aadhaar, aadhar, uid = Aadhaar
pan = PAN
voter, epic = Voter ID
ration = Ration card
photo, img, passport = Photos
sign = Signatures
marksheet, certificate, result = Certificates
bank, passbook, statement = Bank
receipt, invoice, bill = Receipts''';

/// Parses keyword rules; returns (keywords, folder) pairs in order.
List<(List<String>, String)> parseKeywordRules(String text) => [
  for (final line in text.split('\n'))
    if (line.contains('='))
      (
        [
          for (final k in line.split('=').first.split(','))
            if (k.trim().isNotEmpty) k.trim().toLowerCase(),
        ],
        line.split('=').sublist(1).join('=').trim().replaceAll(_illegal, ''),
      ),
].where((r) => r.$1.isNotEmpty && r.$2.isNotEmpty).toList();

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Folder for [f], or null to leave it where it is.
String? folderFor(FileEntry f, OrganiseBy by, {List<(List<String>, String)> rules = const [], bool others = true}) {
  switch (by) {
    case OrganiseBy.type:
      final ext = f.extension.toLowerCase();
      for (final e in typeFolders.entries) {
        if (e.value.contains(ext)) return e.key;
      }
      return others ? 'Other files' : null;
    case OrganiseBy.month:
      final m = f.modified;
      return '${m.year}-${m.month.toString().padLeft(2, '0')} ${_months[m.month - 1]}';
    case OrganiseBy.keyword:
      final name = f.base.toLowerCase();
      for (final (words, folder) in rules) {
        if (words.any((w) => RegExp('(^|[^a-z])${RegExp.escape(w)}', caseSensitive: false).hasMatch(name))) {
          return folder;
        }
      }
      return others ? 'Other files' : null;
  }
}

/// Plans moving files of [folder] into subfolders. Clashing names get
/// " (2)", " (3)"… [taken] holds lower-case paths already present.
List<PlannedMove> planOrganise(
  String folder,
  List<FileEntry> files,
  OrganiseBy by, {
  List<(List<String>, String)> rules = const [],
  bool others = true,
  Set<String> taken = const {},
}) {
  final used = {...taken};
  final out = <PlannedMove>[];
  for (final f in files) {
    final sub = folderFor(f, by, rules: rules, others: others);
    if (sub == null) continue;
    var to = p.join(folder, sub, f.name);
    for (var n = 2; used.contains(to.toLowerCase()); n++) {
      to = p.join(folder, sub, '${f.base} ($n)${f.extension.isEmpty ? '' : '.${f.extension}'}');
    }
    used.add(to.toLowerCase());
    out.add(PlannedMove(f.path, to));
  }
  return out;
}
