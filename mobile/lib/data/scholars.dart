import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';

/// علماء ودعاة (assets/data/scholars.json): a short sourced biography of each scholar or preacher and links to
/// their OFFICIAL channels and websites only. Nothing of theirs is bundled or re-hosted: «أحدث المقاطع» is read
/// at runtime from the public YouTube feed of the official channel ([YoutubeFeed]) and opens in YouTube.
///
/// TO ADD A SCHOLAR: add one object to assets/data/scholars.json (see its "about.how_to_add"). Every link needs
/// `official: true` and `verified_by` (the pages that show it is theirs); test/scholars_test.dart checks this.
class BiL {
  final String ar, en;
  const BiL(this.ar, this.en);
  factory BiL.fromJson(Map<String, dynamic> j) => BiL(j['ar'] as String, j['en'] as String);

  /// The text in the interface language.
  String get l => Lang.isEn && en.isNotEmpty ? en : ar;
}

class ScholarSource {
  final String labelAr, labelEn, url;
  const ScholarSource(this.labelAr, this.labelEn, this.url);
  factory ScholarSource.fromJson(Map<String, dynamic> j) =>
      ScholarSource(j['label_ar'] as String, j['label_en'] as String, j['url'] as String);
  String get label => Lang.isEn ? labelEn : labelAr;
}

/// An official link (website, social page or playlist) with the pages that verified it.
class ScholarLink {
  final String kind, url, labelAr, labelEn, note;
  final bool official;
  final List<String> verifiedBy;
  const ScholarLink({
    required this.kind,
    required this.url,
    required this.labelAr,
    required this.labelEn,
    required this.official,
    required this.verifiedBy,
    this.note = '',
  });
  factory ScholarLink.fromJson(Map<String, dynamic> j) => ScholarLink(
        kind: j['kind'] as String? ?? 'link',
        url: j['url'] as String,
        labelAr: j['label_ar'] as String,
        labelEn: j['label_en'] as String,
        official: j['official'] == true,
        verifiedBy: [for (final v in (j['verified_by'] as List? ?? const [])) v as String],
        note: j['note'] as String? ?? '',
      );
  String get label => Lang.isEn ? labelEn : labelAr;
}

class ScholarChannel {
  final String channelId, url, name, note;
  final bool official;
  final List<String> verifiedBy;
  const ScholarChannel(this.channelId, this.url, this.name, this.official, this.verifiedBy, [this.note = '']);
  factory ScholarChannel.fromJson(Map<String, dynamic> j) => ScholarChannel(
        j['channel_id'] as String,
        j['url'] as String,
        j['name'] as String? ?? '',
        j['official'] == true,
        [for (final v in (j['verified_by'] as List? ?? const [])) v as String],
        j['note'] as String? ?? '',
      );

  /// The public Atom feed of the channel's latest uploads.
  String get feedUrl => 'https://www.youtube.com/feeds/videos.xml?channel_id=$channelId';
}

class Scholar {
  final String id;
  final BiL name, title, bio;
  final ScholarSource bioSource;
  final bool deceased;
  final ScholarChannel? youtube;
  final List<ScholarLink> links, playlists;

  /// Where to read or find their work (external pages, not official channels; the content stays with its owners).
  final List<ScholarLink> references;
  final List<String> keywords;
  const Scholar({
    required this.id,
    required this.name,
    required this.title,
    required this.bio,
    required this.bioSource,
    required this.deceased,
    required this.youtube,
    required this.links,
    this.references = const [],
    required this.playlists,
    required this.keywords,
  });

  factory Scholar.fromJson(Map<String, dynamic> j) {
    final bio = j['bio'] as Map<String, dynamic>;
    final yt = j['youtube'] as Map<String, dynamic>?;
    return Scholar(
      id: j['id'] as String,
      name: BiL.fromJson(j['name'] as Map<String, dynamic>),
      title: BiL.fromJson(j['title'] as Map<String, dynamic>),
      bio: BiL.fromJson(bio),
      bioSource: ScholarSource.fromJson(bio['source'] as Map<String, dynamic>),
      deceased: j['deceased'] == true,
      youtube: yt == null ? null : ScholarChannel.fromJson(yt),
      links: [for (final l in (j['links'] as List? ?? const [])) ScholarLink.fromJson(l as Map<String, dynamic>)],
      references: [for (final l in (j['references'] as List? ?? const [])) ScholarLink.fromJson(l as Map<String, dynamic>)],
      playlists: [for (final l in (j['playlists'] as List? ?? const [])) ScholarLink.fromJson(l as Map<String, dynamic>)],
      keywords: [for (final k in (j['keywords'] as List? ?? const [])) k as String],
    );
  }

  /// The official YouTube channel (null when none is verified as official).
  ScholarChannel? get officialChannel => youtube != null && youtube!.official ? youtube : null;
  List<ScholarLink> get officialLinks => [for (final l in links) if (l.official) l];
  List<ScholarLink> get officialPlaylists => [for (final l in playlists) if (l.official) l];
}

class ScholarsData {
  static const asset = 'assets/data/scholars.json';
  final BiL about;
  final List<Scholar> list;
  const ScholarsData(this.about, this.list);

  factory ScholarsData.parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    final about = j['about'] as Map<String, dynamic>;
    return ScholarsData(
      BiL(about['ar'] as String, about['en'] as String),
      [for (final s in j['scholars'] as List) Scholar.fromJson(s as Map<String, dynamic>)],
    );
  }

  Scholar? byId(String id) {
    for (final s in list) {
      if (s.id == id) return s;
    }
    return null;
  }

  static Future<ScholarsData>? _loading;
  static Future<ScholarsData> load() => _loading ??= rootBundle.loadString(asset).then(ScholarsData.parse);
}

