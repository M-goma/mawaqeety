import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/data/help.dart';
import 'package:mawaqeety/data/repository.dart';
import 'package:mawaqeety/data/sabeel.dart';
import 'package:mawaqeety/ui/home_layout.dart';
import 'package:mawaqeety/ui/settings_page.dart';

/// The help («طريقة الاستخدام», assets/data/help.json) must cover every page: this test fails when a «المزيد»
/// tile, a Home section or shortcut, a Settings group or a tab has no entry whose `covers` lists it.
/// To fix it, add an entry to assets/data/help.json (title, where, 2–5 steps, keywords, route, covers) — the web
/// guide (tools/build_guide.py) is built from the same file.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final help = HelpData.parse(File('assets/data/help.json').readAsStringSync());
  final covered = {for (final e in help.entries) ...e.covers};

  List<String> matches(String file, RegExp re) =>
      [for (final m in re.allMatches(File(file).readAsStringSync())) m[1]!];

  // Interface strings are read through `tr.<key>`: the Arabic text (the id used in help covers) is in app_ar.arb.
  final arb = (jsonDecode(File('lib/l10n/app_ar.arb').readAsStringSync()) as Map<String, dynamic>);
  List<String> trMatches(String file, RegExp re) => [for (final k in matches(file, re)) arb[k] as String];
  List<String> moreTiles() => [
        ...trMatches('lib/ui/more_page.dart', RegExp(r"item\('[^']+',\s*tr\.(\w+)")),
        // The guide tile is built apart from item().
        ...trMatches('lib/ui/more_page.dart', RegExp(r"TileItem\('📘',\s*tr\.(\w+)")),
      ];
  List<String> tabs() => trMatches('lib/ui/home_shell.dart', RegExp(r"NavigationDestination\([^;]*?label: tr\.(\w+)"));

  test('every «المزيد» tile has a help entry', () {
    final tiles = moreTiles();
    expect(tiles, contains('دليل الاستخدام'));
    expect(tiles.length, greaterThan(10));
    expect([for (final t in tiles) if (!covered.contains('more:$t')) t], isEmpty,
        reason: 'Add a help.json entry with "covers": ["more:<title>"] for these tiles');
  });

  test('every Home shortcut and section has a help entry', () {
    expect([for (final s in homeShortcuts) if (!covered.contains('shortcut:${s.id}')) s.id], isEmpty,
        reason: 'Add "shortcut:<id>" to the covers of a help.json entry');
    expect([for (final s in homeSections) if (!covered.contains('section:${s.id}')) s.id], isEmpty,
        reason: 'Add "section:<id>" to the covers of a help.json entry');
  });

  test('every Settings group has a help entry', () {
    final headers = matches('lib/ui/settings_page.dart', RegExp(r"(?:_h|_Header)\('([^']+)'"));
    expect(headers, SettingsPage.sections, reason: 'SettingsPage.sections must list the headers in order');
    expect([for (final h in headers) if (!covered.contains('settings:$h')) h], isEmpty,
        reason: 'Add "settings:<header>" to the covers of a help.json entry');
  });

  test('every tab has a help entry', () {
    final t5 = tabs();
    expect(t5.length, helpTabs.length);
    expect([for (final t in t5) if (!covered.contains('tab:$t')) t], isEmpty);
  });

  test('entries are complete and their routes open a page', () {
    final ids = <String>{};
    final groups = {for (final g in help.groups) g.id};
    for (final e in help.entries) {
      expect(ids.add(e.id), isTrue, reason: 'duplicate id ${e.id}');
      expect(groups, contains(e.group), reason: e.id);
      expect(e.title, isNotEmpty);
      expect(e.where, isNotEmpty, reason: e.id);
      expect(e.steps.length, inInclusiveRange(2, 5), reason: '${e.id}: 2–5 steps');
      expect(e.keywords, isNotEmpty, reason: e.id);
      expect(isHelpRoute(e.route), isTrue, reason: '${e.id}: unknown route ${e.route}');
    }
    for (final g in help.groups) {
      expect(g.titleEn, isNotEmpty, reason: 'group ${g.id}: title_en');
      expect(g.introEn, isNotEmpty, reason: 'group ${g.id}: intro_en');
    }
    // No stale covers (a renamed tile or a removed shortcut).
    final known = {
      ...moreTiles().map((t) => 'more:$t'),
      for (final s in homeShortcuts) 'shortcut:${s.id}',
      for (final s in homeSections) 'section:${s.id}',
      for (final s in SettingsPage.sections) 'settings:$s',
      ...tabs().map((t) => 'tab:$t'),
    };
    expect([for (final c in covered) if (!known.contains(c)) c], isEmpty, reason: 'stale covers in help.json');
  });

  test('every entry has its English fields (title_en, where_en, steps_en, keywords_en)', () {
    for (final e in help.entries) {
      expect(e.titleEn, isNotEmpty, reason: '${e.id}: title_en');
      expect(e.whereEn, isNotEmpty, reason: '${e.id}: where_en');
      expect(e.stepsEn.length, e.steps.length, reason: '${e.id}: steps_en must match steps');
      expect(e.stepsEn.every((s) => s.trim().isNotEmpty), isTrue, reason: e.id);
      expect(e.keywordsEn, isNotEmpty, reason: '${e.id}: keywords_en');
      expect(RegExp('[a-zA-Z]').hasMatch(e.titleEn), isTrue, reason: '${e.id}: title_en is English');
    }
  });

  test('«سبيل» answers English how-to questions from the English fields', () async {
    final repo = Repository();
    await repo.load();
    final s = await Sabeel.load(repo);
    String top(String q) => s.ask(q).library.entries.first.id;
    expect(top('how do I change the adhan voice'), 'help:adhan');
    expect(top('adhan not working'), 'help:faq_adhan');
    expect(top('how do I customize the home page'), 'help:home_customize');
    expect(top('change the city'), 'help:city');
    expect(top('backup'), 'help:backup');
    expect(top('monthly timetable'), 'help:monthly');
    expect(top('change language'), 'help:language');
    final a = s.ask('how do I change the adhan voice');
    expect(a.libraryFirst, isTrue);
    expect(a.ayat, isEmpty);
    expect(a.library.entries.first.steps, isNotEmpty);
  });

  test('«سبيل» answers how-to questions with the help steps first', () async {
    final repo = Repository();
    await repo.load();
    final s = await Sabeel.load(repo);
    String top(String q) => s.ask(q).library.entries.first.id;
    expect(top('ازاي أخصص الصفحة الرئيسية'), 'help:home_customize');
    expect(top('كيف أخصص الرئيسية'), 'help:home_customize');
    expect(top('الأذان مش شغال'), 'help:faq_adhan');
    expect(top('الأذان لا يعمل'), 'help:faq_adhan');
    expect(top('ازاي أغير صوت الأذان'), 'help:adhan');
    expect(top('التنزيل بدون نت'), anyOf('help:downloads', 'help:faq_offline'));
    expect(top('ازاي أغير المدينة'), 'help:city');
    expect(top('النسخ الاحتياطي'), 'help:backup');
    final a = s.ask('الأذان مش شغال');
    expect(a.libraryFirst, isTrue);
    expect(a.ayat, isEmpty, reason: 'a how-to answer shows only the steps');
    expect(a.library.entries.first.steps, isNotEmpty);
    // Content questions keep their answers.
    expect(s.ask('كيف أسلم أبو بكر؟').library.entries.map((e) => e.id), contains('companions_islam:abubakr'));
    expect(s.ask('تفسير آية الكرسي').ayat.single.ayah, 255);
  });
}
