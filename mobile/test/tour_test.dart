import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/core/arabic.dart';
import 'package:mawaqeety/core/settings.dart';
import 'package:mawaqeety/data/help.dart';
import 'package:mawaqeety/data/repository.dart';
import 'package:mawaqeety/data/sabeel.dart';
import 'package:mawaqeety/data/whats_new.dart';
import 'package:mawaqeety/l10n/l10n.dart';
import 'package:mawaqeety/services/intro.dart';
import 'package:mawaqeety/ui/home_layout.dart';
import 'package:mawaqeety/ui/settings_page.dart';
import 'package:mawaqeety/ui/theme.dart';
import 'package:mawaqeety/ui/tour_page.dart';

/// The welcome tour (shown once on first install) and «ما الجديد» (shown once after an update).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pubspecVersion = RegExp(r'^version:\s*([\d.]+)', multiLine: true)
      .firstMatch(File('pubspec.yaml').readAsStringSync())![1]!;
  // The tour reads its feature names from the help (loaded from the asset bundle in the app).
  final help = HelpData.cached = HelpData.parse(File('assets/data/help.json').readAsStringSync());

  group('versions', () {
    test('compareVersions', () {
      expect(Intro.compareVersions('1.31.2', '1.31.2'), 0);
      expect(Intro.compareVersions('1.32.0', '1.31.9'), 1);
      expect(Intro.compareVersions('1.31.10', '1.31.9'), 1);
      expect(Intro.compareVersions('1.9', '1.10.0'), -1);
      expect(Intro.compareVersions('2.0.0+77', '2.0.0'), 0);
      expect(Intro.compareVersions('0', '1.31.2'), -1);
    });

    test('the What\'s new list is not newer than the app and has its texts in both languages', () {
      expect(Intro.compareVersions(WhatsNew.release, pubspecVersion), lessThanOrEqualTo(0));
      expect(WhatsNew.items.length, inInclusiveRange(4, 14));
      for (final lang in ['ar', 'en']) {
        Lang.set(lang);
        for (final it in WhatsNew.items) {
          expect(it.title().trim(), isNotEmpty);
          expect(it.body().trim(), isNotEmpty);
        }
        for (final s in TourPage.slides) {
          expect(s.title().trim(), isNotEmpty);
          expect(s.body().trim(), isNotEmpty);
        }
      }
      Lang.set('ar');
      expect(TourPage.slides.length, inInclusiveRange(14, 18));
    });
  });

  // The tour introduces every feature: each help entry (the help itself covers every «المزيد» tile, Home shortcut
  // and section, Settings group and tab — test/help_test.dart) must be a chip on some page.
  group('covers every feature', () {
    final chips = [for (final s in TourPage.slides) ...s.chips];
    final onTour = {for (final c in chips) if (c.help != null) c.help!};
    final arb = jsonDecode(File('lib/l10n/app_ar.arb').readAsStringSync()) as Map<String, dynamic>;
    List<String> trMatches(String file, RegExp re) =>
        [for (final m in re.allMatches(File(file).readAsStringSync())) arb[m[1]!] as String];
    // Entries whose `covers` list [cover] and that are on a tour page.
    bool shown(String cover) => help.entries.any((e) => e.covers.contains(cover) && onTour.contains(e.id));

    test('chips name real help entries, with short names in both languages, and open known pages', () {
      for (final c in chips) {
        if (c.help case final id?) {
          final e = help.byId(id);
          expect(e, isNotNull, reason: 'unknown help id $id');
          expect(e!.short.trim(), isNotEmpty, reason: '$id: add "short" to help.json');
          expect(e.shortEn.trim(), isNotEmpty, reason: '$id: add "short_en" to help.json');
          expect(e.short.length, lessThanOrEqualTo(22), reason: '$id: short name too long for a chip');
          expect(e.shortEn.length, lessThanOrEqualTo(24), reason: '$id: short_en too long for a chip');
        } else {
          expect(c.label, isNotNull);
          expect(isHelpRoute(c.route!), isTrue, reason: 'unknown route ${c.route}');
        }
        expect(isHelpRoute(c.routeIn(help)!), isTrue);
      }
      for (final lang in ['ar', 'en']) {
        Lang.set(lang);
        for (final c in chips) {
          expect(c.name(help).trim(), isNotEmpty, reason: '${c.help ?? c.route} ($lang)');
        }
      }
      Lang.set('ar');
    });

    test('every help entry is on a page (except the FAQ, which may be)', () {
      final missing = [for (final e in help.entries) if (e.group != 'faq' && !onTour.contains(e.id)) e.id];
      expect(missing, isEmpty, reason: 'Add a TourChip for these help entries to TourPage.slides');
      expect({for (final e in help.entries) if (onTour.contains(e.id)) e.group}, {for (final g in help.groups) g.id},
          reason: 'every help group is introduced');
    });

    test('every «المزيد» tile and band is on a page', () {
      final src = File('lib/ui/more_page.dart').readAsStringSync();
      // Each band and the tiles after it.
      final bands = RegExp(r"band\(Icons\.\w+,\s*tr\.(\w+)\)").allMatches(src).toList();
      expect(bands.length, greaterThanOrEqualTo(6));
      for (var i = 0; i < bands.length; i++) {
        final part = src.substring(bands[i].end, i + 1 < bands.length ? bands[i + 1].start : src.length);
        final tiles = [
          for (final m in RegExp(r"item\('[^']+',\s*tr\.(\w+)").allMatches(part)) arb[m[1]!] as String,
          // The guide tile is built apart from item().
          if (part.contains(RegExp(r'\bguide,'))) arb['moreGuide'] as String,
        ];
        expect(tiles, isNotEmpty, reason: 'band ${bands[i][1]}');
        expect([for (final t in tiles) if (!shown('more:$t')) t], isEmpty,
            reason: 'band ${arb[bands[i][1]!]}: add these More tiles (their help entries) to the tour');
      }
      final all = trMatches('lib/ui/more_page.dart', RegExp(r"item\('[^']+',\s*tr\.(\w+)"));
      expect([for (final t in all) if (!shown('more:$t')) t], isEmpty);
    });

    test('every tab, Home shortcut and section, and Settings group is on a page', () {
      final tabs = trMatches('lib/ui/home_shell.dart', RegExp(r"NavigationDestination\([^;]*?label: tr\.(\w+)"));
      expect(tabs.length, 5);
      expect([for (final t in tabs) if (!shown('tab:$t')) t], isEmpty);
      expect([for (final s in homeShortcuts) if (!shown('shortcut:${s.id}')) s.id], isEmpty);
      expect([for (final s in homeSections) if (!shown('section:${s.id}')) s.id], isEmpty);
      expect([for (final s in SettingsPage.sections) if (!shown('settings:$s')) s], isEmpty);
    });

    test('pages stay short: a title, one line and a few chips', () {
      for (final lang in ['ar', 'en']) {
        Lang.set(lang);
        for (final s in TourPage.slides) {
          expect(s.chips.length, inInclusiveRange(3, 8), reason: s.title());
          expect(s.body().length, lessThanOrEqualTo(140), reason: s.title());
        }
      }
      Lang.set('ar');
      expect({for (final s in TourPage.slides) s.title()}.length, TourPage.slides.length, reason: 'distinct titles');
    });
  });

  group('the tour', () {
    test('first install: the tour, never What\'s new', () {
      final s = Settings.fromJsonString(null);
      expect(s.tourSeen, isFalse);
      expect(s.lastSeenVersion, '');
      expect(Intro.next(s, pubspecVersion), IntroStep.tour);
      expect(Intro.shouldShowWhatsNew(s, pubspecVersion), isFalse);
    });

    test('shown once: not again after it closes, nor after updates', () {
      final s = Settings.fromJsonString(null)
        ..tourSeen = true
        ..tourVersion = Intro.tourVersion
        ..lastSeenVersion = pubspecVersion;
      final r = Settings.fromJsonString(jsonEncode(s.toJson()));
      expect(r.tourSeen, isTrue);
      expect(r.tourVersion, Intro.tourVersion);
      expect(r.lastSeenVersion, pubspecVersion);
      expect(Intro.next(r, pubspecVersion), IntroStep.none);
      expect(Intro.shouldShowTour(r..lastSeenVersion = '1.30.0'), isFalse);
    });

    test('a newer tour version shows it again; a tour closed half-way shows again', () {
      final s = Settings.fromJsonString(null)
        ..tourSeen = true
        ..tourVersion = Intro.tourVersion - 1;
      expect(Intro.shouldShowTour(s), isTrue);
      // Killed during the tour: nothing was marked, so the next launch shows it.
      final half = Settings.fromJsonString(jsonEncode((Settings.fromJsonString(null)..lastSeenVersion = '1.40.0').toJson()));
      expect(Intro.next(half, '1.40.0'), IntroStep.tour);
    });

    test('users from before the tour get What\'s new, not the tour', () {
      final s = Settings.fromJsonString('{"placeChosen":true,"language":"en"}');
      expect(s.tourVersion, Intro.tourVersion);
      expect(s.tourSeen, isFalse);
      expect(s.lastSeenVersion, '0');
      expect(Intro.next(s, pubspecVersion), IntroStep.whatsNew);
    });
  });

  group('What\'s new', () {
    Settings seen(String last) => Settings.fromJsonString(null)
      ..tourSeen = true
      ..tourVersion = Intro.tourVersion
      ..lastSeenVersion = last;

    test('shown once after an update to a version with a list the user has not seen', () {
      expect(Intro.next(seen('1.30.0'), WhatsNew.release), IntroStep.whatsNew);
      expect(Intro.next(seen('1.30.0'), '9.0.0'), IntroStep.whatsNew);
      // Once shown, the running version is stored: the same version shows nothing.
      expect(Intro.next(seen(WhatsNew.release), WhatsNew.release), IntroStep.none);
    });

    test('not shown when the list is older than the last version seen, on a downgrade or an unknown version', () {
      expect(Intro.next(seen(WhatsNew.release), '9.0.0'), IntroStep.none);
      expect(Intro.next(seen('9.0.0'), '1.0.0'), IntroStep.none);
      expect(Intro.next(seen('1.30.0'), ''), IntroStep.none);
    });

    test('the tour wins when both are due', () {
      final s = seen('1.30.0')..tourVersion = 0;
      expect(Intro.next(s, '9.0.0'), IntroStep.tour);
    });
  });

  group('pages', () {
    tearDown(() => Lang.set('ar'));

    Future<void> pump(WidgetTester t, String lang, Widget home) async {
      Lang.set(lang);
      await t.binding.setSurfaceSize(const Size(393, 805));
      final previous = FlutterError.onError;
      FlutterError.onError = (d) {
        if (!d.exceptionAsString().contains('overflowed')) previous?.call(d);
      };
      addTearDown(() => FlutterError.onError = previous);
      await t.pumpWidget(MaterialApp(
        theme: buildTheme(Brightness.dark, paletteById('emerald')),
        locale: Lang.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: home,
      ));
      await t.pump(const Duration(milliseconds: 100));
    }

    for (final lang in ['ar', 'en']) {
      testWidgets('tour pages, next, back and get started ($lang)', (t) async {
        await pump(t, lang, Builder(
          builder: (c) => Scaffold(body: Center(child: TextButton(onPressed: () => openTour(c), child: const Text('open')))),
        ));
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
        expect(find.byType(TourPage), findsOneWidget);
        expect(Directionality.of(t.element(find.byType(TourPage))), lang == 'en' ? TextDirection.ltr : TextDirection.rtl);
        expect(find.text(tr.tourWelcomeTitle), findsOneWidget);
        expect(find.text(tr.tourSkip), findsOneWidget);
        await t.tap(find.text(tr.tourNext));
        await t.pumpAndSettle();
        expect(find.text(tr.tourPrayerTitle), findsOneWidget);
        await t.tap(find.text(tr.tourBack));
        await t.pumpAndSettle();
        expect(find.text(tr.tourWelcomeTitle), findsOneWidget);
        for (var i = 1; i < TourPage.slides.length; i++) {
          await t.tap(find.text(tr.tourNext));
          await t.pumpAndSettle();
        }
        expect(find.text(tr.tourDoneTitle), findsOneWidget);
        expect(find.text(tr.tourNext), findsNothing);
        await t.tap(find.text(tr.tourStart));
        await t.pumpAndSettle();
        expect(find.byType(TourPage), findsNothing);
      });

      for (final dark in [true, false]) {
        testWidgets('every page lays out without overflow, with its chips ($lang, ${dark ? 'dark' : 'light'})', (t) async {
          Lang.set(lang);
          await t.binding.setSurfaceSize(const Size(393, 805));
          addTearDown(() => t.binding.setSurfaceSize(null));
          await t.pumpWidget(MaterialApp(
            theme: buildTheme(dark ? Brightness.dark : Brightness.light, paletteById('emerald')),
            locale: Lang.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const TourPage(),
          ));
          await t.pumpAndSettle();
          final n = TourPage.slides.length;
          for (var i = 0; i < n; i++) {
            final s = TourPage.slides[i];
            expect(find.text(s.title()), findsWidgets);
            expect(find.text(tr.tourPageOf(Arabic.digits(i + 1), Arabic.digits(n))), findsOneWidget);
            expect(find.text(s.chips.first.name(help)), findsWidgets);
            expect(t.takeException(), isNull);
            if (i < n - 1) {
              await t.tap(find.text(tr.tourNext));
              await t.pumpAndSettle();
            }
          }
          expect(find.text(tr.tourStart), findsOneWidget);
        });
      }

      testWidgets('a chip closes the tour and opens its feature ($lang)', (t) async {
        await pump(t, lang, Builder(
          builder: (c) => Scaffold(body: Center(child: TextButton(onPressed: () => openTour(c), child: const Text('open')))),
        ));
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
        // The Mushaf page: «ألوان المصحف» opens the Quran tab (back on the first route).
        final quran = TourPage.slides.indexWhere((s) => s.chips.any((c) => c.help == 'mushaf'));
        for (var i = 0; i < quran; i++) {
          await t.tap(find.text(tr.tourNext));
          await t.pumpAndSettle();
        }
        await t.tap(find.text(tr.tourChipMushafColors));
        await t.pumpAndSettle();
        expect(find.byType(TourPage), findsNothing);
        expect(find.text('open'), findsOneWidget);
      });

      testWidgets('swiping follows the reading direction ($lang)', (t) async {
        await pump(t, lang, const TourPage());
        // The next page comes from the end side: swipe towards the start.
        await t.fling(find.text(tr.tourWelcomeTitle), Offset(lang == 'en' ? -300 : 300, 0), 1000);
        await t.pumpAndSettle();
        expect(find.text(tr.tourPrayerTitle), findsOneWidget);
      });

      testWidgets('What\'s new sheet lists the features and opens the tour ($lang)', (t) async {
        await pump(t, lang, Builder(
          builder: (c) => Scaffold(
            body: Center(child: TextButton(onPressed: () => showWhatsNew(c, version: '1.32.0'), child: const Text('open'))),
          ),
        ));
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
        expect(find.text(tr.whatsNewTitle), findsOneWidget);
        expect(find.text(tr.whatsNewVersion('1.32.0')), findsOneWidget);
        expect(find.text(WhatsNew.items.first.title()), findsOneWidget);
        await t.tap(find.text(tr.whatsNewShowTour));
        await t.pumpAndSettle();
        expect(find.byType(TourPage), findsOneWidget);
        expect(find.text(tr.whatsNewTitle), findsNothing);
      });
    }
  });

  test('«سبيل» finds the tour and What\'s new', () async {
    final repo = Repository();
    await repo.load();
    final s = await Sabeel.load(repo);
    List<String> top(String q) => [for (final e in s.ask(q).library.entries.take(3)) e.id];
    expect(top('جولة في التطبيق'), anyOf(contains('help:tour'), contains('feature:tour')));
    expect(top('ما الجديد في التطبيق'), anyOf(contains('help:tour'), contains('feature:tour')));
    expect(top('تعريف بالتطبيق'), anyOf(contains('help:tour'), contains('feature:tour')));
    expect(top("what's new"), contains('help:tour'));
    expect(top('app tour'), contains('help:tour'));
  });
}
