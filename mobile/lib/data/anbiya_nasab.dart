import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class NasabQuote {
  final String text, ref;
  const NasabQuote(this.text, this.ref);
}

/// A prophet's lineage, as quoted: [lineage] from «البداية والنهاية» (Ibn Kathir) at [sourceUrl], with the ayat
/// that name the relation. [parent] places him in the tree (the prophet his lineage goes back to), or null.
class ProphetNasab {
  final String id, name;
  final String? parent, lineage, sourceLabel, sourceUrl;
  final List<NasabQuote> quran;
  const ProphetNasab(this.id, this.name, this.parent, this.lineage, this.quran, this.sourceLabel, this.sourceUrl);
}

/// «أنساب الأنبياء» (assets/data/anbiya_nasab.json, built by tools/content/build_anbiya_nasab.py: every lineage is
/// cut word for word from islamweb.net's copy of al-Bidaya wa al-Nihaya, book 59; the ayat from quran.json).
class AnbiyaNasab {
  static const asset = 'assets/data/anbiya_nasab.json';
  final String source, sourceUrl;
  final List<ProphetNasab> prophets;
  AnbiyaNasab(this.source, this.sourceUrl, this.prophets);

  static Future<AnbiyaNasab>? _loading;
  static Future<AnbiyaNasab> load() => _loading ??= rootBundle.loadString(asset).then(parse);

  static AnbiyaNasab parse(String s) {
    final j = jsonDecode(s) as Map<String, dynamic>;
    return AnbiyaNasab(j['source'], j['sourceUrl'], [
      for (final p in j['prophets'] as List)
        ProphetNasab(p['id'], p['name'], p['parent'], p['lineage'],
            [for (final q in p['quran'] as List) NasabQuote(q['text'], q['ref'])],
            p['source']?['label'], p['source']?['url']),
    ]);
  }

  /// The prophets whose lineage goes back to [id] (or the roots, for null), in the book's order.
  List<ProphetNasab> childrenOf(String? id) => [for (final p in prophets) if (p.parent == id) p];
}
