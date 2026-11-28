import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/arabic.dart';
import '../data/hifz.dart';
import 'media_controls.dart';
import 'quran_downloads.dart';
import 'recitation.dart';

/// The memorization helper's saved state: progress and the last choices (range, repetitions, reciter).
class HifzStore extends ChangeNotifier {
  static const _key = 'hifz.v1';
  static const eachChoices = [1, 3, 5, 7, 10];
  static const roundChoices = [1, 2, 3, 5];
  static const gapChoices = [0, 1, 2, 3];
  SharedPreferences? _prefs;
  final progress = HifzProgress();
  HifzRange? lastRange;
  int each = 3, rounds = 1;
  int gap = 0; // seconds of silence between two repetitions
  String reciter = ''; // empty = the app's reciter
  bool firstLetters = false; // self-test: show the first letter of each word instead of hiding all

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    try {
      final raw = _prefs!.getString(_key);
      if (raw != null) importJson(jsonDecode(raw) as Map<String, dynamic>, save: false);
    } catch (e) {
      debugPrint('hifz load failed: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    notifyListeners();
    await _prefs?.setString(_key, jsonEncode(toJson()));
  }

  Map<String, dynamic> toJson() => {
        'p': progress.toJson(),
        if (lastRange != null) 'r': lastRange!.toJson(),
        'n': each,
        'm': rounds,
        if (gap > 0) 'g': gap,
        if (reciter.isNotEmpty) 'q': reciter,
        if (firstLetters) 'fl': 1,
      };

  /// Restores saved (or backed-up) data.
  Future<void> importJson(Map<String, dynamic> j, {bool save = true}) async {
    progress.loadJson(((j['p'] ?? <String, dynamic>{}) as Map).cast<String, dynamic>());
    lastRange = HifzRange.fromJson(j['r']);
    each = eachChoices.contains(j['n']) ? j['n'] : 3;
    rounds = roundChoices.contains(j['m']) ? j['m'] : 1;
    gap = gapChoices.contains(j['g']) ? j['g'] : 0;
    reciter = j['q'] is String ? j['q'] : '';
    firstLetters = j['fl'] == 1;
    if (save) await _save();
  }

  Future<void> change(void Function(HifzStore s) f) async {
    f(this);
    await _save();
  }

  Future<void> mastered(int surah, int ayah, DateTime today) => change((s) => s.progress.mastered(surah, ayah, today));
  Future<void> needsReview(int surah, int ayah, DateTime today) => change((s) => s.progress.needsReview(surah, ayah, today));
  Future<void> forget(int surah, int ayah) => change((s) => s.progress.forget(surah, ayah));
}

/// The notification title of the memorization helper.
String hifzMediaTitle(String surahName, int ayah, int rep, int each) =>
    'مساعد الحفظ • سورة $surahName الآية ${Arabic.digits(ayah)} (التكرار ${Arabic.digits(rep)}/${Arabic.digits(each)})';

/// Repeats each ayah of a range N times, then the next, and the whole range M times (everyayah.com audio,
/// or the saved recitation when it was downloaded). It lives with the app (not the page), so it keeps playing
/// when the page is closed or the screen is locked, with controls in the notification / lock screen.
class HifzPlayer extends ChangeNotifier implements MediaSource {
  AudioPlayer? _p;
  AudioPlayer get _player => _p ??= _create();
  QuranDownloads? downloads;
  /// Called (and awaited) before playing, to stop the other audio of the app.
  Future<void> Function()? onStart;
  /// Names shown in the notification.
  String Function(int surah)? surahName;
  String Function(String reciter)? reciterName;

  HifzRange? range;
  int each = 1, rounds = 1;
  int ayah = 0, rep = 0, round = 0;
  /// Position in the round's queue.
  int index = 0;
  /// Silence between two repetitions (and between two ayat).
  Duration gap = Duration.zero;
  bool active = false;
  /// True during the silence between two repetitions.
  bool waiting = false;
  String? error;
  String _reciter = '';
  List<(int, int)> _queue = [];
  Timer? _gapTimer;
  int _session = 0;

  bool get playing => active && ((_p?.playing ?? false) || waiting);

  AudioPlayer _create() {
    final p = AudioPlayer();
    p.currentIndexStream.listen((i) {
      if (!active || i == null || i >= _queue.length || i == index) return;
      // Moved on by itself (our own jumps set [index] before seeking).
      final auto = i == index + 1;
      _at(i);
      if (auto && gap > Duration.zero) {
        unawaited(p.pause());
        unawaited(p.seek(Duration.zero, index: i));
        _wait();
      }
      notifyListeners();
      _publish();
    });
    p.playerStateStream.listen((st) {
      if (st.processingState == ProcessingState.completed && active) unawaited(_roundDone());
      notifyListeners();
      _publish();
    });
    p.positionDiscontinuityStream.listen((_) => _publish());
    return p;
  }

  void _at(int i) {
    index = i;
    ayah = _queue[i].$1;
    rep = _queue[i].$2;
  }

