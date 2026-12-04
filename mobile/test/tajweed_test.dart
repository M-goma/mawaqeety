import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/data/repository.dart';
import 'package:mawaqeety/data/sabeel_library.dart';
import 'package:mawaqeety/data/tajweed.dart';
import 'package:mawaqeety/l10n/l10n.dart';
import 'package:mawaqeety/main.dart';
import 'package:mawaqeety/ui/ayah_sheet.dart';
import 'package:mawaqeety/ui/tajweed_card.dart';

/// «أحكام التجويد» (tools/build_tajweed.py): cpfair/quran-tajweed's annotations moved onto quran.json — every ayah
/// but the two spelled differently is coloured, every range sits on the letters its rule needs, every rule has its
/// colour, names and a quoted, sourced explanation, and the ayah sheet shows the card.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Repository repo;
  late Tajweed t;
  setUpAll(() async {
    repo = Repository();
    await repo.load();
    t = await Tajweed.load();
  });
  tearDown(() => Lang.set('ar'));

  /// Ayat whose spelling in quran.json differs from the annotated Tanzil text: left uncoloured.
  const unaligned = {(17, 7), (52, 21)};

  const ruleIds = [
    'madd_6', 'madd_muttasil', 'madd_munfasil', 'madd_246', 'madd_2', 'ghunnah', 'ikhfa', 'ikhfa_shafawi', 'iqlab',
    'idghaam_ghunnah', 'idghaam_shafawi', 'idghaam_no_ghunnah', 'idghaam_mutajanisayn', 'idghaam_mutaqaribayn',
    'qalqalah', 'hamzat_wasl', 'lam_shamsiyyah', 'silent',
  ];

  test('every ayah of quran.json is coloured except the two that cannot be aligned', () {
    expect(t.surahCount, 114);
    var coloured = 0, marks = 0;
    for (final s in repo.surahs) {
      expect(t.ayahCount(s.number), s.verses.length, reason: 'surah ${s.number}');
      for (var a = 1; a <= s.verses.length; a++) {
        final text = s.verses[a - 1];
        expect(t.has(s.number, a), !unaligned.contains((s.number, a)), reason: '${s.number}:$a');
        if (!t.has(s.number, a)) {
          expect(t.of(s.number, a), isEmpty);
          continue;
        }
        coloured++;
        for (final m in t.of(s.number, a)) {
          marks++;
          final where = '${s.number}:$a ${m.rule.id} ${m.start}-${m.end}';
          expect(m.start, lessThan(m.end), reason: where);
          expect(m.start, greaterThanOrEqualTo(0), reason: where);
          expect(m.end, lessThanOrEqualTo(text.length), reason: where);
          final part = text.substring(m.start, m.end);
          expect(part.trim(), isNotEmpty, reason: where);
          // The range is on the letters its rule is about (the build checks the full letter skeleton).
          switch (m.rule.id) {
            case 'hamzat_wasl':
              expect(part, startsWith('ٱ'), reason: where);
            case 'lam_shamsiyyah':
              expect(part, startsWith('ل'), reason: where);
            case 'qalqalah':
              expect(part, matches(RegExp('[قطبجد]')), reason: where);
            case 'ikhfa_shafawi' || 'idghaam_shafawi':
              expect(part, contains('م'), reason: where);
            case 'iqlab':
              expect(part, matches(RegExp('[نًٌٍُِۭۢ]')), reason: where);
            case 'ghunnah':
              expect(part, matches(RegExp('[نم]')), reason: where);
            case 'madd_muttasil' || 'madd_munfasil' || 'madd_6' || 'madd_2' || 'madd_246':
              expect(part, matches(RegExp('[اويىٰۥۦۧٓ]')), reason: where);
          }
        }
      }
    }
    expect(coloured, 6236 - unaligned.length);
    expect(marks, 60029);
  });

  test('spot checks: Al-Fatiha and Al-Baqarah 2:6', () {
    String parts(int s, int a, String rule) {
      final text = repo.surahs[s - 1].verses[a - 1];
      return [for (final m in t.of(s, a)) if (m.rule.id == rule) text.substring(m.start, m.end)].join('|');
    }

    // بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ
    expect(parts(1, 1, 'hamzat_wasl'), 'ٱ|ٱ|ٱ');
    expect(parts(1, 1, 'lam_shamsiyyah'), 'ل|ل');
    expect(parts(1, 1, 'madd_246'), 'ي');
    // إِنَّ ٱلَّذِينَ كَفَرُواْ سَوَآءٌ عَلَيۡهِمۡ ءَأَنذَرۡتَهُمۡ أَمۡ لَمۡ تُنذِرۡهُمۡ لَا يُؤۡمِنُونَ
    expect(parts(2, 6, 'ghunnah'), startsWith('ن'));
    expect(parts(2, 6, 'madd_muttasil'), contains('\u0653')); // سَوَآءٌ: the madda
    expect(parts(2, 6, 'ikhfa').split('|'), hasLength(2));
    expect(parts(2, 6, 'silent'), contains('ا'));
    // ذَٰلِكَ ٱلۡكِتَٰبُ لَا رَيۡبَۛ فِيهِۛ هُدٗى لِّلۡمُتَّقِينَ: idgham without ghunnah of the tanween into the lam.
    expect(parts(2, 2, 'idghaam_no_ghunnah'), isNotEmpty);
    // الٓمٓ: the necessary madd.
    expect(parts(2, 1, 'madd_6'), isNotEmpty);
  });

  test('the colour key: every rule has its colour, names and a quoted, sourced explanation', () {
    expect([for (final r in t.rules) r.id], ruleIds);
    final used = <String>{};
    for (final s in repo.surahs) {
      for (var a = 1; a <= s.verses.length; a++) {
        used.addAll(t.of(s.number, a).map((m) => m.rule.id));
      }
    }
    expect(used, ruleIds.toSet());
    for (final r in t.rules) {
      expect(r.ar, matches(RegExp(r'^[؀-ۿ\s()٠-٩]+$')), reason: r.id);
      expect(r.en, matches(RegExp(r"^[A-Za-z0-9 ,()'/-]+$")), reason: r.id);
      expect(r.def.length, greaterThan(40), reason: r.id);
      expect(r.defEn.length, greaterThan(40), reason: r.id);
      expect(r.url, matches(RegExp(r'^https://www\.islamweb\.net/ar/library/content/231/\d+$')), reason: r.id);
      expect(r.color.a, 1.0);
    }
    // Families of the Dar al-Ma'rifah key: the madd darker as it gets longer; what is not pronounced is grey.
    Color c(String id) => t.rules.firstWhere((r) => r.id == id).color;
    expect(c('silent'), c('hamzat_wasl'));
    expect(c('silent'), c('lam_shamsiyyah'));
    expect(c('madd_6').computeLuminance(), lessThan(c('madd_muttasil').computeLuminance()));
    // Names in the interface language.
    expect(t.rules.first.name, 'مد لازم (٦ حركات)');
    Lang.set('en');
    expect(t.rules.first.name, 'Madd Lazim (necessary, 6 counts)');
  });

  test('runs rebuild the ayah text', () {
    for (final (s, a) in [(1, 1), (2, 6), (2, 255), (114, 6)]) {
      final text = repo.surahs[s - 1].verses[a - 1];
      final runs = Tajweed.runs(text, t.of(s, a));
      expect(runs.map((r) => r.$1).join(), text);
      expect(runs.where((r) => r.$2 != null), isNotEmpty);
    }
  });

  test('attribution: data file, TAFSIR_SOURCES.txt, its rules registered with «سبيل»', () {
    expect(t.data, contains('cpfair/quran-tajweed'));
    expect(t.data, contains('CC BY 4.0'));
    expect(t.dataUrl, 'https://github.com/cpfair/quran-tajweed');
    expect(t.via, contains('496f71c'));
    expect(t.book, contains('هداية القاري'));
    expect(t.bookEn, contains('Hidayat al-Qari'));
    final sources = File('assets/data/TAFSIR_SOURCES.txt').readAsStringSync();
    for (final s in ['tajweed.json.gz', 'cpfair/quran-tajweed', '496f71cd191da00fa2a37ded79dbbddb033bb0ad',
        'CC BY 4.0', 'Tanzil.net', '17:7 and 52:21', 'هداية القاري', 'islamweb.net/ar/library/content/231']) {
      expect(sources, contains(s));
    }
    expect(SabeelLibrary.sources.where((s) => s.assets.contains(Tajweed.asset)).map((s) => s.id), ['tajweed']);
    expect(File('pubspec.yaml').readAsStringSync(), contains(Tajweed.asset));
  });

  Future<void> pumpCard(WidgetTester tester, int surah, int ayah) async {
    await tester.runAsync(Tajweed.load);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ArabicContent(
          child: SingleChildScrollView(
            child: TajweedCard(surah: surah, ayah: ayah, text: repo.surahs[surah - 1].verses[ayah - 1]),
          ),
        ),
      ),
    ));
    await tester.pump();
  }

  testWidgets('the card colours the ayah, lists its rules and explains them', (tester) async {
    await pumpCard(tester, 2, 6);
    expect(find.text('أحكام التجويد'), findsOneWidget);
    expect(find.byKey(const ValueKey('tajweed-text')), findsOneWidget);
    expect(find.byKey(const ValueKey('tajweed-rule-ikhfa')), findsOneWidget);
    expect(find.byKey(const ValueKey('tajweed-rule-madd_muttasil')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tajweed-rule-ikhfa')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('tajweed-rule-dialog-ikhfa')), findsOneWidget);
    expect(find.textContaining('على صفة بين الإظهار والإدغام'), findsOneWidget);
    expect(find.text('islamweb.net/ar/library/content/231/29'), findsOneWidget);
    // English only in the English interface.
    expect(find.textContaining('concealed'), findsNothing);
  });

  testWidgets('the colour key lists every rule', (tester) async {
    await pumpCard(tester, 1, 1);
    await tester.tap(find.byKey(const ValueKey('tajweed-key')));
    await tester.pumpAndSettle();
    for (final id in ruleIds) {
      expect(find.byKey(ValueKey('tajweed-key-$id'), skipOffstage: false), findsOneWidget, reason: id);
    }
  });

  testWidgets('English: names in English, only the sourced Arabic quote (no self-made translation)', (tester) async {
    Lang.set('en');
    await pumpCard(tester, 2, 6);
    expect(find.text('Tajweed rules'), findsOneWidget);
    expect(find.textContaining("Ikhfa' (concealment)"), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tajweed-rule-ikhfa')));
    await tester.pumpAndSettle();
    expect(find.textContaining('على صفة بين الإظهار والإدغام'), findsOneWidget);
    // No self-made English translation of the definition: only the sourced Arabic quote is shown.
    expect(find.textContaining('between clear pronunciation (izhar) and merging'), findsNothing);
  });

  testWidgets('an ayah that cannot be aligned says so', (tester) async {
    await pumpCard(tester, 17, 7);
    expect(find.byKey(const ValueKey('tajweed-text')), findsNothing);
    expect(find.textContaining('تلوين التجويد غير متاح لهذه الآية'), findsOneWidget);
  });

  testWidgets('the ayah sheet shows the tajweed card', (tester) async {
    await tester.runAsync(() async {
      await app.repo.load();
      await app.mushaf.load();
      await Tajweed.load();
    });
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: AyahSheet(surah: 2, ayah: 6, hifz: false))));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('tajweed-card')), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const ValueKey('tajweed-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('tajweed-text')), findsOneWidget);
  });
}
