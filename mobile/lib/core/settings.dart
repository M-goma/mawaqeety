import 'dart:convert';

import '../l10n/l10n.dart';
import 'methods.dart';
import 'prayer_calculator.dart';

class Place {
  final String nameAr, nameEn, countryAr, countryCode, tz;
  final double lat, lng;
  const Place({required this.nameAr, required this.nameEn, required this.countryAr, required this.countryCode,
      required this.lat, required this.lng, required this.tz});

  static const cairo = Place(nameAr: 'القاهرة', nameEn: 'Cairo', countryAr: 'مصر', countryCode: 'EG',
      lat: 30.0444, lng: 31.2357, tz: 'Africa/Cairo');

  /// English country names by code (filled from assets/data/cities.json).
  static Map<String, String> countriesEn = const {'EG': 'Egypt'};

  String get countryLabel => Lang.isEn ? (countriesEn[countryCode] ?? '') : countryAr;
  String get nameLabel => Lang.isEn && nameEn.isNotEmpty ? nameEn : nameAr;

  String get display => Lang.isEn
      ? (countryLabel.isEmpty ? nameLabel : '$nameLabel, $countryLabel')
      : (countryAr.isEmpty ? nameAr : '$nameAr، $countryAr');

  Map<String, dynamic> toJson() =>
      {'nameAr': nameAr, 'nameEn': nameEn, 'countryAr': countryAr, 'cc': countryCode, 'lat': lat, 'lng': lng, 'tz': tz};

  factory Place.fromJson(Map<String, dynamic> j) => Place(
      nameAr: j['nameAr'] ?? '', nameEn: j['nameEn'] ?? '', countryAr: j['countryAr'] ?? '', countryCode: j['cc'] ?? '',
      lat: (j['lat'] as num).toDouble(), lng: (j['lng'] as num).toDouble(), tz: j['tz'] ?? '');
}

enum ThemeChoice { dark, light, system }

class Bookmark {
  final int surah, ayah;
  const Bookmark(this.surah, this.ayah);
  Map<String, dynamic> toJson() => {'s': surah, 'a': ayah};
  factory Bookmark.fromJson(Map<String, dynamic> j) => Bookmark(j['s'], j['a']);
  @override
  bool operator ==(Object o) => o is Bookmark && o.surah == surah && o.ayah == ayah;
  @override
  int get hashCode => Object.hash(surah, ayah);
}

