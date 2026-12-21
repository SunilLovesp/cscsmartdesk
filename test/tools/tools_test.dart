import 'dart:io';
import 'dart:typed_data';

import 'package:cscsmartdesk/core/errors/app_exception.dart';
import 'package:cscsmartdesk/features/tools/data/file_ops.dart';
import 'package:cscsmartdesk/features/tools/data/image_convert.dart';
import 'package:cscsmartdesk/features/tools/domain/calc_engine.dart';
import 'package:cscsmartdesk/features/tools/domain/date_math.dart';
import 'package:cscsmartdesk/features/tools/domain/file_plans.dart';
import 'package:cscsmartdesk/features/tools/domain/number_words.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

void main() {
  group('calculator', () {
    test('precedence, brackets, decimals and desk-calculator percent', () {
      expect(evaluate('2 + 3 × 4'), 14);
      expect(evaluate('(2 + 3) * 4'), 20);
      expect(evaluate('10 ÷ 4'), 2.5);
      expect(evaluate('200 + 18%'), 236);
      expect(evaluate('500 − 10%'), 450);
      expect(evaluate('200 x 10%'), 20);
      expect(evaluate('50%'), 0.5);
      expect(evaluate('-5 + 2'), -3);
      expect(evaluate('1,25,000 / 5'), 25000);
      expect(formatNumber(evaluate('0.1 + 0.2')), '0.3');
    });

    test('incomplete or invalid input', () {
      expect(tryEvaluate('2 +'), isNull);
      expect(tryEvaluate('(2 + 3'), isNull);
      expect(() => evaluate('1 / 0'), throwsA(isA<CalcError>()));
      expect(() => evaluate('2 @ 3'), throwsA(isA<CalcError>()));
    });

    test('Indian grouping and amounts in words', () {
      expect(formatNumber(1234567.5), '12,34,567.5');
      expect(formatNumber(-1000), '-1,000');
      expect(indianWords(0), 'zero');
      expect(indianWords(1234567), 'twelve lakh thirty-four thousand five hundred sixty-seven');
      expect(indianWords(250000000), 'twenty-five crore');
      expect(rupeesInWords(125050), 'Rupees one thousand two hundred fifty and fifty paise only');
      expect(rupeesInWords(10000000), 'Rupees one lakh only');
      expect(rupeesInWords(1000000000), 'Rupees one crore only');
    });
  });

  group('dates', () {
    test('age in years, months and days, the calendar way', () {
      final a = ageOn(DateTime(1990, 8, 15), DateTime(2026, 12, 21))!;
      expect(a.age, const Span(36, 4, 6));
      expect(a.nextBirthday, DateTime(2027, 8, 15));
      expect(ageOn(DateTime(2000, 1, 31), DateTime(2000, 3, 1))!.age, const Span(0, 1, 1));
      expect(ageOn(DateTime(2027), DateTime(2026)), isNull);
    });

    test('29 February birthdays fall on 28 February in other years, consistently', () {
      final dob = DateTime(2008, 2, 29);
      expect(ageOn(dob, DateTime(2026, 2, 27))!.age.years, 17);
      expect(ageOn(dob, DateTime(2026, 2, 28))!.age, const Span(18, 0, 0));
      expect(ageOn(dob, DateTime(2026, 1, 10))!.nextBirthday, DateTime(2026, 2, 28));
      expect(ageOn(dob, DateTime(2028, 1, 10))!.nextBirthday, DateTime(2028, 2, 29));
      // The eligibility window agrees with the age check at the edges.
      for (final cutoff in [
        DateTime(2026, 2, 28),
        DateTime(2027, 2, 28),
        DateTime(2028, 2, 28),
        DateTime(2028, 2, 29),
      ]) {
        for (final (min, max) in [(18, null), (null, 18), (null, 19), (18, 20)]) {
          final rule = AgeRule(cutoff: cutoff, minYears: min, maxYears: max);
          for (
            var d = DateTime(2006, 2, 20);
            d.isBefore(DateTime(2011, 3, 10));
            d = DateTime(d.year, d.month, d.day + 1)
          ) {
            final inWindow =
                (rule.bornFrom == null || !d.isBefore(rule.bornFrom!)) &&
                (rule.bornTo == null || !d.isAfter(rule.bornTo!));
            expect(checkEligibility(d, rule)?.eligible ?? false, inWindow, reason: '$d $cutoff $min $max');
          }
        }
      }
    });

    test('eligibility: completed years on the cut-off date, with relaxation', () {
      final rule = AgeRule(cutoff: DateTime(2026, 1, 1), minYears: 18, maxYears: 40);
      expect(rule.bornTo, DateTime(2008, 1, 1));
      expect(rule.bornFrom, DateTime(1985, 1, 2));
      // Turns 18 exactly on the cut-off: eligible. One day later: not.
      expect(checkEligibility(DateTime(2008, 1, 1), rule)!.eligible, isTrue);
      final young = checkEligibility(DateTime(2008, 1, 2), rule)!;
      expect(young.eligible, isFalse);
      expect(young.shortBy, const Span(0, 0, 1));
      // 40 until the day before the 41st birthday.
      expect(checkEligibility(DateTime(1985, 1, 2), rule)!.eligible, isTrue);
      expect(checkEligibility(DateTime(1985, 1, 1), rule)!.eligible, isFalse);
      final relaxed = AgeRule(cutoff: DateTime(2026, 1, 1), minYears: 18, maxYears: 40, relaxationYears: 5);
      expect(checkEligibility(DateTime(1981, 6, 1), relaxed)!.eligible, isTrue);
      expect(relaxed.bornFrom, DateTime(1980, 1, 2));
    });

    test('differences, Sundays, month arithmetic and typed dates', () {
      expect(daysBetween(DateTime(2026, 1, 1), DateTime(2026, 12, 31)), 364);
      expect(sundaysBetween(DateTime(2026, 12, 1), DateTime(2026, 12, 31)), 4);
      expect(addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
      expect(addMonths(DateTime(2028, 1, 31), 1), DateTime(2028, 2, 29));
      expect(addYears(DateTime(2028, 2, 29), -1), DateTime(2027, 2, 28));
      expect(parseDate('21/12/2026'), DateTime(2026, 12, 21));
      expect(parseDate('1-2-1990'), DateTime(1990, 2, 1));
      expect(parseDate('21122026'), DateTime(2026, 12, 21));
      expect(parseDate('2026-12-21'), DateTime(2026, 12, 21));
      expect(parseDate('31/02/2026'), isNull);
      expect(parseDate('21/12/26'), isNull);
      expect(weekdayOf(DateTime(2026, 12, 21)), 'Monday');
    });
  });

  group('file renamer and organiser', () {
    // Native separators, as listFolder returns them (\\ on Windows).
    final x = p.join(p.separator, 'x');
    FileEntry f(String name, {DateTime? at}) =>
        FileEntry(path: p.join(x, name), size: 1, modified: at ?? DateTime(2026));

    test('new names: replace, prefix, numbering, clean-up and extension case', () {
      const o = RenameOptions(
        newName: 'Ramesh Docs',
        numbering: NumberPosition.end,
        digits: 2,
        spacesToUnderscore: true,
        lowerExtension: true,
      );
      expect(renamed(f('IMG_001.JPG'), 0, o), 'Ramesh_Docs_01.jpg');
      expect(renamed(f('IMG_002.JPG'), 1, o), 'Ramesh_Docs_02.jpg');
      expect(
        renamed(
          f('scan copy (1)&#.pdf'),
          0,
          const RenameOptions(find: 'scan copy', replace: 'aadhaar', removeSpecial: true),
        ),
        'aadhaar (1).pdf',
      );
      expect(
        renamed(f('my file.pdf'), 0, const RenameOptions(nameCase: NameCase.title, prefix: 'csc ')),
        'Csc My File.pdf',
      );
    });

    test('plan flags clashes within the batch and with other files, case-insensitively', () {
      final files = [f('a.pdf'), f('b.pdf')];
      final clash = planRename(files, const RenameOptions(newName: 'same'), {'a.pdf', 'b.pdf'});
      expect(clash.every((m) => m.problem == 'Two files would get this name'), isTrue);
      final taken = planRename([f('a.pdf')], const RenameOptions(newName: 'C'), {'a.pdf', 'c.pdf'});
      expect(taken.single.problem, 'Another file already has this name');
      // Renaming onto a name that another file in the batch is giving up is fine.
      final chain = planRename([f('a.pdf'), f('a_1.pdf')], const RenameOptions(suffix: '_1'), {'a.pdf', 'a_1.pdf'});
      expect(chain.map((m) => p.basename(m.to)), ['a_1.pdf', 'a_1_1.pdf']);
      expect(chain.every((m) => m.problem == null), isTrue);
    });

    test('rename on disk: swap names, then undo', () async {
      final dir = await Directory.systemTemp.createTemp('rename');
      addTearDown(() => dir.delete(recursive: true));
      await File(p.join(dir.path, 'one.txt')).writeAsString('1');
      await File(p.join(dir.path, 'two.txt')).writeAsString('2');
      final files = await listFolder(dir.path);
      final j = await applyMoves([
        PlannedMove(files[0].path, p.join(dir.path, 'two.txt')),
        PlannedMove(files[1].path, p.join(dir.path, 'one.txt')),
      ]);
      expect(await File(p.join(dir.path, 'two.txt')).readAsString(), '1');
      expect(await File(p.join(dir.path, 'one.txt')).readAsString(), '2');
      await undoMoves(j);
      expect(await File(p.join(dir.path, 'one.txt')).readAsString(), '1');
      expect((await listFolder(dir.path)).length, 2, reason: 'no temporary files left behind');
    });

    test('refuses to overwrite a file that appeared meanwhile, and puts everything back', () async {
      final dir = await Directory.systemTemp.createTemp('rename');
      addTearDown(() => dir.delete(recursive: true));
      final a = File(p.join(dir.path, 'a.txt'))..writeAsStringSync('a');
      File(p.join(dir.path, 'b.txt')).writeAsStringSync('b');
      await expectLater(applyMoves([PlannedMove(a.path, p.join(dir.path, 'b.txt'))]), throwsA(isA<AppException>()));
      expect(a.readAsStringSync(), 'a');
      expect((await listFolder(dir.path)).map((e) => e.name), ['a.txt', 'b.txt']);
    });

    test('organise by type, month and keywords; clashes get (2)', () async {
      final files = [f('Aadhaar front.jpg', at: DateTime(2026, 3, 5)), f('pan.pdf'), f('notes.txt'), f('song.mp3')];
      final byType = planOrganise(x, files, OrganiseBy.type);
      expect(byType.map((m) => p.basename(p.dirname(m.to))), ['Images', 'PDFs', 'Documents', 'Other files']);
      expect(planOrganise(x, files, OrganiseBy.type, others: false).length, 3);
      expect(p.basename(p.dirname(planOrganise(x, files, OrganiseBy.month).first.to)), '2026-03 March');
      final rules = parseKeywordRules(defaultKeywordRules);
      final byWord = planOrganise(x, files, OrganiseBy.keyword, rules: rules, others: false);
      expect(
        {for (final m in byWord) p.basename(m.from): p.basename(p.dirname(m.to))},
        {'Aadhaar front.jpg': 'Aadhaar', 'pan.pdf': 'PAN'},
      );
      // "company.pdf" contains "pan" but not as a word start.
      expect(folderFor(f('company.pdf'), OrganiseBy.keyword, rules: rules, others: false), isNull);
      final clash = planOrganise(
        x,
        [f('pan.pdf')],
        OrganiseBy.type,
        taken: {p.join(x, 'PDFs', 'pan.pdf').toLowerCase()},
      );
      expect(p.basename(clash.single.to), 'pan (2).pdf');
    });

    test('organise on disk creates folders and undo removes them', () async {
      final dir = await Directory.systemTemp.createTemp('organise');
      addTearDown(() => dir.delete(recursive: true));
      File(p.join(dir.path, 'a.pdf')).writeAsStringSync('a');
      File(p.join(dir.path, 'b.jpg')).writeAsStringSync('b');
      final j = await applyMoves(planOrganise(dir.path, await listFolder(dir.path), OrganiseBy.type));
      expect(File(p.join(dir.path, 'PDFs', 'a.pdf')).existsSync(), isTrue);
      expect(File(p.join(dir.path, 'Images', 'b.jpg')).existsSync(), isTrue);
      await undoMoves(j);
      expect(Directory(p.join(dir.path, 'PDFs')).existsSync(), isFalse);
      expect((await listFolder(dir.path)).length, 2);
    });
  });

  group('image converter', () {
    final transparent = img.Image(width: 400, height: 200, numChannels: 4)..clear(img.ColorRgba8(0, 0, 255, 0));
    final png = img.encodePng(transparent);

    test('PNG with transparency to JPG on white, resized, with DPI', () {
      final r = convertImageSync(ConvertRequest(bytes: png, format: ConvertFormat.jpg, maxSide: 100, dpi: 300));
      expect((r.width, r.height), (100, 50));
      final back = img.decodeJpg(r.bytes)!;
      final px = back.getPixel(10, 10);
      expect(px.r, greaterThan(240), reason: 'transparent areas become white');
      expect(r.bytes[13], 1);
      expect((r.bytes[14] << 8) | r.bytes[15], 300);
    });

    test('BMP and TIFF out; small images are never enlarged; unreadable input is explained', () {
      expect(img.decodeBmp(convertImageSync(ConvertRequest(bytes: png, format: ConvertFormat.bmp)).bytes), isNotNull);
      final tif = convertImageSync(ConvertRequest(bytes: png, format: ConvertFormat.tiff, maxSide: 2000));
      expect(tif.width, 400);
      expect(
        () => convertImageSync(ConvertRequest(bytes: Uint8List.fromList([1, 2, 3]), format: ConvertFormat.png)),
        throwsA(isA<AppException>()),
      );
    });
  });
}
