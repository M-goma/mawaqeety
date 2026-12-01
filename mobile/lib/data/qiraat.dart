import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../l10n/l10n.dart';

/// A riwayah of «المصحف بالروايات»: its text (`assets/data/qiraat/<id>.json.gz`, built by tools/build_qiraat.py from
/// the King Fahd Glorious Quran Printing Complex data, verbatim) and the KFGQPC Uthmanic font made for it. Each
/// riwayah keeps its own ayah numbering ([count] ayat).
class Riwayah {
  final String id, family;
  final int count;
  const Riwayah(this.id, this.family, this.count);

  String get asset => 'assets/data/qiraat/$id.json.gz';

  /// «ورش عن نافع» — in the interface language.
  String get name => switch (id) {
        'hafs' => tr.riwayahHafs,
        'shouba' => tr.riwayahShouba,
        'warsh' => tr.riwayahWarsh,
        'qaloon' => tr.riwayahQaloon,
        'doori' => tr.riwayahDoori,
        'soosi' => tr.riwayahSoosi,
        'bazzi' => tr.riwayahBazzi,
        _ => tr.riwayahQumbul,
      };

  /// Ayah counting the riwayah follows in the KFGQPC edition.
  String get counting => switch (id) {
        'hafs' || 'shouba' => tr.countKufi,
        'warsh' || 'qaloon' => tr.countMadaniLast,
        'bazzi' || 'qumbul' => tr.countMakki,
        _ => tr.countKfgqpc,
      };

  bool get isHafs => id == 'hafs';
}

/// A font for Hafs in the text Mushaf. KFGQPC's goes with its own Hafs text; Amiri Quran and Scheherazade New
/// with the app's Hafs text (quran.json, QuranEnc), which they are built for.
class QuranFont {
  final String id, family;
  const QuranFont(this.id, this.family);

  String get name => switch (id) {
        'amiri' => tr.fontAmiri,
        'scheherazade' => tr.fontScheherazade,
        _ => tr.fontKfgqpc,
      };

  bool get kfgqpc => id == 'kfgqpc';
}

/// The text of one riwayah, per surah and ayah.
class RiwayahText {
  final Riwayah riwayah;
  final List<List<String>> surahs;
  /// For each ayah: the Hafs ayah with exactly the same start and end, or 0 (boundaries differ).
  final List<List<int>> _hafs;
  RiwayahText(this.riwayah, this.surahs, this._hafs);

  int get count => surahs.fold(0, (n, s) => n + s.length);

  /// The Hafs ayah number of [ayah] in [surah] (same start and end), or null when the numbering differs there.
  int? hafsAyah(int surah, int ayah) {
    final h = _hafs[surah - 1][ayah - 1];
    return h == 0 ? null : h;
  }

  /// The ayah text without KFGQPC's trailing no-break space and ayah number (drawn as the ayah-end mark).
  static String bare(String text) => text.replaceFirst(RegExp(r'[  ]*[٠-٩]+\s*$'), '');

  /// Whether the basmala is ayah 1 of al-Fatihah in this riwayah's counting (Kufi and Makki counts).
  bool get fatihaBasmalaIsAyah => surahs[0][0].startsWith('بِسۡمِ') || surahs[0][0].startsWith('بِسْمِ');

  /// The basmala as written in this riwayah, quoted from its own text of an-Naml 27:30 («…وَإِنَّهُۥ بِسۡمِ …»).
  late final String basmala = () {
    final t = bare(surahs[26][29]);
    final i = t.indexOf(RegExp('بِس[ْۡ]مِ'));
    return t.substring(i).trim();
  }();

  static RiwayahText parse(Riwayah r, String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    return RiwayahText(
      r,
      [for (final s in j['surahs'] as List) [for (final a in s as List) a as String]],
      [for (final s in j['hafs'] as List) [for (final a in s as List) a as int]],
    );
  }
}

class Qiraat {
  static const riwayat = [
    Riwayah('hafs', 'KFGQPC Hafs', 6236),
    Riwayah('shouba', 'KFGQPC Shouba', 6236),
    Riwayah('warsh', 'KFGQPC Warsh', 6214),
    Riwayah('qaloon', 'KFGQPC Qaloon', 6214),
    Riwayah('doori', 'KFGQPC Doori', 6217),
    Riwayah('soosi', 'KFGQPC Soosi', 6217),
    Riwayah('bazzi', 'KFGQPC Bazzi', 6220),
    Riwayah('qumbul', 'KFGQPC Qumbul', 6220),
  ];

  static const fonts = [
    QuranFont('kfgqpc', 'KFGQPC Hafs'),
    QuranFont('amiri', 'AmiriQuran'),
    QuranFont('scheherazade', 'ScheherazadeNew'),
  ];

  static Riwayah riwayah(String id) => riwayat.firstWhere((r) => r.id == id, orElse: () => riwayat.first);
  static QuranFont font(String id) => fonts.firstWhere((f) => f.id == id, orElse: () => fonts.first);

  static final _loading = <String, Future<RiwayahText>>{};

  static Future<RiwayahText> load(String id) {
    final r = riwayah(id);
    return _loading[r.id] ??= () async {
      final bytes = (await rootBundle.load(r.asset)).buffer.asUint8List();
      return RiwayahText.parse(r, utf8.decode(const GZipDecoder().decodeBytes(bytes)));
    }()
        .catchError((Object e) {
      _loading.remove(r.id);
      throw e;
    });
  }
}