  /// Waits [gap], then goes on playing (unless paused, moved or stopped meanwhile).
  void _wait() {
    _gapTimer?.cancel();
    waiting = true;
    final session = _session;
    _gapTimer = Timer(gap, () {
      _gapTimer = null;
      waiting = false;
      if (active && session == _session) unawaited(_player.play());
      notifyListeners();
      _publish();
    });
  }

  void _cancelWait() {
    _gapTimer?.cancel();
    _gapTimer = null;
    waiting = false;
  }

  Future<void> play(String reciter, HifzRange r,
      {required int each, required int rounds, int? startAt, Duration gap = Duration.zero}) async {
    final session = ++_session;
    _cancelWait();
    try {
      await onStart?.call();
    } catch (_) {}
    if (session != _session) return;
    range = r;
    _reciter = reciter;
    this.each = each;
    this.rounds = rounds;
    this.gap = gap;
    round = 1;
    _queue = hifzRound(r, each);
    final start = startAt == null ? 0 : _queue.indexWhere((q) => q.$1 == startAt).clamp(0, _queue.length - 1);
    _at(start);
    active = true;
    error = null;
    notifyListeners();
    try {
      await _player.setAudioSources([
        for (final (a, _) in _queue)
          switch (downloads?.localPath(reciter, r.surah, a)) {
            final String path => AudioSource.file(path),
            null => AudioSource.uri(Uri.parse(Recitation.url(reciter, r.surah, a))),
          }
      ], initialIndex: start);
      if (session != _session) return;
      _publish();
      unawaited(_player.play());
    } catch (e) {
      debugPrint('hifz audio failed: $e');
      if (session != _session) return;
      error = 'تعذّر تشغيل التلاوة. تأكد من الاتصال بالإنترنت، أو نزّل السورة للاستماع دون إنترنت.';
      active = false;
      notifyListeners();
      MediaControls.instance?.hide(this);
    }
  }

  Future<void> _roundDone() async {
    final nextPos = hifzAfter(_queue.length, (index: index, round: round), rounds);
    if (nextPos == null) {
      await stop();
      return;
    }
    await _go(nextPos, pauseFirst: gap > Duration.zero);
  }

  /// Moves to [p]; keeps playing if it was playing (after the pause between repetitions when [pauseFirst]).
  Future<void> _go(HifzPos p, {bool pauseFirst = false}) async {
    if (!active || _queue.isEmpty) return;
    final wasPlaying = _player.playing || waiting;
    _cancelWait();
    round = p.round;
    _at(p.index.clamp(0, _queue.length - 1));
    notifyListeners();
    _publish();
    if (pauseFirst) await _player.pause();
    await _player.seek(Duration.zero, index: index);
    if (!active) return;
    if (pauseFirst) {
      _wait();
    } else if (wasPlaying) {
      unawaited(_player.play());
    }
  }

  /// «الآية التالية» (stops after the last ayah of the last round).
  Future<void> nextAyah() async {
    if (!active) return;
    final p = hifzNextAyah(_queue, (index: index, round: round), rounds);
    p == null ? await stop() : await _go(p);
  }

  /// «الآية السابقة».
  Future<void> previousAyah() async {
    if (!active) return;
    await _go(hifzPrevAyah(_queue, (index: index, round: round)));
  }

  Future<void> togglePause() async => playing ? pause() : resume();

  @override
  Future<void> pause() async {
    if (!active) return;
    _cancelWait();
    await _player.pause();
    notifyListeners();
    _publish();
  }

  @override
  Future<void> resume() async {
    if (!active) return;
    _cancelWait();
    unawaited(_player.play());
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    _cancelWait();
    if (!active && _p == null) return;
    _session++;
    active = false;
    await _p?.stop();
    notifyListeners();
    MediaControls.instance?.hide(this);
  }

  // ---------------- notification / lock screen ----------------
  void _publish() {
    final mc = MediaControls.instance;
    if (mc == null) return;
    final r = range;
    if (!active || r == null || _p == null) {
      mc.hide(this);
      return;
    }
    final ps = _player.processingState;
    mc.show(this,
        id: 'hifz-${r.surah}-$ayah-$rep-$round',
        title: hifzMediaTitle(surahName?.call(r.surah) ?? '${r.surah}', ayah, rep, each),
        subtitle: [
          reciterName?.call(_reciter) ?? '',
          if (rounds > 1) 'الدورة ${Arabic.digits(round)} من ${Arabic.digits(rounds)}',
        ].where((t) => t.isNotEmpty).join(' • '),
        album: 'مساعد الحفظ',
        playing: playing,
        loading: !waiting && (ps == ProcessingState.loading || ps == ProcessingState.buffering),
        position: _player.position,
        duration: _player.duration);
  }

  @override
  Future<void> next() => nextAyah();
  @override
  Future<void> previous() => previousAyah();
  @override
  Future<void> seekTo(Duration position) async {
    if (active) await _player.seek(position);
  }

  @override
  Future<void> rewind15() => seekTo(Duration.zero);
  @override
  Future<void> forward15() async {
    if (active) await _player.seek(_player.position + const Duration(seconds: 15));
  }
}
