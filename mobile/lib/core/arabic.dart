import '../l10n/l10n.dart';

/// Arabic text helpers (numbers and counts follow the interface language).
class Arabic {
  static const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  /// «٥ دقائق»، «١٥ دقيقة»، «دقيقتان»، «دقيقة واحدة».
  static String minutes(int n) {
    if (Lang.isEn) return n == 1 ? tr.minuteOne : tr.minutesN(n);
    if (n == 1) return 'دقيقة واحدة';
    if (n == 2) return 'دقيقتان';
    return n >= 3 && n <= 10 ? '${digits(n)} دقائق' : '${digits(n)} دقيقة';
  }

  /// «٥ صفحات»، «٢٠ صفحة».
  static String pages(int n) {
    if (Lang.isEn) return n == 1 ? tr.pageOne : tr.pagesN(n);
    if (n == 1) return 'صفحة واحدة';
    if (n == 2) return 'صفحتان';
    return n >= 3 && n <= 10 ? '${digits(n)} صفحات' : '${digits(n)} صفحة';
  }

  /// Arabic-Indic digits in the Arabic interface, Latin digits in English.
  static String digits(Object n) => Lang.isEn ? n.toString() : digitsAr(n);

  /// Always Arabic-Indic digits (verse numbers inside the Quran text).
  static String digitsAr(Object n) => n.toString().split('').map((c) {
        final d = int.tryParse(c);
        return d == null ? c : _digits[d];
      }).join();

  /// Arabic-Indic digits → Latin digits (for parsing numbers typed with an Arabic keyboard).
  static String latinDigits(String s) => s.split('').map((c) {
        final i = _digits.indexOf(c);
        return i < 0 ? c : '$i';
      }).join();

  static final _marks = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]');

  /// Removes harakat/Quranic marks and unifies letter forms, for search.
  static String normalize(String s) => s
      .replaceAll(_marks, '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .toLowerCase()
      .trim();

  /// Search key: like [normalize] but without alefs — the Uthmani script omits many alefs
  /// (ٱلۡعَٰلَمِينَ vs العالمين). Apply to both the query and the text.
  static String searchKey(String s) => normalize(s).replaceAll('ا', '');
}
