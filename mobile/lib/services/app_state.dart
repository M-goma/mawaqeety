import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show EventChannel;
import 'package:flutter/material.dart' show MaterialPageRoute, Navigator, WidgetsBinding;
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/methods.dart';
import '../core/prayer_calculator.dart';
import '../core/settings.dart';
import '../data/mushaf.dart';
import '../data/repository.dart';
import '../main.dart' show navigatorKey;
import '../ui/mushaf_page.dart' show openMushaf;
import '../ui/planner_page.dart' show PlannerPage;
import 'adhan_player.dart';
import 'app_updater.dart';
import 'narration.dart';
import 'download_notifier.dart';
import 'hifz.dart';
import 'mushaf_store.dart';
import 'notification_service.dart';
import 'planner_store.dart';
import 'quran_downloads.dart';
import 'story_downloads.dart';
import 'ghazwa_audio.dart';
import 'ghazwa_downloads.dart';
import '../data/occasions.dart';
import 'tracker.dart';
import 'radio.dart';
import 'recitation.dart';
import 'widget_service.dart';
import '../l10n/l10n.dart';

class PrayerStatus {
  final Prayer? current;
  final Prayer next;
  final DateTime nextTime; // utc
  final Duration remaining;
  final double progress;
  PrayerStatus(this.current, this.next, this.nextTime, this.remaining, this.progress);
}

/// Central app state: settings, data, prayer times and services.
class AppState extends ChangeNotifier {
  static const _key = 'settings.v1';
  final repo = Repository();
  final notifications = NotificationService();
  final adhan = AdhanPlayer();
  final recitation = Recitation();
  final downloads = QuranDownloads();
  final mushaf = MushafIndex();
  final mushafStore = MushafStore();
  final tajweedStore = MushafStore.tajweed();

  /// The page images the Mushaf shows now: tajweed-coloured or plain (Settings › the Mushaf look sheet).
  MushafStore get pageStore => settings.mushafTajweed ? tajweedStore : mushafStore;
  final stories = StoryDownloads();
  final ghazawat = GhazwaDownloads();
  late final ghazwaAudio = GhazwaAudio(ghazawat);
  final tracker = Tracker();
  final planner = PlannerStore();
  final hifz = HifzStore();
  final hifzPlayer = HifzPlayer();
  late final downloadNotifier = DownloadNotifier(downloads, mushafStore, repo, stories, ghazawat);
  final narration = Narration();
  final radio = QuranRadio();
  final updater = AppUpdater();
  final widgets = WidgetService();
  late SharedPreferences _prefs;
  Settings settings = Settings();
  bool ready = false;
  Timer? _ticker;
  String? _lastAutoAdhan;

  static const hijriMonthsAr = [
    'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة',
    'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
  ];

  /// Hijri month names in the interface language (Muharram, Safar, Rabi' al-Awwal…).
  static List<String> get hijriMonths => [
        tr.hMuharram, tr.hSafar, tr.hRabi1, tr.hRabi2, tr.hJumada1, tr.hJumada2,
        tr.hRajab, tr.hShaban, tr.ramadan, tr.hShawwal, tr.hDhulQadah, tr.hDhulHijjah,
      ];

