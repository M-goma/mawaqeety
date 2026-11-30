import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../core/arabic.dart';
import '../l10n/l10n.dart';
import 'hadith.dart';
import 'hisn.dart';
import 'translation.dart';

/// «الرقية الشرعية» (assets/data/ruqyah.json). The file holds references only, never religious text of its own:
/// - the ayat (surah, first and last ayah) listed by the fatwa pages of [RuqyahData.sources] — their text comes
///   from the app's Qur'an (assets/data/quran.json) and their English from Saheeh International;
/// - the Prophetic duas: a dhikr of «حصن المسلم» by its number, or the words of a hadith of the app's Sahih
///   al-Bukhari / Sahih Muslim, cut between two phrases ([RuqyahExcerpt]);
/// - the etiquette notes quoted from those fatwa pages, each with its source and link.
/// test/ruqyah_test.dart checks every reference against the bundled data.
class RuqyahSource {
  final String id, ar, en, url;
  const RuqyahSource(this.id, this.ar, this.en, this.url);
  String get label => Lang.isEn ? en : ar;
}

/// The words of a hadith from the app's Sahih: collection, hadith number, and the plain phrases it starts and ends
/// with (letters only, without diacritics: see [RuqyahData.excerpt]).
class RuqyahExcerpt {
  final String col, from, to;
  final int number;
  const RuqyahExcerpt(this.col, this.number, this.from, this.to);

  /// «البخاري ٥٧٤٣» / «Bukhari 5743».
  String get label => '${col == 'bukhari' ? tr.bukhariShort : tr.muslimShort} ${Arabic.digits(number)}';

  /// «صحيح البخاري ٥٧٤٣».
  String get fullLabel => '${col == 'bukhari' ? tr.bukhari : tr.muslim} ${Arabic.digits(number)}';

  static RuqyahExcerpt? parse(Map<String, dynamic>? j) =>
      j == null ? null : RuqyahExcerpt(j['col'] as String, j['n'] as int, j['from'] as String, j['to'] as String);
}

class RuqyahAyat {
  final String id;
  final int surah, from, to, count;
  final List<RuqyahSource> sources;

  /// A hadith of the Sahih on reciting it for healing (or on its virtue), shown under the ayat.
  final RuqyahExcerpt? proof;
  const RuqyahAyat(this.id, this.surah, this.from, this.to, this.count, this.sources, this.proof);
}

class RuqyahDua {
  final String id;
  final int count;

  /// A dhikr of «حصن المسلم» by its number in the book, or the words of a hadith.
  final int? hisn;
  final RuqyahExcerpt? hadith;
  final List<RuqyahSource> sources;
  const RuqyahDua(this.id, this.count, this.hisn, this.hadith, this.sources);
}

/// An etiquette note: a quotation of a fatwa page ([text] + [source]) or the words of a hadith.
class RuqyahNote {
  final String id;
  final String? text;
  final RuqyahSource? source;
  final RuqyahExcerpt? hadith;
  const RuqyahNote(this.id, this.text, this.source, this.hadith);
}

/// A dua or note ready to show: its Arabic, where it is from, and the published English when there is one.
class RuqyahText {
  final String text, source;
  final int count;
  final String? english, englishBy;

  /// The hadith it is quoted from (null for a fatwa quotation or a Hisn dhikr).
  final Hadith? hadith;
  final HisnDhikr? dhikr;
  const RuqyahText(this.text, this.source, {this.count = 1, this.english, this.englishBy, this.hadith, this.dhikr});
}

class RuqyahData {
  static const asset = 'assets/data/ruqyah.json';
  final Map<String, RuqyahSource> sources;
  final List<RuqyahAyat> ayat;
  final List<RuqyahDua> duas;
  final List<RuqyahNote> adab;
  const RuqyahData(this.sources, this.ayat, this.duas, this.adab);

  static Future<RuqyahData>? _loading;
  static Future<RuqyahData> load() => _loading ??= rootBundle.loadString(asset).then(parse).catchError((Object e) {
        _loading = null;
        throw e;
      });

