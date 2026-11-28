import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show Intl;

import 'app_localizations.dart';

export 'app_localizations.dart';

/// The interface language (Settings › اللغة / Language): 'ar' (default) or 'en'.
///
/// Interface strings live in lib/l10n/app_ar.arb and app_en.arb (gen_l10n). Code reads them through [tr], which
/// also works outside widgets (notifications, the adhan alarm, the home-screen widget). Religious content (Quran,
/// hadith, adhkar, tafsir, fatwas, seerah…) stays in Arabic in both languages — see [ArabicContent].
class Lang {
  static String _code = 'ar';
  static AppLocalizations _l = lookupAppLocalizations(const Locale('ar'));

  static String get code => _code;
  static bool get isEn => _code == 'en';
  static bool get isAr => _code != 'en';
  static Locale get locale => Locale(_code);

  /// The text direction of the interface.
  static TextDirection get direction => isEn ? TextDirection.ltr : TextDirection.rtl;

  /// Switches the interface language; returns true when it changed.
  static bool set(String code) {
    final c = code == 'en' ? 'en' : 'ar';
    if (c == _code) return false;
    _code = c;
    _l = lookupAppLocalizations(Locale(c));
    Intl.defaultLocale = c;
    return true;
  }

  /// Rebuilds every widget after a language switch, so text read through [tr] in const subtrees updates too.
  static void rebuildAll() {
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(mark);
  }
}

/// Material chevrons mirror themselves in right-to-left layouts. The Arabic pages use them with that look (a
/// trailing «forward» chevron_left, month arrows…); in a left-to-right (English) layout the same spots take the other
/// chevron, so it is the true mirror image of the Arabic one. Right-to-left (Arabic, or Arabic content) is unchanged.
class ChevronIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double? size;
  const ChevronIcon(this.icon, {super.key, this.color, this.size});

  @override
  Widget build(BuildContext context) {
    var i = icon;
    if (Directionality.of(context) == TextDirection.ltr) {
      if (icon == Icons.chevron_left) i = Icons.chevron_right;
      if (icon == Icons.chevron_right) i = Icons.chevron_left;
      if (icon == Icons.chevron_left_rounded) i = Icons.chevron_right_rounded;
    }
    return Icon(i, color: color, size: size);
  }
}

/// The interface strings in the current language.
AppLocalizations get tr => Lang._l;

/// Religious content (Quran, hadith, adhkar, tafsir…) is Arabic: keeps it right-to-left inside English pages.
///
/// With [note] (a page body), the English interface also shows a small «Content is in Arabic» line above it
/// («Arabic text, with a published English translation» when the page shows one: [translated]).
class ArabicContent extends StatelessWidget {
  final Widget child;
  final bool note, translated;
  const ArabicContent({super.key, required this.child, this.note = false, this.translated = false});

  @override
  Widget build(BuildContext context) {
    final body = Directionality(textDirection: TextDirection.rtl, child: child);
    if (!note || Lang.isAr) return body;
    final theme = DefaultTextStyle.of(context).style;
    return Column(children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        color: const Color(0x14808080),
        child: Row(children: [
          Icon(Icons.translate, size: 14, color: theme.color?.withValues(alpha: 0.7)),
          const SizedBox(width: 6),
          Text(translated ? tr.contentTranslated : tr.contentInArabic, style: TextStyle(fontSize: 12, color: theme.color?.withValues(alpha: 0.7))),
        ]),
      ),
      Expanded(child: body),
    ]);
  }
}
