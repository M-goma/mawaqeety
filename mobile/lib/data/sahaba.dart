import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// One companion: the opening of his or her entry in «سير أعلام النبلاء» (al-Dhahabi), quoted as written.
class Sahabi {
  final String id, name, head, group, url;
  final List<String> bio;

  /// The entry goes on beyond the quoted opening (read it in full at [url]).
  final bool more;
  const Sahabi(this.id, this.name, this.head, this.bio, this.more, this.group, this.url);

  /// «صغار الصحابة» in the book (those who were young in the Prophet's ﷺ lifetime), else the senior companions.
  bool get young => group == 'sighar';
}

/// «سير الصحابة» (assets/data/sahaba.json, built by tools/content/build_sahaba.py from islamweb.net's copy of the
/// book: book 60, the companions' part, 313 entries).
class SahabaData {
  static const asset = 'assets/data/sahaba.json';
  final String source, sourceUrl, note;
  final List<Sahabi> list;
  SahabaData(this.source, this.sourceUrl, this.note, this.list);

  static Future<SahabaData>? _loading;
  static Future<SahabaData> load() => _loading ??= rootBundle.loadString(asset).then(parse);

  static SahabaData parse(String s) {
    final j = jsonDecode(s) as Map<String, dynamic>;
    return SahabaData(j['source'], j['sourceUrl'], j['note'], [
      for (final e in j['list'] as List)
        Sahabi(e['id'], e['name'], e['head'], [for (final b in e['bio'] as List) b as String], e['more'] == true,
            e['group'], e['url']),
    ]);
  }
}
