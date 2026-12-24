import 'dart:convert';
import 'package:flutter/foundation.dart';

import '../data/hisn.dart';
import 'dhikr_plan.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/arabic.dart';
import '../core/prayer_calculator.dart';
import '../data/occasions.dart';
import '../data/planner.dart';
import 'adhan_player.dart';
import 'app_state.dart';
import 'download_notifier.dart';
import 'tracker.dart';
import '../l10n/l10n.dart';

/// Schedules local notifications for the coming days (Android & iOS). No-op on web.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ok = false;

  /// iOS keeps at most 64 pending notifications; stay under it.
  static const _maxPending = 60;

  Future<void> init({void Function(NotificationResponse r)? onTap}) async {
    if (kIsWeb) return;
    try {
      const android = AndroidInitializationSettings('@drawable/ic_stat_notify');
      const darwin = DarwinInitializationSettings(
          requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false);
      await _plugin.initialize(
        settings: const InitializationSettings(android: android, iOS: darwin),
        onDidReceiveNotificationResponse: (r) => onTap?.call(r),
        onDidReceiveBackgroundNotificationResponse: downloadActionInBackground,
      );
      _ok = true;
    } catch (e) {
      debugPrint('notifications init failed: $e');
    }
  }

  Future<void> requestPermissions() async {
    if (!_ok) return;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, sound: true, badge: false);
  }

  static NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      'prayer_times_v1', tr.chPrayerTimes,
      channelDescription: tr.chPrayerTimesDesc,
      importance: Importance.max,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('chime'),
      category: AndroidNotificationCategory.alarm,
    ),
    iOS: DarwinNotificationDetails(presentSound: true, presentAlert: true),
  );

  static NotificationDetails get _preDetails => NotificationDetails(
    android: AndroidNotificationDetails(
      'prayer_reminder_v1', tr.chPreAlert,
      channelDescription: tr.chPreAlertDesc,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(presentSound: true, presentAlert: true),
  );

  static const _countdownBaseId = 9000;

  static AndroidNotificationDetails _countdownDetails(DateTime nextUtc, Duration visibleFor) => AndroidNotificationDetails(
        'prayer_countdown_v1', tr.chCountdown,
        channelDescription: tr.chCountdownDesc,
        importance: Importance.low,
        priority: Priority.low,
        playSound: false,
        enableVibration: false,
        silent: true,
        onlyAlertOnce: true,
        ongoing: true,
        autoCancel: false,
        channelShowBadge: false,
        showWhen: true,
        when: nextUtc.millisecondsSinceEpoch,
        usesChronometer: true,
        chronometerCountDown: true,
        // Disappears exactly when the next countdown (scheduled for that moment) appears.
        timeoutAfter: visibleFor.inMilliseconds,
        visibility: NotificationVisibility.public,
        category: AndroidNotificationCategory.status,
      );

  /// Android only: a silent, persistent notification counting down to the next prayer,
  /// pre-scheduled for every prayer of the coming days so it keeps rolling without the app running.
  Future<void> _scheduleCountdown(AppState app) async {
    if (defaultTargetPlatform != TargetPlatform.android || !app.settings.ongoingCountdown) return;
    final s = app.settings;
    final nowUtc = DateTime.now().toUtc();
    final timeline = <(Prayer, DateTime)>[];
    for (var d = -1; d < 8; d++) {
      final day = app.day(app.today.add(Duration(days: d)));
      for (final p in Prayer.values) {
        timeline.add((p, day[p]));
      }
    }
    timeline.sort((a, b) => a.$2.compareTo(b.$2));
    String title(Prayer p, DateTime t) => p == Prayer.sunrise
        ? tr.sunriseAt(_fmt(app.local(t), s.use24h))
        : tr.prayerAt(p.label, _fmt(app.local(t), s.use24h));
    final body = tr.countdownTitle(s.place.nameLabel);
    var id = _countdownBaseId;
    for (var i = 1; i < timeline.length; i++) {
      final (prevP, prevT) = timeline[i - 1];
      final (nextP, nextT) = timeline[i];
      if (!nextT.isAfter(nowUtc)) continue;
      final details = NotificationDetails(android: _countdownDetails(nextT, nextT.difference(prevT.isAfter(nowUtc) ? prevT : nowUtc)));
      if (!prevT.isAfter(nowUtc)) {
        // Current period: show it right away.
        await _plugin.show(id: id++, title: title(nextP, nextT), body: body, notificationDetails: details);
      } else {
        await _plugin.zonedSchedule(
          id: id++,
          scheduledDate: tz.TZDateTime.from(prevT, tz.UTC),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          title: title(nextP, nextT),
          body: body,
        );
      }
    }
  }

  static const _adhan = MethodChannel('mawaqeety/adhan');

  /// Android: the full adhan plays at prayer time from a native service, even when the app is closed.
  bool _fullAdhan(AppState app) => defaultTargetPlatform == TargetPlatform.android && app.settings.adhanEnabled;

  /// Android 12+: whether the adhan may ring at the exact minute («المنبهات والتذكيرات» permission).
  /// Without it Android may delay the alarm or refuse to start the adhan.
  Future<bool> canExactAlarms() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      return await _adhan.invokeMethod<bool>('canExact') ?? true;
    } catch (_) {
      return true;
    }
  }

  /// Android 14+: whether the adhan may open its full screen over the lock screen.
  Future<bool> canFullScreen() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      return await _adhan.invokeMethod<bool>('canFullScreen') ?? true;
    } catch (_) {
      return true;
    }
  }

  /// Opens the system page where the user allows full-screen notifications for the app.
  Future<void> requestFullScreen() async {
    try {
      await _adhan.invokeMethod('requestFullScreen');
    } catch (_) {}
  }

  /// The prayers marked «صلّيت» on the adhan screen since the last call: (time of the adhan, prayer).
  Future<List<(DateTime, Prayer)>> takePrayed() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return const [];
    try {
      final raw = await _adhan.invokeMethod<String>('takePrayed') ?? '[]';
      return [
        for (final o in jsonDecode(raw) as List)
          if (Prayer.values.where((p) => p.name == o['prayer']).firstOrNull case final p?)
            (DateTime.fromMillisecondsSinceEpoch(o['at'] as int, isUtc: true), p),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Opens the system page where the user allows exact alarms for the app.
  Future<void> requestExactAlarms() async {
    try {
      await _adhan.invokeMethod('requestExact');
    } catch (_) {}
  }

  Future<void> _scheduleFullAdhan(AppState app) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      if (!_fullAdhan(app)) {
        _test = null;
        await _adhan.invokeMethod('cancel');
        return;
      }
      final items = await _fullAdhanItems(app);
      // A test alert («جرّب الأذان بعد دقيقة») rides along until it has played: `schedule` replaces the whole list,
      // so every re-plan (e.g. when the app is opened again) must keep it.
      final test = _test;
      if (test != null && (test['at'] as int) > DateTime.now().millisecondsSinceEpoch) {
        items.add(test);
      } else {
        _test = null;
      }
      await _adhan.invokeMethod('schedule', items);
    } catch (e) {
      debugPrint('full adhan scheduling failed: $e');
    }
  }

  /// The pending test alert (Android), kept in every re-plan until its time has passed.
  Map<String, Object>? _test;

  /// What the full adhan screen (Android, AdhanScreen.kt) shows with an adhan at prayer time: the time and place,
  /// «الدعاء بعد الأذان» quoted from Hisn al-Muslim (no. 25), and the «صلّيت» button for [p].
  Future<Map<String, Object>> _screen(AppState app, Prayer p, String timeText) async {
    final s = app.settings;
    if (!s.adhanFullScreen) return const {'full': false};
    var dua = '';
    try {
      await Hisn.load();
      final d = Hisn.chapters.expand((c) => c.items).where((d) => d.number == 25).firstOrNull;
      final t = d?.text ?? '';
      final a = t.indexOf('«'), b = t.lastIndexOf('»');
      dua = a >= 0 && b > a ? t.substring(a, b + 1) : t;
    } catch (_) {}
    // The animated screen: when each phrase of this recording starts (it shows the words of the adhan in time
    // with them; none for the short voice alert). The screen reads the words themselves from the app's data.
    final v = s.adhanMode == 'voice' ? null : app.repo.voice(p == Prayer.fajr ? s.fajrAdhanId : s.adhanId) ?? app.repo.voices.first;
    return {
      'full': true,
      'prayer': p.name,
      'time': timeText,
      'place': s.place.nameLabel,
      'dua': dua,
      'duaTitle': tr.duaAfterAdhan,
      'duaSrc': tr.duaAfterAdhanSrc(Arabic.digits(25)),
      'prayedLabel': tr.iPrayed,
      'anim': s.adhanAnimated,
      'close': tr.adhanSceneClose,
      'rtl': !Lang.isEn,
      'cues': v?.cues ?? const <double>[],
    };
  }

  /// The adhans of the coming month, as sent to the native AdhanAlarms list.
  Future<List<Map<String, Object>>> _fullAdhanItems(AppState app) async {
    final s = app.settings;
    final nowUtc = DateTime.now().toUtc();
    final items = <Map<String, Object>>[];
    var id = 0;
    // A month ahead, so the adhan keeps coming even if the app is not opened for weeks.
    for (var d = 0; d < 30; d++) {
      final date = app.today.add(Duration(days: d));
      final times = app.day(date);
      for (final p in Prayer.values.where((p) => p.isObligatory && (s.notify[p] ?? false))) {
        final at = times[p];
        if (!at.isAfter(nowUtc)) continue;
        final friday = p == Prayer.dhuhr && date.weekday == DateTime.friday;
        final name = friday ? tr.jumuah : p.label;
        final voice = s.adhanMode == 'voice';
        final timeText = _fmt(app.local(at), s.use24h);
        String path;
        if (voice) {
          path = await AdhanPlayer.alertFile(p, near: false, friday: friday) ?? '';
        } else {
          final v = app.repo.voice(p == Prayer.fajr ? s.fajrAdhanId : s.adhanId) ?? app.repo.voices.first;
          path = await app.adhan.localPath(v) ?? '';
        }
        // Voice alerts: «اقتربت صلاة …» before the time too (the reminder minutes in the settings).
        if (voice && s.preAlertMinutes > 0) {
          final pre = at.subtract(Duration(minutes: s.preAlertMinutes));
          if (pre.isAfter(nowUtc)) {
            items.add({
              'id': id++,
              'at': pre.millisecondsSinceEpoch,
              'title': tr.prayerNear(name),
              'body': tr.preAlertBody(Arabic.minutes(s.preAlertMinutes), name, timeText),
              'path': await AdhanPlayer.alertFile(p, near: true, friday: friday) ?? '',
              'short': true,
              'flip': s.adhanFlip,
              'power': s.adhanPower,
              'silent': s.adhanSilent,
              'stop': tr.stopAdhan,
              'hint': tr.adhanSilenceHint,
            });
          }
        }
        items.add({
          'id': id++,
          'at': at.millisecondsSinceEpoch,
          'title': tr.prayerTimeNow(name),
          'body': '$name • $timeText • ${s.place.nameLabel}',
          'path': path,
          'short': voice,
          'flip': s.adhanFlip,
          'power': s.adhanPower,
          'silent': s.adhanSilent,
          'stop': tr.stopAdhan,
          'hint': tr.adhanSilenceHint,
          ...await _screen(app, p, timeText),
        });
      }
    }
    return items;
  }

  /// «جرّب الأذان بعد دقيقة»: one alert [after] from now through exactly the path of a real prayer, in the current
  /// mode (full adhan, or Mazen's «حان الآن موعد صلاة …» for [prayer]) with the silent-mode and flip/power settings.
  /// Android: added to the native adhan list next to the real adhans. Elsewhere: a local notification, and the
  /// in-app player while the app is open. Returns the moment it should sound.
  Future<DateTime> scheduleTest(AppState app, Prayer prayer, {Duration after = const Duration(seconds: 60)}) async {
    final s = app.settings;
    final friday = prayer == Prayer.dhuhr && app.today.weekday == DateTime.friday;
    final name = friday ? tr.jumuah : prayer.label;
    final voice = s.adhanMode == 'voice';
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android && _fullAdhan(app)) {
      String path;
      if (voice) {
        path = await AdhanPlayer.alertFile(prayer, near: false, friday: friday) ?? '';
      } else {
        final v = app.repo.voice(prayer == Prayer.fajr ? s.fajrAdhanId : s.adhanId) ?? app.repo.voices.first;
        // Downloaded now if needed, so the test plays the real recording (the service falls back to a chime).
        path = await app.adhan.ensure(v) ?? '';
      }
      final items = await _fullAdhanItems(app);
      // Native alarms are keyed by minute: never share a minute with a real adhan.
      final used = {for (final i in items) (i['at'] as int) ~/ 60000};
      var at = DateTime.now().add(after);
      while (used.contains(at.millisecondsSinceEpoch ~/ 60000)) {
        at = at.add(const Duration(minutes: 1));
      }
      final test = <String, Object>{
        'id': 999,
        'at': at.millisecondsSinceEpoch,
        'title': tr.prayerTimeNow(name),
        'body': tr.adhanTestAt(_fmt(app.local(at.toUtc()), s.use24h)),
        'path': path,
        'short': voice,
        'flip': s.adhanFlip,
        'power': s.adhanPower,
        'silent': s.adhanSilent,
        'stop': tr.stopAdhan,
        'hint': tr.adhanSilenceHint,
        ...await _screen(app, prayer, _fmt(app.local(at.toUtc()), s.use24h)),
      };
      _test = test;
      await _adhan.invokeMethod('schedule', [...items, test]);
      return at;
    }
    // iOS, web (and Android with the adhan off): the prayer notification, plus the in-app adhan while the app is open.
    final at = DateTime.now().add(after);
    if (_ok) {
      try {
        await _plugin.zonedSchedule(
          id: 8990,
          scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          title: tr.prayerTimeNow(name),
          body: tr.adhanTest,
          payload: prayer.name,
        );
      } catch (e) {
        debugPrint('test notification failed: $e');
      }
    }
    if (s.adhanEnabled) {
      Future.delayed(after, () => app.adhan.playFor(prayer, app.repo, app.settings, friday: friday));
    }
    return at;
  }

  /// Android: whether notifications are allowed for the app (null where unknown).
  Future<bool?> notificationsEnabled() async {
    if (!_ok || kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      return await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.areNotificationsEnabled();
    } catch (_) {
      return null;
    }
  }

  /// Android: whether the app is exempt from battery optimization («غير مقيّد»); null where unknown.
  Future<bool?> batteryUnrestricted() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      return await _adhan.invokeMethod<bool>('batteryUnrestricted');
    } catch (_) {
      return null;
    }
  }

  /// Android: the phone's maker and model ({manufacturer, brand, model, sdk}); empty elsewhere.
  Future<Map<String, Object?>> deviceInfo() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return const {};
    try {
      final m = await _adhan.invokeMethod<Map<Object?, Object?>>('device');
      return {for (final e in (m ?? const <Object?, Object?>{}).entries) '${e.key}': e.value};
    } catch (_) {
      return const {};
    }
  }

  /// Android: opens a system settings page: 'app' (the app's info page), 'battery' (the battery optimization list),
  /// 'notifications' (the app's notification settings) or 'autostart' (the maker's auto-launch / background page
  /// for [brand], else the app's info page). Returns false if nothing could be opened.
  Future<bool> openSystemSettings(String page, {String? brand}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _adhan.invokeMethod<bool>('openSettings', {'page': page, 'brand': brand ?? ''}) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> schedule(AppState app) async {
    if (!_ok) return;
    try {
      await _plugin.cancelAll();
      await _scheduleFullAdhan(app);
      final full = _fullAdhan(app);
      final s = app.settings;
      final nowUtc = DateTime.now().toUtc();
      var id = 1;
      var count = 0;
      // Android: our own alarms post these, so a late one (phone asleep or the app just updated) is dropped.
      final native = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
      final notes = <Map<String, Object>>[];
      for (var dayOffset = 0; dayOffset < 14 && count < _maxPending; dayOffset++) {
        final date = app.today.add(Duration(days: dayOffset));
        final times = app.day(date);
        for (final p in Prayer.values) {
          if (!(s.notify[p] ?? false)) continue;
          final at = times[p];
          final timeText = _fmt(app.local(at), s.use24h);
          final name = p == Prayer.dhuhr && date.weekday == DateTime.friday ? tr.jumuah : p.label;
          // The spoken «اقتربت صلاة …» replaces the written reminder for the five prayers.
          final spoken = full && s.adhanMode == 'voice' && p.isObligatory;
          if (s.preAlertMinutes > 0 && count < _maxPending && !spoken) {
            final pre = at.subtract(Duration(minutes: s.preAlertMinutes));
            if (pre.isAfter(nowUtc)) {
              final left = Arabic.minutes(s.preAlertMinutes);
              final title = p == Prayer.sunrise ? tr.leftToSunrise(left) : tr.leftToPrayer(left, name);
              final body = '$name • $timeText';
              if (native) {
                // Shown only until the prayer time; never after it.
                notes.add({'at': pre.millisecondsSinceEpoch, 'title': title, 'body': body,
                  'late': s.preAlertMinutes * 60000 ~/ 2, 'ttl': s.preAlertMinutes * 60000});
              } else {
                await _plugin.zonedSchedule(
                  id: id++,
                  scheduledDate: tz.TZDateTime.from(pre, tz.UTC),
                  notificationDetails: _preDetails,
                  androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
                  title: title,
                  body: body,
                );
              }
              count++;
            }
          }
          // The native adhan shows its own notification at prayer time.
          if (full && p.isObligatory) continue;
          if (at.isAfter(nowUtc) && count < _maxPending) {
            final title = p == Prayer.sunrise ? tr.sunriseNow : tr.prayerTimeNow(name);
            final body = '$name • $timeText • ${s.place.nameLabel}';
            if (native) {
              notes.add({'at': at.millisecondsSinceEpoch, 'title': title, 'body': body, 'late': 15 * 60000, 'ttl': 40 * 60000});
            } else {
              await _plugin.zonedSchedule(
                id: id++,
                scheduledDate: tz.TZDateTime.from(at, tz.UTC),
                notificationDetails: _details,
                androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
                title: title,
                body: body,
                payload: p.name,
              );
            }
            count++;
          }
        }
      }
      // White days (13–15 of each Hijri month): a reminder half an hour after Isha the evening before.
      if (s.whiteDaysReminder) {
        final h = app.hijriOf(app.today);
        for (var k = 0; k < 3; k++) {
          var m = h.hMonth + k, y = h.hYear;
          if (m > 12) { m -= 12; y++; }
          final first = app.fromHijri(y, m, 13);
          final at = app.day(first.subtract(const Duration(days: 1)))[Prayer.isha].add(const Duration(minutes: 30));
          if (!at.isAfter(nowUtc)) continue;
          final title = tr.whiteDaysTomorrow;
          final body = tr.whiteDaysBody(AppState.hijriMonths[m - 1]);
          if (native) {
            notes.add({'at': at.millisecondsSinceEpoch, 'title': title, 'body': body, 'late': 2 * 3600000, 'ttl': 12 * 3600000});
          } else {
            await _plugin.zonedSchedule(
              id: 8600 + k,
              scheduledDate: tz.TZDateTime.from(at, tz.UTC),
              notificationDetails: _details,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              title: title,
              body: body,
            );
          }
        }
      }
      // Evening reminders (half an hour after Isha the day before) and the daily Quran wird.
      final extra = <(DateTime, String, String)>[];
      DateTime eveOf(DateTime day) => app.day(day.subtract(const Duration(days: 1)))[Prayer.isha].add(const Duration(minutes: 30));
      final hNow = app.hijriOf(app.today);
      if (s.occasionsReminder) {
        for (final o in occasions.where((o) => o.isFast || o.id == 'ramadan' || o.id == 'dhulhijja' || o.id == 'lastten')) {
          for (var y = hNow.hYear; y <= hNow.hYear + 1; y++) {
            final d = app.fromHijri(y, o.month, o.day);
            if (d.difference(app.today).inDays > 120) continue;
            final title = o.isFast ? tr.tomorrowOccasion(o.name) : tr.tomorrowOccasion2(o.name);
            extra.add((eveOf(d), title, o.note.isNotEmpty ? o.note : o.name));
          }
        }
      }
      if (s.monThuReminder) {
        for (var i = 1; i <= 14; i++) {
          final d = app.today.add(Duration(days: i));
          if (d.weekday != DateTime.monday && d.weekday != DateTime.thursday) continue;
          if (app.hijriOf(d).hMonth == 9) continue;
          extra.add((eveOf(d), d.weekday == DateTime.monday ? tr.tomorrowMonday : tr.tomorrowThursday, tr.monThuBody));
        }
      }
      if (s.khatmaDays > 0 && s.khatmaReminder) {
        final pages = Arabic.pages(app.khatmaDaily);
        for (var i = 0; i < 7; i++) {
          final d = app.today.add(Duration(days: i));
          extra.add((app.day(d)[Prayer.fajr].add(const Duration(minutes: 30)), tr.khatmaNotifTitle, tr.khatmaNotifBody(pages)));
        }
      }
      // Fasting days (Ramadan, Arafah, Ashura, the white days, Mon/Thu when chosen, «أنا صائم اليوم»): the suhoor
      // reminder before Fajr and the iftar at Maghrib with the iftar dua of Hisn al-Muslim (no. 176).
      if (s.suhoorReminder || s.iftarReminder) {
        var dua = '';
        try {
          await Hisn.load();
          dua = Hisn.chapters.expand((c) => c.items).where((d) => d.number == 176).firstOrNull?.text ?? '';
        } catch (_) {}
        var fid = 8800;
        for (var i = 0; i < 14; i++) {
          final d = app.today.add(Duration(days: i));
          final reason = app.fastingReason(d);
          if (reason == null) continue;
          final t = app.day(d);
          final fasts = <(DateTime, String, String, int, int)>[
            if (s.suhoorReminder)
              (t[Prayer.fajr].subtract(Duration(minutes: s.suhoorMinutes)), tr.suhoorNotifTitle(Arabic.minutes(s.suhoorMinutes)),
                  tr.suhoorNotifBody(reason, _fmt(app.local(t[Prayer.fajr]), s.use24h)), 10 * 60000, s.suhoorMinutes * 60000),
            if (s.iftarReminder) (t[Prayer.maghrib], tr.iftarNotifTitle, dua.isEmpty ? reason : dua, 30 * 60000, 2 * 3600000),
          ];
          for (final (at, title, body, late, ttl) in fasts) {
            if (!at.isAfter(nowUtc)) continue;
            if (native) {
              notes.add({'at': at.millisecondsSinceEpoch, 'title': title, 'body': body, 'late': late, 'ttl': ttl});
            } else {
              await _plugin.zonedSchedule(
                id: fid++,
                scheduledDate: tz.TZDateTime.from(at, tz.UTC),
                notificationDetails: _details,
                androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
                title: title,
                body: body,
              );
            }
          }
        }
      }
      // «التذكير بالذكر»: the salawat on the Prophet ﷺ (with the virtue in Hisn al-Muslim no. 219) and the other
      // chosen adhkar of Hisn al-Muslim, in turn, in the daily window; the next 3 days (refreshed on each reschedule).
      if (s.salawatEvery > 0 || (s.dhikrItems.isNotEmpty && s.dhikrEvery > 0)) {
        final texts = <int, String>{};
        try {
          await Hisn.load();
          for (final d in Hisn.chapters.expand((c) => c.items)) {
            if (d.number == salawatHisn || s.dhikrItems.contains(d.number)) texts[d.number!] = d.text;
          }
        } catch (_) {}
        final plan = dhikrPlan(
          now: nowUtc,
          days: [for (var i = 0; i < 3; i++) app.today.add(Duration(days: i))],
          at: (d, m) => tz.TZDateTime(app.location, d.year, d.month, d.day, m ~/ 60, m % 60).toUtc(),
          prayers: (d) => [for (final p in Prayer.values) app.day(d)[p]],
          salawatEvery: s.salawatEvery,
          salawatFriday: s.salawatFriday,
          items: [for (final n in s.dhikrItems) if (texts.containsKey(n)) n],
          dhikrEvery: s.dhikrEvery,
          from: s.dhikrFrom,
          to: s.dhikrTo,
          skipPrayer: s.dhikrSkipPrayer,
          cap: native ? 80 : 20,
        );
        var did = 8900;
        for (final r in plan) {
          final title = r.salawat ? tr.salawatNotifTitle : tr.dhikrNotifTitle(dhikrLabel(r.number!));
          final body = texts[r.number ?? salawatHisn] ?? '';
          if (native) {
            notes.add({'at': r.at.millisecondsSinceEpoch, 'title': title, 'body': body, 'late': 10 * 60000, 'ttl': 30 * 60000, 'ch': 'dhikr_${s.dhikrSound}'});
          } else {
            await _plugin.zonedSchedule(
              id: did++,
              scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
              notificationDetails: _details,
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              title: title,
              body: body,
            );
          }
        }
      }
      var xid = 8700;
      for (final (at, title, body) in extra) {
        if (!at.isAfter(nowUtc)) continue;
        if (native) {
          notes.add({'at': at.millisecondsSinceEpoch, 'title': title, 'body': body, 'late': 2 * 3600000, 'ttl': 12 * 3600000});
        } else {
          await _plugin.zonedSchedule(
            id: xid++,
            scheduledDate: tz.TZDateTime.from(at, tz.UTC),
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: title,
            body: body,
          );
        }
      }
      // Daily planner: each task's reminder, the morning plan and the evening summary. On Android they go into the
      // same list of native notes (each call replaces all of them), never as a separate call.
      var pid = _plannerBaseId;
      for (final (at, title, body) in _plannerNotes(app, nowUtc)) {
        if (native) {
          notes.add({'at': at.millisecondsSinceEpoch, 'title': title, 'body': body, 'late': 10 * 60000, 'ttl': 60 * 60000});
        } else if (count < _maxPending) {
          await _plugin.zonedSchedule(
            id: pid++,
            scheduledDate: tz.TZDateTime.from(at, tz.UTC),
            notificationDetails: _plannerDetails,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            title: title,
            body: body,
            payload: 'planner',
          );
          count++;
        }
      }
      if (native) {
        // Native alarms are keyed by minute: give reminders that share a minute their own minute.
        final used = <int>{};
        for (final n in notes) {
          var m = (n['at'] as int) ~/ 60000;
          while (!used.add(m)) {
            m++;
          }
          n['at'] = m * 60000;
        }
        try {
          await _adhan.invokeMethod('notes', notes);
        } catch (e) {
          debugPrint('reminder scheduling failed: $e');
        }
      }
      await _schedulePrayerChecks(app);
      await _scheduleFriday(app);
      await _scheduleCountdown(app);
    } catch (e) {
      debugPrint('scheduling failed: $e');
    }
  }

  static const _plannerBaseId = 7000;

  static NotificationDetails get _plannerDetails => NotificationDetails(
    android: AndroidNotificationDetails(
      'planner_v1', tr.plannerTitle,
      channelDescription: tr.chPlannerDesc,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(presentSound: true, presentAlert: true),
  );

  /// The planner's notifications for today and tomorrow (UTC time, title, body). No adhan: they only open the app.
  static List<(DateTime, String, String)> _plannerNotes(AppState app, DateTime nowUtc) {
    final pl = app.planner;
    final c = pl.config;
    final s = app.settings;
    final out = <(DateTime, String, String)>[];
    for (var d = 0; d < 2; d++) {
      final date = app.today.add(Duration(days: d));
      final plan = pl.plan(date);
      if (c.reminders) {
        for (final b in plan.taskBlocks) {
          final t = b.task!;
          if (t.done || t.remind == null) continue;
          final at = app.utcAt(date, b.start - t.remind!);
          if (!at.isAfter(nowUtc)) continue;
          final time = _fmt(app.local(app.utcAt(date, b.start)), s.use24h);
          out.add((
            at,
            '⏰ ${t.title}',
            t.remind == 0 ? tr.taskNow(time, Arabic.minutes(t.minutes)) : tr.taskSoon(Arabic.minutes(t.remind!), time),
          ));
        }
      }
      final times = app.day(date);
      final tasks = pl.of(date);
      if (c.morningNote) {
        // Tomorrow's plan also gets today's unfinished tasks (they roll over at midnight).
        var n = tasks.where((t) => !t.done).length;
        if (d == 1 && c.carryOver) n += pl.of(app.today).where((t) => !t.done).length;
        final at = times[Prayer.fajr].add(const Duration(minutes: 45));
        if (n > 0 && at.isAfter(nowUtc)) out.add((at, tr.planTitle(_tasks(n)), tr.planBody));
      }
      if (c.eveningNote) {
        final at = times[Prayer.isha].add(const Duration(minutes: 45));
        final st = PlanStat.of(tasks);
        if (at.isAfter(nowUtc) && (st.total > 0 || d == 1)) {
          out.add((
            at,
            tr.daySummaryTitle,
            d == 0
                ? tr.daySummaryBody(Arabic.digits(st.done), _tasks(st.total), st.minutes > 0 ? tr.focusMinutes(Arabic.minutes(st.minutes)) : '')
                : tr.daySummaryHint,
          ));
        }
      }
    }
    return out;
  }

  static String _tasks(int n) => n == 1 ? tr.taskOne : (n == 2 ? tr.taskTwo : (n <= 10 ? tr.tasksFew(Arabic.digits(n)) : tr.tasksMany(Arabic.digits(n))));

  static const fridayBaseId = 8500;

  static NotificationDetails get kahfDetails => NotificationDetails(
    android: AndroidNotificationDetails(
      'friday_v1', tr.chFriday,
      channelDescription: tr.chFridayDesc,
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(''),
      actions: [
        AndroidNotificationAction('kahf_read', tr.readNow, showsUserInterface: true),
        AndroidNotificationAction('kahf_later', tr.remindInHour),
      ],
    ),
  );
  static String get kahfTitle => tr.kahfNotifTitle;
  static const kahfBody = '«من قرأ سورة الكهف يوم الجمعة أضاء له من النور ما بين الجمعتين» — رواه الحاكم والبيهقي، وصححه الألباني';

  /// Friday reminders for the next two Fridays: al-Kahf on Thursday after Maghrib and on Friday morning,
  /// and the hour of answered prayer (the last hour before Maghrib).
  Future<void> _scheduleFriday(AppState app) async {
    final s = app.settings;
    if (!s.fridayKahf && !s.fridayHour) return;
    final nowUtc = DateTime.now().toUtc();
    var id = fridayBaseId;
    for (var d = 0; d < 14; d++) {
      final date = app.today.add(Duration(days: d));
      if (date.weekday != DateTime.friday) continue;
      final fri = app.day(date);
      final thu = app.day(date.subtract(const Duration(days: 1)));
      Future<void> at(DateTime when, String title, String body, NotificationDetails details, String payload) async {
        if (!when.isAfter(nowUtc)) return;
        await _plugin.zonedSchedule(
          id: id++,
          scheduledDate: tz.TZDateTime.from(when, tz.UTC),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: title,
          body: body,
          payload: payload,
        );
      }

      final done = s.kahfDay == dayKey(date) && s.kahfPages.length >= app.kahfTotal;
      if (s.fridayKahf && !done) {
        await at(thu[Prayer.maghrib].add(const Duration(minutes: 40)), kahfTitle, tr.fridayNightBegan(kahfBody), kahfDetails, 'kahf');
        await at(fri[Prayer.sunrise].add(const Duration(minutes: 90)), kahfTitle, kahfBody, kahfDetails, 'kahf');
      }
      if (s.fridayHour) {
        await at(
          fri[Prayer.maghrib].subtract(const Duration(hours: 1)),
          tr.fridayHourTitle,
          tr.fridayHourBody,
          NotificationDetails(
            android: AndroidNotificationDetails('friday_v1', tr.chFriday,
                channelDescription: tr.chFridayDesc,
                importance: Importance.high, priority: Priority.high),
          ),
          'friday_hour',
        );
      }
    }
  }

  static const _checkBaseId = 8000;

  /// Android only: about 30 minutes after each prayer, "Did you pray?" with buttons that log it directly.
  Future<void> _schedulePrayerChecks(AppState app) async {
    if (defaultTargetPlatform != TargetPlatform.android || !app.settings.prayerCheck) return;
    final nowUtc = DateTime.now().toUtc();
    var id = _checkBaseId;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_check_v1', tr.didYouPray,
        channelDescription: tr.chPrayerCheckDesc,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        playSound: false,
        actions: [
          AndroidNotificationAction('pt_1', tr.prayedMosque),
          AndroidNotificationAction('pt_2', tr.prayedJamaah),
          AndroidNotificationAction('pt_3', tr.prayedAlone),
        ],
      ),
    );
    for (var d = 0; d < 3; d++) {
      final date = app.today.add(Duration(days: d));
      final times = app.day(date);
      for (final p in trackedPrayers) {
        final at = times[p].add(const Duration(minutes: 30));
        if (!at.isAfter(nowUtc) || app.tracker.day(date).of(p) != PrayerLog.none) continue;
        await _plugin.zonedSchedule(
          id: id++,
          scheduledDate: tz.TZDateTime.from(at, tz.UTC),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: tr.didYouPrayName(p == Prayer.dhuhr && date.weekday == DateTime.friday ? tr.jumuah : p.label),
          body: tr.logToComplete,
          payload: 'pt|${dayKey(date)}|${p.name}',
        );
      }
    }
  }

  /// Re-plans the "did you pray?" questions (e.g. after a prayer was logged in the app, so it is not asked).
  Future<void> refreshPrayerChecks(AppState app) async {
    if (!_ok) return;
    for (var i = 0; i < 15; i++) {
      await _plugin.cancel(id: _checkBaseId + i);
    }
    await _schedulePrayerChecks(app);
  }

  static String _fmt(DateTime t, bool h24) {
    if (h24) return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? tr.am : tr.pm}';
  }
}

