import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/core/settings.dart';
import 'package:mawaqeety/data/repository.dart';
import 'package:mawaqeety/data/sabeel.dart';
import 'package:mawaqeety/data/whats_new.dart';
import 'package:mawaqeety/l10n/l10n.dart';
import 'package:mawaqeety/services/intro.dart';
import 'package:mawaqeety/ui/theme.dart';
import 'package:mawaqeety/ui/tour_page.dart';

/// The welcome tour (shown once on first install) and «ما الجديد» (shown once after an update).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pubspecVersion = RegExp(r'^version:\s*([\d.]+)', multiLine: true)
      .firstMatch(File('pubspec.yaml').readAsStringSync())![1]!;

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
      expect(TourPage.slides.length, inInclusiveRange(6, 8));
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