/// All user settings, persisted as one JSON document.
class Settings {
  Place place = Place.cairo;
  bool placeChosen = false;
  MethodId method = MethodId.egyptian;
  AsrMadhab madhab = AsrMadhab.shafii;
  HighLatitudeRule highLat = HighLatitudeRule.angleBased;
  double customFajr = 18, customIsha = 17;
  Map<Prayer, int> adjust = {for (final p in Prayer.values) p: 0};
  Map<Prayer, bool> notify = {for (final p in Prayer.values) p: p != Prayer.sunrise};
  int preAlertMinutes = 10; // 0 = off
  bool adhanEnabled = true;
  /// At prayer time: 'full' = the full adhan, 'voice' = a short spoken alert («حان الآن موعد صلاة …»).
  String adhanMode = 'full';
  bool adhanFlip = true; // turning the phone face down silences the adhan
  bool adhanPower = true; // the power button silences the adhan
  bool autoLocation = false; // update the place from the phone's location when the app opens (no background location)
  bool adhanFullScreen = true; // Android: the adhan opens a full screen over the lock screen
  bool adhanAnimated = true; // …the animated one (scenes of mosques and the words of the adhan), or the plain one
  // Fasting times (السحور والإفطار) on fasting days: Ramadan, the white days, Mondays/Thursdays, Arafah, Ashura…
  bool suhoorReminder = true; // a reminder before Fajr on fasting days
  int suhoorMinutes = 45; // how long before Fajr
  bool iftarReminder = true; // at Maghrib on fasting days, with the iftar dua
  String fastingToday = ''; // yyyy-mm-dd the user marked «أنا صائم اليوم»
  // «التذكير بالذكر»: the salawat on the Prophet ﷺ and other adhkar, in a daily window.
  int salawatEvery = 0; // minutes between salawat reminders; 0 = off
  bool salawatFriday = true; // on Fridays twice as often (at least every 30 minutes)
  List<int> dhikrItems = []; // Hisn al-Muslim numbers of the other adhkar to remind of, in turn
  bool adhkarMine = false; // the Adhkar tab shows «أذكاري» (the user's own list) instead of all the adhkar
  List<String> adhkarHidden = []; // «m:<key>» / «e:<key>» (Dhikr.key): the app's adhkar left out of «أذكاري»
  List<Map<String, Object?>> adhkarCustom = []; // the adhkar the user wrote: {text, count, m, e}
  int dhikrEvery = 120; // minutes between the other adhkar
  int dhikrFrom = 7, dhikrTo = 23; // the window (hours, local)
  bool dhikrSkipPrayer = true; // no reminder within 15 minutes of a prayer
  String dhikrSound = 'vibrate'; // 'vibrate' | 'soft' | 'silent'
  bool whiteDaysReminder = true; // reminder the evening before the white days (13–15 of each Hijri month)
  bool adhanSilent = true; // the adhan sounds even when the phone is on silent / vibrate
  bool flipStopsAudio = false; // turning the phone face down also pauses a recitation, story or the radio
  String adhanId = 'minshawi';
  String fajrAdhanId = 'cairo-fajr';
  int hijriAdjust = 0;
  bool use24h = false;
  ThemeChoice theme = ThemeChoice.dark;
  String palette = 'emerald';
  double quranFontSize = 26;
  String reciterId = 'Minshawy_Murattal_128kbps';
  /// English audio of the meanings (Saheeh International read by Ibrahim Walk, everyayah.com) in the recitation
  /// player: 'off', 'after' (after each Arabic ayah) or 'only' (the English alone).
  String enAudio = 'off';
  String tafsirId = 'muyassar'; // the ayah sheet's tafsir: Tafsir.books (muyassar | saadi | mukhtasar)
  bool continueNextSurah = true;
  String narrationVoice = 'male'; // 'male' | 'female'
  // Per-gender voice tuning (device voice name, pitch, speed). Empty name = automatic.
  String voiceMale = '', voiceFemale = '';
  double pitchMale = 0.62, pitchFemale = 1.1;
  double rateMale = 0.42, rateFemale = 0.47;
  bool ongoingCountdown = true;
  /// Home-screen widget style: 'clock' (clock + countdown badge), 'cell' (countdown in the prayer cell), 'countdown' (big countdown).
  String widgetStyle = 'clock';
  /// Home tab: the sections shown, in order, and the shortcut tiles (ids from ui/home_layout.dart).
  List<String> homeSections = List.of(defaultHomeSections);
  List<String> homeShortcuts = List.of(defaultHomeShortcuts);
  static const defaultHomeSections = ['prayer', 'radio', 'harvest', 'kahf', 'hadith', 'shortcuts', 'ask'];
  static const defaultHomeShortcuts = ['prophets', 'companions', 'hadith', 'hisn', 'tasbeeh', 'qibla'];
  /// Interface language: 'ar' (default) or 'en'. Religious content stays in Arabic.
  String language = 'ar';
  bool storyAutoplay = false; // play the next prophet story when one ends // Android: persistent notification with the time left to the next prayer
  Bookmark? lastRead;
  List<Bookmark> bookmarks = [];
  /// Mushaf colours: 'auto' (follows the app theme), 'paper', 'white', 'navy', 'sepia', 'charcoal'.
  String mushafMode = 'auto';
  String mushafNight = 'navy'; // night colours used by 'auto'
  double mushafDim = 0; // 0..0.6 extra dimming inside the Mushaf
  int mushafPage = 1; // last page opened
  bool mushafHint = false; // the long-press tip was shown
  bool mushafTajweed = false; // the tajweed-coloured Mushaf pages instead of the plain ones
  /// «المصحف بالروايات» (text reading view): the riwayah ('hafs' default; ids in data/qiraat.dart), the font used
  /// for Hafs ('kfgqpc' default, 'amiri', 'scheherazade' — the other riwayat always use their own KFGQPC font),
  /// the text size and the last surah read there. The image Mushaf above is not affected.
  String riwayah = 'hafs';
  String quranFont = 'kfgqpc';
  double qiraatFontSize = 27;
  int qiraatSurah = 1;
  // Tasbeeh and the daily tracker
  int wirdGoal = 100; // daily tasbeeh goal (0 = none)
  bool prayerCheck = true; // "did you pray?" notification after each prayer
  bool fridayKahf = true; // Surat al-Kahf reminder (Thursday after Maghrib and Friday morning)
  bool fridayHour = true; // the hour of answered prayer (last hour before Maghrib on Friday)
  String kahfDay = ''; // Friday (yyyy-mm-dd) the pages below belong to
  List<int> kahfPages = []; // Mushaf pages of al-Kahf opened that Friday
  int iconSize = 1; // 0 small, 1 medium (default), 2 large
  bool hadithFull = false; // show hadiths with their full chain of narrators (default: the text only)
  List<String> hadithMarks = []; // saved hadiths: "<collection>:<index>"
  int tasbeehPhrase = 0; // index in the phrase list (built-in first, then custom)
  int tasbeehTarget = 33; // 33, 100, 0 = free, -1 = after-prayer sequence (33+33+34)
  List<String> tasbeehCustom = [];
  int tasbeehCount = 0; // current round
  int tasbeehStep = 0; // step of the after-prayer sequence
  // Quran khatma plan
  int khatmaDays = 0; // 0 = no plan; else finish the Mushaf in this many days
  String khatmaStart = ''; // yyyy-mm-dd the current khatma began
  int khatmaPage = 0; // furthest page reached in the current khatma
  int khatmaDone = 0; // completed khatmas
  bool khatmaReminder = true; // daily reminder of the wird
  String quranDay = ''; // yyyy-mm-dd the pages below belong to
  List<int> quranPages = []; // Mushaf pages read that day
  // Occasions and voluntary fasts
  bool occasionsReminder = true; // Arafah, Ashura, Tasu'a, the six of Shawwal…
  bool monThuReminder = false; // Monday and Thursday fasts
  // Zakat
  double goldPrice = 0, silverPrice = 0; // per gram (24k gold, pure silver), entered by the user
  bool nisabSilver = false; // nisab by silver (595 g) instead of gold (85 g)
  // The welcome tour and «ما الجديد» (services/intro.dart decides when each one opens by itself).
  bool tourSeen = false; // the tour was shown (and closed) at least once
  int tourVersion = 0; // the tour version last shown: it opens by itself again only when Intro.tourVersion grows
  String lastSeenVersion = ''; // app version at the last launch ('' = first install, '0' = from before the tour)

