import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:url_launcher/url_launcher.dart';

import '../l10n/l10n.dart';
import '../ui/downloads_page.dart';
import '../ui/home_layout.dart';
import '../ui/home_shell.dart';
import '../ui/monthly_page.dart';
import '../ui/sabeel_page.dart';
import '../ui/settings_page.dart';
import '../ui/tour_page.dart';

/// «طريقة الاستخدام»: how to use each page, from assets/data/help.json — the single source of the in-app help
/// («سبيل» answers how-to questions from it) and of the web guide (tools/build_guide.py builds web/guide/ from it).
///
/// EVERY NEW PAGE NEEDS AN ENTRY: test/help_test.dart fails when a «المزيد» tile, a Home section or shortcut, a
/// Settings group or a tab has no entry whose `covers` lists it, or when an entry's `route` is unknown here.
///
/// Each entry also has English fields (title_en, where_en, steps_en, keywords_en) for the English interface;
/// [titleL], [whereL] and [stepsL] pick the interface language.
class HelpEntry {
  final String id, group, title, where, route;
  final List<String> steps, keywords, covers;
  final String titleEn, whereEn;
  /// A short name (a chip in the welcome tour); falls back to the title.
  final String short, shortEn;
  final List<String> stepsEn, keywordsEn;
  final String? img;
  const HelpEntry({
    required this.id, required this.group, required this.title, required this.where, required this.route,
    required this.steps, required this.keywords, required this.covers, this.img,
    this.titleEn = '', this.whereEn = '', this.stepsEn = const [], this.keywordsEn = const [],
    this.short = '', this.shortEn = '',
  });

  String get titleL => Lang.isEn && titleEn.isNotEmpty ? titleEn : title;
  String get shortL => Lang.isEn ? (shortEn.isNotEmpty ? shortEn : titleL) : (short.isNotEmpty ? short : title);
  String get whereL => Lang.isEn && whereEn.isNotEmpty ? whereEn : where;
  List<String> get stepsL => Lang.isEn && stepsEn.isNotEmpty ? stepsEn : steps;

  factory HelpEntry.fromJson(Map<String, dynamic> j) => HelpEntry(
        id: j['id'] as String,
        group: j['group'] as String,
        title: j['title'] as String,
        where: j['where'] as String,
        route: j['route'] as String,
        steps: [for (final s in j['steps'] as List) s as String],
        keywords: [for (final s in (j['keywords'] as List? ?? const [])) s as String],
        covers: [for (final s in (j['covers'] as List? ?? const [])) s as String],
        img: j['img'] as String?,
        titleEn: j['title_en'] as String? ?? '',
        short: j['short'] as String? ?? '',
        shortEn: j['short_en'] as String? ?? '',
        whereEn: j['where_en'] as String? ?? '',
        stepsEn: [for (final s in (j['steps_en'] as List? ?? const [])) s as String],
        keywordsEn: [for (final s in (j['keywords_en'] as List? ?? const [])) s as String],
      );
}

class HelpGroup {
  final String id, title, intro, titleEn, introEn;
  const HelpGroup(this.id, this.title, this.intro, [this.titleEn = '', this.introEn = '']);
}

class HelpData {
  static const asset = 'assets/data/help.json';
  static const guideUrl = 'https://m-goma.github.io/mawaqeety/guide/';
  static const privacyUrl = 'https://m-goma.github.io/mawaqeety/privacy.html';

  final List<HelpGroup> groups;
  final List<HelpEntry> entries;
  const HelpData(this.groups, this.entries);

  factory HelpData.parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    return HelpData(
      [for (final g in j['groups'] as List) HelpGroup(g['id'] as String, g['title'] as String, g['intro'] as String? ?? '',
          g['title_en'] as String? ?? '', g['intro_en'] as String? ?? '')],
      [for (final e in j['entries'] as List) HelpEntry.fromJson(e as Map<String, dynamic>)],
    );
  }

  static Future<HelpData>? _loading;
  static Future<HelpData> load() =>
      _loading ??= rootBundle.loadString(asset).then(HelpData.parse).then((h) => cached = h);

  /// The help once [load] has finished (the welcome tour reads its feature names from it).
  static HelpData? cached;

  HelpEntry? byId(String id) {
    for (final e in entries) {
      if (e.id == id) return e;
    }
    return null;
  }
}

/// The tabs of [HomeShell], by route name («tab:prayer»).
const helpTabs = ['home', 'prayer', 'quran', 'adhkar', 'more'];

/// Routes that are not a [homeShortcuts] page.
final Map<String, Widget Function()> _pages = {
  'settings': () => const SettingsPage(),
  'home_customize': () => const HomeCustomizePage(),
  'city': () => const CityPickerPage(),
  'backup': () => const BackupPage(),
  'downloads': () => const DownloadsPage(),
  'monthly': () => const MonthlyPage(),
  'sabeel': () => const SabeelPage(),
  'tour': () => const TourPage(),
};

/// True when [openHelpRoute] knows [route] (checked for every entry by test/help_test.dart).
bool isHelpRoute(String route) {
  if (route == 'guide' || route == 'privacy') return true;
  if (route.startsWith('tab:')) return helpTabs.contains(route.substring(4));
  if (route.startsWith('settings:')) return SettingsPage.sections.contains(route.substring(9));
  return _pages.containsKey(route) || shortcutById(route) != null;
}

/// Opens the page of a help entry: a tab («tab:prayer»), a Settings group («settings:الأذان»), the web guide, or a page.
Future<void> openHelpRoute(BuildContext context, String route) async {
  if (route == 'guide' || route == 'privacy') {
    await launchUrl(Uri.parse(route == 'guide' ? HelpData.guideUrl : HelpData.privacyUrl), mode: LaunchMode.externalApplication);
    return;
  }
  if (route.startsWith('tab:')) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    HomeShell.tab.value = helpTabs.indexOf(route.substring(4)).clamp(0, helpTabs.length - 1);
    return;
  }
  final Widget page;
  if (route.startsWith('settings:')) {
    page = SettingsPage(focus: route.substring(9));
  } else if (_pages[route] case final f?) {
    page = f();
  } else if (shortcutById(route) case final sc?) {
    page = sc.page();
  } else {
    return;
  }
  await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}
