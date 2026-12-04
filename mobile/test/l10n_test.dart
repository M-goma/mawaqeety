import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/core/arabic.dart';
import 'package:mawaqeety/core/prayer_calculator.dart';
import 'package:mawaqeety/core/settings.dart';
import 'package:mawaqeety/l10n/l10n.dart';
import 'package:mawaqeety/main.dart';
import 'package:mawaqeety/services/app_state.dart';
import 'package:mawaqeety/ui/home_page.dart';
import 'package:mawaqeety/ui/more_page.dart';
import 'package:mawaqeety/ui/settings_page.dart';
import 'package:mawaqeety/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;

/// The English interface (Settings › اللغة / Language): the two ARB files stay in step, and the main pages build in
/// both languages.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> arb(String lang) =>
      jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
  Set<String> keys(Map<String, dynamic> m) => {for (final k in m.keys) if (!k.startsWith('@')) k};
  Set<String> placeholders(String s) => {for (final m in RegExp(r'\{(\w+)\}').allMatches(s)) m[1]!};

  test('app_ar.arb and app_en.arb have the same keys, no empty values and the same placeholders', () {
    final ar = arb('ar'), en = arb('en');
    expect(keys(ar).difference(keys(en)), isEmpty, reason: 'keys missing from app_en.arb');
    expect(keys(en).difference(keys(ar)), isEmpty, reason: 'keys missing from app_ar.arb');
    for (final k in keys(en)) {
      expect((en[k] as String).trim(), isNotEmpty, reason: 'empty English value: $k');
      expect((ar[k] as String).trim(), isNotEmpty, reason: 'empty Arabic value: $k');
      expect(placeholders(en[k] as String), placeholders(ar[k] as String), reason: 'placeholders differ: $k');
    }
    expect(keys(en).length, greaterThan(1000));
  });

  test('English strings are English: no Arabic letters except in a few bilingual labels', () {
    final en = arb('en');
    // Bilingual or Arabic-on-purpose (example searches in Arabic, the language picker, a quoted hadith…).
    final ok = RegExp(r'^(langSection|langArabic|sabeelHint|sabeelNoResult|howToAskBody|fiqhSearchHint|searchHadithHint|'
        r'sabeelEx\d+|zakatHow|asmaNote)$');
    final bad = [
      for (final k in keys(en))
        if (!ok.hasMatch(k) && RegExp('[ء-ي]').hasMatch(en[k] as String)) k,
    ];
    expect(bad, isEmpty);
  });

  test('the language setting is saved, backed up and switches the strings', () {
    final s = Settings.fromJsonString(null);
    expect(s.language, 'ar');
    s.language = 'en';
    final r = Settings.fromJsonString(jsonEncode(s.toJson()));
    expect(r.language, 'en');
    expect(Settings.fromJsonString('{"language":"fr"}').language, 'ar');

    Lang.set('en');
    expect(tr.tabPrayer, 'Prayer Times');
    expect(Prayer.fajr.label, 'Fajr');
    expect(Prayer.dhuhr.labelOn(DateTime(2026, 11, 27)), "Jumu'ah"); // a Friday
    expect(AppState.hijriMonths[2], "Rabi' al-Awwal");
    expect(Arabic.digits(123), '123');
    expect(Arabic.minutes(5), '5 minutes');
    expect(Lang.direction, TextDirection.ltr);
    Lang.set('ar');
    expect(tr.tabPrayer, 'المواقيت');
    expect(Prayer.fajr.label, 'الفجر');
    expect(AppState.hijriMonths[2], 'ربيع الأول');
    expect(Arabic.digits(123), '١٢٣');
    expect(Arabic.minutes(5), '٥ دقائق');
  });

  group('pages build in both languages', () {
    setUpAll(() async {
      SharedPreferences.setMockInitialValues({});
      tzdata.initializeTimeZones();
      await app.repo.load();
      // Real fonts, so text has its real width (the test font draws wide boxes).
      for (final (family, files) in [
        ('Cairo', ['assets/fonts/Cairo-Regular.ttf', 'assets/fonts/Cairo-SemiBold.ttf', 'assets/fonts/Cairo-Bold.ttf']),
        ('AmiriQuran', ['assets/fonts/AmiriQuran-Regular.ttf']),
      ]) {
        final l = FontLoader(family);
        for (final f in files) {
          l.addFont(rootBundle.load(f));
        }
        await l.load();
      }
      // On Fridays Home shows the Kahf card, which reads the Mushaf page index.
      await app.mushaf.load();
    });
    tearDown(() => Lang.set('ar'));

    Future<void> pump(WidgetTester t, String lang, Widget page) async {
      Lang.set(lang);
      app.settings.language = lang;
      await t.binding.setSurfaceSize(const Size(393, 805));
      final previous0 = FlutterError.onError;
      FlutterError.onError = (d) {
        if (!d.exceptionAsString().contains('overflowed')) previous0?.call(d);
      };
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
        home: page,
      ));
      FlutterError.onError = previous0;
      // Overflow warnings depend on the test fonts (emoji and digits have no real glyphs here); anything else fails.
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (d) {
        if (!d.exceptionAsString().contains('overflowed')) errors.add(d);
      };
      try {
        await t.pump(const Duration(milliseconds: 100));
      } finally {
        FlutterError.onError = previous;
      }
      expect(errors, isEmpty, reason: errors.map((e) => e.exceptionAsString()).join('\n'));
      expect(t.takeException(), isNull);
      expect(Directionality.of(t.element(find.byType(page.runtimeType))), lang == 'en' ? TextDirection.ltr : TextDirection.rtl);
    }

    for (final lang in ['ar', 'en']) {
      testWidgets('More ($lang)', (t) async {
        await pump(t, lang, const MorePage());
        expect(find.text(lang == 'en' ? 'More' : 'المزيد'), findsWidgets);
        expect(find.text(lang == 'en' ? 'Seerah' : 'السيرة النبوية'), findsWidgets);
      });

      testWidgets('Settings ($lang)', (t) async {
        await pump(t, lang, const SettingsPage());
        expect(find.text(lang == 'en' ? 'Language / اللغة' : 'اللغة / Language'), findsOneWidget);
        expect(find.text('English'), findsOneWidget);
      });

      testWidgets('Home ($lang)', (t) async {
        await pump(t, lang, const HomePage());
        expect(find.text(lang == 'en' ? 'Assalamu Alaikum' : 'السلام عليكم'), findsOneWidget);
      });
    }
  });
}
