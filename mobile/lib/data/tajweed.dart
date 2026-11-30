import 'dart:convert';
import 'dart:ui' show Color;

import 'package:archive/archive.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../l10n/l10n.dart';

/// A tajweed rule of the colour key: its names, colour and explanation. [def] is quoted from «هداية القاري إلى
/// تجويد كلام الباري» (المرصفي) on islamweb.net ([url] = its page; condensed quotes are joined with « … »);
/// [defEn] translates that quote for the English interface.
class TajweedRule {
  final int index;
  final String id, ar, en, def, defEn, url;
  final Color color;
  const TajweedRule(this.index, this.id, this.ar, this.en, this.color, this.def, this.defEn, this.url);

  /// The rule's name in the interface language.
  String get name => Lang.isEn ? en : ar;
}

/// One coloured range of an ayah: [start]–[end] are code-unit offsets in the ayah text of quran.json.
class TajweedMark {
  final TajweedRule rule;
  final int start, end;
  const TajweedMark(this.rule, this.start, this.end);
}

/// The tajweed colouring of the Quran (assets/data/tajweed.json.gz, built by tools/build_tajweed.py from
/// cpfair/quran-tajweed — CC BY 4.0 — mapped onto quran.json). Loaded lazily and once.
class Tajweed {
  static const asset = 'assets/data/tajweed.json.gz';
  static Future<Tajweed>? _loading;

  final String name, data, dataUrl, via, book, bookEn;
  final List<TajweedRule> rules;
  /// Per surah and ayah: the flat [rule, start, end, …] triples, or null when the ayah could not be aligned.
  final List<List<List<int>?>> _a;
  Tajweed(this.name, this.data, this.dataUrl, this.via, this.book, this.bookEn, this.rules, this._a);

  /// The data once loaded (null before), so a card can show it without waiting a frame.
  static Tajweed? loaded;

  static Future<Tajweed> load() => _loading ??= _load().then((t) => loaded = t).catchError((Object e) {
        _loading = null;
        throw e;
      });

  static Future<Tajweed> _load() async {
    final bytes = (await rootBundle.load(asset)).buffer.asUint8List();
    return parse(utf8.decode(const GZipDecoder().decodeBytes(bytes)));
  }

  static Tajweed parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    final rules = [
      for (final (i, r) in (j['rules'] as List).indexed)
        TajweedRule(i, r['id'] as String, r['ar'] as String, r['en'] as String,
            Color(0xFF000000 | int.parse(r['color'] as String, radix: 16)), r['def'] as String, r['def_en'] as String,
            r['url'] as String)
    ];
    return Tajweed(j['name'] as String, j['data'] as String, j['data_url'] as String, j['via'] as String,
        j['book'] as String, j['book_en'] as String, rules, [
      for (final s in j['a'] as List) [for (final a in s as List) a == null ? null : (a as List).cast<int>()]
    ]);
  }

  int get surahCount => _a.length;
  int ayahCount(int surah) => _a[surah - 1].length;

  /// Whether the ayah has a colouring (false for the few ayat whose spelling differs from the annotated text).
  bool has(int surah, int ayah) => _a[surah - 1][ayah - 1] != null;

  /// The ayah's coloured ranges, in order ([] when it has none or could not be aligned).
  List<TajweedMark> of(int surah, int ayah) {
    final a = _a[surah - 1][ayah - 1];
    if (a == null) return const [];
    return [for (var i = 0; i + 2 < a.length; i += 3) TajweedMark(rules[a[i]], a[i + 1], a[i + 2])];
  }

  /// The ayah text cut into runs: each run is plain (rule null) or coloured by one rule. Where two ranges overlap
  /// (rare: a ghunnah inside an idgham…), the later one colours the shared letters.
  static List<(String, TajweedMark?)> runs(String text, List<TajweedMark> marks) {
    final by = List<TajweedMark?>.filled(text.length, null);
    for (final m in marks) {
      for (var i = m.start; i < m.end && i < text.length; i++) {
        by[i] = m;
      }
    }
    final out = <(String, TajweedMark?)>[];
    var start = 0;
    for (var i = 1; i <= text.length; i++) {
      if (i == text.length || by[i] != by[start]) {
        out.add((text.substring(start, i), by[start]));
        start = i;
      }
    }
    return out;
  }
}