  CalculationOptions get options {
    var m = CalculationMethod.get(method);
    if (method == MethodId.custom) m = m.withAngles(customFajr, customIsha);
    return CalculationOptions(m, madhab: madhab, highLatitude: highLat);
  }

  Map<String, dynamic> toJson() => {
        'place': place.toJson(), 'placeChosen': placeChosen, 'method': method.name, 'madhab': madhab.name,
        'highLat': highLat.name, 'customFajr': customFajr, 'customIsha': customIsha,
        'adjust': {for (final e in adjust.entries) e.key.name: e.value},
        'notify': {for (final e in notify.entries) e.key.name: e.value},
        'preAlert': preAlertMinutes, 'adhanEnabled': adhanEnabled, 'adhanMode': adhanMode, 'adhanFlip': adhanFlip, 'adhanPower': adhanPower, 'adhanFullScreen': adhanFullScreen, 'adhanAnimated': adhanAnimated, 'autoLocation': autoLocation, 'suhoorReminder': suhoorReminder, 'suhoorMinutes': suhoorMinutes, 'iftarReminder': iftarReminder, 'fastingToday': fastingToday, 'salawatEvery': salawatEvery, 'salawatFriday': salawatFriday, 'dhikrItems': dhikrItems, 'adhkarMine': adhkarMine, 'adhkarHidden': adhkarHidden, 'adhkarCustom': adhkarCustom, 'dhikrEvery': dhikrEvery, 'dhikrFrom': dhikrFrom, 'dhikrTo': dhikrTo, 'dhikrSkipPrayer': dhikrSkipPrayer, 'dhikrSound': dhikrSound, 'adhanSilent': adhanSilent, 'whiteDaysReminder': whiteDaysReminder, 'flipStopsAudio': flipStopsAudio, 'adhanId': adhanId, 'fajrAdhanId': fajrAdhanId,
        'hijriAdjust': hijriAdjust, 'use24h': use24h, 'theme': theme.name, 'palette': palette, 'quranFontSize': quranFontSize, 'reciterId': reciterId, 'enAudio': enAudio, 'tafsirId': tafsirId, 'continueNextSurah': continueNextSurah, 'narrationVoice': narrationVoice, 'voiceMale': voiceMale, 'voiceFemale': voiceFemale,
        'pitchMale': pitchMale, 'pitchFemale': pitchFemale, 'rateMale': rateMale, 'rateFemale': rateFemale,
        'language': language, 'ongoingCountdown': ongoingCountdown, 'widgetStyle': widgetStyle, 'storyAutoplay': storyAutoplay, 'homeSections': homeSections, 'homeShortcuts': homeShortcuts,
        'mushafMode': mushafMode, 'mushafNight': mushafNight, 'mushafDim': mushafDim, 'mushafPage': mushafPage, 'mushafHint': mushafHint, 'mushafTajweed': mushafTajweed, 'riwayah': riwayah, 'quranFont': quranFont, 'qiraatFontSize': qiraatFontSize, 'qiraatSurah': qiraatSurah, 'wirdGoal': wirdGoal, 'prayerCheck': prayerCheck, 'fridayKahf': fridayKahf, 'fridayHour': fridayHour, 'kahfDay': kahfDay, 'kahfPages': kahfPages, 'hadithFull': hadithFull, 'iconSize': iconSize, 'hadithMarks': hadithMarks, 'tasbeehPhrase': tasbeehPhrase, 'tasbeehTarget': tasbeehTarget, 'tasbeehCustom': tasbeehCustom, 'tasbeehCount': tasbeehCount, 'tasbeehStep': tasbeehStep,
        'khatmaDays': khatmaDays, 'khatmaStart': khatmaStart, 'khatmaPage': khatmaPage, 'khatmaDone': khatmaDone, 'khatmaReminder': khatmaReminder,
        'quranDay': quranDay, 'quranPages': quranPages, 'occasionsReminder': occasionsReminder, 'monThuReminder': monThuReminder,
        'goldPrice': goldPrice, 'silverPrice': silverPrice, 'nisabSilver': nisabSilver,
        'tourSeen': tourSeen, 'tourVersion': tourVersion, 'lastSeenVersion': lastSeenVersion,
        'lastRead': lastRead?.toJson(), 'bookmarks': bookmarks.map((b) => b.toJson()).toList(),
      };

