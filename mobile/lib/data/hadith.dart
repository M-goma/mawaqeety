import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/arabic.dart';
import '../l10n/l10n.dart';

/// One hadith: book number, the common hadith number, the full text (with its chain) and where the
/// companion's narration starts (−1 = show the full text).
class Hadith {
  final HadithCollection col;
  final int index, book, number, matnStart;
  final String text;
  const Hadith(this.col, this.index, this.book, this.number, this.text, this.matnStart);

  bool get hasMatn => matnStart > 0;
  String get matn => hasMatn ? text.substring(matnStart) : text;
  /// Stable id for bookmarks: collection and position in the data file.
  String get key => '${col.id}:$index';
  String get ref => '${col.name} • ${col.bookName(book)}';

  /// The published English translation of this hadith, once [HadithEnglish.load] has loaded it (English interface).
  String? get english => HadithEnglish.cached(col.id)?.of(this);
}

/// The published English of the two Sahihs (Muhammad Muhsin Khan's al-Bukhari, Abdul Hamid Siddiqui's Muslim), from
/// the same project and rows as the Arabic: `assets/data/hadith_<id>_en.json.gz`, built by
/// tools/build_translations_en.py — one text per row of `hadith_<id>.json.gz`, with that row's number to check against.
/// Loaded only when the interface is English; shown under the Arabic, never instead of it.
class HadithEnglish {
  final String id, translator, source;
  final List<int> numbers;
  final List<String> texts;
  HadithEnglish._(this.id, this.translator, this.source, this.numbers, this.texts);

  static String asset(String id) => 'assets/data/hadith_${id}_en.json.gz';

  static final Map<String, Future<HadithEnglish>> _loading = {};
  static final Map<String, HadithEnglish> _loaded = {};

  static HadithEnglish? cached(String id) => _loaded[id];

  static Future<HadithEnglish> load(String id) => _loading[id] ??= () async {
        final bytes = (await rootBundle.load(asset(id))).buffer.asUint8List();
        final e = parse(utf8.decode(const GZipDecoder().decodeBytes(bytes)));
        return _loaded[id] = e;
      }();

  /// Loads both translations (for «سبيل» and the hadith pages in the English interface).
  static Future<void> loadAll() => Future.wait([for (final id in HadithCollection.ids) load(id)]);

  static HadithEnglish parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    return HadithEnglish._(j['id'], j['translator'], j['source'], [for (final n in j['n'] as List) n as int],
        [for (final t in j['t'] as List) t as String]);
  }

  /// The English of [h], or null when its row does not line up (a stale or missing translation file).
  String? of(Hadith h) => h.index < texts.length && numbers[h.index] == h.number ? texts[h.index] : null;

  late final List<String> _lower = [for (final t in texts) t.toLowerCase()];

  /// Rows of [col] whose English has a word starting with each of [words] (lower case), up to [max].
  List<Hadith> search(HadithCollection col, List<String> words, {int max = 60}) {
    final out = <Hadith>[];
    if (words.isEmpty) return out;
    final res = [for (final w in words) RegExp('(^|[^a-z])${RegExp.escape(w)}')];
    for (var i = 0; i < col.all.length && i < _lower.length && out.length < max; i++) {
      if (numbers[i] == col.all[i].number && res.every((r) => r.hasMatch(_lower[i]))) out.add(col.all[i]);
    }
    return out;
  }
}

/// صحيح البخاري / صحيح مسلم (assets/data/hadith_<id>.json.gz, built by tools/build_hadith.py).
class HadithCollection {
  final String id, name;
  final List<(int, String)> books;
  late final List<Hadith> all;
  final Map<int, int> _bookCounts = {};
  HadithCollection._(this.id, this.name, this.books);

  /// The collection's name in the interface language (Sahih al-Bukhari, Sahih Muslim).
  String get label => Lang.isAr ? name : (id == 'bukhari' ? tr.bukhari : tr.muslim);

  static final Map<String, HadithCollection> _cache = {};
  static const ids = ['bukhari', 'muslim'];

  static Future<HadithCollection> load(String id) async {
    final c = _cache[id];
    if (c != null) return c;
    final bytes = (await rootBundle.load('assets/data/hadith_$id.json.gz')).buffer.asUint8List();
    final j = jsonDecode(utf8.decode(const GZipDecoder().decodeBytes(bytes))) as Map<String, dynamic>;
    final col = HadithCollection._(id, j['name'], [for (final b in j['books'] as List) (b[0] as int, b[1] as String)]);
    final rows = j['h'] as List;
    col.all = [for (var i = 0; i < rows.length; i++) Hadith(col, i, rows[i][0], rows[i][1], rows[i][2], rows[i][3])];
    for (final h in col.all) {
      col._bookCounts[h.book] = (col._bookCounts[h.book] ?? 0) + 1;
    }
    return _cache[id] = col;
  }

  String bookName(int n) => tr.bookN(books.firstWhere((b) => b.$1 == n, orElse: () => (n, '')).$2);
  int bookCount(int n) => _bookCounts[n] ?? 0;
  List<Hadith> inBook(int n) => all.where((h) => h.book == n).toList();

  static final _diacritics = RegExp('[ً-ْٰـ]');
  static String plain(String s) => s
      .replaceAll(_diacritics, '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي');

  late final List<String> _plain = [for (final h in all) plain(h.text)];

  List<Hadith> search(String q, {int max = 150}) {
    final words = plain(q.trim()).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];
    final out = <Hadith>[];
    for (var i = 0; i < all.length && out.length < max; i++) {
      if (words.every(_plain[i].contains)) out.add(all[i]);
    }
    return out;
  }

  /// A short hadith with the Prophet's ﷺ own words: five a day, a new one with each prayer ([slot] 0–4).
  Hadith ofDay(DateTime day, [int slot = 0]) {
    final pool = _dailyPool ??= all.where((h) => h.hasMatn && h.matn.length >= 70 && h.matn.length <= 330 && h.matn.contains('"')).toList();
    final n = DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ 86400000;
    return pool[((n * 5 + slot) * 7919) % pool.length];
  }

  List<Hadith>? _dailyPool;
}

String hadithCount(int n) {
  if (n == 1) return tr.hadithOne;
  if (n == 2) return tr.hadithTwo;
  return n <= 10 ? tr.hadithsFew(Arabic.digits(n)) : tr.hadithsMany(Arabic.digits(n));
}

/// Finds a saved hadith from its [Hadith.key].
Future<Hadith?> hadithByKey(String key) async {
  final p = key.split(':');
  if (p.length != 2 || !HadithCollection.ids.contains(p[0])) return null;
  final c = await HadithCollection.load(p[0]);
  final i = int.tryParse(p[1]) ?? -1;
  return i >= 0 && i < c.all.length ? c.all[i] : null;
}
