import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/arabic.dart';
import '../data/mushaf.dart';
import '../data/repository.dart';
import 'mushaf_store.dart';
import 'notification_service.dart';
import 'quran_downloads.dart';
import 'ghazwa_downloads.dart';
import 'story_downloads.dart';
import 'tracker.dart';
import '../l10n/l10n.dart';

/// Buttons in a notification that do not open the app run in a separate isolate;
/// they forward the button id to the app through this port.
@pragma('vm:entry-point')
Future<void> downloadActionInBackground(NotificationResponse r) async {
  final port = IsolateNameServer.lookupPortByName(DownloadNotifier.portName);
  final action = r.actionId ?? '';
  if (action == 'kahf_later') {
    // Ask again in an hour (works while the app is closed).
    final plugin = FlutterLocalNotificationsPlugin();
    tzdata.initializeTimeZones();
    await plugin.zonedSchedule(
      id: NotificationService.fridayBaseId + 50,
      scheduledDate: tz.TZDateTime.now(tz.UTC).add(const Duration(hours: 1)),
      notificationDetails: NotificationService.kahfDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: NotificationService.kahfTitle,
      body: NotificationService.kahfBody,
      payload: 'kahf',
    );
    return;
  }
  if (action.startsWith('pt_')) {
    // "Did you pray?" buttons: tell the running app, or save directly when it is not running.
    if (port != null) {
      port.send('$action#${r.payload ?? ''}');
    } else {
      DartPluginRegistrant.ensureInitialized();
      await logPrayerFromBackground(r.payload ?? '', action);
    }
    return;
  }
  port?.send(r.actionId);
}

/// Keeps Qur'an and Mushaf downloads running after the user leaves the app (Android foreground service),
/// with a progress notification and a notice when they finish — like the media notification of the stories.
class DownloadNotifier {
  static const portName = 'mawaqeety.downloads';
  static const _id = 7700, _doneId = 7701;
  static const payload = 'downloads';

  final QuranDownloads quran;
  final MushafStore mushaf;
  final Repository repo;
  final StoryDownloads stories;
  final GhazwaDownloads ghazawat;
  DownloadNotifier(this.quran, this.mushaf, this.repo, this.stories, this.ghazawat);

  final _plugin = FlutterLocalNotificationsPlugin();
  final _port = ReceivePort();
  Timer? _timer;
  bool _running = false;

  // What is (or was) being downloaded, to report the result and to resume after a pause.
  final _quranJobs = <String, List<int>>{}; // reciter -> surahs
  bool _mushafJob = false;
  (List<String>, List<String>?)? _storiesJob; // voices, story ids (null = all)
  List<(String, String)>? _ghazawatJob; // battles (id, name)
  bool _paused = false;

  bool get _supported => !kIsWeb && Platform.isAndroid;

  /// A "did you pray?" button was pressed: (action id, payload).
  void Function(String action, String payload)? onPrayerAction;

  void init() {
    if (!_supported) return;
    IsolateNameServer.removePortNameMapping(portName);
    IsolateNameServer.registerPortWithName(_port.sendPort, portName);
    _port.listen((msg) {
      final m = msg as String?;
      if (m != null && m.startsWith('pt_')) {
        final i = m.indexOf('#');
        onPrayerAction?.call(m.substring(0, i), m.substring(i + 1));
        return;
      }
      handleAction(m);
    });
    quran.addListener(_changed);
    mushaf.addListener(_changed);
    stories.addListener(_changed);
    ghazawat.addListener(_changed);
  }

  bool get _anyActive => quran.jobs.isNotEmpty || mushaf.downloading || stories.downloading || ghazawat.downloading;

  void _changed() {
    for (final j in quran.jobs.values) {
      _quranJobs.putIfAbsent(j.reciter, () => j.all ? [] : [...j.surahs]);
    }
    if (mushaf.downloading) _mushafJob = true;
    if (stories.downloading) _storiesJob = (stories.jobGenders, stories.jobIds);
    if (ghazawat.downloading) _ghazawatJob = ghazawat.job;
    if (_anyActive && !_running) _start();
    if (!_anyActive && _running) _finish();
  }

