import '../l10n/l10n.dart';

/// «التذكير بالذكر»: when the salawat and the other chosen adhkar are due, in the user's daily window.
///
/// Pure and testable: [at] turns a day and a minute of that day (in the place's time zone) into an instant, and
/// [prayers] gives that day's five prayer instants (reminders within 15 minutes of one are skipped when asked).
class DhikrReminder {
  final DateTime at;
  final int? number; // Hisn al-Muslim number of the dhikr; null = the salawat on the Prophet ﷺ
  const DhikrReminder(this.at, this.number);
  bool get salawat => number == null;
}

/// The Hisn al-Muslim adhkar offered in the page (all sourced in the app's Hisn data), in display order.
const dhikrChoices = [254, 256, 260, 253, 255, 257];

/// The salawat reminder quotes the virtue in Hisn al-Muslim no. 219 (Muslim).
const salawatHisn = 219;

List<DhikrReminder> dhikrPlan({
  required DateTime now,
  required List<DateTime> days, // local calendar days, today first
  required DateTime Function(DateTime day, int minute) at,
  required List<DateTime> Function(DateTime day) prayers,
  required int salawatEvery,
  required bool salawatFriday,
  required List<int> items,
  required int dhikrEvery,
  required int from,
  required int to,
  required bool skipPrayer,
  int cap = 120,
}) {
  final out = <DhikrReminder>[];
  if (to <= from || (salawatEvery <= 0 && (items.isEmpty || dhikrEvery <= 0))) return out;
  var turn = 0; // which of the chosen adhkar comes next
  for (final d in days) {
    final pray = prayers(d);
    bool nearPrayer(DateTime t) => skipPrayer && pray.any((p) => t.difference(p).inMinutes.abs() < 15);
    final taken = <int>{}; // minutes of the day already used
    final day = <(int, int?)>[];
    var sEvery = salawatEvery;
    if (sEvery > 0 && salawatFriday && d.weekday == DateTime.friday && sEvery > 30) sEvery = 30;
    if (sEvery > 0) {
      for (var m = from * 60; m < to * 60; m += sEvery) {
        if (taken.add(m)) day.add((m, null));
      }
    }
    if (items.isNotEmpty && dhikrEvery > 0) {
      // Offset by half a step so the other adhkar fall between the salawat reminders.
      final off = sEvery > 0 ? (sEvery ~/ 2).clamp(5, 60) : 0;
      for (var m = from * 60 + off; m < to * 60; m += dhikrEvery) {
        var x = m;
        while (taken.contains(x)) {
          x++;
        }
        taken.add(x);
        day.add((x, -1));
      }
    }
    day.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (m, kind) in day) {
      final t = at(d, m);
      if (!t.isAfter(now) || nearPrayer(t)) continue;
      if (out.length >= cap) return out;
      if (kind == null) {
        out.add(DhikrReminder(t, null));
      } else {
        out.add(DhikrReminder(t, items[turn++ % items.length]));
      }
    }
  }
  return out;
}

/// A short name for a dhikr of [dhikrChoices] (the chip and the notification title).
String dhikrLabel(int n) => switch (n) {
      254 => tr.dhikr254,
      256 => tr.dhikr256,
      260 => tr.dhikr260,
      253 => tr.dhikr253,
      255 => tr.dhikr255,
      257 => tr.dhikr257,
      _ => tr.hisnRef(n),
    };