// ───────────────────────── «أحدث المقاطع»: the channel's public YouTube feed ─────────────────────────

class FeedVideo {
  final String id, title, url, thumbnail;
  final DateTime? published;
  const FeedVideo({required this.id, required this.title, required this.url, required this.thumbnail, this.published});

  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'url': url, 'thumb': thumbnail, if (published != null) 'pub': published!.toIso8601String()};
  factory FeedVideo.fromJson(Map<String, dynamic> j) => FeedVideo(
        id: j['id'] as String,
        title: j['title'] as String,
        url: j['url'] as String,
        thumbnail: j['thumb'] as String? ?? '',
        published: DateTime.tryParse(j['pub'] as String? ?? ''),
      );
}

/// Parses the Atom feed YouTube publishes for a channel (`/feeds/videos.xml?channel_id=…`): one `<entry>` per
/// video with `<yt:videoId>`, `<title>`, `<link rel="alternate" href>`, `<published>` and
/// `<media:group><media:thumbnail url>`. A small tolerant reader (no XML package): entities and CDATA are decoded.
class YoutubeFeed {
  static final _entry = RegExp(r'<entry\b[^>]*>([\s\S]*?)</entry>');

  static List<FeedVideo> parse(String xml) {
    final out = <FeedVideo>[];
    for (final m in _entry.allMatches(xml)) {
      final e = m[1]!;
      final id = _text(e, 'yt:videoId') ?? _text(e, 'id')?.replaceFirst('yt:video:', '');
      if (id == null || id.isEmpty) continue;
      final title = _text(e, 'title') ?? _text(e, 'media:title') ?? '';
      final link = _attr(e, RegExp(r'<link\b[^>]*rel="alternate"[^>]*>'), 'href') ?? _attr(e, RegExp(r'<link\b[^>]*>'), 'href');
      final thumb = _attr(e, RegExp(r'<media:thumbnail\b[^>]*>'), 'url');
      out.add(FeedVideo(
        id: id,
        title: title,
        url: link ?? 'https://www.youtube.com/watch?v=${Uri.encodeQueryComponent(id)}',
        thumbnail: thumb ?? '',
        published: DateTime.tryParse(_text(e, 'published') ?? ''),
      ));
    }
    return out;
  }

  static String? _text(String s, String tag) {
    final m = RegExp('<${RegExp.escape(tag)}\\b[^>]*>([\\s\\S]*?)</${RegExp.escape(tag)}>').firstMatch(s);
    return m == null ? null : decode(m[1]!).trim();
  }

  static String? _attr(String s, RegExp el, String name) {
    final m = el.firstMatch(s);
    if (m == null) return null;
    final a = RegExp('\\b$name\\s*=\\s*("([^"]*)"|\'([^\']*)\')').firstMatch(m[0]!);
    return a == null ? null : decode(a[2] ?? a[3] ?? '');
  }

  /// XML text: CDATA sections and the five named entities plus numeric references.
  static String decode(String s) {
    final cdata = RegExp(r'<!\[CDATA\[([\s\S]*?)\]\]>');
    final buf = StringBuffer();
    var last = 0;
    for (final m in cdata.allMatches(s)) {
      buf
        ..write(_entities(s.substring(last, m.start)))
        ..write(m[1]);
      last = m.end;
    }
    buf.write(_entities(s.substring(last)));
    return buf.toString();
  }

  static String _entities(String s) => s.replaceAllMapped(RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|amp|lt|gt|quot|apos);'), (m) {
        final e = m[1]!;
        switch (e) {
          case 'amp':
            return '&';
          case 'lt':
            return '<';
          case 'gt':
            return '>';
          case 'quot':
            return '"';
          case 'apos':
            return "'";
        }
        final code = e.startsWith('#x') ? int.tryParse(e.substring(2), radix: 16) : int.tryParse(e.substring(1));
        return code == null || code > 0x10FFFF ? m[0]! : String.fromCharCode(code);
      });
}

/// The latest videos of a channel: fetched from its feed and cached (SharedPreferences) so they show offline.
class FeedResult {
  final List<FeedVideo> videos;

  /// When [videos] were fetched (null = never).
  final DateTime? fetched;

  /// True when this is the cached list because the fetch failed.
  final bool stale;
  const FeedResult(this.videos, this.fetched, {this.stale = false});
}

class ScholarFeeds {
  static String _key(String channelId) => 'scholars.feed.$channelId';

  static Future<FeedResult?> cached(String channelId) async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString(_key(channelId));
      if (s == null) return null;
      final j = jsonDecode(s) as Map<String, dynamic>;
      return FeedResult(
        [for (final v in j['videos'] as List) FeedVideo.fromJson(v as Map<String, dynamic>)],
        DateTime.tryParse(j['at'] as String? ?? ''),
      );
    } catch (_) {
      return null;
    }
  }

  /// Fetches the feed; on failure returns the cached list (stale), or rethrows when nothing is cached.
  static Future<FeedResult> load(ScholarChannel c, {http.Client? client}) async {
    try {
      final r = await (client ?? http.Client()).get(Uri.parse(c.feedUrl)).timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
      final videos = YoutubeFeed.parse(utf8.decode(r.bodyBytes, allowMalformed: true));
      final now = DateTime.now();
      try {
        final p = await SharedPreferences.getInstance();
        await p.setString(_key(c.channelId), jsonEncode({'at': now.toIso8601String(), 'videos': [for (final v in videos) v.toJson()]}));
      } catch (_) {}
      return FeedResult(videos, now);
    } catch (e) {
      final old = await cached(c.channelId);
      if (old != null) return FeedResult(old.videos, old.fetched, stale: true);
      rethrow;
    }
  }
}