  AndroidNotificationDetails _progressDetails(int done, int total) => AndroidNotificationDetails(
        'downloads_v1', tr.downloads,
        channelDescription: tr.downloadsChannelDesc,
        importance: Importance.low,
        priority: Priority.low,
        playSound: false,
        enableVibration: false,
        onlyAlertOnce: true,
        ongoing: true,
        autoCancel: false,
        showProgress: true,
        maxProgress: total,
        progress: done,
        indeterminate: total == 0,
        category: AndroidNotificationCategory.progress,
        actions: [
          AndroidNotificationAction('dl_pause', tr.pause, cancelNotification: false),
          AndroidNotificationAction('dl_cancel', tr.cancel, cancelNotification: false),
        ],
      );

  (String, String, int, int) _status() {
    final titles = <String>[], lines = <String>[];
    var done = 0, total = 0;
    for (final j in quran.jobs.values) {
      final name = repo.reciter(j.reciter).name;
      final pct = (j.progress * 100).round();
      titles.add(tr.downloadingRecitation(name));
      final s = j.currentSurah > 0 ? tr.surahBullet(repo.surahs[j.currentSurah - 1].label) : '';
      lines.add(tr.recitationProgress(s, Arabic.digits(pct), Arabic.digits(j.doneFiles), Arabic.digits(j.totalFiles)));
      done += j.doneFiles;
      total += j.totalFiles;
    }
    if (mushaf.downloading) {
      titles.add(tr.downloadingMushafPages);
      final pages = (mushaf.savedProgress * MushafIndex.pageCount).round();
      lines.add(tr.pagesProgress(Arabic.digits(pages), Arabic.digits(MushafIndex.pageCount)));
      done += pages;
      total += MushafIndex.pageCount;
    }
    if (stories.downloading) {
      titles.add(tr.downloadingStoriesG(_voices(stories.jobGenders)));
      final p = repo.prophets.where((x) => x.id == stories.currentId).firstOrNull;
      lines.add(tr.storyProgress(p != null ? tr.storyOfBullet(p.label) : '', Arabic.digits((stories.progress * 100).round())));
      done += stories.doneFiles;
      total += stories.totalFiles;
    }
    if (ghazawat.downloading) {
      titles.add(tr.downloadingGhazawatMazen);
      final n = ghazawat.currentName;
      lines.add(tr.ghazwaProgress(n.isNotEmpty ? '$n • ' : '', Arabic.digits((ghazawat.progress * 100).round())));
      done += ghazawat.doneFiles;
      total += ghazawat.totalFiles;
    }
    return (titles.isEmpty ? tr.downloading : titles.first, lines.join('\n'), done, total);
  }

