import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/core/settings.dart';
import 'package:mawaqeety/data/qiraat.dart';
import 'package:mawaqeety/data/sabeel_library.dart';
import 'package:mawaqeety/main.dart';
import 'package:mawaqeety/ui/qiraat_page.dart';

/// «المصحف بالروايات والخطوط» (tools/build_qiraat.py): eight riwayat from the KFGQPC data, complete in their own
/// numbering, with the known differences between them, a Hafs mapping only where an ayah has the same boundaries,
/// the riwayah-specific KFGQPC fonts bundled with their licence, and the settings (defaults: Hafs, KFGQPC font).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final texts = <String, RiwayahText>{};
  setUpAll(() async {
    for (final r in Qiraat.riwayat) {
      texts[r.id] = await Qiraat.load(r.id);
    }
  });

  const digits = '٠١٢٣٤٥٦٧٨٩';
  /// Letters only (hamzat al-wasl as alif), to compare texts whose marks are ordered differently.
  String sk(String t) => t
      .replaceAll('ٱ', 'ا')
      .split(' ')
      .map((w) => w.replaceAll(RegExp('[^\u0621-\u063a\u0641-\u064a]'), ''))
      .where((w) => w.isNotEmpty)
      .join(' ');
  String ar(int n) => n.toString().split('').map((c) => digits[int.parse(c)]).join();

  test('every riwayah is complete: 114 surahs, its own ayah count, numbered 1..n', () {
    const counts = {'hafs': 6236, 'shouba': 6236, 'warsh': 6214, 'qaloon': 6214, 'doori': 6217, 'soosi': 6217,
        'bazzi': 6220, 'qumbul': 6220};
    expect(Qiraat.riwayat.map((r) => r.id), counts.keys);
    for (final r in Qiraat.riwayat) {
      final t = texts[r.id]!;
      expect(t.surahs.length, 114, reason: r.id);
      expect(t.count, counts[r.id], reason: r.id);
      expect(r.count, counts[r.id], reason: r.id);
      for (final (si, s) in t.surahs.indexed) {
        expect(s, isNotEmpty);
        for (final (i, a) in s.indexed) {
          // KFGQPC's ayah-end number (drawn as the ayah mark by the font) is the ayah's own number.
          expect(a.trimRight().endsWith(' ${ar(i + 1)}') || a.trimRight().endsWith(' ${ar(i + 1)}'), isTrue,
              reason: '${r.id} ${si + 1}:${i + 1}');
          expect(RiwayahText.bare(a), isNotEmpty);
          expect(RegExp('[٠-٩]').hasMatch(RiwayahText.bare(a)), isFalse, reason: '${r.id} ${si + 1}:${i + 1}');
        }
      }
    }
    // Hafs: the same surah lengths as the app's Hafs text (quran.json).
    final quran = jsonDecode(File('assets/data/quran.json').readAsStringSync()) as List;
    expect([for (final s in texts['hafs']!.surahs) s.length], [for (final s in quran) (s['v'] as List).length]);
    expect([for (final s in texts['shouba']!.surahs) s.length], [for (final s in texts['hafs']!.surahs) s.length]);
    // Al-Baqarah: 286 in the Kufan count, 285 in the others.
    for (final r in Qiraat.riwayat) {
      expect(texts[r.id]!.surahs[1].length, r.id == 'hafs' || r.id == 'shouba' ? 286 : 285, reason: r.id);
    }
  });

  test('known differences between the riwayat are in the text', () {
    String a(String r, int s, int n) => RiwayahText.bare(texts[r]!.surahs[s - 1][n - 1]);
    // Al-Fatihah: «مَٰلِكِ» for 'Asim (Hafs, Shu'bah), «مَلِكِ» for the others. The basmala is ayah 1 only in the
    // Kufan and Makkan counts.
    expect(a('hafs', 1, 4), startsWith('مَٰلِكِ'));
    expect(a('shouba', 1, 4), startsWith('مَٰلِكِ'));
    expect(a('warsh', 1, 3), startsWith('مَلِكِ'));
    expect(a('qaloon', 1, 3), startsWith('مَلِكِ'));
    expect(a('doori', 1, 3), startsWith('مَلِكِ'));
    expect(sk(a('soosi', 1, 3)), startsWith('ملك يوم'));
    expect(a('soosi', 1, 3), contains('\u0651')); // al-Susi's idgham kabir after «ٱلرَّحِيمِ»
    expect(a('bazzi', 1, 4), startsWith('مَلِكِ'));
    expect(a('qumbul', 1, 4), startsWith('مَلِكِ'));
    for (final r in ['hafs', 'shouba', 'bazzi', 'qumbul']) {
      expect(texts[r]!.fatihaBasmalaIsAyah, isTrue, reason: r);
    }
    for (final r in ['warsh', 'qaloon', 'doori', 'soosi']) {
      expect(texts[r]!.fatihaBasmalaIsAyah, isFalse, reason: r);
    }
    // Al-Baqarah 2:9 (Hafs) «وَمَا يَخۡدَعُونَ»; «وَمَا يُخَٰدِعُونَ» for Nafi', Ibn Kathir and Abu 'Amr (their 2:8).
    expect(a('hafs', 2, 9), contains('وَمَا يَخۡدَعُونَ'));
    expect(a('shouba', 2, 9), contains('وَمَا يَخۡدَعُونَ'));
    expect(a('warsh', 2, 8), contains('وَمَا يُخَٰدِعُونَ'));
    expect(a('qaloon', 2, 8), contains('وَمَا يُخَٰدِعُونَ'));
    expect(a('doori', 2, 8), contains('وَمَا يُخَٰدِعُونَ'));
    expect(a('bazzi', 2, 8), contains('وَمَا يُخَٰدِعُونَ'));
    // Warsh and Qalun: «الٓمٓ» is not a separate ayah (2:1 runs to «لِّلْمُتَّقِينَ»).
    expect(sk(a('warsh', 2, 1)), endsWith('للمتقين'));
    // Qunbul: «ٱلسِّرَٰطَ» with the small seen over the sad.
    expect(sk(a('qumbul', 1, 6)), contains('الصرط'));
    expect(a('qumbul', 1, 6), contains('\u06dc'));
    expect(a('hafs', 1, 6), isNot(contains('\u06dc')));
  });

  test('the basmala is quoted from each riwayah\'s own an-Naml 27:30', () {
    for (final r in Qiraat.riwayat) {
      final t = texts[r.id]!;
      expect(t.basmala, matches(RegExp('^بِس[ْۡ]مِ ')), reason: r.id);
      expect(sk(t.basmala), 'بسم الله الرحمن الرحيم', reason: r.id);
      expect(RiwayahText.bare(t.surahs[26][29]), endsWith(t.basmala), reason: r.id);
    }
    expect(texts['hafs']!.basmala, RiwayahText.bare(texts['hafs']!.surahs[0][0]));
  });

  test('ayat map to Hafs only where their start and end are the same', () {
    final hafs = texts['hafs']!;
    for (var s = 1; s <= 114; s++) {
      for (var a = 1; a <= hafs.surahs[s - 1].length; a++) {
        expect(hafs.hafsAyah(s, a), a);
      }
    }
    final w = texts['warsh']!;
    expect([for (var a = 1; a <= 7; a++) w.hafsAyah(1, a)], [2, 3, 4, 5, 6, null, null]);
    expect(w.hafsAyah(2, 1), isNull); // «الٓمٓ ذَٰلِكَ…» = Hafs 2:1–2
    expect(w.hafsAyah(2, 8), 9);
    expect(texts['bazzi']!.hafsAyah(1, 7), 7);
    // Most ayat map; every mapped ayah is a real Hafs ayah, in order within its surah.
    for (final r in Qiraat.riwayat) {
      final t = texts[r.id]!;
      var mapped = 0;
      for (var s = 1; s <= 114; s++) {
        var last = 0;
        for (var a = 1; a <= t.surahs[s - 1].length; a++) {
          final h = t.hafsAyah(s, a);
          if (h == null) continue;
          mapped++;
          expect(h, inInclusiveRange(1, hafs.surahs[s - 1].length));
          expect(h, greaterThan(last), reason: '${r.id} $s:$a');
          last = h;
        }
      }
      expect(mapped / t.count, greaterThan(0.95), reason: r.id);
    }
  });

  test('settings: Hafs and the KFGQPC font by default, persisted, unknown values fall back', () {
    final d = Settings();
    expect(d.riwayah, 'hafs');
    expect(d.quranFont, 'kfgqpc');
    expect(Settings.fromJsonString(null).riwayah, 'hafs');
    final s = Settings()
      ..riwayah = 'warsh'
      ..quranFont = 'scheherazade'
      ..qiraatFontSize = 31
      ..qiraatSurah = 18;
    final back = Settings.fromJsonString(s.toJsonString());
    expect(back.riwayah, 'warsh');
    expect(back.quranFont, 'scheherazade');
    expect(back.qiraatFontSize, 31);
    expect(back.qiraatSurah, 18);
    // Older settings without these keys keep today's behaviour.
    final old = Settings.fromJsonString('{"mushafMode":"paper"}');
    expect(old.riwayah, 'hafs');
    expect(old.quranFont, 'kfgqpc');
    final bad = Settings.fromJsonString('{"riwayah":"xyz","quranFont":"nope","qiraatSurah":999,"qiraatFontSize":2}');
    expect(Qiraat.riwayah(bad.riwayah).id, 'hafs');
    expect(Qiraat.font(bad.quranFont).id, 'kfgqpc');
    expect(bad.qiraatSurah, 114);
    expect(bad.qiraatFontSize, 18);
  });

  test('the fonts are bundled, declared and licensed; the text assets are registered', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    List<int> utf16be(String s) => [for (final c in s.codeUnits) ...[c >> 8, c & 0xff]];
    bool hasBytes(List<int> hay, List<int> needle) {
      outer:
      for (var i = 0; i + needle.length <= hay.length; i++) {
        for (var j = 0; j < needle.length; j++) {
          if (hay[i + j] != needle[j]) continue outer;
        }
        return true;
      }
      return false;
    }

    const files = {'hafs': 'KFGQPC-Hafs-18.ttf', 'shouba': 'KFGQPC-Shouba-8.ttf', 'warsh': 'KFGQPC-Warsh-10.ttf',
        'qaloon': 'KFGQPC-Qaloon-10.ttf', 'doori': 'KFGQPC-Doori-9.ttf', 'soosi': 'KFGQPC-Soosi-9.ttf',
        'bazzi': 'KFGQPC-Bazzi-7.ttf', 'qumbul': 'KFGQPC-Qumbul-7.ttf'};
    final sources = File('assets/data/QIRAAT_SOURCES.txt').readAsStringSync();
    expect(sources, contains('ELECTRONIC END-USER LICENSE AGREEMENT'));
    expect(sources, contains('281dbbe8eed1370daa5a023b6cd81655cbfd6473'));
    for (final r in Qiraat.riwayat) {
      final path = 'assets/fonts/qiraat/${files[r.id]}';
      expect(pubspec, contains('- family: ${r.family}\n      fonts:\n        - asset: $path'), reason: r.id);
      final bytes = File(path).readAsBytesSync();
      // The font carries KFGQPC's licence and copyright in its name table (it is bundled unmodified).
      expect(hasBytes(bytes, utf16be('ELECTRONIC END-USER LICENSE AGREEMENT')), isTrue, reason: path);
      expect(hasBytes(bytes, utf16be('King Fahd Glorious Quran Printing Complex')), isTrue, reason: path);
      expect(sources, contains(files[r.id]!));
      expect(pubspec, contains('- ${r.asset}'));
      expect(SabeelLibrary.notContent, contains(r.asset));
    }
    for (final f in Qiraat.fonts) {
      expect(pubspec, contains('- family: ${f.family}\n'), reason: f.id);
    }
    expect(File('assets/fonts/ScheherazadeNew-Regular.ttf').existsSync(), isTrue);
    expect(File('assets/fonts/OFL-ScheherazadeNew.txt').readAsStringSync(), contains('SIL OPEN FONT LICENSE Version 1.1'));
  });

  testWidgets('the reader shows al-Fatihah in Hafs (KFGQPC) by default and the settings list every riwayah and font',
      (tester) async {
    await tester.runAsync(() async {
      await app.repo.load();
      await app.mushaf.load();
    });
    expect(app.settings.riwayah, 'hafs');
    await tester.pumpWidget(const MaterialApp(home: QiraatReaderPage(surah: 1)));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();
    final rich = tester.widgetList<RichText>(find.byType(RichText)).map((r) => r.text.toPlainText()).join('\n');
    expect(rich, contains(texts['hafs']!.surahs[0][3]));
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: QiraatSettingsSheet())));
    for (final r in Qiraat.riwayat) {
      expect(find.byKey(ValueKey('riwayah-${r.id}'), skipOffstage: false), findsOneWidget);
    }
    for (final f in Qiraat.fonts) {
      expect(find.byKey(ValueKey('font-${f.id}'), skipOffstage: false), findsOneWidget);
    }
  });
}