  static T _enum<T extends Enum>(List<T> values, Object? name, T fallback) =>
      values.firstWhere((v) => v.name == name, orElse: () => fallback);

  static Settings fromJsonString(String? s) {
    final r = Settings();
    if (s == null || s.isEmpty) return r;
    try {
      final j = jsonDecode(s) as Map<String, dynamic>;
      if (j['place'] != null) r.place = Place.fromJson(j['place']);
      r.placeChosen = j['placeChosen'] ?? false;
      r.method = _enum(MethodId.values, j['method'], r.method);
      r.madhab = _enum(AsrMadhab.values, j['madhab'], r.madhab);
      r.highLat = _enum(HighLatitudeRule.values, j['highLat'], r.highLat);
      r.customFajr = (j['customFajr'] ?? 18).toDouble();
      r.customIsha = (j['customIsha'] ?? 17).toDouble();
      for (final p in Prayer.values) {
        r.adjust[p] = (j['adjust']?[p.name] ?? 0) as int;
        r.notify[p] = (j['notify']?[p.name] ?? (p != Prayer.sunrise)) as bool;
      }
      r.preAlertMinutes = j['preAlert'] ?? 10;
      r.adhanEnabled = j['adhanEnabled'] ?? true;
      r.adhanMode = j['adhanMode'] == 'voice' ? 'voice' : 'full';
      r.adhanFlip = j['adhanFlip'] ?? true;
      r.adhanPower = j['adhanPower'] ?? true;
      r.adhanSilent = j['adhanSilent'] ?? true;
      r.whiteDaysReminder = j['whiteDaysReminder'] ?? true;
      r.flipStopsAudio = j['flipStopsAudio'] ?? false;
      r.adhanId = j['adhanId'] ?? r.adhanId;
      r.fajrAdhanId = j['fajrAdhanId'] ?? r.fajrAdhanId;
      r.hijriAdjust = j['hijriAdjust'] ?? 0;
      r.use24h = j['use24h'] ?? false;
      r.theme = _enum(ThemeChoice.values, j['theme'], r.theme);
      r.palette = j['palette'] ?? 'emerald';
      r.quranFontSize = (j['quranFontSize'] ?? 26).toDouble();
      r.reciterId = j['reciterId'] ?? r.reciterId;
      // Alafasy was removed from the app (1.28): move anyone who chose him to the new defaults.
      bool removed(String id) => RegExp('afasy|mishary', caseSensitive: false).hasMatch(id);
      if (removed(r.adhanId)) r.adhanId = 'minshawi';
      if (removed(r.fajrAdhanId)) r.fajrAdhanId = 'cairo-fajr';
      if (removed(r.reciterId)) r.reciterId = 'Minshawy_Murattal_128kbps';
      r.enAudio = const ['after', 'only'].contains(j['enAudio']) ? j['enAudio'] : 'off';
      r.tafsirId = j['tafsirId'] ?? r.tafsirId;
      r.continueNextSurah = j['continueNextSurah'] ?? true;
      r.narrationVoice = j['narrationVoice'] ?? 'male';
      r.voiceMale = j['voiceMale'] ?? '';
      r.voiceFemale = j['voiceFemale'] ?? '';
      r.pitchMale = (j['pitchMale'] ?? 0.62).toDouble();
      r.pitchFemale = (j['pitchFemale'] ?? 1.1).toDouble();
      r.rateMale = (j['rateMale'] ?? 0.42).toDouble();
      r.rateFemale = (j['rateFemale'] ?? 0.47).toDouble();
      r.language = j['language'] == 'en' ? 'en' : 'ar';
      r.ongoingCountdown = j['ongoingCountdown'] ?? true;
      r.widgetStyle = j['widgetStyle'] ?? 'clock';
      r.storyAutoplay = j['storyAutoplay'] ?? false;
      if (j['homeSections'] is List) r.homeSections = (j['homeSections'] as List).whereType<String>().toList();
      if (j['homeShortcuts'] is List) r.homeShortcuts = (j['homeShortcuts'] as List).whereType<String>().toList();
      r.mushafMode = j['mushafMode'] ?? 'auto';
      r.mushafNight = j['mushafNight'] ?? 'navy';
      r.mushafDim = (j['mushafDim'] ?? 0).toDouble();
      r.mushafPage = j['mushafPage'] ?? 1;
      r.mushafHint = j['mushafHint'] ?? false;
      r.mushafTajweed = j['mushafTajweed'] ?? false;
      r.adhanFullScreen = j['adhanFullScreen'] ?? true;
      r.adhanAnimated = j['adhanAnimated'] ?? true;
      r.autoLocation = j['autoLocation'] ?? false;
      r.suhoorReminder = j['suhoorReminder'] ?? true;
      r.suhoorMinutes = ((j['suhoorMinutes'] ?? 45) as num).toInt().clamp(10, 180);
      r.iftarReminder = j['iftarReminder'] ?? true;
      r.fastingToday = j['fastingToday'] is String ? j['fastingToday'] : '';
      r.salawatEvery = ((j['salawatEvery'] ?? 0) as num).toInt();
      r.salawatFriday = j['salawatFriday'] ?? true;
      r.dhikrItems = [for (final x in (j['dhikrItems'] as List?) ?? const []) if (x is int) x];
      r.adhkarMine = j['adhkarMine'] ?? false;
      r.adhkarHidden = [for (final x in (j['adhkarHidden'] as List?) ?? const []) if (x is String) x];
      r.adhkarCustom = [
        for (final x in (j['adhkarCustom'] as List?) ?? const [])
          if (x is Map && x['text'] is String) {for (final e in x.entries) '${e.key}': e.value},
      ];
      r.dhikrEvery = ((j['dhikrEvery'] ?? 120) as num).toInt();
      r.dhikrFrom = ((j['dhikrFrom'] ?? 7) as num).toInt().clamp(0, 23);
      r.dhikrTo = ((j['dhikrTo'] ?? 23) as num).toInt().clamp(1, 24);
      r.dhikrSkipPrayer = j['dhikrSkipPrayer'] ?? true;
      r.dhikrSound = j['dhikrSound'] is String ? j['dhikrSound'] : 'vibrate';
      r.riwayah = j['riwayah'] is String ? j['riwayah'] : 'hafs';
      r.quranFont = j['quranFont'] is String ? j['quranFont'] : 'kfgqpc';
      r.qiraatFontSize = ((j['qiraatFontSize'] ?? 27) as num).toDouble().clamp(18, 48).toDouble();
      r.qiraatSurah = ((j['qiraatSurah'] ?? 1) as num).toInt().clamp(1, 114);
      r.wirdGoal = j['wirdGoal'] ?? 100;
      r.prayerCheck = j['prayerCheck'] ?? true;
      r.fridayKahf = j['fridayKahf'] ?? true;
      r.fridayHour = j['fridayHour'] ?? true;
      r.kahfDay = j['kahfDay'] ?? '';
      r.kahfPages = [for (final x in (j['kahfPages'] as List?) ?? const []) x as int];
      r.hadithFull = j['hadithFull'] ?? false;
      r.iconSize = (j['iconSize'] as int?)?.clamp(0, 2) ?? 1;
      r.hadithMarks = [for (final x in (j['hadithMarks'] as List?) ?? const []) x as String];
      r.khatmaDays = j['khatmaDays'] ?? 0;
      r.khatmaStart = j['khatmaStart'] ?? '';
      r.khatmaPage = j['khatmaPage'] ?? 0;
      r.khatmaDone = j['khatmaDone'] ?? 0;
      r.khatmaReminder = j['khatmaReminder'] ?? true;
      r.quranDay = j['quranDay'] ?? '';
      r.quranPages = [for (final x in (j['quranPages'] as List?) ?? const []) x as int];
      r.occasionsReminder = j['occasionsReminder'] ?? true;
      r.monThuReminder = j['monThuReminder'] ?? false;
      r.goldPrice = (j['goldPrice'] ?? 0).toDouble();
      r.silverPrice = (j['silverPrice'] ?? 0).toDouble();
      r.nisabSilver = j['nisabSilver'] ?? false;
      if (j.containsKey('tourVersion')) {
        r.tourSeen = j['tourSeen'] ?? false;
        r.tourVersion = j['tourVersion'] ?? 0;
        r.lastSeenVersion = j['lastSeenVersion'] ?? '';
      } else {
        // Saved before the tour existed (1.31 and earlier): an existing user, who gets «ما الجديد» rather than the
        // tour (it stays in More › App tour).
        r.tourVersion = 1;
        r.lastSeenVersion = '0';
      }
      r.tasbeehPhrase = j['tasbeehPhrase'] ?? 0;
      r.tasbeehTarget = j['tasbeehTarget'] ?? 33;
      r.tasbeehCustom = ((j['tasbeehCustom'] ?? []) as List).cast<String>();
      r.tasbeehCount = j['tasbeehCount'] ?? 0;
      r.tasbeehStep = j['tasbeehStep'] ?? 0;
      if (j['lastRead'] != null) r.lastRead = Bookmark.fromJson(j['lastRead']);
      r.bookmarks = ((j['bookmarks'] ?? []) as List).map((e) => Bookmark.fromJson(e)).toList();
    } catch (_) {/* corrupted -> defaults */}
    return r;
  }

  String toJsonString() => jsonEncode(toJson());
}
