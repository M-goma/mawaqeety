import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/data/repository.dart';
import 'package:mawaqeety/data/sabeel.dart';
import 'package:mawaqeety/data/sabeel_library.dart';
import 'package:mawaqeety/l10n/l10n.dart';
import 'package:mawaqeety/ui/ayah_sheet.dart';

/// The English texts of the English interface: the meanings of the Quran (Saheeh International, Tanzil.net) and
/// المختصر in English (QuranEnc via QUL). Complete, aligned with quran.json, attributed, and shown/searched only in
/// English (tools/build_translations.py builds and cross-checks them).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Repository repo;
  setUpAll(() async {
    repo = Repository();
    await repo.load();
  });
  tearDown(() => Lang.set('ar'));

  test('Saheeh International: all 6236 ayat, surah by surah as in quran.json', () async {
    final t = await QuranTranslation.load();
    expect(identical(await QuranTranslation.load(), t), isTrue);
    expect(QuranTranslation.loaded, same(t));
    expect(t.t.length, 114);
    var n = 0;
    for (final s in repo.surahs) {
      expect(t.t[s.number - 1].length, s.verses.length, reason: 'surah ${s.number}');
      for (final a in t.t[s.number - 1]) {
        expect(a.trim(), isNotEmpty);
        expect(a, isNot(matches(RegExp(r'[؀-ۿ<>]|\s\s'))));
        n++;
      }
    }
    expect(n, 6236);
    expect(t.of(1, 1), 'In the name of Allah, the Entirely Merciful, the Especially Merciful.');
    expect(t.of(2, 153), 'O you who have believed, seek help through patience and prayer. Indeed, Allah is with the patient.');
    expect(t.of(112, 1), 'Say, "He is Allah, [who is] One,');
    expect(t.of(114, 6), 'From among the jinn and mankind."');
  });

  test('English Mukhtasar: every ayah but the five the source lacks, in order', () async {
    Lang.set('en');
    final b = Tafsir.byId('mukhtasar_en');
    expect(b.en, isTrue);
    final t = await Tafsir.load(b.id);
    const missing = {(2, 3), (4, 98), (14, 49), (37, 165), (42, 49)};
    expect(t.sections.length, 114);
    var ayat = 0;
    for (final s in repo.surahs) {
      var next = 1;
      for (final sec in t.sections[s.number - 1]) {
        while (next < sec.from && missing.contains((s.number, next))) {
          next++;
        }
        expect(sec.from, next, reason: '${s.number}:${sec.from}');
        expect(sec.text.trim(), isNotEmpty);
        next = sec.to + 1;
      }
      expect(next - 1, s.verses.length, reason: 'surah ${s.number}');
      for (var a = 1; a <= s.verses.length; a++) {
        final sec = t.sectionOf(s.number, a);
        expect(sec == null, missing.contains((s.number, a)), reason: '${s.number}:$a');
        if (sec != null) ayat++;
      }
    }
    expect(ayat, 6236 - missing.length);
    expect(t.of(1, 1), startsWith('I begin by calling on Allah, Who is Ar-Raḥmān'));
    expect(t.name, 'Al-Mukhtasar (English)');
    expect(t.source, contains('Tafsir Center for Quranic Studies'));
  });

  test('attribution: in the data files and in TAFSIR_SOURCES.txt', () async {
    final t = await QuranTranslation.load();
    expect(t.name, 'Saheeh International');
    expect(t.source, contains('Tanzil.net'));
    expect(t.url, 'https://tanzil.net/trans/en.sahih');
    expect(t.terms, contains('non-commercial'));
    expect(t.via, contains('GlobalQuran/data'));
    final sources = File('assets/data/TAFSIR_SOURCES.txt').readAsStringSync();
    for (final s in ['quran_en_sahih.json.gz', 'tafsir_mukhtasar_en.json.gz', 'Saheeh International', 'Tanzil.net',
        'QuranEnc.com', 'english_mokhtasar', '2:3, 4:98, 14:49, 37:165, 42:49']) {
      expect(sources, contains(s));
    }
    // Registered like the tafsirs: known to «سبيل», not indexed as library entries.
    expect(SabeelLibrary.notContent, containsAll([QuranTranslation.asset, 'assets/data/tafsir_mukhtasar_en.json.gz']));
    expect(File('pubspec.yaml').readAsStringSync(), contains(QuranTranslation.asset));
  });

  test('the English tafsir is offered only in the English interface', () {
    expect(Tafsir.books.map((b) => b.id), ['muyassar', 'saadi', 'mukhtasar']);
    expect(Tafsir.byId('mukhtasar_en').id, 'muyassar');
    Lang.set('en');
    expect(Tafsir.books.map((b) => b.id), ['muyassar', 'saadi', 'mukhtasar', 'mukhtasar_en']);
    expect(Tafsir.byId('mukhtasar_en').label, 'Al-Mukhtasar (English)');
  });

  test('English stems', () {
    expect(EnglishSearch.keywords('What does the Quran say about patience?'), ['pati']);
    expect(EnglishSearch.stem('prayers'), 'pray');
    expect(EnglishSearch.stem('mercy'), 'merc');
    expect(EnglishSearch.stem('parents'), 'parent');
    expect(EnglishSearch.has('allah is with the patient.', 'pati'), isTrue);
    expect(EnglishSearch.has('the patio', 'pat'), isFalse);
  });

  test('«سبيل» in English: an English topic finds the ayat, a how-to question still gets the help', () async {
    Lang.set('en');
    final s = await Sabeel.load(repo);
    expect(s.english, isNotNull);
    expect(s.englishTafsir, isNotNull);
    final a = s.ask('patience');
    final refs = [for (final x in a.ayat) '${x.surah.number}:${x.ayah}'];
    // ignore: avoid_print
    print('patience => ${a.title} | $refs');
    expect(a.ayat, hasLength(12));
    expect(a.more, isTrue);
    expect(a.title, contains('patience'));
    for (final x in a.ayat) {
      expect(EnglishSearch.has(s.english!.lower[x.surah.number - 1][x.ayah - 1], 'pati'), isTrue, reason: refs.join(','));
    }
    expect(s.ask('patience and prayer').ayat.take(3).map((x) => '${x.surah.number}:${x.ayah}'), containsAll(['2:45', '2:153']));
    final help = s.ask('how do I change the adhan voice');
    expect(help.ayat, isEmpty);
    expect(help.library.entries.first.isHelp, isTrue);
    expect(s.ask('monthly timetable').library.entries, isNotEmpty);
    expect(s.ask('monthly timetable').ayat, isEmpty);
    // Arabic queries are unchanged.
    expect(s.ask('الصبر').ayat, isNotEmpty);
  });

  test('«سبيل» in Arabic does not load or search the English texts', () async {
    final s = await Sabeel.load(repo);
    expect(s.english, isNull);
    expect(s.englishTafsir, isNull);
    expect(s.ask('patience').ayat, isEmpty);
  });

  Future<void> pumpTranslation(WidgetTester t, String lang) async {
    Lang.set(lang);
    await t.runAsync(QuranTranslation.load);
    await t.pumpWidget(MaterialApp(
      home: Scaffold(body: ArabicContent(child: AyahTranslation(surah: 2, ayah: 153, source: true))),
    ));
  }

  testWidgets('the meaning shows under the ayah only in English, left to right', (t) async {
    await pumpTranslation(t, 'en');
    final text = find.textContaining('seek help through patience and prayer');
    expect(text, findsOneWidget);
    expect(Directionality.of(t.element(text)), TextDirection.ltr);
    expect(find.text('Translation of the meanings: Saheeh International (Tanzil.net)'), findsOneWidget);
  });

  testWidgets('nothing is shown in Arabic', (t) async {
    await pumpTranslation(t, 'ar');
    expect(find.byKey(const ValueKey('ayah-translation')), findsNothing);
    expect(find.textContaining('patience'), findsNothing);
  });
}
