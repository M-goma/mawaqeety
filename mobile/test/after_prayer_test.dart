import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/core/prayer_calculator.dart';
import 'package:mawaqeety/data/hisn.dart';
import 'package:mawaqeety/ui/hisn_page.dart';

/// «أذكار بعد الصلاة»: every dhikr on its own card with its own count, cut from Hisn al-Muslim's text unchanged.
void main() {
  Hisn.parse(File('assets/data/hisn.json').readAsStringSync());
  final c = Hisn.chapters.firstWhere((c) => c.number == AfterPrayerAdhkarPage.chapter);

  test('the chapter is split into single adhkar with their counts', () {
    final fajr = AfterPrayerAdhkarPage.itemsFor(c, Prayer.fajr);
    expect(fajr.map((d) => d.count).toList(), [3, 1, 3, 1, 1, 33, 33, 33, 1, 1, 1, 1, 1, 10, 1]);
    expect(fajr.first.text, startsWith('أَسْتَغْفِرُ'));
    expect(fajr[5].text, startsWith('سُبْحَانَ'));
    expect(fajr[8].virtue, isNotEmpty); // the virtue stays with the last of the tasbeeh
    expect(fajr[5].virtue, isEmpty);
    expect(AfterPrayerAdhkarPage.itemsFor(c, Prayer.dhuhr).length, 13);
    expect(AfterPrayerAdhkarPage.itemsFor(c, Prayer.maghrib).length, 14);
  });

  test("every piece is the book's own words", () {
    String bare(String s) => s.replaceAll(RegExp(r'[\s،,.﴿﴾]'), '');
    for (final d in c.items) {
      for (final p in AfterPrayerAdhkarPage.split(d)) {
        expect(bare(d.text).contains(bare(p.text)), isTrue, reason: '${d.number}: ${p.text}');
        expect(p.text, isNot(contains('ثلاث')), reason: 'count markers are left out');
      }
    }
  });
}
