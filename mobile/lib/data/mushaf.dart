import 'dart:convert';

import 'package:flutter/services.dart';

/// Where one ayah sits on a printed page, in image pixels.
class AyahBox {
  final int surah, ayah;
  final List<Rect> rects;
  const AyahBox(this.surah, this.ayah, this.rects);
  bool contains(Offset p) => rects.any((r) => r.inflate(4).contains(p));
}

/// Page layout of the Madinah Mushaf (604 pages): where each page, juz and hizb quarter starts.
class MushafIndex {
  static const pageCount = 604;
  late final String base;
  // key (surah*1000+ayah) of each page's first ayah: of the plain pages, and of the tajweed-coloured ones (from the
  // 1441 print, whose page breaks differ on a few pages).
  late final List<int> _plainPages, _tajweedPages;
  /// True while the tajweed-coloured pages are shown (set by the app from its settings).
  bool Function() tajweedOn = () => false;
  List<int> get _pages => tajweedOn() ? _tajweedPages : _plainPages;
  late final List<int> _juz, _quarters;

  /// Size of the page images the ayah boxes refer to.
  double imageW = 1440, imageH = 2330;
  List<List<AyahBox>>? _ayahs, _tajweedAyahs;
  Future<void>? _ayahsLoading;
  bool get ayahsReady => _ayahs != null;

  /// Ayah positions on every page: of the plain pages (detected from their ayah-end markers) and of the
  /// tajweed-coloured pages (recorded when they were rendered by tools/tajweed_pages.js). Both are 1440 × 2330.
  Future<void> loadAyahs() => _ayahsLoading ??= () async {
        final j = jsonDecode(await rootBundle.loadString('assets/data/mushaf_ayahs.json')) as Map<String, dynamic>;
        imageW = (j['w'] as num).toDouble();
        imageH = (j['h'] as num).toDouble();
        _ayahs = _boxes(j);
        try {
          _tajweedAyahs = _boxes(jsonDecode(await rootBundle.loadString('assets/data/mushaf_tajweed_ayahs.json')));
        } catch (_) {}
      }();

  static List<List<AyahBox>> _boxes(Map<String, dynamic> j) => [
        for (final page in j['pages'] as List)
          [
            for (final a in page as List)
              AyahBox(a[0], a[1], [
                for (var i = 0; i + 3 < (a[2] as List).length; i += 4)
                  Rect.fromLTRB((a[2][i] as num).toDouble(), (a[2][i + 1] as num).toDouble(),
                      (a[2][i + 2] as num).toDouble(), (a[2][i + 3] as num).toDouble()),
              ]),
          ],
      ];

  List<AyahBox> ayahsOn(int page, {bool tajweed = false}) {
    final all = tajweed ? _tajweedAyahs : _ayahs;
    return all == null ? const [] : all[page - 1];
  }

  Future<void> load() async {
    final j = jsonDecode(await rootBundle.loadString('assets/data/mushaf.json')) as Map<String, dynamic>;
    int key(dynamic e) => (e[0] as int) * 1000 + (e[1] as int);
    base = j['base'];
    _plainPages = (j['pages'] as List).map(key).toList();
    _tajweedPages = (j['tajweed_pages'] as List?)?.map(key).toList() ?? _plainPages;
    _juz = (j['juz'] as List).map(key).toList();
    _quarters = (j['quarters'] as List).map(key).toList();
  }

  static int _floor(List<int> starts, int k) {
    var lo = 0, hi = starts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (starts[mid] <= k) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  String url(int page) => '$base${page.toString().padLeft(3, '0')}.png';

  /// The page (1..604) that holds an ayah.
  int pageOf(int surah, int ayah) => _floor(_pages, surah * 1000 + ayah) + 1;

  /// First ayah on a page, as (surah, ayah).
  (int, int) startOf(int page) {
    final k = _pages[page - 1];
    return (k ~/ 1000, k % 1000);
  }

  /// Surah shown at the top of a page (the one its first line belongs to).
  int surahOf(int page) => _pages[page - 1] ~/ 1000;

  int juzOf(int page) => _floor(_juz, _pages[page - 1]) + 1;

  /// Hizb number (1..60) and the quarter (0..3) the page starts in.
  (int, int) hizbOf(int page) {
    final q = _floor(_quarters, _pages[page - 1]);
    return (q ~/ 4 + 1, q % 4);
  }

  /// First ayah of a juz, as (surah, ayah).
  (int, int) juzStart(int juz) => (_juz[juz - 1] ~/ 1000, _juz[juz - 1] % 1000);

  int juzStartPage(int juz) => pageOf(_juz[juz - 1] ~/ 1000, _juz[juz - 1] % 1000);
}
