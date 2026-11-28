import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../core/arabic.dart';
import '../l10n/l10n.dart';

/// «حصن المسلم» (assets/data/hisn.json, built by tools/build_hisn.py): the book's chapters, numbered as in the
/// book, with each dhikr's text, repetition count, virtue, the book's takhrij and grading.
/// Chapter 27 (أذكار الصباح والمساء) is kept once, in the «الأذكار» tab ([HisnChapter.link] == 'adhkar').
class HisnPart {
  /// Plain text, or a Qur'an quotation: surah, first and last ayah ([partial]: part of an ayah, shown as quoted).
  final String text;
  final (int, int, int)? quran;
  final bool partial;
  const HisnPart(this.text, this.quran, this.partial);
}

/// A hadith of the two Sahihs located in the app's own data: collection id, hadith number and a phrase of the
/// dhikr found in it (checked by test/hisn_test.dart).
class HisnRef {
  final String col, key;
  final int number;
  const HisnRef(this.col, this.number, this.key);
  String get label => '${col == 'bukhari' ? tr.bukhariShort : tr.muslimShort} ${Arabic.digits(number)}';
}

class HisnDhikr {
  final HisnChapter chapter;

  /// The book's number of the dhikr (1–267); null in «فضل الذكر».
  final int? number;
  final String text, virtue, takhrij, grade;
  final int count;
  final List<HisnPart> parts;
  final List<HisnRef> refs;
  HisnDhikr(this.chapter, this.number, this.text, this.count, this.virtue, this.takhrij, this.grade, this.parts, this.refs);

  /// «البخاري مع الفتح ١١/١١٣ ومسلم … (البخاري ٦٣١٢، مسلم ٢٧١١) — في الصحيحين»: Arabic-Indic numerals throughout,
  /// so a volume/page such as «٤/٢٠٨٣» stays one run in right-to-left text.
  String get source {
    final b = StringBuffer(takhrij.isEmpty ? Hisn.bookSource : Arabic.digits(takhrij));
    if (refs.isNotEmpty) b.write(' (${refs.map((r) => r.label).join(tr.listSep)})');
    if (grade.isNotEmpty) b.write(' — $grade');
    return b.toString();
  }

  late final String searchKey = Arabic.searchKey(text);

  /// The English of hisnmuslim.com for this dhikr (English interface, after [Hisn.load]); null in «فضل الذكر».
  String? get english => number == null ? null : Hisn.english?.items[chapter.number]?[number!];
}

class HisnChapter {
  final int number;
  final String title, topic;
  final String? link;
  final List<String> urls, sources;
  late final List<HisnDhikr> items;
  HisnChapter(this.number, this.title, this.topic, this.link, this.urls, this.sources);

  /// The chapter-level takhrij, with Arabic-Indic numerals as in [HisnDhikr.source].
  String get sourcesText => Arabic.digits(sources.join(' • '));

  /// «١٢. دعاء الذهاب إلى المسجد»; «فضل الذكر» has no number in the book.
  String get heading => number == 0 ? title : '${Arabic.digits(number)}. $title';

  /// The chapter's title in hisnmuslim.com's English (English interface, after [Hisn.load]), else null.
  String? get titleEn => Hisn.english?.titles[number];

  /// The heading in the interface language: «12. Invocation for going to the mosque» in English.
  String get headingLocal => titleEn == null ? heading : '${Arabic.digits(number)}. $titleEn';
  late final String searchKey = Arabic.searchKey(title);
}

class HisnTopic {
  final String id, title, emoji;
  const HisnTopic(this.id, this.title, this.emoji);
}

/// The English of «حصن المسلم» from hisnmuslim.com (assets/data/hisn_en.json, built by
/// tools/build_translations_en.py, which checks each chapter's dhikr numbers, counts and Arabic against hisn.json):
/// chapter titles and one text per dhikr number. Loaded only for the English interface.
class HisnEnglish {
  static const asset = 'assets/data/hisn_en.json';
  final String by;
  final Map<int, String> titles;
  final Map<int, Map<int, String>> items;
  const HisnEnglish(this.by, this.titles, this.items);

  factory HisnEnglish.parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    final ch = (j['chapters'] as Map<String, dynamic>).map((k, v) => MapEntry(int.parse(k), v as Map<String, dynamic>));
    return HisnEnglish(j['by'] as String, {for (final e in ch.entries) e.key: e.value['title'] as String}, {
      for (final e in ch.entries)
        e.key: (e.value['items'] as Map<String, dynamic>).map((k, v) => MapEntry(int.parse(k), v as String)),
    });
  }
}

class Hisn {
  static String bookSource = '';
  static List<HisnTopic> topics = const [];
  static List<HisnChapter> chapters = const [];

  static HisnEnglish? _english;

  /// The English translation, only while the interface is English (loaded by [load]).
  static HisnEnglish? get english => Lang.isEn ? _english : null;

  static Future<void> load() async {
    if (chapters.isEmpty) parse(await rootBundle.loadString('assets/data/hisn.json'));
    if (Lang.isEn && _english == null) _english = HisnEnglish.parse(await rootBundle.loadString(HisnEnglish.asset));
  }

  static void parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    bookSource = j['source'] as String;
    topics = [for (final t in j['topics'] as List) HisnTopic(t['id'], t['title'], t['emoji'])];
    chapters = [
      for (final c in j['chapters'] as List)
        () {
          final ch = HisnChapter(c['n'], c['title'], c['topic'], c['link'], [for (final u in c['url'] as List) u as String],
              [for (final s in (c['sources'] as List?) ?? const []) s as String]);
          ch.items = [
            for (final d in (c['items'] as List?) ?? const [])
              HisnDhikr(
                ch,
                d['n'],
                d['text'],
                d['count'] ?? 1,
                d['virtue'] ?? '',
                d['takhrij'] ?? '',
                d['grade'] ?? '',
                [
                  for (final p in (d['parts'] as List?) ?? const [])
                    p['q'] == null
                        ? HisnPart(p['t'], null, false)
                        : HisnPart(p['src'], (p['q'][0] as int, p['q'][1] as int, p['q'][2] as int), p['part'] == true),
                ],
                [for (final r in (d['refs'] as List?) ?? const []) HisnRef(r['col'], r['n'], r['key'])],
              ),
          ];
          return ch;
        }(),
    ];
  }

  static HisnChapter? byNumber(int n) => chapters.where((c) => c.number == n).firstOrNull;

  /// Chapters whose title has every word of [q], then chapters with a dhikr that has them.
  static List<(HisnChapter, HisnDhikr?)> search(String q) {
    if (english != null && RegExp('[a-zA-Z]').hasMatch(q) && !RegExp('[\u0600-\u06FF]').hasMatch(q)) return _searchEnglish(q);
    final words = Arabic.searchKey(q).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];
    final out = <(HisnChapter, HisnDhikr?)>[
      for (final c in chapters)
        if (words.every(c.searchKey.contains)) (c, null),
    ];
    for (final c in chapters) {
      for (final d in c.items) {
        if (words.every(d.searchKey.contains)) out.add((c, d));
      }
    }
    return out;
  }

  /// English letters (English interface): the English chapter titles, then the English adhkar.
  static List<(HisnChapter, HisnDhikr?)> _searchEnglish(String q) {
    final words = q.toLowerCase().split(RegExp('[^a-z0-9]+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];
    bool has(String? t) => t != null && words.every(t.toLowerCase().contains);
    return [
      for (final c in chapters)
        if (has(c.titleEn)) (c, null),
      for (final c in chapters)
        for (final d in c.items)
          if (has(d.english)) (c, d),
    ];
  }
}