  Future<void> _start() async {
    _running = true;
    _paused = false;
    final (title, body, done, total) = _status();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    try {
      await _plugin.cancel(id: _doneId);
      await android?.startForegroundService(
        id: _id,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: _progressDetails(done, total),
        startType: AndroidServiceStartType.startNotSticky,
        foregroundServiceTypes: {AndroidServiceForegroundType.foregroundServiceTypeDataSync},
      );
    } catch (e) {
      debugPrint('download service failed: $e');
    }
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _update());
  }

  Future<void> _update() async {
    if (!_running || !_anyActive) return;
    final (title, body, done, total) = _status();
    try {
      await _plugin.show(
        id: _id,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: NotificationDetails(
          android: _progressDetails(done, total).copyWithStyle(body),
        ),
      );
    } catch (_) {}
  }

  Future<void> _finish() async {
    _running = false;
    _timer?.cancel();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    try {
      await android?.stopForegroundService();
      await _plugin.cancel(id: _id);
    } catch (_) {}

    String? title, body;
    var withResume = false;
    if (_paused) {
      title = tr.downloadPaused;
      body = tr.downloadPausedBody;
      withResume = true;
    } else {
      final errors = [
        for (final r in _quranJobs.keys)
          if (quran.lastError.containsKey(r)) quran.lastError[r]!,
        if (_mushafJob && mushaf.error != null) mushaf.error!,
        if (_storiesJob != null && stories.error != null) stories.error!,
        if (_ghazawatJob != null && ghazawat.error != null) ghazawat.error!,
      ];
      final cancelled = _quranJobs.keys.any(quran.wasCancelled) || (_mushafJob && mushaf.wasCancelled) ||
          (_storiesJob != null && stories.wasCancelled) ||
          (_ghazawatJob != null && ghazawat.wasCancelled);
      if (errors.isNotEmpty) {
        title = tr.downloadStopped;
        body = errors.first;
        withResume = true;
      } else if (!cancelled) {
        final parts = <String>[];
        for (final e in _quranJobs.entries) {
          final what = e.value.isEmpty
              ? tr.wholeQuran
              : e.value.length == 1 ? tr.surahName(repo.surahs[e.value.first - 1].label) : tr.nSurahs(Arabic.digits(e.value.length));
          parts.add(tr.whatByVoice(what, repo.reciter(e.key).name));
        }
        if (_mushafJob) parts.add(tr.mushafPagesCount(Arabic.digits(mushaf.savedCount)));
        if (_storiesJob case (final g, final ids)?) {
          parts.add(ids == null ? tr.storiesByVoice(_voices(g)) : tr.storyOf(repo.prophets.firstWhere((x) => x.id == ids.first).label));
        }
        if (_ghazawatJob != null) parts.add(tr.ghazawatByMazen);
        if (parts.isNotEmpty) {
          title = tr.downloadComplete;
          body = tr.readyOffline(parts.join(tr.listSep));
        }
      }
    }
    if (!withResume) {
      _quranJobs.clear();
      _mushafJob = false;
      _storiesJob = null;
      _ghazawatJob = null;
    }
    _paused = false;
    if (title == null) return;
    try {
      await _plugin.show(
        id: _doneId,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'downloads_done_v1', tr.downloadsDone,
            channelDescription: tr.downloadsDoneDesc,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            styleInformation: BigTextStyleInformation(body ?? ''),
            actions: withResume
                ? [AndroidNotificationAction('dl_resume', tr.resumeDownload, showsUserInterface: true)]
                : null,
          ),
        ),
      );
    } catch (_) {}
  }

  /// Notification buttons: pause, cancel, resume.
  void handleAction(String? id) {
    switch (id) {
      case 'dl_pause':
      case 'dl_cancel':
        _paused = id == 'dl_pause';
        if (!_paused) {
          _quranJobs.clear();
          _mushafJob = false;
          _storiesJob = null;
          _ghazawatJob = null;
        }
        for (final r in quran.jobs.keys.toList()) {
          quran.cancel(r);
        }
        if (mushaf.downloading) mushaf.cancel();
        if (stories.downloading) stories.cancel();
        if (ghazawat.downloading) ghazawat.cancel();
      case 'dl_resume':
        _plugin.cancel(id: _doneId);
        final jobs = Map.of(_quranJobs);
        final m = _mushafJob;
        final st = _storiesJob;
        final gz = _ghazawatJob;
        for (final e in jobs.entries) {
          quran.download(repo, e.key, surahs: e.value.isEmpty ? null : e.value);
        }
        if (m) mushaf.downloadAll();
        if (st != null) stories.download(st.$1, ids: st.$2);
        if (gz != null) ghazawat.downloadAll(gz);
    }
  }
}

String _voices(List<String> g) => g.map((x) => x == 'female' ? tr.areen : tr.nabil).join(tr.andSep);

extension on AndroidNotificationDetails {
  /// Same details, with the multi-line body shown in full.
  AndroidNotificationDetails copyWithStyle(String body) => AndroidNotificationDetails(
        channelId, channelName,
        channelDescription: channelDescription,
        importance: importance,
        priority: priority,
        playSound: false,
        enableVibration: false,
        onlyAlertOnce: true,
        ongoing: true,
        autoCancel: false,
        showProgress: true,
        maxProgress: maxProgress,
        progress: progress,
        indeterminate: indeterminate,
        category: category,
        actions: actions,
        styleInformation: BigTextStyleInformation(body),
      );
}