  static RuqyahData parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    final src = {
      for (final e in (j['sources'] as Map<String, dynamic>).entries)
        e.key: RuqyahSource(e.key, e.value['ar'] as String, e.value['en'] as String, e.value['url'] as String),
    };
    List<RuqyahSource> list(Object? ids) => [for (final id in (ids as List?) ?? const []) src[id]!];
    return RuqyahData(
      src,
      [
        for (final a in j['ayat'] as List)
          RuqyahAyat(a['id'], a['surah'], a['from'], a['to'], a['count'] ?? 1, list(a['src']), RuqyahExcerpt.parse(a['proof'])),
      ],
      [
        for (final d in j['duas'] as List)
          RuqyahDua(d['id'], d['count'] ?? 1, d['hisn'], d['col'] == null ? null : RuqyahExcerpt.parse(d), list(d['src'])),
      ],
      [
        for (final n in j['adab'] as List)
          RuqyahNote(n['id'], n['text'], n['src'] == null ? null : src[n['src']], n['col'] == null ? null : RuqyahExcerpt.parse(n)),
      ],
    );
  }

  static bool _diacritic(int c) => (c >= 0x064B && c <= 0x065F) || c == 0x0670 || c == 0x0640;

  /// The letters of [s] without diacritics, with the hamza forms of alif, ى, ة, ؤ and ئ folded as in
  /// [HadithCollection.plain], and the position in [s] of each letter kept.
  static (String, List<int>) _letters(String s) {
    final b = StringBuffer();
    final at = <int>[];
    for (var i = 0; i < s.length; i++) {
      final c = s.codeUnitAt(i);
      if (_diacritic(c)) continue;
      var ch = s[i];
      switch (ch) {
        case 'أ' || 'إ' || 'آ' || 'ٱ':
          ch = 'ا';
        case 'ى':
          ch = 'ي';
        case 'ة':
          ch = 'ه';
        case 'ؤ':
          ch = 'و';
        case 'ئ':
          ch = 'ي';
      }
      final k = ch.codeUnitAt(0);
      if (k < 0x0621 || k > 0x064A) continue;
      b.write(ch);
      at.add(i);
    }
    return (b.toString(), at);
  }

  /// The words of [text] from the phrase [from] to the phrase [to] (both matched on letters only), exactly as
  /// written in [text] with their diacritics; null when either phrase is not found.
  static String? excerpt(String text, String from, String to) {
    final (plain, at) = _letters(text);
    final f = _letters(from).$1, t = _letters(to).$1;
    if (f.isEmpty || t.isEmpty) return null;
    final i = plain.indexOf(f);
    if (i < 0) return null;
    final j = plain.indexOf(t, i);
    if (j < 0) return null;
    var end = at[j + t.length - 1] + 1;
    while (end < text.length && _diacritic(text.codeUnitAt(end))) {
      end++;
    }
    return text.substring(at[i], end).trim();
  }

  /// The hadith numbered [e.number] in its collection whose text holds [e]'s words, and those words.
  static Future<(Hadith, String)?> resolve(RuqyahExcerpt e) async {
    final col = await HadithCollection.load(e.col);
    for (final h in col.all) {
      if (h.number != e.number) continue;
      if (excerpt(h.text, e.from, e.to) case final x?) return (h, x);
    }
    return null;
  }

  static String sourcesLabel(List<RuqyahSource> s) => s.map((x) => x.label).join(tr.listSep);

  /// Loads what the page shows: the Qur'an translation, Hisn al-Muslim and the Sahihs (with their English in the
  /// English interface), and resolves every dua and note.
  Future<RuqyahResolved> resolveAll() async {
    await Hisn.load();
    if (Lang.isEn) {
      await QuranTranslation.load().then<void>((_) {}, onError: (_) {});
      await HadithEnglish.loadAll().then<void>((_) {}, onError: (_) {});
    }
    Future<RuqyahText?> fromHadith(RuqyahExcerpt e, int count, String extra) async {
      final r = await resolve(e);
      if (r == null) return null;
      final (h, words) = r;
      return RuqyahText(words, '${e.fullLabel}${extra.isEmpty ? '' : ' — $extra'}',
          count: count, hadith: h, english: Lang.isEn ? h.english : null, englishBy: HadithEnglish.cached(e.col)?.translator);
    }

    final texts = <RuqyahText>[];
    for (final d in duas) {
      final extra = sourcesLabel(d.sources);
      if (d.hisn case final n?) {
        final dhikr = [for (final c in Hisn.chapters) ...c.items].where((x) => x.number == n).firstOrNull;
        if (dhikr == null) continue;
        texts.add(RuqyahText(dhikr.text, '${tr.hisnTitle} ${Arabic.digits(n)}: ${dhikr.source}',
            count: d.count, dhikr: dhikr, english: dhikr.english, englishBy: Hisn.english?.by));
      } else if (d.hadith case final e?) {
        if (await fromHadith(e, d.count, extra) case final t?) texts.add(t);
      }
    }
    final notes = <RuqyahText>[];
    for (final n in adab) {
      if (n.text case final text?) {
        notes.add(RuqyahText(text, n.source?.label ?? ''));
      } else if (n.hadith case final e?) {
        if (await fromHadith(e, 1, '') case final t?) notes.add(t);
      }
    }
    final proofs = <String, RuqyahText>{};
    for (final a in ayat) {
      if (a.proof case final e?) {
        if (await fromHadith(e, 1, '') case final t?) proofs[a.id] = t;
      }
    }
    return RuqyahResolved(this, texts, notes, proofs);
  }
}

class RuqyahResolved {
  final RuqyahData data;
  final List<RuqyahText> duas, adab;

  /// The hadith shown under an ayat item, by its id.
  final Map<String, RuqyahText> proofs;
  const RuqyahResolved(this.data, this.duas, this.adab, this.proofs);
}
