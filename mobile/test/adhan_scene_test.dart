import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/ui/adhan_scene.dart';

void main() {
  final words = jsonDecode(File('assets/data/adhan_words.json').readAsStringSync()) as Map<String, dynamic>;
  final voices = jsonDecode(File('assets/data/adhan_voices.json').readAsStringSync()) as List;

  test('the words of the adhan: 12 phrases (14 at Fajr), each sourced', () {
    final phrases = words['phrases'] as Map<String, dynamic>;
    final order = (words['order'] as List).cast<String>();
    final fajr = (words['fajrOrder'] as List).cast<String>();
    expect(order.length, 12);
    expect(fajr.length, 14);
    expect(order.where((k) => k == 'takbir').length, 3);
    expect(fajr.where((k) => k == 'tathwib').length, 2);
    for (final k in {...order, ...fajr}) {
      expect(phrases[k], isNotNull, reason: k);
      expect((phrases[k]['text'] as String).trim(), isNotEmpty, reason: k);
      expect((phrases[k]['src'] as String).trim(), isNotEmpty, reason: k);
    }
    // the tathwib only in the Fajr adhan, after «حي على الفلاح»
    expect(order.contains('tathwib'), isFalse);
    expect(fajr.indexOf('tathwib'), fajr.lastIndexOf('falah') + 1);
  });

  test('cues: one per phrase, in order, inside the recording', () {
    final defaults = {'minshawi', 'cairo-fajr'};
    var withCues = 0;
    for (final v in voices) {
      final cues = [for (final x in (v['cues'] as List? ?? const [])) (x as num).toDouble()];
      if (cues.isEmpty) continue;
      withCues++;
      defaults.remove(v['id']);
      expect(cues.length, v['fajr'] == true ? 14 : 12, reason: v['id']);
      expect(cues.first, greaterThanOrEqualTo(0), reason: v['id']);
      for (var i = 1; i < cues.length; i++) {
        expect(cues[i] - cues[i - 1], greaterThanOrEqualTo(2), reason: '${v['id']} #$i');
      }
    }
    expect(defaults, isEmpty, reason: 'the default muezzins have their phrases');
    expect(withCues, greaterThan(100));
  });

  test('adhanMoment follows the cues and changes the shot with each phrase', () {
    final cues = [for (var i = 0; i < 12; i++) 1.0 + i * 15];
    expect(adhanMoment(cues, 0).take, -1);
    expect(adhanMoment(cues, 1).take, 0);
    expect(adhanMoment(cues, 20).take, 1);
    expect(adhanMoment(cues, 999).take, 11);
    final shots = [for (final c in cues) adhanMoment(cues, c + 1).scene];
    expect(shots.map((s) => s.$1).toSet().length, greaterThanOrEqualTo(6), reason: 'outside, inside, the Haram…');
    expect(shots.where((s) => s.$1 == Shot.haram).length, greaterThanOrEqualTo(3));
    expect(shots.where((s) => s.$1 == Shot.nabawi).length, greaterThanOrEqualTo(3));
    for (var i = 1; i < shots.length; i++) {
      expect(shots[i], isNot(shots[i - 1]), reason: 'take $i');
      expect(adhanMoment(cues, cues[i] + 1).previous, shots[i - 1]);
    }
    // no cues: the scenes change by time
    expect(adhanMoment(const [], 0).scene, isNot(adhanMoment(const [], shotSeconds + 1.0).scene));
  });

  test('photos of the Two Holy Mosques: free licences, author and page, file in the app', () {
    final j = jsonDecode(File('assets/data/adhan_photos.json').readAsStringSync()) as Map<String, dynamic>;
    final photos = j['photos'] as List;
    const free = {'CC0 1.0', 'CC BY 2.0', 'CC BY 3.0', 'CC BY 4.0', 'CC BY-SA 2.0', 'CC BY-SA 3.0', 'CC BY-SA 4.0'};
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final p in photos) {
      expect(free.contains(p['license']), isTrue, reason: p['id']);
      expect((p['author'] as String).trim(), isNotEmpty, reason: p['id']);
      expect(p['page'], startsWith('https://commons.wikimedia.org/wiki/File:'), reason: p['id']);
      expect(p['licenseUrl'], startsWith('https://creativecommons.org/'), reason: p['id']);
      expect(File(p['file']).existsSync(), isTrue, reason: p['file']);
      expect(File(p['file']).lengthSync(), lessThan(900 * 1024), reason: p['file']);
      expect(pubspec.contains('assets/images/adhan/'), isTrue);
    }
    // every photo the plans ask for exists (4 of the Haram, 5 of the Prophet's Mosque)
    expect(photos.where((p) => p['place'] == 'haram').length, greaterThanOrEqualTo(4));
    expect(photos.where((p) => p['place'] == 'nabawi').length, greaterThanOrEqualTo(5));
  });

  testWidgets('the screen draws every shot and the words', (t) async {
    final keys = (words['order'] as List).cast<String>();
    final phrases = words['phrases'] as Map<String, dynamic>;
    final cues = [for (var i = 0; i < 12; i++) 1.0 + i * 15];
    for (final at in [for (final c in cues) c + 7]) {
      await t.pumpWidget(MaterialApp(
        home: AdhanScene(
          at: at,
          onStop: () {},
          data: AdhanSceneData(
            prayer: 'isha',
            time: '7:30',
            title: 'Isha',
            stop: 'Stop',
            cues: cues,
            words: [for (final k in keys) phrases[k]['text'] as String],
            wordSrc: [for (final k in keys) phrases[k]['src'] as String],
          ),
        ),
      ));
      await t.pump();
      expect(t.takeException(), isNull, reason: 'at $at');
    }
    expect(find.text('Stop'), findsOneWidget);

    // Fajr (14 phrases), then the end of the adhan: the dua after it and «Close»
    final fajr = (words['fajrOrder'] as List).cast<String>();
    final fc = [for (var i = 0; i < 14; i++) 1.0 + i * 15];
    final done = ValueNotifier(false);
    for (final at in [for (final c in fc) c + 7]) {
      await t.pumpWidget(MaterialApp(
        home: AdhanScene(
          at: at,
          onStop: () {},
          finished: done,
          data: AdhanSceneData(
            prayer: 'fajr',
            stop: 'Stop',
            close: 'Close',
            dua: '«dua»',
            cues: fc,
            words: [for (final k in fajr) phrases[k]['text'] as String],
            wordSrc: [for (final k in fajr) phrases[k]['src'] as String],
          ),
        ),
      ));
      await t.pump();
      expect(t.takeException(), isNull, reason: 'fajr at $at');
    }
    expect(find.text('«dua»'), findsNothing);
    done.value = true;
    await t.pump();
    expect(find.text('«dua»'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
  });
}
