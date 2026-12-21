// Amounts in words, Indian system (thousand, lakh, crore), as written on
// cheques, receipts and forms.

const _ones = [
  '',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];
const _tens = ['', '', 'twenty', 'thirty', 'forty', 'fifty', 'sixty', 'seventy', 'eighty', 'ninety'];

String _below100(int n) => n < 20 ? _ones[n] : '${_tens[n ~/ 10]}${n % 10 == 0 ? '' : '-${_ones[n % 10]}'}';

String _below1000(int n) {
  final h = n ~/ 100, r = n % 100;
  return [if (h > 0) '${_ones[h]} hundred', if (r > 0) _below100(r)].join(' ');
}

/// 1234567 → "twelve lakh thirty-four thousand five hundred sixty-seven".
String indianWords(int n) {
  if (n == 0) return 'zero';
  if (n < 0) return 'minus ${indianWords(-n)}';
  final parts = <String>[];
  final crore = n ~/ 10000000;
  n %= 10000000;
  if (crore > 0) parts.add('${indianWords(crore)} crore');
  final lakh = n ~/ 100000;
  n %= 100000;
  if (lakh > 0) parts.add('${_below100(lakh)} lakh');
  final thousand = n ~/ 1000;
  n %= 1000;
  if (thousand > 0) parts.add('${_below100(thousand)} thousand');
  if (n > 0) parts.add(_below1000(n));
  return parts.join(' ');
}

/// "Rupees one thousand two hundred fifty and fifty paise only".
String rupeesInWords(int paise) {
  final negative = paise < 0;
  final abs = paise.abs();
  final r = abs ~/ 100, p = abs % 100;
  final text = ['Rupees ${indianWords(r)}', if (p > 0) 'and ${_below100(p)} paise', 'only'].join(' ');
  return negative ? 'Minus ${text[0].toLowerCase()}${text.substring(1)}' : text;
}
