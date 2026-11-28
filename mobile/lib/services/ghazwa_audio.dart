import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../data/ghazawat.dart';
import 'ghazwa_downloads.dart';
import 'media_controls.dart';
import '../l10n/l10n.dart';

/// Plays the recorded narration of a battle (Mazen), with the notification / lock-screen controls.
/// [missing] holds the ids whose recording could not be loaded.
class GhazwaAudio extends ChangeNotifier implements MediaSource {
  GhazwaAudio(this.store);

  /// Offline copies; the download itself lives in [GhazwaDownloads] so it can run in the background.
  final GhazwaDownloads store;

  /// Called (and awaited) before playing, to stop the other audio of the app.
  Future<void> Function()? onStart;

  AudioPlayer? _player;
  String? currentId;
  bool loading = false;
  bool playing = false;
  final missing = <String>{};
  int _session = 0;

  /// The battles in timeline order (id, name), for the titles and the previous/next buttons.
  List<(String, String)> order = [];

  bool get supported => store.supported;
  bool get active => currentId != null;
  bool isSaved(String id) => store.isSaved(id);
  Future<void> init() => store.init();

  Future<void> _loadOrder() async {
    if (order.isNotEmpty) return;
    try {
      order = [for (final g in (await GhazawatData.load()).list) (g.id, g.name)];
    } catch (e) {
      debugPrint('ghazawat order: $e');
    }
  }

  String _nameOf(String id) {
    for (final (i, n) in order) {
      if (i == id) return n;
    }
    return tr.moreGhazawat;
  }

  AudioPlayer _create() {
    final p = AudioPlayer();
    p.playerStateStream.listen((s) {
      final done = s.processingState == ProcessingState.completed;
      final now = s.playing && !done;
      if (done && currentId != null) {
        currentId = null;
        MediaControls.instance?.hide(this);
      }
      if (now != playing || done) {
        playing = now;
        notifyListeners();
      }
      _publish();
    });
    p.positionDiscontinuityStream.listen((_) => _publish());
    p.durationStream.listen((_) => _publish());
    return p;
  }

  /// Returns false when the recording is not available (yet).
  Future<bool> play(String id) async {
    await stop();
    final session = ++_session;
    // Only one thing plays at a time.
    try {
      await onStart?.call();
    } catch (_) {}
    await _loadOrder();
    if (session != _session) return false;
    final p = _player ??= _create();
    currentId = id;
    loading = true;
    notifyListeners();
    _publish();
    try {
      final local = await store.localFile(id);
      if (local != null) {
        await p.setFilePath(local.path);
      } else {
        await p.setUrl(GhazwaDownloads.urlOf(id)).timeout(const Duration(seconds: 25));
        // Keep a copy so it plays offline next time.
        if (store.supported) unawaited(store.save(id));
      }
      if (session != _session) return false;
      loading = false;
      notifyListeners();
      unawaited(p.play());
      return true;
    } catch (e) {
      debugPrint('ghazwa audio $id: $e');
      if (session != _session) return false;
      missing.add(id);
      currentId = null;
      loading = false;
      playing = false;
      notifyListeners();
      MediaControls.instance?.hide(this);
      return false;
    }
  }

  // ---------------- notification / lock screen ----------------
  void _publish() {
    final mc = MediaControls.instance;
    final id = currentId;
    final p = _player;
    if (mc == null || p == null) return;
    if (id == null) {
      mc.hide(this);
      return;
    }
    final ps = p.processingState;
    mc.show(this,
        id: 'ghazwa-$id',
        title: _nameOf(id),
        subtitle: tr.ghazawatMazen,
        album: tr.moreGhazawat,
        playing: p.playing,
        loading: loading || ps == ProcessingState.loading || ps == ProcessingState.buffering,
        position: p.position,
        duration: p.duration,
        story: true);
  }

  Future<void> _jump(int delta) async {
    final id = currentId;
    if (id == null) return;
    await _loadOrder();
    final to = ghazwaNeighbour([for (final (i, _) in order) i], id, delta);
    if (to != null) await play(to);
  }

  @override
  Future<void> pause() async => _player?.pause();
  @override
  Future<void> resume() async {
    if (currentId != null) await _player?.play();
  }

  @override
  Future<void> stop() async {
    _session++;
    final was = currentId != null || playing || loading;
    currentId = null;
    playing = false;
    loading = false;
    await _player?.stop();
    MediaControls.instance?.hide(this);
    if (was) notifyListeners();
  }

  @override
  Future<void> next() => _jump(1);
  @override
  Future<void> previous() => _jump(-1);
  @override
  Future<void> seekTo(Duration position) async => _player?.seek(position);
  @override
  Future<void> rewind15() async {
    final p = _player;
    if (p == null) return;
    final t = p.position - const Duration(seconds: 15);
    await p.seek(t < Duration.zero ? Duration.zero : t);
  }

  @override
  Future<void> forward15() async {
    final p = _player;
    if (p == null) return;
    await p.seek(p.position + const Duration(seconds: 15));
  }
}
