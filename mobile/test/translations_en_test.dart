import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/data/arbaeen.dart';
import 'package:mawaqeety/data/asma.dart';
import 'package:mawaqeety/data/asma_en.dart';
import 'package:mawaqeety/data/hadith.dart';
import 'package:mawaqeety/data/hisn.dart';
import 'package:mawaqeety/data/repository.dart';
import 'package:mawaqeety/data/sabeel.dart';
import 'package:mawaqeety/data/sabeel_library.dart';
import 'package:mawaqeety/l10n/l10n.dart';
import 'package:mawaqeety/ui/translation.dart';

/// The published English translations (tools/build_translations_en.py): complete, aligned with the Arabic data
/// row by row, attributed, and shown only in the English interface.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => Lang.set('ar'));

  Map<String, dynamic> gz(String path) =>
      jsonDecode(utf8.decode(const GZipDecoder().decodeBytes(File(path).readAsBytesSync()))) as Map<String, dynamic>;

  group('the two Sahihs', () {
    for (final (id, translator) in [('bukhari', 'Muhammad Muhsin Khan'), ('muslim', 'Abdul Hamid Siddiqui')]) {
      test('$id: one English text per Arabic row, with the same hadith number', () {
        final ar = gz('assets/data/hadith_$id.json.gz')['h'] as List;
        final en = HadithEnglish.parse(utf8.decode(const GZipDecoder().decodeBytes(File('assets/data/hadith_${id}_en.json.gz').readAsBytesSync())));
        expect(en.id, id);
        expect(en.translator, translator);
        expect(en.source, contains('fawazahmed0/hadith-api'));
        expect(en.texts.length, ar.length);
        expect(en.numbers.length, ar.length);
        for (var i = 0; i < ar.length; i++) {
          expect(en.numbers[i], ar[i][1], reason: '$id row $i');
          expect(en.texts[i].trim(), isNotEmpty, reason: '$id row $i');
        }
      });
    }

    test('well-known hadith carry their own English', () {
      final b = gz('assets/data/hadith_bukhari.json.gz')['h'] as List, m = gz('assets/data/hadith_muslim.json.gz')['h'] as List;
      final be = gz('assets/data/hadith_bukhari_en.json.gz')['t'] as List, me = gz('assets/data/hadith_muslim_en.json.gz')['t'] as List;
      String bukhari(int n) => be[b.indexWhere((r) => r[1] == n)] as String;
      String muslim(int n) => me[m.indexWhere((r) => r[1] == n)] as String;
      expect(bukhari(1), contains('intentions'));
      expect(bukhari(8), contains('Islam is based on'));
      expect(bukhari(50), contains('Gabriel'));
      expect(bukhari(6114), contains('controls himself while in anger'));
      expect(bukhari(7563), contains('Subhan Allah'));
      expect(muslim(1907), contains('intention'));
      expect(muslim(8), contains('qadr'));
      expect(muslim(55), contains('sincerity'));
      expect(muslim(2999), contains('believer'));
      expect(muslim(1631), contains('When a man dies'));
    });
  });

  test('Hisn al-Muslim: English titles for every chapter and English for every dhikr shown', () {
    Hisn.parse(File('assets/data/hisn.json').readAsStringSync());
    final en = HisnEnglish.parse(File(HisnEnglish.asset).readAsStringSync());
    expect(en.by, 'hisnmuslim.com');
    expect(en.titles.keys.toSet(), {for (var n = 1; n <= 132; n++) n});
    for (final c in Hisn.chapters.where((c) => c.number > 0)) {
      expect(en.titles[c.number], isNotEmpty);
      expect(en.items[c.number]!.keys.toList(), [for (final d in c.items) d.number], reason: 'chapter ${c.number}');
      for (final t in en.items[c.number]!.values) {
        expect(t.trim(), isNotEmpty);
        expect(t, isNot(contains('AA')));
      }
    }
    expect(en.titles[96], contains('traveling'));
    expect(en.titles[26], contains('Istikharah'));
    expect(en.items[15]![25], contains('perfect call'));
    expect(en.items[62]![168], contains('thunder'));
  });

  test("an-Nawawi's Forty: 42 English texts numbered as arbaeen.json", () {
    final j = jsonDecode(File(Arbaeen.englishAsset).readAsStringSync()) as Map<String, dynamic>;
    final h = (j['hadiths'] as Map<String, dynamic>).cast<String, String>();
    expect(h.keys.toList(), [for (var n = 1; n <= 42; n++) '$n']);
    expect(j['by'], 'sunnah.com');
    expect(h['1'], contains('intended'));
    expect(h['16'], contains('angry'));
    expect(h['19'], contains('Allah'));
  });

  test('Names of Allah: one English per name, in the same order', () {
    expect(asmaEnglish.length, asmaAlHusna.length);
    expect(asmaEnglish[1].$1, 'Ar-Raḥmān');
    expect(asmaEnglish[56].$1, 'Al-Ḥamīd');
    expect(asmaEnglish.last.$1, 'Aṣ-Ṣabūr');
    for (final (latin, meaning) in asmaEnglish) {
      expect(latin, isNotEmpty);
      expect(meaning, isNotEmpty);
    }
  });

  test('attribution file names every translation file and translator', () {
    final t = File('assets/data/TRANSLATIONS_EN.txt').readAsStringSync();
    for (final s in [
      'hadith_bukhari_en.json.gz', 'hadith_muslim_en.json.gz', 'hisn_en.json', 'arbaeen_en.json', 'asma_en.dart',
      'Muhammad Muhsin Khan', 'Abdul Hamid Siddiqui', 'hisnmuslim.com', 'Tirmidhi 3507', 'fawazahmed0/hadith-api',
    ]) {
      expect(t, contains(s));
    }
  });

  testWidgets('the translation shows only in the English interface', (tester) async {
    Widget page() => MaterialApp(home: Scaffold(body: Column(children: const [EnglishTranslation('Actions are by intentions', by: 'X')])));
    Lang.set('ar');
    await tester.pumpWidget(page());
    expect(find.text('Actions are by intentions'), findsNothing);
    Lang.set('en');
    await tester.pumpWidget(Container());
    await tester.pumpWidget(page());
    expect(find.text('Actions are by intentions'), findsOneWidget);
    expect(find.text(tr.translationBy('X')), findsOneWidget);
  });

  test('Arabic interface: no English on Hisn or the Forty', () async {
    Lang.set('ar');
    Hisn.parse(File('assets/data/hisn.json').readAsStringSync());
    expect(Hisn.english, isNull);
    expect(Hisn.chapters[1].titleEn, isNull);
    expect(Hisn.chapters[1].headingLocal, Hisn.chapters[1].heading);
    expect(Arbaeen.englishOf(1), isNull);
  });

  test('«سبيل» in English finds hadith and app content by their English', () async {
    Lang.set('en');
    SabeelLibrary.reset();
    final repo = Repository();
    await repo.load();
    final s = await Sabeel.load(repo);
    final a = s.ask('intentions');
    final hits = [for (final h in a.hadith) '${h.col.id}:${h.number}'];
    // ignore: avoid_print
    print('intentions => $hits | ${a.library.entries.map((e) => e.id).take(6).toList()}');
    expect(hits, anyOf(contains('bukhari:1'), contains('muslim:1907')));
    expect(s.ask('hadith about migration and motives').library.entries.map((e) => e.id), contains('arbaeen:1'));
    expect(s.ask('dua for traveling').library.entries.map((e) => e.id).where((id) => id.startsWith('hisn:96')), isNotEmpty);
    expect(s.ask('Ar-Rahman').library.entries.map((e) => e.id), isNotEmpty);
    // How-to questions keep their help answer.
    expect(s.ask('how do I change the adhan voice').library.entries.first.isHelp, isTrue);
    SabeelLibrary.reset();
  });
}
