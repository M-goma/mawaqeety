import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mawaqeety/data/repository.dart';
import 'package:mawaqeety/data/sabeel_library.dart';
import 'package:mawaqeety/data/scholars.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// علماء ودعاة (assets/data/scholars.json): every scholar has Arabic + English names, titles and bios with a
/// source, and every link is official and says how it was verified. The YouTube feed parser is tested on a
/// fixture built from the documented Atom format (fake ids only).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final raw = File('assets/data/scholars.json').readAsStringSync();
  final json = jsonDecode(raw) as Map<String, dynamic>;
  final data = ScholarsData.parse(raw);
  final https = RegExp(r'^https://[^\s]+$');

  group('scholars.json', () {
    test('ids are unique and every scholar has Arabic + English fields', () {
      expect(data.list.length, greaterThanOrEqualTo(6));
      final ids = <String>{};
      for (final s in data.list) {
        expect(ids.add(s.id), isTrue, reason: 'duplicate id ${s.id}');
        expect(RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(s.id), isTrue, reason: s.id);
        for (final t in [s.name, s.title, s.bio]) {
          expect(t.ar.trim(), isNotEmpty, reason: s.id);
          expect(t.en.trim(), isNotEmpty, reason: s.id);
          expect(RegExp('[ء-ي]').hasMatch(t.ar), isTrue, reason: '${s.id}: Arabic field is Arabic');
          expect(RegExp('[ء-ي]').hasMatch(t.en), isFalse, reason: '${s.id}: English field is English');
        }
        expect(s.bioSource.labelAr, isNotEmpty, reason: s.id);
        expect(s.bioSource.labelEn, isNotEmpty, reason: s.id);
        expect(s.bioSource.url, matches(https), reason: '${s.id}: bio source URL');
        expect(s.keywords, isNotEmpty, reason: s.id);
      }
      for (final id in ['zakir_naik', 'yusuf_estes', 'omar_abdelkafy', 'shaarawi', 'samir_mostafa', 'heweny']) {
        expect(data.byId(id), isNotNull, reason: id);
      }
      expect(data.about.ar, isNotEmpty);
      expect(data.about.en, isNotEmpty);
    });

    test('every link is official and has its verification sources', () {
      for (final s in json['scholars'] as List) {
        final id = s['id'];
        final links = [
          if (s['youtube'] != null) s['youtube'],
          ...(s['links'] as List),
          ...(s['playlists'] as List),
        ];
        for (final l in links.cast<Map<String, dynamic>>()) {
          expect(l['url'], matches(https), reason: '$id: url');
          expect(l['official'], isTrue, reason: '$id: only official links are listed');
          final v = l['verified_by'] as List;
          expect(v, isNotEmpty, reason: '$id: ${l['url']} needs verified_by');
          for (final u in v) {
            expect(u, matches(https), reason: '$id: verified_by');
          }
        }
        for (final l in [...(s['links'] as List), ...(s['playlists'] as List)].cast<Map<String, dynamic>>()) {
          expect(l['label_ar'], isNotEmpty, reason: id);
          expect(l['label_en'], isNotEmpty, reason: id);
        }
        if (s['youtube'] case final Map<String, dynamic> y) {
          expect(RegExp(r'^UC[A-Za-z0-9_-]{22}$').hasMatch(y['channel_id'] as String), isTrue, reason: '$id: channel id');
          expect(y['url'], contains(y['channel_id']), reason: '$id: the channel URL is the channel id\'s');
        }
      }
      final channels = [for (final s in data.list) if (s.officialChannel != null) s.officialChannel!.channelId];
      expect(channels.toSet().length, channels.length, reason: 'a channel is listed twice');
    });

    test('the feed URL is the public channel feed', () {
      final c = data.byId('omar_abdelkafy')!.officialChannel!;
      expect(c.feedUrl, 'https://www.youtube.com/feeds/videos.xml?channel_id=${c.channelId}');
    });
  });

  group('YoutubeFeed.parse', () {
    final xml = File('test/fixtures/youtube_feed_sample.xml').readAsStringSync();

    test('reads id, title, link, date and thumbnail of each entry', () {
      final v = YoutubeFeed.parse(xml);
      expect(v.map((e) => e.id), ['FAKEVIDEO01', 'FAKE-VID_02', 'FAKEVIDEO03']);
      expect(v[0].title, 'درس تجريبي & اختبار "الأول"');
      expect(v[0].url, 'https://www.youtube.com/watch?v=FAKEVIDEO01');
      expect(v[0].thumbnail, 'https://i1.ytimg.com/vi/FAKEVIDEO01/hqdefault.jpg');
      expect(v[0].published, DateTime.utc(2026, 11, 20, 18, 30));
      // The feed's own <title> is not taken for an entry.
      expect(v.any((e) => e.title == 'Fake Test Channel'), isFalse);
    });

    test('decodes CDATA and numeric entities; tolerates missing fields', () {
      final v = YoutubeFeed.parse(xml);
      expect(v[1].title, 'Second <fake> lecture – part 2');
      expect(v[1].thumbnail, 'https://i2.ytimg.com/vi/FAKE-VID_02/hqdefault.jpg');
      expect(v[2].url, 'https://www.youtube.com/watch?v=FAKEVIDEO03');
      expect(v[2].thumbnail, isEmpty);
      expect(v[2].published, isNull);
    });

    test('empty or broken input gives no videos', () {
      expect(YoutubeFeed.parse(''), isEmpty);
      expect(YoutubeFeed.parse('<html>Not a feed</html>'), isEmpty);
      expect(YoutubeFeed.parse('<feed><entry><title>no id</title></entry></feed>'), isEmpty);
    });
  });

  group('ScholarFeeds', () {
    const c = ScholarChannel('UCFAKEFAKEFAKEFAKEFAKE00', 'https://www.youtube.com/channel/UCFAKEFAKEFAKEFAKEFAKE00', 'Fake', true,
        ['https://example.com/']);
    final xml = File('test/fixtures/youtube_feed_sample.xml').readAsStringSync();

    test('caches the last list and shows it when offline', () async {
      SharedPreferences.setMockInitialValues({});
      final ok = MockClient((r) async {
        expect(r.url.toString(), c.feedUrl);
        return http.Response.bytes(utf8.encode(xml), 200);
      });
      final r = await ScholarFeeds.load(c, client: ok);
      expect(r.videos.length, 3);
      expect(r.stale, isFalse);

      final offline = MockClient((_) async => throw const SocketException('offline'));
      final o = await ScholarFeeds.load(c, client: offline);
      expect(o.stale, isTrue);
      expect(o.videos.map((v) => v.id), r.videos.map((v) => v.id));
      expect(o.videos.first.title, r.videos.first.title);
      expect(o.fetched, isNotNull);
    });

    test('fails when offline with nothing cached', () async {
      SharedPreferences.setMockInitialValues({});
      final err = MockClient((_) async => http.Response('nope', 500));
      expect(ScholarFeeds.load(c, client: err), throwsA(anything));
    });
  });

  test('«سبيل» opens the scholar page for «ذاكر نايك» and «الشعراوي»', () async {
    final repo = Repository();
    await repo.load();
    final lib = await SabeelLibrary.load(repo);
    String top(String q) => lib.search(q).entries.first.id;
    expect(top('ذاكر نايك'), 'scholars:zakir_naik');
    expect(top('الشعراوي'), 'scholars:shaarawi');
    expect(top('الشيخ الشعراوي'), 'scholars:shaarawi');
    expect(top('عمر عبد الكافي'), 'scholars:omar_abdelkafy');
    expect(lib.searchEnglish('zakir naik').entries.first.id, 'scholars:zakir_naik');
  });
}
