import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/core/settings.dart';
import 'package:mawaqeety/data/adhkar.dart';
import 'package:mawaqeety/data/my_adhkar.dart';

void main() {
  test('the last two verses of al-Baqarah are read in the evening only, with their source', () {
    final b = adhkar.singleWhere((d) => d.quran.length == 1 && d.quran.first == (2, 285, 286));
    expect(b.availableAt(false), isTrue);
    expect(b.availableAt(true), isFalse);
    expect(b.source, contains('البخاري (٥٠٠٩)'));
    expect(b.source, contains('مسلم (٨٠٧)'));
    expect(b.virtue, contains('في ليلة كفتاه'));
    // The other Qur'anic passages keep both times.
    for (final d in adhkar.where((d) => d.quran.isNotEmpty && d != b)) {
      expect(d.availableAt(true) && d.availableAt(false), isTrue, reason: d.source);
    }
    // Hisn al-Muslim's 31 morning and 30 evening adhkar, and al-Baqarah 285–286 in the evening.
    expect(adhkar.where((d) => d.availableAt(true)).length, 31);
    expect(adhkar.where((d) => d.availableAt(false)).length, 31);
  });

  test('each of the app adhkar has its own key', () {
    expect(adhkar.map((d) => d.key).toSet().length, adhkar.length);
    expect(adhkar.first.key, adhkar.first.key);
  });

  test('«أذكاري» keeps every app dhikr until one is left out, then adds what the user wrote', () {
    final s = Settings();
    expect(MyAdhkar.list(s, true).length, MyAdhkar.app(true).length);

    final kursi = adhkar.first;
    s.adhkarHidden = [MyAdhkar.hiddenKey(kursi, true)];
    expect(MyAdhkar.list(s, true), isNot(contains(kursi)));
    expect(MyAdhkar.list(s, false), contains(kursi)); // left out of the morning only

    s.adhkarCustom = [
      MyAdhkar.custom(text: '  نص أضافه المستخدم  ', count: 5, morning: true, evening: false),
      MyAdhkar.custom(text: 'نص للمساء', count: 0, morning: false, evening: true),
      MyAdhkar.custom(text: '   ', count: 3, morning: true, evening: true), // empty: ignored
    ];
    final morning = MyAdhkar.list(s, true), evening = MyAdhkar.list(s, false);
    expect(morning.last.mine, isTrue);
    expect(morning.last.morning, 'نص أضافه المستخدم');
    expect(morning.last.count, 5);
    expect(morning.last.source, isEmpty);
    expect(evening.last.evening, 'نص للمساء');
    expect(evening.last.count, 1);
    expect(morning.where((d) => d.mine).length, 1);
    expect(evening.where((d) => d.mine).length, 1);
  });

  test('«أذكاري» is saved with the settings', () {
    final s = Settings()
      ..adhkarMine = true
      ..adhkarHidden = ['e:0000abcd']
      ..adhkarCustom = [MyAdhkar.custom(text: 'ذكر', count: 7, morning: true, evening: true)];
    final r = Settings.fromJsonString(jsonEncode(s.toJson()));
    expect(r.adhkarMine, isTrue);
    expect(r.adhkarHidden, ['e:0000abcd']);
    expect(MyAdhkar.written(r.adhkarCustom.single)?.count, 7);
    expect(Settings.fromJsonString('{}').adhkarMine, isFalse);
  });
}
