import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/services/dhikr_plan.dart';

void main() {
  // A Thursday (2026-12-17) and the Friday after it, in UTC for simplicity.
  final thu = DateTime.utc(2026, 12, 17), fri = DateTime.utc(2026, 12, 18);
  DateTime at(DateTime d, int m) => DateTime.utc(d.year, d.month, d.day, m ~/ 60, m % 60);
  List<DateTime> prayers(DateTime d) => [for (final h in [5, 12, 15, 17, 19]) DateTime.utc(d.year, d.month, d.day, h)];

  List<DhikrReminder> plan({int salawat = 60, List<int> items = const [], bool skip = true, List<DateTime>? days}) => dhikrPlan(
        now: DateTime.utc(2026, 12, 17),
        days: days ?? [thu],
        at: at,
        prayers: prayers,
        salawatEvery: salawat,
        salawatFriday: true,
        items: items,
        dhikrEvery: 120,
        from: 8,
        to: 22,
        skipPrayer: skip,
      );

  test('reminders stay in the window and away from the prayers', () {
    final p = plan();
    expect(p, isNotEmpty);
    for (final r in p) {
      expect(r.at.hour, inInclusiveRange(8, 21));
      for (final q in prayers(thu)) {
        expect(r.at.difference(q).inMinutes.abs(), greaterThanOrEqualTo(15));
      }
    }
    expect(p.every((r) => r.salawat), isTrue);
    // 8:00 … 21:00 hourly = 14, less 12:00, 15:00, 17:00, 19:00 (prayers).
    expect(p.length, 10);
    expect(plan(skip: false).length, 14);
  });

  test('Friday is at least every 30 minutes', () {
    final p = plan(days: [fri]);
    expect(p.length, greaterThan(plan().length));
  });

  test('the other adhkar come in turn between the salawat', () {
    final p = plan(items: [254, 256]);
    final others = p.where((r) => !r.salawat).map((r) => r.number).toList();
    expect(others.take(3), [254, 256, 254]);
    final minutes = p.map((r) => r.at.millisecondsSinceEpoch).toSet();
    expect(minutes.length, p.length, reason: 'no two reminders share a minute');
  });

  test('nothing when all is off, and the cap holds', () {
    expect(plan(salawat: 0), isEmpty);
    final many = dhikrPlan(
        now: DateTime.utc(2026), days: [thu, fri], at: at, prayers: prayers, salawatEvery: 15, salawatFriday: true,
        items: dhikrChoices, dhikrEvery: 30, from: 0, to: 24, skipPrayer: false, cap: 50);
    expect(many.length, 50);
  });
}
