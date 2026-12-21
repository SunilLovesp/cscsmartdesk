import 'package:cscsmartdesk/database/app_database.dart';
import 'package:cscsmartdesk/features/customers/domain/customer_profile.dart';
import 'package:cscsmartdesk/features/hindi/data/hindi_words_repository.dart';
import 'package:cscsmartdesk/features/hindi/domain/hindi_dictionary.dart';
import 'package:cscsmartdesk/features/hindi/domain/transliterator.dart';
import 'package:cscsmartdesk/features/settings/domain/app_settings.dart';
import 'package:cscsmartdesk/features/snippets/data/snippet_repository.dart';
import 'package:cscsmartdesk/features/snippets/data/snippet_seeds.dart';
import 'package:cscsmartdesk/features/snippets/domain/snippet.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('transliteration', () {
    const rules = Transliterator(dictionary: {});
    const t = Transliterator();

    test('phonetic rules: vowels, conjuncts, silent a, anusvara', () {
      final expected = {
        'namaste': 'नमस्ते',
        'kamal': 'कमल',
        'sundar': 'सुंदर',
        'hindi': 'हिंदी',
        'rahna': 'रहना',
        'karna': 'करना',
        'samajhna': 'समझना',
        'dharm': 'धर्म',
        'sharma': 'शर्मा',
        'patni': 'पत्नी',
        'gupta': 'गुप्ता',
        'pyaar': 'प्यार',
        'shree': 'श्री',
        'kya': 'क्या',
        'pakka': 'पक्का',
        'achchha': 'अच्छा',
        'janm': 'जन्म',
        'sampark': 'संपर्क',
        'aao': 'आओ',
        'gae': 'गए',
        'rohtak': 'रोहतक',
        'garmi': 'गर्मी',
        'aatma': 'आत्मा',
        'lakshmi': 'लक्ष्मी',
        'mantri': 'मंत्री',
        'baDa': 'बडा',
        'beTa': 'बेटा',
      };
      for (final e in expected.entries) {
        expect(rules.best(e.key), e.value, reason: e.key);
      }
    });

    test('ambiguous words offer the other spellings', () {
      expect(rules.candidates('bharat'), containsAllInOrder(['भरत', 'भारत']));
      expect(rules.candidates('janta'), contains('जनता'));
      expect(rules.candidates('sadak'), contains('सड़क'));
      expect(rules.candidates('gyaan'), contains('ज्ञान'));
      expect(rules.candidates('ram', max: 3).length, lessThanOrEqualTo(3));
    });

    test('dictionary first, the operator\'s choice before that', () {
      expect(t.best('bharat'), 'भारत');
      expect(t.best('Ramesh'), 'रमेश');
      expect(t.best('nahin'), 'नहीं');
      expect(t.candidates('bharat', learned: {'bharat': 'भरत'}).first, 'भरत');
      expect(hindiDictionary.values.every((v) => RegExp('^[\u0900-\u097F]+\$').hasMatch(v)), isTrue);
    });

    test('whole text: only Latin words change; digits optional', () {
      expect(t.convertText('mera naam ramesh hai, umar 34.'), 'मेरा नाम रमेश है, उम्र 34.');
      expect(t.convertText('pin 125001', hindiDigits: true), 'पिन १२५००१');
      expect(t.candidates('123'), isEmpty);
      expect(t.candidates('hello-world'), isEmpty);
      expect(isLatinWord('abc'), isTrue);
      expect(isLatinWord('ab1'), isFalse);
    });

    test('remembered spellings are stored and can be forgotten', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = HindiWordsRepository(db);
      await repo.learn('Jitender', 'जितेंद्र');
      await repo.learn('jitender', 'जितेन्द्र');
      await repo.learn('12ab', 'x'); // not a word: ignored
      expect(await repo.watchAll().first, {'jitender': 'जितेन्द्र'});
      await repo.forgetAll();
      expect(await repo.watchAll().first, isEmpty);
    });
  });

  group('snippets', () {
    const settings = AppSettings(
      centreName: 'Sharma CSC',
      centreAddress: 'Main Road, Hisar',
      centrePhone: '98xxxxxx10',
      operatorName: 'Ramesh',
    );
    final customer = CustomerProfile(
      id: 'c1',
      fullName: 'Sunita Devi',
      mobile: '9876543210',
      dateOfBirth: DateTime(1990, 8, 15),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    test('placeholders fill from Settings, the clock and the customer', () {
      final (text, empty) = fillSnippet(
        '{centre}, {centre_address} · {operator} · {today} · {name} {mobile} {dob} {csc_id} {unknown}',
        settings: settings,
        customer: customer,
        now: DateTime(2026, 12, 21),
      );
      expect(text, 'Sharma CSC, Main Road, Hisar · Ramesh · 21/12/2026 · Sunita Devi 9876543210 15/08/1990  {unknown}');
      expect(empty.map((p) => p.key), ['csc_id']);
    });

    test('customer templates ask for a customer; sensitive ones clear the clipboard', () {
      const remark = Snippet(
        id: 'a',
        title: 'x',
        body: 'Documents received at {centre}.',
        category: SnippetCategory.remarks,
      );
      const template = Snippet(id: 'b', title: 'y', body: '{name}, {mobile}', category: SnippetCategory.customer);
      const nameOnly = Snippet(id: 'c', title: 'z', body: 'Dear {name}', category: SnippetCategory.customer);
      expect(remark.needsCustomer, isFalse);
      expect(template.needsCustomer, isTrue);
      expect(template.sensitive, isTrue);
      expect(nameOnly.sensitive, isFalse);
    });

    test('repository: no Aadhaar or OTP, titles from text, usage counted, starters restorable', () async {
      final db = AppDatabase(
        NativeDatabase.memory(),
        const [],
        const [],
        const [],
        const [],
        const [],
        const [],
        snippetSeedRows(),
      );
      addTearDown(db.close);
      final repo = SnippetRepository(db);
      expect((await repo.watchAll().first).length, starterSnippets.length);

      await expectLater(
        repo.save(const Snippet(id: '', title: '', body: 'Aadhaar 2345 6789 0124', category: SnippetCategory.general)),
        throwsA(isA<SnippetRejected>()),
      );
      await expectLater(
        repo.save(const Snippet(id: '', title: '', body: 'OTP is 482913', category: SnippetCategory.general)),
        throwsA(isA<SnippetRejected>()),
      );
      final id = await repo.save(
        const Snippet(
          id: '',
          title: '',
          body: 'Bring two photos\nand a copy of the ration card',
          category: SnippetCategory.remarks,
        ),
      );
      await repo.markUsed(id);
      await repo.markUsed(id);
      final saved = (await repo.watchAll().first).firstWhere((s) => s.id == id);
      expect(saved.title, 'Bring two photos');
      expect(saved.useCount, 2);

      await repo.delete('snip-centre');
      await repo.save(saved.copyWith(body: 'Edited'));
      expect(await repo.restoreStarters(), 1);
      expect((await repo.watchAll().first).firstWhere((s) => s.id == id).body, 'Edited');
    });
  });
}
