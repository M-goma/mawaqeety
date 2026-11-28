import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart' show rootBundle;

/// The meanings of the Quran in English: Saheeh International (Tanzil.net «en.sahih»), shown under the Arabic ayah
/// only when the interface is English (never instead of it). assets/data/quran_en_sahih.json.gz, built and checked
/// against two other copies by tools/build_translations.py; source and terms in assets/data/TAFSIR_SOURCES.txt.
class QuranTranslation {
  static const asset = 'assets/data/quran_en_sahih.json.gz';
  static Future<QuranTranslation>? _loading;

  /// The loaded translation, once [load] has finished (null before).
  static QuranTranslation? loaded;

  /// «Saheeh International», the publisher line, the copy it came from, its page and the terms of use.
  final String name, source, via, url, terms;
  final List<List<String>> t;
  late final List<List<String>> lower = [for (final s in t) [for (final a in s) a.toLowerCase()]];
  QuranTranslation(this.name, this.source, this.via, this.url, this.terms, this.t);

  static Future<QuranTranslation> load() => _loading ??= _load().then((t) => loaded = t).catchError((Object e) {
        _loading = null;
        throw e;
      });

  static Future<QuranTranslation> _load() async {
    final bytes = (await rootBundle.load(asset)).buffer.asUint8List();
    return parse(utf8.decode(const GZipDecoder().decodeBytes(bytes)));
  }

  static QuranTranslation parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    return QuranTranslation(j['name'] as String, j['src'] as String, (j['via'] ?? '') as String, (j['url'] ?? '') as String,
        (j['terms'] ?? '') as String, [for (final s in j['t'] as List) [for (final a in s as List) a as String]]);
  }

  String of(int surah, int ayah) => t[surah - 1][ayah - 1];

  /// Ayat whose translation has the English [query]'s words (see [EnglishSearch]), best first: (score, surah, ayah).
  /// [full] are those with every word; [partial] those missing one (for two words or more).
  ({List<(int, int, int)> full, List<(int, int, int)> partial}) search(String query) {
    final kw = EnglishSearch.keywords(query);
    final full = <(int, int, int)>[], partial = <(int, int, int)>[];
    if (kw.isEmpty) return (full: full, partial: partial);
    final phrase = EnglishSearch.words(query).join(' ');
    for (var s = 1; s <= lower.length; s++) {
      for (var a = 1; a <= lower[s - 1].length; a++) {
        final v = lower[s - 1][a - 1];
        var score = 0, found = 0;
        for (final k in kw) {
          if (EnglishSearch.has(v, k)) {
            found++;
            score += 3;
          }
        }
        if (found == kw.length) {
          if (kw.length > 1 && v.contains(phrase)) score += 10;
          full.add((score, s, a));
        } else if (kw.length > 1 && found == kw.length - 1) {
          partial.add((score, s, a));
        }
      }
    }
    return (full: full, partial: partial);
  }
}

/// Word matching for English searches of the translation (and the English tafsir): lower-case words without
/// common question words, cut to a stem so «patience» also finds «patient» and «patiently», «mercy» «merciful».
class EnglishSearch {
  static const _stop = {
    'how', 'do', 'does', 'did', 'i', 'can', 'could', 'the', 'a', 'an', 'to', 'my', 'me', 'is', 'are', 'am', 'where',
    'what', 'which', 'in', 'on', 'of', 'for', 'it', 'its', 'and', 'or', 'with', 'from', 'this', 'that', 'there', 'please',
    'about', 'verse', 'verses', 'ayah', 'ayat', 'aya', 'quran', 'qur\'an', 'koran', 'say', 'says', 'said', 'tell', 'show',
    'tafsir', 'tafseer', 'meaning', 'explain', 'explanation', 'sabeel', 'want', 'need', 'you', 'your', 'be', 'by', 'at',
    'who', 'whom', 'why', 'when', 'was', 'were', 'has', 'have', 'had', 'not', 'no', 'as', 'so', 'than', 'then', 'they',
    'them', 'their', 'he', 'his', 'him', 'she', 'her', 'we', 'our', 'us', 'find', 'search', 'look', 'give',
  };

  /// The query's words, lower case, in order.
  static List<String> words(String s) => [
        for (final w in s.toLowerCase().replaceAll('’', "'").split(RegExp(r"[^a-z0-9']+")))
          if (w.replaceAll("'", '').isNotEmpty) w.replaceAll(RegExp(r"^'+|'+$"), ''),
      ];

  /// The query's search stems (stop words removed, each once).
  static List<String> keywords(String query) =>
      {for (final w in words(query)) if (!_stop.contains(w) && !RegExp(r'^\d+$').hasMatch(w)) stem(w)}
          .where((w) => w.length >= 2)
          .toList();

  static const _suffixes = [
    'fulness', 'ness', 'ments', 'ment', 'ings', 'ing', 'ence', 'ance', 'ents', 'ent', 'ants', 'ant', 'ers',
    'er', 'ies', 'ied', 'ed', 'es', 'ly', 's', 'y',
  ];

  /// «patience» → «pati», «prayers» → «pray», «forgiveness» → «forgive», «mercy» → «merc»: a stem of at least
  /// four letters (shorter words are kept whole).
  static String stem(String w) {
    w = w.replaceAll("'", '');
    if (w.endsWith('s') && w.length > 4 && !w.endsWith('ss')) w = w.substring(0, w.length - 1);
    for (final s in _suffixes) {
      if (w.endsWith(s) && w.length - s.length >= 4) return w.substring(0, w.length - s.length);
    }
    return w;
  }

  static final _re = <String, RegExp>{};

  /// True when lower-case [text] has a word that starts with [stem] (a stem of three letters or less must be the
  /// whole word).
  static bool has(String text, String stem) =>
      (_re[stem] ??= RegExp('(^|[^a-z])${RegExp.escape(stem)}${stem.length <= 3 ? r'($|[^a-z])' : ''}')).hasMatch(text);
}
