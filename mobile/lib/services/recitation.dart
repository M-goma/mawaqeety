import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../core/arabic.dart';
import '../data/repository.dart';
import 'media_controls.dart';
import 'quran_downloads.dart';
import '../l10n/l10n.dart';

/// One file of the recitation queue: an Arabic ayah, or its English meaning ([english]); [basmala] is the
/// basmala (1:1) played before a surah.
class RecitationItem {
  final int surah, ayah;
  final bool basmala, english;
  const RecitationItem(this.surah, this.ayah, {this.basmala = false, this.english = false});

  @override
  bool operator ==(Object o) =>
      o is RecitationItem && o.surah == surah && o.ayah == ayah && o.basmala == basmala && o.english == english;
  @override
  int get hashCode => Object.hash(surah, ayah, basmala, english);
  @override
  String toString() => '${english ? 'en' : 'ar'}:$surah:$ayah${basmala ? ':basmala' : ''}';
}

/// Verse-by-verse Qur'an recitation from everyayah.com, with the current ayah exposed for highlighting.
/// With Settings › التلاوة › «تلاوة الترجمة الإنجليزية» it also plays the English meaning of each ayah
/// ([Reciter.englishId]) after the Arabic, or instead of it.
class Recitation extends ChangeNotifier implements MediaSource {
  final _player = AudioPlayer();
  /// Saved recitations, used instead of the internet when available.
  QuranDownloads? downloads;
  /// The English audio mode (Settings.enAudio): 'off', 'after' or 'only'.
  String Function() englishMode = () => 'off';
  List<RecitationItem> _queue = [];
  int surah = 0, ayah = 0;
  /// The file playing now is the English meaning.
  bool english = false;
  bool active = false;
  String? error;

  /// Called when a surah ends; return the next surah number to continue, or null to stop.
  int? Function(int lastSurah)? onFinished;
  Repository? _repo;
  String _reciterName = '';

  Recitation() {
    _player.currentIndexStream.listen((i) {
      if (i == null || i >= _queue.length) return;
      final q = _queue[i];
      surah = q.basmala ? _queue.last.surah : q.surah;
      ayah = q.basmala ? 0 : q.ayah;
      english = q.english;
      notifyListeners();
      _publish();
    });
    _player.playerStateStream.listen((st) {
      if (st.processingState == ProcessingState.completed && active) _finished();
      notifyListeners();
      _publish();
    });
    _player.positionDiscontinuityStream.listen((_) => _publish());
  }

  bool get playing => _player.playing;

  static String url(String reciter, int surah, int ayah) =>
      'https://everyayah.com/data/$reciter/${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  /// The files to play for ayahs [from]..[end] of [surah]: the basmala first when a surah (other than al-Fatiha and
  /// at-Tawbah) starts from its first ayah, then each ayah in Arabic, followed by its English meaning when [mode] is
  /// 'after', or the English alone when it is 'only'.
  static List<RecitationItem> queueFor(int surah, int from, int end, String mode) {
    final arabic = mode != 'only', en = mode == 'after' || mode == 'only';
    return [
      for (final (s, a, b) in [
        if (from == 1 && surah != 1 && surah != 9) (1, 1, true),
        for (var a = from; a <= end; a++) (surah, a, false),
      ]) ...[
        if (arabic) RecitationItem(s, a, basmala: b),
        if (en) RecitationItem(s, a, basmala: b, english: true),
      ],
    ];
  }

  /// The everyayah.com folder of an item: the chosen reciter, or the English meanings.
  static String folderOf(RecitationItem q, String reciter) => q.english ? Reciter.englishId : reciter;

  Future<void> play(Repository repo, String reciter, int surah, int from, [int? to]) async {
    final s = repo.surahs[surah - 1];
    _repo = repo;
    _reciterName = repo.reciter(reciter).name;
    final end = (to ?? s.verses.length).clamp(from, s.verses.length);
    _queue = queueFor(surah, from, end, englishMode());
    error = null;
    active = true;
    this.surah = surah;
    ayah = from;
    english = _queue.first.english;
    notifyListeners();
    try {
      await _player.setAudioSources([
        for (final q in _queue)
          switch (downloads?.localPath(folderOf(q, reciter), q.surah, q.ayah)) {
            final String path => AudioSource.file(path),
            null => AudioSource.uri(Uri.parse(url(folderOf(q, reciter), q.surah, q.ayah))),
          }
      ]);
      unawaited(_player.play());
    } catch (e) {
      debugPrint('recitation failed: $e');
      error = tr.recitationFailed;
      active = false;
      notifyListeners();
    }
  }

  void _finished() {
    final next = onFinished?.call(surah);
    if (next == null) {
      stop();
    }
  }

  Future<void> togglePause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    active = false;
    ayah = 0;
    await _player.stop();
    notifyListeners();
    MediaControls.instance?.hide(this);
  }

  // ---------------- notification / lock screen ----------------
  void _publish() {
    final mc = MediaControls.instance;
    if (mc == null) return;
    if (!active || _repo == null || surah < 1) {
      mc.hide(this);
      return;
    }
    final ps = _player.processingState;
    mc.show(this,
        id: 'quran-$surah-$ayah${english ? '-en' : ''}',
        title: tr.surahBulletAyah(_repo!.surahs[surah - 1].label,
            '${ayah == 0 ? tr.basmala : tr.ayahN(Arabic.digits(ayah))}${english ? ' · ${tr.enAudioTag}' : ''}'),
        subtitle: english ? tr.enAudioVoice : _reciterName,
        album: tr.quranTitle,
        playing: _player.playing,
        loading: ps == ProcessingState.loading || ps == ProcessingState.buffering,
        position: _player.position,
        duration: _player.duration);
  }

  @override
  Future<void> resume() => _player.play();
  @override
  Future<void> pause() async {
    await _player.pause();
    notifyListeners();
  }
  @override
  Future<void> next() async {
    if (_player.hasNext) {
      await _player.seekToNext();
    } else {
      _finished();
    }
  }
  @override
  Future<void> previous() async {
    if (_player.position > const Duration(seconds: 3) || !_player.hasPrevious) {
      await _player.seek(Duration.zero);
    } else {
      await _player.seekToPrevious();
    }
  }
  @override
  Future<void> seekTo(Duration position) => _player.seek(position);
  @override
  Future<void> rewind15() => _player.seek(_player.position - const Duration(seconds: 15) < Duration.zero
      ? Duration.zero
      : _player.position - const Duration(seconds: 15));
  @override
  Future<void> forward15() => _player.seek(_player.position + const Duration(seconds: 15));
}