  Future<void> init() async {
    tzdata.initializeTimeZones();
    _prefs = await SharedPreferences.getInstance();
    settings = Settings.fromJsonString(_prefs.getString(_key));
    Lang.set(settings.language);
    await repo.load();
    await downloads.init();
    await mushaf.load();
    mushaf.tajweedOn = () => settings.mushafTajweed;
    await mushafStore.init(mushaf);
    await tajweedStore.init(mushaf);
    await narration.loadRecordings();
    await stories.init();
    await ghazawat.init();
    tracker.wirdGoal = () => settings.wirdGoal;
    await tracker.load();
    planner
      ..today = (() => today)
      ..prayers = prayerMinutes
      ..nowMinute = (() => now.hour * 60 + now.minute)
      ..onChanged = _plannerChanged;
    await planner.load();
    await hifz.load();
    narration.onSaved = stories.noteSaved;
    narration.storyOrder = [for (final p in repo.prophets) p.id];
    recitation
      ..downloads = downloads
      ..englishMode = (() => settings.enAudio);
    hifzPlayer
      ..downloads = downloads
      ..surahName = ((s) => repo.surahs[s - 1].name)
      ..reciterName = ((id) => repo.reciter(id).name)
      ..onStart = (() => quietExcept(hifzPlayer));
    ghazwaAudio.onStart = () => quietExcept(ghazwaAudio);
    // Only one thing plays at a time (stories, recitation, radio, battles, memorization helper):
    // the radio, the helper and the battles stop the others before they start; a recitation or story
    // that starts stops them (listeners below).
    radio.onStart = () => unawaited(quietExcept(radio));
    recitation.addListener(() {
      if (!_quieting && recitation.playing) {
        if (radio.on) unawaited(radio.stop());
        if (ghazwaAudio.active) unawaited(ghazwaAudio.stop());
      }
      if (!_quieting && recitation.active && hifzPlayer.active) unawaited(hifzPlayer.stop());
      _watchFlip();
    });
    radio.addListener(_watchFlip);
    hifzPlayer.addListener(_watchFlip);
    ghazwaAudio.addListener(_watchFlip);
    narration.addListener(() {
      if (!_quieting && narration.speaking && !narration.paused) {
        if (radio.on) unawaited(radio.stop());
        if (hifzPlayer.active) unawaited(hifzPlayer.stop());
        if (ghazwaAudio.active) unawaited(ghazwaAudio.stop());
      }
      _watchFlip();
    });
    await notifications.init(onTap: (r) {
      if (r.actionId?.startsWith('dl_') ?? false) return downloadNotifier.handleAction(r.actionId);
      if (r.actionId?.startsWith('pt_') ?? false) {
        logPrayerAction(r.actionId!, r.payload ?? '');
        return;
      }
      if (r.payload == 'planner') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final ctx = navigatorKey.currentContext;
          if (ctx != null) Navigator.push(ctx, MaterialPageRoute(builder: (_) => const PlannerPage()));
        });
        return;
      }
      if (r.payload == 'kahf') {
        if (r.actionId == 'kahf_later') {
          unawaited(downloadActionInBackground(r));
          return;
        }
        WidgetsBinding.instance.addPostFrameCallback((_) => openKahf());
        return;
      }
      // Any other notification (the ongoing countdown, prayer-time and reminder notices) just opens the app:
      // tapping it never starts the adhan.
    });
    downloadNotifier.onPrayerAction = logPrayerAction;
    downloadNotifier.init();
    ready = true;
    notifyListeners();
    unawaited(reschedule());
    unawaited(adhan.prefetch(repo, settings));
    // Once per second: refresh the countdown and play the adhan if the app is open at prayer time.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> update(void Function(Settings s) change, {bool reschedule = true}) async {
    change(settings);
    await _prefs.setString(_key, settings.toJsonString());
    notifyListeners();
    if (reschedule) await this.reschedule();
  }

  /// Backup file: the settings, the tracker (prayers, adhkar, fasts…) and the memorization progress, as JSON.
  String exportBackup() => jsonEncode({
        'app': 'sabeel',
        'version': 1,
        'date': DateTime.now().toIso8601String(),
        'settings': settings.toJson(),
        'tracker': jsonDecode(tracker.exportJson()),
        'hifz': hifz.toJson(),
        'planner': planner.toJson(),
      });

  /// Restores a backup made by [exportBackup]. Returns false if the file is not one.
  Future<bool> importBackup(String text) async {
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      if (j['app'] != 'sabeel' || j['settings'] is! Map) return false;
      settings = Settings.fromJsonString(jsonEncode(j['settings']));
      Lang.set(settings.language);
      await _prefs.setString(_key, settings.toJsonString());
      await tracker.importJson((j['tracker'] ?? <String, dynamic>{}) as Map<String, dynamic>);
      if (j['hifz'] is Map) await hifz.importJson((j['hifz'] as Map).cast<String, dynamic>());
      if (j['planner'] is Map) await planner.importJson((j['planner'] as Map).cast<String, dynamic>());
      notifyListeners();
      await reschedule();
      return true;
    } catch (e) {
      debugPrint('backup import failed: $e');
      return false;
    }
  }

  /// A "did you pray?" notification button (payload "pt|yyyy-mm-dd|prayer", action "pt_<PrayerLog index>").
  Future<void> logPrayerAction(String action, String payload) async {
    final parts = payload.split('|');
    final v = int.tryParse(action.replaceFirst('pt_', ''));
    if (parts.length != 3 || v == null || v >= PrayerLog.values.length) return;
    final d = DateTime.tryParse(parts[1]);
    final p = Prayer.values.where((x) => x.name == parts[2]).firstOrNull;
    if (d == null || p == null) return;
    await tracker.setPrayer(d, p, PrayerLog.values[v]);
  }

  /// Logs a prayer from the app and stops asking about it.
  Future<void> logPrayer(DateTime date, Prayer p, PrayerLog log) async {
    await tracker.setPrayer(date, p, log);
    unawaited(notifications.refreshPrayerChecks(this));
  }

  Timer? _plannerDebounce;

  /// Planner tasks changed: re-plan their reminders shortly after (a burst of changes re-plans once).
  void _plannerChanged() {
    if (!ready) return;
    _plannerDebounce?.cancel();
    _plannerDebounce = Timer(const Duration(seconds: 2), () => unawaited(reschedule()));
  }

  /// The day's prayers in minutes from its local midnight (a time after midnight is above 1440).
  Map<Prayer, int> prayerMinutes(DateTime date) {
    final times = day(date);
    final midnight = tz.TZDateTime(location, date.year, date.month, date.day);
    return {for (final p in Prayer.values) p: local(times[p]).difference(midnight).inMinutes};
  }

  /// The instant (UTC) of a minute of a local day, as used by the planner.
  DateTime utcAt(DateTime date, int minute) =>
      tz.TZDateTime(location, date.year, date.month, date.day).add(Duration(minutes: minute)).toUtc();

  /// Why [day] is a fasting day, or null: the user's own «أنا صائم اليوم», Ramadan, Arafah, Ashura, Tasu'a, the
  /// white days (13–15), and Mondays/Thursdays when their reminder is on. Never on the Eids or the days of tashreeq.
  String? fastingReason(DateTime day) {
    final h = hijriOf(day);
    final m = h.hMonth, d = h.hDay;
    if ((m == 10 && d == 1) || (m == 12 && d >= 10 && d <= 13)) return null;
    if (settings.fastingToday == dayKey(day)) return tr.fastManualReason;
    if (m == 9) return tr.ramadan;
    for (final o in occasions) {
      if (o.isFast && o.days == 1 && o.month == m && o.day == d) return o.name;
    }
    if (d >= 13 && d <= 15) return tr.whiteDays;
    if (settings.monThuReminder && (day.weekday == DateTime.monday || day.weekday == DateTime.thursday)) {
      return day.weekday == DateTime.monday ? tr.fastMonday : tr.fastThursday;
    }
    return null;
  }

  /// Prayers marked «صلّيت» on the full adhan screen (Android) go into the prayer tracker.
  Future<void> syncPrayedFromAdhan() async {
    for (final (at, p) in await notifications.takePrayed()) {
      final l = local(at);
      final day = DateTime(l.year, l.month, l.day);
      if (tracker.day(day).prayers[p] == null) await tracker.setPrayer(day, p, PrayerLog.alone);
    }
  }

  Future<void> reschedule() async {
    await notifications.schedule(this);
    await widgets.update(this);
  }

  // ---------------- time ----------------
  tz.Location get location {
    try {
      return tz.getLocation(settings.place.tz);
    } catch (_) {
      return tz.local;
    }
  }

  tz.TZDateTime local(DateTime utc) => tz.TZDateTime.from(utc, location);
  tz.TZDateTime get now => tz.TZDateTime.now(location);

  bool _isRamadan(DateTime d) {
    try {
      return HijriCalendar.fromDate(d.add(Duration(days: settings.hijriAdjust))).hMonth == 9;
    } catch (_) {
      return false;
    }
  }

  final Map<String, DailyTimes> _cache = {};

  DailyTimes day(DateTime date) {
    final s = settings;
    final key = '${s.place.lat},${s.place.lng},${s.method},${s.madhab},${s.highLat},${s.customFajr},${s.customIsha},'
        '${s.adjust.values.join(',')},${date.year}-${date.month}-${date.day}';
    return _cache.putIfAbsent(key, () {
      if (_cache.length > 400) _cache.clear();
      final raw = PrayerCalculator.calculate(date.year, date.month, date.day, s.place.lat, s.place.lng, s.options,
          isRamadan: _isRamadan(date));
      return DailyTimes(raw.date, {
        for (final p in Prayer.values) p: raw[p].add(Duration(minutes: s.adjust[p] ?? 0)),
      });
    });
  }

  DateTime get today {
    final n = now;
    return DateTime(n.year, n.month, n.day);
  }

  /// Which of the day's five hadiths to show: it changes with each prayer (Fajr … Isha).
  int get hadithSlot => switch (status().current) {
        Prayer.dhuhr => 1,
        Prayer.asr => 2,
        Prayer.maghrib => 3,
        Prayer.isha => 4,
        _ => 0,
      };

  String get hadithSlotName => [tr.fajr, tr.dhuhr, tr.asr, tr.maghrib, tr.isha][hadithSlot];

  PrayerStatus status() {
    final t = today;
    final nowUtc = DateTime.now().toUtc();
    final timeline = <(Prayer, DateTime)>[];
    for (final d in [t.subtract(const Duration(days: 1)), t, t.add(const Duration(days: 1))]) {
      final day = this.day(d);
      for (final p in Prayer.values) {
        timeline.add((p, day[p]));
      }
    }
    timeline.sort((a, b) => a.$2.compareTo(b.$2));
    var i = timeline.indexWhere((e) => e.$2.isAfter(nowUtc));
    if (i <= 0) i = 1;
    final next = timeline[i], prev = timeline[i - 1];
    final span = next.$2.difference(prev.$2).inSeconds;
    final progress = span <= 0 ? 0.0 : (nowUtc.difference(prev.$2).inSeconds / span).clamp(0.0, 1.0);
    return PrayerStatus(prev.$1 == Prayer.sunrise ? null : prev.$1, next.$1, next.$2, next.$2.difference(nowUtc), progress);
  }

  /// Hijri date of a (local) day, with the user's adjustment.
  HijriCalendar hijriOf(DateTime date) => HijriCalendar.fromDate(date.add(Duration(days: settings.hijriAdjust)));

  /// The local day of a Hijri date (inverse of [hijriOf]).
  DateTime fromHijri(int y, int m, int d) {
    final g = HijriCalendar().hijriToGregorian(y, m, d);
    return DateTime(g.year, g.month, g.day).subtract(Duration(days: settings.hijriAdjust));
  }

  /// Days in a Hijri month (29 or 30).
  int hijriMonthLength(int y, int m) => fromHijri(m == 12 ? y + 1 : y, m == 12 ? 1 : m + 1, 1).difference(fromHijri(y, m, 1)).inDays;

  String hijri(DateTime date) {
    try {
      final h = HijriCalendar.fromDate(date.add(Duration(days: settings.hijriAdjust)));
      return tr.hijriDate(h.hDay, hijriMonths[h.hMonth - 1], h.hYear);
    } catch (_) {
      return '';
    }
  }

  void _tick() {
    if (!ready) return;
    planner.rollover();
    notifyListeners();
    if (!settings.adhanEnabled) return;
    // Android: the native adhan service plays it (also when the app is closed).
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return;
    final nowUtc = DateTime.now().toUtc();
    final d = day(today);
    for (final p in Prayer.values.where((p) => p.isObligatory && (settings.notify[p] ?? true))) {
      final diff = nowUtc.difference(d[p]).inSeconds;
      final key = '${today.toIso8601String()}-${p.name}';
      if (diff >= 0 && diff < 5 && _lastAutoAdhan != key) {
        _lastAutoAdhan = key;
        // Never cut off a recitation, story or the radio the user is listening to:
        // the prayer notification still alerts them, and the in-app adhan is skipped.
        if (audioPlaying) continue;
        unawaited(adhan.playFor(p, repo, settings, friday: today.weekday == DateTime.friday));
      }
    }
  }

  // ---------------- one audio source at a time ----------------
  bool _quieting = false;

  /// True while something the user listens to is playing (stories, recitation, radio, battles, memorization).
  bool get audioPlaying => recitation.playing || (narration.speaking && !narration.paused) || radio.playing ||
      hifzPlayer.playing || ghazwaAudio.playing;

  /// Stops every audio source except [keep] (null = all of them).
  Future<void> quietExcept(Object? keep) async {
    _quieting = true;
    try {
      if (!identical(keep, recitation) && recitation.active) await recitation.stop();
      if (!identical(keep, narration) && narration.speaking) await narration.stop();
      if (!identical(keep, radio) && radio.on) await radio.stop();
      if (!identical(keep, hifzPlayer) && hifzPlayer.active) await hifzPlayer.stop();
      if (!identical(keep, ghazwaAudio) && ghazwaAudio.active) await ghazwaAudio.stop();
    } catch (e) {
      debugPrint('stopping audio: $e');
    } finally {
      _quieting = false;
    }
  }

  // ---------------- Turn the phone face down to pause what is playing (optional) ----------------
  static const _flipEvents = EventChannel('mawaqeety/flip');
  StreamSubscription<dynamic>? _flip;

  void _watchFlip() {
    final playing = recitation.playing || (narration.speaking && !narration.paused) || radio.on ||
        hifzPlayer.playing || ghazwaAudio.playing;
    final want = !kIsWeb && defaultTargetPlatform == TargetPlatform.android && settings.flipStopsAudio && playing;
    if (want && _flip == null) {
      _flip = _flipEvents.receiveBroadcastStream().listen((_) {
        if (recitation.playing) unawaited(recitation.pause());
        if (narration.speaking && !narration.paused) unawaited(narration.pause());
        if (radio.on) unawaited(radio.stop());
        if (hifzPlayer.playing) unawaited(hifzPlayer.pause());
        if (ghazwaAudio.playing) unawaited(ghazwaAudio.pause());
      }, onError: (_) {});
    } else if (!want && _flip != null) {
      unawaited(_flip!.cancel());
      _flip = null;
    }
  }

  // ---------------- Friday: Surat al-Kahf ----------------
  int get kahfFirst => mushaf.pageOf(18, 1);
  int get kahfLast => mushaf.pageOf(18, 110);
  int get kahfTotal => kahfLast - kahfFirst + 1;

  /// The Friday whose Kahf reading is due now: Friday itself, or Thursday after Maghrib. Null otherwise.
  DateTime? get kahfFriday {
    final t = today;
    if (t.weekday == DateTime.friday) {
      // Friday ends at Maghrib.
      return DateTime.now().toUtc().isBefore(day(t)[Prayer.maghrib]) ? t : null;
    }
    if (t.weekday == DateTime.thursday && DateTime.now().toUtc().isAfter(day(t)[Prayer.maghrib])) return t.add(const Duration(days: 1));
    return null;
  }

  /// Pages of al-Kahf opened for the current Friday.
  int get kahfRead {
    final f = kahfFriday;
    return f != null && settings.kahfDay == dayKey(f) ? settings.kahfPages.length : 0;
  }

  /// Called when a Mushaf page is shown.
  // ---------------- Quran wird and khatma ----------------
  static const mushafPages = 604;

  /// Pages per day of the current khatma plan (0 = no plan).
  int get khatmaDaily => settings.khatmaDays <= 0 ? 0 : (mushafPages / settings.khatmaDays).ceil();

  /// Day of the plan (1 = the day it started).
  int get khatmaDay {
    final s = DateTime.tryParse(settings.khatmaStart);
    return s == null ? 1 : today.difference(DateTime(s.year, s.month, s.day)).inDays + 1;
  }

  /// Page the reader should reach by the end of today.
  int get khatmaTarget => (khatmaDaily * khatmaDay).clamp(0, mushafPages);

  /// Pages read today (distinct Mushaf pages opened).
  int get pagesToday => settings.quranDay == dayKey(today) ? settings.quranPages.length : 0;

  void startKhatma(int days) => update((x) {
        x.khatmaDays = days;
        x.khatmaStart = dayKey(today);
        x.khatmaPage = 0;
      });

  void stopKhatma() => update((x) {
        x.khatmaDays = 0;
        x.khatmaPage = 0;
      });

  void _noteQuranPage(int page) {
    final key = dayKey(today);
    final s = settings;
    final newDay = s.quranDay != key;
    if (!newDay && s.quranPages.contains(page) && (s.khatmaDays == 0 || page <= s.khatmaPage)) return;
    update((x) {
      if (newDay) {
        x.quranDay = key;
        x.quranPages = [];
      }
      if (!x.quranPages.contains(page)) x.quranPages = [...x.quranPages, page];
      if (x.khatmaDays > 0 && page > x.khatmaPage) {
        // The last page after reading most of the Mushaf in order (not a jump to the end): a khatma is
        // complete, and the next one starts.
        final complete = page == mushafPages && x.khatmaPage >= 560;
        x.khatmaPage = page;
        if (complete) {
          x.khatmaDone++;
          x.khatmaPage = 0;
          x.khatmaStart = key;
        }
      }
    }, reschedule: false);
    tracker.setPages(today, settings.quranPages.length);
  }

  void noteMushafPage(int page) {
    _noteQuranPage(page);
    final f = kahfFriday;
    if (f == null || page < kahfFirst || page > kahfLast) return;
    final key = dayKey(f);
    if (settings.kahfDay == key && settings.kahfPages.contains(page)) return;
    update((x) {
      if (x.kahfDay != key) {
        x.kahfDay = key;
        x.kahfPages = [];
      }
      x.kahfPages = [...x.kahfPages, page];
    }, reschedule: false);
  }

  /// Opens the Mushaf at the first unread page of al-Kahf.
  void openKahf() {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return;
    final read = kahfFriday != null && settings.kahfDay == dayKey(kahfFriday!) ? settings.kahfPages : const <int>[];
    var p = kahfFirst;
    while (p < kahfLast && read.contains(p)) {
      p++;
    }
    openMushaf(ctx, p);
  }

  Future<void> playAdhanForCurrent() async {
    final st = status();
    final p = st.current ?? Prayer.dhuhr;
    await quietExcept(null);
    await adhan.playFor(p, repo, settings);
  }

  // ---------------- location ----------------
  Future<String?> detectLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return tr.locationOff;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return tr.locationDenied;
      final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 20)));
      final near = repo.nearestCity(pos.latitude, pos.longitude);
      String tzId = near.tz;
      await setPlace(Place(
          nameAr: near.nameAr, nameEn: near.nameEn, countryAr: near.countryAr, countryCode: near.countryCode,
          lat: pos.latitude, lng: pos.longitude, tz: tzId));
      return null;
    } catch (e) {
      return tr.locationFailed;
    }
  }

  /// «تحديث الموقع تلقائيًا»: when the app opens or comes back, if the user turned it on and the location permission
  /// is already granted (never asked here), the place follows the phone once it is [autoLocationKm] or more away.
  /// At most every 20 minutes; low accuracy, the last known position first. Returns the new place, or null.
  static const autoLocationKm = 15.0;
  DateTime _autoLocatedAt = DateTime.fromMillisecondsSinceEpoch(0);
  Future<Place?> autoLocate() async {
    if (kIsWeb || !settings.autoLocation) return null;
    final now = DateTime.now();
    if (now.difference(_autoLocatedAt) < const Duration(minutes: 20)) return null;
    _autoLocatedAt = now;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      final perm = await Geolocator.checkPermission();
      if (perm != LocationPermission.always && perm != LocationPermission.whileInUse) return null;
      var pos = await Geolocator.getLastKnownPosition();
      if (pos == null || now.difference(pos.timestamp) > const Duration(minutes: 30)) {
        pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 15)));
      }
      final old = settings.place;
      if (!placeMoved(old, pos.latitude, pos.longitude)) return null;
      final near = repo.nearestCity(pos.latitude, pos.longitude);
      final p = Place(
          nameAr: near.nameAr, nameEn: near.nameEn, countryAr: near.countryAr, countryCode: near.countryCode,
          lat: pos.latitude, lng: pos.longitude, tz: near.tz);
      await setPlace(p);
      return p;
    } catch (_) {
      return null;
    }
  }

  /// Whether a position is far enough from [old] to move the place (prayer times shift about a minute per 25 km).
  static bool placeMoved(Place old, double lat, double lng) =>
      Geolocator.distanceBetween(old.lat, old.lng, lat, lng) >= autoLocationKm * 1000;

  Future<void> setPlace(Place p) async {
    final countryChanged = p.countryCode != settings.place.countryCode;
    await update((s) {
      s.place = p;
      s.placeChosen = true;
      if (countryChanged) {
        s.method = CalculationMethod.defaultForCountry(p.countryCode);
        s.madhab = CalculationMethod.defaultMadhabForCountry(p.countryCode);
      }
    });
  }

  bool get isWeb => kIsWeb;
}
