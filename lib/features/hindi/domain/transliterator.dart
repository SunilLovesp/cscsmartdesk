import 'hindi_dictionary.dart';

// English-letters-to-Hindi (Devanagari) transliteration, offline.
//
// How a word is spelt is ambiguous in Roman letters ("ram" may be रम or राम,
// "t" may be त or ट), so the engine returns ranked candidates:
//   1. the operator's own earlier choice for this word,
//   2. a built-in dictionary of common words (names, forms, addresses),
//   3. a phonetic spelling from rules,
//   4. variations of it (long/short vowels, retroflex consonants, joined or
//      separate consonants).

enum _Kind { vowel, consonant, junction, nasal }

class _Tok {
  _Tok(this.key, {this.forms = const [], this.indep = const [], this.matra = const []}) : vowel = forms.isEmpty;
  final String key;
  final bool vowel;

  /// Consonant glyphs, default first.
  final List<String> forms;

  /// Vowel as a letter (word start, after another vowel), default first.
  final List<String> indep;

  /// Vowel sign after a consonant, default first ('' = the inherent a).
  final List<String> matra;
}

const _consonants = <String, List<String>>{
  'ksh': ['क्ष'],
  'chh': ['छ'],
  'ch': ['च', 'छ'],
  'kh': ['ख'],
  'gh': ['घ'],
  'jh': ['झ'],
  'th': ['थ', 'ठ'],
  'dh': ['ध', 'ढ', 'ढ़'],
  'ph': ['फ'],
  'bh': ['भ'],
  'sh': ['श', 'ष'],
  'gy': ['ग्य', 'ज्ञ'],
  'k': ['क'],
  'g': ['ग'],
  'c': ['क', 'च'],
  'j': ['ज'],
  't': ['त', 'ट'],
  'd': ['द', 'ड', 'ड़'],
  'n': ['न', 'ण'],
  'p': ['प'],
  'f': ['फ़', 'फ'],
  'b': ['ब'],
  'm': ['म'],
  'y': ['य'],
  'r': ['र'],
  'l': ['ल'],
  'v': ['व'],
  'w': ['व'],
  's': ['स'],
  'h': ['ह'],
  'z': ['ज़', 'ज'],
  'q': ['क़', 'क'],
  'x': ['क्स'],
};

/// Capital letters for retroflex sounds, used when a word has a capital
/// after its first letter: "baDa" → बडा, "beTa" → बेटा, "laRkI" → लड़की.
const _caseConsonants = <String, List<String>>{
  'Th': ['ठ'],
  'Dh': ['ढ'],
  'Sh': ['ष'],
  'Rh': ['ढ़'],
  'T': ['ट'],
  'D': ['ड'],
  'N': ['ण'],
  'R': ['ड़'],
};

const _vowels = <String, (List<String>, List<String>)>{
  'aa': (['आ'], ['ा']),
  'ai': (['ऐ'], ['ै']),
  'au': (['औ'], ['ौ']),
  'ou': (['औ'], ['ौ']),
  'ee': (['ई'], ['ी']),
  'ii': (['ई'], ['ी']),
  'oo': (['ऊ'], ['ू']),
  'uu': (['ऊ'], ['ू']),
  'a': (['अ', 'आ'], ['', 'ा']),
  'i': (['इ', 'ई'], ['ि', 'ी']),
  'u': (['उ', 'ऊ'], ['ु', 'ू']),
  'e': (['ए', 'ऐ'], ['े', 'ै']),
  'o': (['ओ', 'औ', 'ऑ'], ['ो', 'ौ', 'ॉ']),
};

const _caseVowels = <String, (List<String>, List<String>)>{
  'A': (['आ'], ['ा']),
  'I': (['ई'], ['ी']),
  'U': (['ऊ'], ['ू']),
};

/// Splits a word into sound units, longest match first. In case-sensitive
/// mode the capital-letter retroflex units are tried first.
List<_Tok>? _tokenize(String word, {required bool caseSensitive}) {
  final out = <_Tok>[];
  var i = 0;
  while (i < word.length) {
    _Tok? hit;
    for (final len in const [3, 2, 1]) {
      if (i + len > word.length) continue;
      final part = word.substring(i, i + len);
      var c = caseSensitive ? _caseConsonants[part] : null;
      var v = caseSensitive ? _caseVowels[part] : null;
      if (c == null && v == null) {
        c = _consonants[part.toLowerCase()];
        v = _vowels[part.toLowerCase()];
      }
      if (c != null) hit = _Tok(part.toLowerCase(), forms: c);
      if (v != null) hit = _Tok(part.toLowerCase(), indep: v.$1, matra: v.$2);
      if (hit != null) {
        i += len;
        break;
      }
    }
    if (hit == null) return null; // not a plain Latin word
    out.add(hit);
  }
  return out;
}

/// Keys that start with these sounds take an anusvara (ं) after n.
bool _nasalBefore(String nasal, String next) {
  final n = next.toLowerCase();
  if (nasal == 'm') return n == 'p' || n == 'ph' || n == 'b' || n == 'bh';
  return !const {'y', 'r', 'l', 'v', 'w', 'h', 'n', 'm'}.contains(n);
}

