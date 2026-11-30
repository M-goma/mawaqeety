import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/data/hadith.dart';
import 'package:mawaqeety/data/hisn.dart';
import 'package:mawaqeety/data/repository.dart';
import 'package:mawaqeety/data/ruqyah.dart';
import 'package:mawaqeety/data/sabeel_library.dart';

/// «الرقية الشرعية» (assets/data/ruqyah.json) holds references only: every ayah must exist in the app's Qur'an,
/// every hadith in the app's Sahihs (with the dua's own words), every Hisn dhikr in hisn.json, and every source
/// must be an https page of a known fatwa site.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final data = RuqyahData.parse(File(RuqyahData.asset).readAsStringSync());
  final quran = jsonDecode(File('assets/data/quran.json').readAsStringSync()) as List;
  final rows = <String, List<List>>{
    for (final id in HadithCollection.ids)
      id: (jsonDecode(utf8.decode(const GZipDecoder().decodeBytes(File('assets/data/hadith_$id.json.gz').readAsBytesSync())))
              as Map<String, dynamic>)['h']
          .cast<List>(),
  };

  /// The words of [e] in the bundled hadith numbered [e.number], or null.
  String? words(RuqyahExcerpt e) {
    for (final r in rows[e.col]!) {
      if (r[1] == e.number) {
        if (RuqyahData.excerpt(r[2] as String, e.from, e.to) case final x?) return x;
      }
    }
    return null;
  }

  test('the list of ayat is the one of the fatwa pages, and every ayah is in quran.json', () {
    expect([for (final a in data.ayat) (a.surah, a.from, a.to)], [
      (1, 1, 7), (2, 255, 255), (2, 285, 286), (7, 117, 121), (10, 79, 82), (20, 65, 69),
      (109, 1, 6), (112, 1, 4), (113, 1, 5), (114, 1, 6),
    ]);
    for (final a in data.ayat) {
      expect(a.surah, inInclusiveRange(1, 114));
      final verses = (quran[a.surah - 1] as Map)['v'] as List;
      expect(a.from, greaterThanOrEqualTo(1), reason: a.id);
      expect(a.to, inInclusiveRange(a.from, verses.length), reason: a.id);
      expect(a.sources, isNotEmpty, reason: '${a.id}: which page lists it');
      expect(a.count, greaterThanOrEqualTo(1));
    }
    // Whole surahs: al-Fatiha and the three Quls end at their last ayah.
    for (final id in ['fatiha', 'kafirun', 'ikhlas', 'falaq', 'nas']) {
      final a = data.ayat.firstWhere((x) => x.id == id);
      expect(a.to, ((quran[a.surah - 1] as Map)['v'] as List).length, reason: id);
    }
  });

  test('every hadith is in the app\'s Sahih and holds the dua\'s words', () {
    final keys = {
      'adhhib': 'لا شفاء الا شفاوك',
      'arqika': 'من شر كل نفس او عين حاسد',
      'turbah': 'يشفي سقيمنا',
      'shirk': 'لا باس بالرقي',
    };
    final excerpts = <String, RuqyahExcerpt>{
      for (final d in data.duas) d.id: ?d.hadith,
      for (final n in data.adab) n.id: ?n.hadith,
      for (final a in data.ayat) 'proof:${a.id}': ?a.proof,
    };
    expect(excerpts.keys, containsAll(keys.keys));
    for (final MapEntry(key: id, value: e) in excerpts.entries) {
      expect(rows[e.col]!.any((r) => r[1] == e.number), isTrue, reason: '$id: ${e.col} ${e.number} not in the app');
      final w = words(e);
      expect(w, isNotNull, reason: '$id: «${e.from}…${e.to}» not in ${e.col} ${e.number}');
      if (keys[id] case final k?) expect(HadithCollection.plain(w!), contains(k), reason: id);
      // The words are cut exactly from the hadith's text (diacritics kept), starting and ending on its phrases.
      expect(rows[e.col]!.any((r) => r[1] == e.number && (r[2] as String).contains(w!)), isTrue, reason: id);
      expect(HadithCollection.plain(w!).replaceAll(RegExp('[^ء-ي]'), ''),
          allOf(startsWith(e.from.replaceAll(' ', '')), endsWith(e.to.replaceAll(' ', ''))), reason: id);
    }
  });

  test('every Hisn al-Muslim dhikr exists, with its Sahih reference where it has one', () {
    Hisn.parse(File('assets/data/hisn.json').readAsStringSync());
    final dhikrs = {for (final c in Hisn.chapters) for (final d in c.items) if (d.number != null) d.number!: d};
    final expected = {243: ('muslim', 2202), 146: ('bukhari', 3371), 148: null};
    final used = [for (final d in data.duas) if (d.hisn != null) d.hisn!];
    expect(used.toSet(), expected.keys.toSet());
    for (final n in used) {
      final d = dhikrs[n];
      expect(d, isNotNull, reason: 'Hisn $n');
      if (expected[n] case (final col, final number)) {
        expect(d!.refs.map((r) => (r.col, r.number)), contains((col, number)), reason: 'Hisn $n');
      }
    }
    expect(HadithCollection.plain(dhikrs[243]!.text), contains('اعوذ بالله وقدرته'));
  });

  test('sources are https pages of known fatwa sites, and every note is quoted from one', () {
    const hosts = {'islamqa.info', 'binbaz.org.sa', 'www.islamweb.net', 'www.dar-alifta.org'};
    expect(data.sources, isNotEmpty);
    for (final s in data.sources.values) {
      final u = Uri.parse(s.url);
      expect(u.scheme, 'https', reason: s.id);
      expect(hosts, contains(u.host), reason: s.id);
      expect(s.ar, isNotEmpty);
      expect(s.en, isNotEmpty);
    }
    for (final n in data.adab) {
      expect(n.text != null || n.hadith != null, isTrue, reason: n.id);
      if (n.text != null) expect(n.source, isNotNull, reason: '${n.id}: quoted from which page');
    }
    expect(data.duas, isNotEmpty);
    expect(data.adab, isNotEmpty);
  });

  test('«سبيل» opens the page for «رقية» and «ruqyah»', () async {
    final repo = Repository();
    await repo.load();
    final lib = await SabeelLibrary.load(repo);
    final ids = {for (final e in lib.entries) if (e.id.startsWith('ruqyah:')) e.id};
    expect(ids, contains('ruqyah:page'));
    expect(ids.where((i) => i.startsWith('ruqyah:dua:')).length, data.duas.length);
    expect(ids.where((i) => i.startsWith('ruqyah:adab:')).length, data.adab.length);
    expect(lib.search('رقية').entries.first.id, 'ruqyah:page');
    expect(lib.search('الرقية الشرعية').entries.take(2).map((e) => e.id), contains('ruqyah:page'));
    expect(lib.searchEnglish('ruqyah').entries.map((e) => e.id), contains('ruqyah:page'));
  });
}
