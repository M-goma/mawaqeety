import '../core/settings.dart';
import 'adhkar.dart';

/// «أذكاري»: the user's own morning/evening list — the app's adhkar they keep (all of them until they leave some
/// out), then the adhkar they wrote themselves. What they write stays theirs: it has no source, is not shared as an
/// image and is not part of «سبيل»'s library.
class MyAdhkar {
  static String hiddenKey(Dhikr d, bool morning) => '${morning ? 'm' : 'e'}:${d.key}';

  static bool keeps(Settings s, Dhikr d, bool morning) => !s.adhkarHidden.contains(hiddenKey(d, morning));

  /// The app's adhkar of that time, in their order.
  static List<Dhikr> app(bool morning) => [
    for (final d in adhkar)
      if (d.availableAt(morning)) d,
  ];

  static Map<String, Object?> custom({
    required String text,
    required int count,
    required bool morning,
    required bool evening,
  }) => {'text': text.trim(), 'count': count.clamp(1, 1000), 'm': morning, 'e': evening};

  /// A written dhikr as a [Dhikr] (null when it is empty or set for neither time).
  static Dhikr? written(Map<String, Object?> o) {
    final text = (o['text'] as String? ?? '').trim();
    final m = o['m'] == true, e = o['e'] == true;
    if (text.isEmpty || (!m && !e)) return null;
    return Dhikr(
      morning: m ? text : null,
      evening: e ? text : null,
      count: ((o['count'] as num?) ?? 1).toInt().clamp(1, 1000),
      source: '',
      mine: true,
    );
  }

  /// The list the Adhkar tab shows in «أذكاري» at that time.
  static List<Dhikr> list(Settings s, bool morning) => [
    for (final d in app(morning))
      if (keeps(s, d, morning)) d,
    for (final o in s.adhkarCustom)
      if (written(o) case final d? when d.availableAt(morning)) d,
  ];

  /// A short name for one of the app's adhkar in the chooser.
  static String label(Dhikr d, bool morning) {
    if (d.quran.isNotEmpty) {
      final dot = d.source.indexOf('.');
      return dot > 0 ? d.source.substring(0, dot) : d.source;
    }
    final t = (d.textFor(morning) ?? '').trim();
    return t.length <= 80 ? t : '${t.substring(0, 78).trimRight()}…';
  }
}