/// Whether two consonants typed together are usually written joined
/// (प्र, क्य, स्त, क्त, र्म…) rather than with a silent a between them
/// (करना, रहना, समझना).
bool _joins(String a, String b) {
  final x = a.toLowerCase(), y = b.toLowerCase();
  if (x == y) return true;
  if (y == 'r' || y == 'y') return true;
  if ((y == 'v' || y == 'w') && const {'d', 't', 's', 'sh', 'dh', 'j', 'k'}.contains(x)) return true;
  if (x == 's' || x == 'sh' || x == 'ksh') return true;
  if (y == '${x}h') return true; // t+th, d+dh, ch+chh…
  if (x == 'ch' && y == 'chh') return true;
  if (x == 'r' &&
      const {'m', 'v', 'w', 'sh', 't', 'th', 'd', 'dh', 'g', 'k', 'ch', 'j', 'p', 'b', 'bh', 'y'}.contains(y)) {
    return true;
  }
  return const {'kt', 'pt', 'tm', 'dm', 'gn', 'tn', 'nm', 'hm', 'lp', 'ks'}.contains('$x$y');
}

class _Slot {
  _Slot(this.options, this.kind, this.pos);
  final List<String> options;
  final _Kind kind;
  final int pos;
}

/// Rule-based spelling: one slot per sound, each with options (default first).
List<_Slot>? _slots(String word) {
  final upperInside = word.length > 1 && word.substring(1).contains(RegExp('[A-Z]'));
  final allUpper = word == word.toUpperCase();
  final toks = _tokenize(word, caseSensitive: upperInside && !allUpper);
  if (toks == null || toks.isEmpty) return null;
  final slots = <_Slot>[];
  final last = toks.length - 1;
  for (var i = 0; i < toks.length; i++) {
    final t = toks[i];
    if (t.vowel) {
      final afterConsonant = i > 0 && !toks[i - 1].vowel;
      if (!afterConsonant) {
        slots.add(_Slot(t.indep, _Kind.vowel, i));
        continue;
      }
      var m = t.matra;
      if (i == last) {
        // Typed final vowels are usually long in Hindi: "mata" माता,
        // "pani" पानी (a final consonant already reads with no vowel).
        if (t.key == 'a') m = const ['ा', ''];
        if (t.key == 'i') m = const ['ी', 'ि'];
      }
      slots.add(_Slot(m, _Kind.vowel, i));
      continue;
    }
    final next = i < last ? toks[i + 1] : null;
    final prevVowel = i > 0 && toks[i - 1].vowel;
    final key = t.key.toLowerCase();
    if ((key == 'n' || key == 'm') && prevVowel && next != null && !next.vowel && _nasalBefore(key, next.key)) {
      final base = key == 'n' ? 'न' : 'म';
      slots.add(_Slot(['ं', '$base्', base], _Kind.nasal, i));
      continue;
    }
    slots.add(_Slot(t.forms, _Kind.consonant, i));
    if (next != null && !next.vowel) {
      final joined = i + 1 == last || _joins(t.key, next.key);
      slots.add(_Slot(joined ? ['्', ''] : ['', '्'], _Kind.junction, i));
    }
  }
  return slots;
}

int _priority(_Kind k) => switch (k) {
  _Kind.vowel => 0,
  _Kind.nasal => 1,
  _Kind.junction => 2,
  _Kind.consonant => 3,
};

const _devanagariDigits = ['०', '१', '२', '३', '४', '५', '६', '७', '८', '९'];

/// 0–9 → ०–९.
String toHindiDigits(String s) => s.replaceAllMapped(RegExp('[0-9]'), (m) => _devanagariDigits[int.parse(m[0]!)]);

final _latinWord = RegExp(r'[A-Za-z]+');

/// True for text that is only Latin letters (a word to transliterate).
bool isLatinWord(String s) => s.isNotEmpty && _latinWord.matchAsPrefix(s)?.end == s.length;

class Transliterator {
  const Transliterator({this.dictionary = hindiDictionary});
  final Map<String, String> dictionary;

  /// Ranked Hindi spellings for [latin], at most [max]. Empty if [latin] is
  /// not a plain Latin word.
  List<String> candidates(String latin, {Map<String, String> learned = const {}, int max = 8}) {
    if (!isLatinWord(latin)) return const [];
    final key = latin.toLowerCase();
    final out = <String>[];
    void add(String? s) {
      if (s != null && s.isNotEmpty && !out.contains(s)) out.add(s);
    }

    add(learned[key]);
    add(dictionary[key]);
    final slots = _slots(latin);
    if (slots != null) {
      final primary = [for (final s in slots) s.options.first];
      add(primary.join());
      final variants = <(int, int, String)>[];
      for (final (i, s) in slots.indexed) {
        for (final o in s.options.skip(1)) {
          final v = [...primary]..[i] = o;
          // Rank: vowels first, then nasal/junction, then consonants; later
          // sounds first (word endings are the most ambiguous).
          variants.add((_priority(s.kind), -s.pos, v.join()));
        }
      }
      variants.sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
      for (final v in variants) {
        add(v.$3);
      }
    }
    return out.length > max ? out.sublist(0, max) : out;
  }

  String best(String latin, {Map<String, String> learned = const {}}) {
    final c = candidates(latin, learned: learned, max: 1);
    return c.isEmpty ? latin : c.first;
  }

  /// Converts every Latin word in [text], leaving everything else as is.
  String convertText(String text, {Map<String, String> learned = const {}, bool hindiDigits = false}) {
    final words = text.replaceAllMapped(_latinWord, (m) => best(m[0]!, learned: learned));
    return hindiDigits ? toHindiDigits(words) : words;
  }
}
