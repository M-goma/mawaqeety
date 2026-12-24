import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// The animated adhan screen: scenes of mosques (outside and inside, the Haram of Makkah with the tawaf, the
/// Prophet's Mosque) that change with every phrase of the adhan, and the phrase the muezzin is singing in gold
/// calligraphy, in time with the recording (cues in assets/data/adhan_voices.json, see tools/adhan_cues.py).
///
/// Drawn by Flutter so the same screen runs over the lock screen (its own engine, android/.../AdhanScene.kt,
/// [adhanScreenMain] in main.dart) and as the preview in Settings › الأذان.

/// The words of the adhan (assets/data/adhan_words.json): one phrase per sung take.
class AdhanWords {
  final Map<String, ({String text, String src})> phrases;
  final List<String> order, fajrOrder;
  AdhanWords(this.phrases, this.order, this.fajrOrder);

  static AdhanWords? _cache;
  static Future<AdhanWords> load() async {
    if (_cache != null) return _cache!;
    final j = jsonDecode(await rootBundle.loadString('assets/data/adhan_words.json')) as Map<String, dynamic>;
    final ph = {
      for (final e in (j['phrases'] as Map<String, dynamic>).entries)
        e.key: (text: (e.value as Map)['text'] as String, src: (e.value as Map)['src'] as String),
    };
    return _cache = AdhanWords(ph, List<String>.from(j['order']), List<String>.from(j['fajrOrder']));
  }

  /// The phrase of each take for a recording with [n] cues (12, or 14 for a Fajr recording); empty otherwise.
  List<String> keysFor(int n) => n == order.length ? order : n == fajrOrder.length ? fajrOrder : const [];

  /// What the screen needs for a recording with [cues]: one phrase (and its source) per cue, none when the
  /// phrases of the recording are not known, and the takbir shown alone then. [digits] writes the numbers.
  Map<String, Object> payload(List<double> cues, String Function(String) digits) {
    final keys = keysFor(cues.length);
    final takbir = phrases['takbir']!;
    return {
      'cues': keys.isEmpty ? const <double>[] : cues,
      'words': [for (final k in keys) phrases[k]!.text],
      'wordSrc': [for (final k in keys) digits(phrases[k]!.src)],
      'takbir': takbir.text,
      'takbirSrc': digits(takbir.src),
    };
  }
}

/// Photos of the Two Holy Mosques (assets/data/adhan_photos.json): Wikimedia Commons, free licences, each shown
/// with its author and licence.
class AdhanPhoto {
  final String id, file, place, time, nameAr, nameEn, title, author, license, licenseUrl, page;
  final double focus; // the part of a wide photo to keep in view (0 left … 1 right)
  const AdhanPhoto(this.id, this.file, this.place, this.time, this.focus, this.nameAr, this.nameEn, this.title,
      this.author, this.license, this.licenseUrl, this.page);
}

class AdhanPhotos {
  final List<AdhanPhoto> all;
  final String site, siteAr;
  AdhanPhotos(this.all, this.site, this.siteAr);

  static AdhanPhotos? _cache;
  static Future<AdhanPhotos> load() async {
    if (_cache != null) return _cache!;
    final j = jsonDecode(await rootBundle.loadString('assets/data/adhan_photos.json')) as Map<String, dynamic>;
    return _cache = AdhanPhotos([
      for (final o in j['photos'] as List)
        AdhanPhoto(o['id'], o['file'], o['place'], o['time'] ?? 'day', (o['focus'] as num).toDouble(), o['name_ar'],
            o['name_en'], o['title'], o['author'], o['license'], o['licenseUrl'], o['page']),
    ], j['site'] as String, j['site_ar'] as String);
  }

  /// The [i]th photo of [place] ('haram' or 'nabawi') for [prayer]: the night photos first at Fajr, Maghrib
  /// and Isha, the day ones first otherwise. Null when there is none.
  AdhanPhoto? of(String place, int i, [String prayer = 'dhuhr']) {
    final night = const {'fajr', 'maghrib', 'isha'}.contains(prayer);
    final l = all.where((p) => p.place == place).toList();
    final first = [...l.where((p) => (p.time == 'night') == night), ...l.where((p) => (p.time == 'night') != night)];
    return first.isEmpty || i < 0 ? null : first[i % first.length];
  }

  /// The photo of [scene] at [prayer], if it has one.
  AdhanPhoto? forScene(Scene scene, [String prayer = 'dhuhr']) => switch (scene.$1) {
        Shot.haram => of('haram', scene.$2, prayer),
        Shot.nabawi => of('nabawi', scene.$2, prayer),
        _ => null,
      };

  /// The line under a photo: its author, licence and where it is from.
  String credit(AdhanPhoto p, bool rtl) => '📷 ${p.author} • ${p.license} • ${rtl ? siteAr : site}';
}

/// Everything the screen shows (sent with the adhan item from the app, see NotificationService._screen).
class AdhanSceneData {
  final String prayer, place, time, title, dua, duaTitle, duaSrc, stop, prayed, hint, takbir, takbirSrc, close;
  final List<double> cues;
  final List<String> words, wordSrc;
  final bool short, rtl;

  const AdhanSceneData({
    this.prayer = 'dhuhr',
    this.place = '',
    this.time = '',
    this.title = '',
    this.dua = '',
    this.duaTitle = '',
    this.duaSrc = '',
    this.stop = '',
    this.prayed = '',
    this.hint = '',
    this.takbir = '',
    this.takbirSrc = '',
    this.close = '',
    this.cues = const [],
    this.words = const [],
    this.wordSrc = const [],
    this.short = false,
    this.rtl = true,
  });

  factory AdhanSceneData.fromJson(Map<String, dynamic> o) {
    List<String> strings(String k) => [for (final x in (o[k] as List? ?? const [])) '$x'];
    final cues = [for (final x in (o['cues'] as List? ?? const [])) (x as num).toDouble()];
    final words = strings('words');
    return AdhanSceneData(
      prayer: o['prayer'] as String? ?? 'dhuhr',
      place: o['place'] as String? ?? '',
      time: o['time'] as String? ?? '',
      title: o['title'] as String? ?? '',
      dua: o['dua'] as String? ?? '',
      duaTitle: o['duaTitle'] as String? ?? '',
      duaSrc: o['duaSrc'] as String? ?? '',
      stop: o['stop'] as String? ?? '',
      prayed: o['prayer'] == null || o['prayer'] == '' ? '' : o['prayedLabel'] as String? ?? '',
      hint: o['hint'] as String? ?? '',
      takbir: o['takbir'] as String? ?? '',
      takbirSrc: o['takbirSrc'] as String? ?? '',
      close: o['close'] as String? ?? '',
      // Words only when there is one per cue: otherwise the screen would show a phrase the muezzin is not saying.
      cues: words.length == cues.length ? cues : const [],
      words: words.length == cues.length ? words : const [],
      wordSrc: strings('wordSrc'),
      short: o['short'] == true,
      rtl: o['rtl'] != false,
    );
  }
}

/// The playing adhan: (position, duration) in seconds, or null when unknown.
typedef AdhanClock = Future<(double, double)?> Function();

/// The shot (camera angle) of every take: 12 takes, or 14 with «الصلاة خير من النوم».
enum Shot { exterior, haram, hall, dome, nabawi, minaret, mihrab, arcade }

/// A shot and, for the Haram and the Prophet's Mosque, which of their photos (-1: drawn).
typedef Scene = (Shot, int);

const _plan12 = <Scene>[
  (Shot.haram, 0), (Shot.haram, 1), (Shot.hall, -1), (Shot.dome, -1), (Shot.nabawi, 0), (Shot.nabawi, 1), //
  (Shot.mihrab, -1), (Shot.haram, 2), (Shot.nabawi, 2), (Shot.minaret, -1), (Shot.nabawi, 3), (Shot.haram, 3),
];
const _plan14 = <Scene>[
  (Shot.haram, 0), (Shot.haram, 1), (Shot.hall, -1), (Shot.dome, -1), (Shot.nabawi, 0), (Shot.nabawi, 1), //
  (Shot.mihrab, -1), (Shot.haram, 2), (Shot.nabawi, 2), (Shot.minaret, -1), (Shot.arcade, -1), (Shot.nabawi, 3),
  (Shot.nabawi, 4), (Shot.haram, 3),
];

/// Seconds per shot when the phrases of a recording are not known.
const shotSeconds = 14.0;

/// What the screen shows at [t] seconds into the adhan: the take (-1 before the first), its scene, when the
/// scene began, the scene before it (for the cross-fade) and the next one (its photo is made ready).
({int take, Scene scene, double start, Scene? previous, Scene next}) adhanMoment(List<double> cues, double t) {
  if (cues.isEmpty) {
    final k = (t / shotSeconds).floor().clamp(0, 1 << 20);
    final n = _plan12.length;
    return (
      take: -1,
      scene: _plan12[k % n],
      start: k * shotSeconds,
      previous: k == 0 ? null : _plan12[(k - 1) % n],
      next: _plan12[(k + 1) % n],
    );
  }
  final plan = cues.length == 14 ? _plan14 : _plan12;
  final n = plan.length;
  var take = -1;
  for (var i = 0; i < cues.length; i++) {
    if (t >= cues[i] - 0.2) take = i;
  }
  if (take < 0) return (take: -1, scene: plan[0], start: 0, previous: null, next: plan[1 % n]);
  return (
    take: take,
    scene: plan[take % n],
    start: cues[take] - 0.2,
    previous: take == 0 ? plan[0] : plan[(take - 1) % n],
    next: plan[(take + 1) % n],
  );
}

class AdhanScene extends StatefulWidget {
  final AdhanSceneData data;
  final AdhanClock? clock;
  final VoidCallback onStop;
  final VoidCallback? onPrayed;

  /// A fixed moment (seconds) instead of the clock, for screenshots.
  final double? at;

  /// Set when the adhan has ended: the screen then shows the dua after the adhan, and [onStop] closes it.
  final ValueListenable<bool>? finished;

  const AdhanScene({super.key, required this.data, required this.onStop, this.onPrayed, this.clock, this.at, this.finished});

  @override
  State<AdhanScene> createState() => _AdhanSceneState();
}

class _AdhanSceneState extends State<AdhanScene> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _t = ValueNotifier<double>(0);
  double _dur = 0;
  // The clock is asked a few times a second; in between the position runs on with the frames.
  double _pos = 0, _posAt = 0, _asked = -1;
  bool _asking = false, _known = false;

  // The photos of the Two Holy Mosques: the ones the screen shows now, before and next are decoded, the rest let go.
  AdhanPhotos? _photos;
  bool _noPhotos = false;
  final _images = <String, ui.Image>{};
  final _loading = <String>{}, _failed = <String>{};
  final _loaded = ValueNotifier(0);
  final _credit = ValueNotifier('');
  int _sceneTake = -2;

  @override
  void initState() {
    super.initState();
    _t.value = widget.at ?? 0;
    _ticker = createTicker(_tick);
    if (widget.at == null) _ticker.start();
    widget.finished?.addListener(_ended);
    AdhanPhotos.load().then((p) {
      if (!mounted) return;
      _photos = p;
      _sceneTake = -2;
      _scenes();
    }, onError: (_) => _noPhotos = true);
  }

  /// Keeps the photos of the scenes around now decoded, and the credit line of the one on screen.
  void _scenes() {
    final p = _photos;
    if (p == null) return;
    final m = adhanMoment(widget.data.cues, _t.value);
    final key = widget.data.cues.isEmpty ? (_t.value / shotSeconds).floor() : m.take;
    if (key == _sceneTake) return;
    _sceneTake = key;
    final want = {
      for (final s in [m.scene, m.previous, m.next])
        if (s != null) p.forScene(s, widget.data.prayer)?.id,
    }..remove(null);
    for (final id in _images.keys.where((k) => !want.contains(k)).toList()) {
      _images.remove(id)?.dispose();
    }
    for (final id in want) {
      if (_images.containsKey(id) || _loading.contains(id) || _failed.contains(id)) continue;
      _decode(p.all.firstWhere((x) => x.id == id));
    }
    final now = p.forScene(m.scene, widget.data.prayer);
    _credit.value = now == null || _failed.contains(now.id) ? '' : p.credit(now, widget.data.rtl);
  }

  Future<void> _decode(AdhanPhoto ph) async {
    _loading.add(ph.id);
    try {
      final bytes = await rootBundle.load(ph.file);
      final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List(), targetHeight: 1500);
      final img = (await codec.getNextFrame()).image;
      if (!mounted) {
        img.dispose();
        return;
      }
      _images[ph.id]?.dispose();
      _images[ph.id] = img;
    } catch (_) {
      _failed.add(ph.id);
      _sceneTake = -2;
    } finally {
      _loading.remove(ph.id);
      if (mounted) {
        _loaded.value++;
        _scenes();
      }
    }
  }

  void _ended() => setState(() {});

  @override
  void didUpdateWidget(AdhanScene old) {
    super.didUpdateWidget(old);
    if (old.finished != widget.finished) {
      old.finished?.removeListener(_ended);
      widget.finished?.addListener(_ended);
    }
  }

  void _tick(Duration e) {
    final now = e.inMicroseconds / 1e6;
    final clock = widget.clock;
    if (clock != null && !_asking && now - _asked > 0.4) {
      _asking = true;
      _asked = now;
      clock().then((v) {
        if (v != null && v.$1 >= 0) {
          _known = true;
          _pos = v.$1;
          _posAt = _asked;
          if (v.$2 > 0) _dur = v.$2;
        }
      }).whenComplete(() => _asking = false);
    }
    // Before the recording plays (still downloading, say) the words wait at its start.
    _t.value = clock == null ? now : _known ? _pos + (now - _posAt) : 0;
    _scenes();
  }

  @override
  void dispose() {
    widget.finished?.removeListener(_ended);
    _ticker.dispose();
    for (final i in _images.values) {
      i.dispose();
    }
    _images.clear();
    _loaded.dispose();
    _credit.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final still = widget.at != null || MediaQuery.of(context).disableAnimations;
    final ended = (widget.finished?.value ?? false) && d.dua.isNotEmpty;
    final total = _dur > 0 ? _dur : (d.cues.isEmpty ? 0.0 : d.cues.last + 12);
    const hint = Color(0xFFB7C4D8), gold = Color(0xFFF1CF6A);
    const shadow = [Shadow(color: Color(0x99000000), blurRadius: 12)];
    return Directionality(
      textDirection: d.rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Material(
        type: MaterialType.transparency,
        child: ColoredBox(
        color: const Color(0xFF07111F),
        child: Stack(fit: StackFit.expand, children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _ScenePainter(_t, d, still, _loaded, (s) {
                // A scene's photo: decoded (draw it), on its way (wait on the sky) or none (draw the scene).
                final ph = _photos?.forScene(s, d.prayer);
                if (ph == null) return _noPhotos || _photos != null ? null : (null, 0.0);
                final img = _images[ph.id];
                if (img != null) return (img, ph.focus);
                return _failed.contains(ph.id) ? null : (null, 0.0);
              }),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
              child: Column(children: [
                if (d.place.isNotEmpty) Text(d.place, style: const TextStyle(color: hint, fontSize: 14, shadows: shadow)),
                Text(d.time,
                    style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold, height: 1.25, shadows: shadow)),
                Text(d.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.bold, shadows: shadow)),
                Expanded(
                  child: ended
                      ? Center(child: SingleChildScrollView(child: _duaCard(d, hint)))
                      : RepaintBoundary(child: CustomPaint(painter: _PhrasePainter(_t, d, total), size: Size.infinite)),
                ),
                // Who took the photo on screen, and its licence (Wikimedia Commons).
                SizedBox(
                  height: 18,
                  child: ValueListenableBuilder<String>(
                    valueListenable: _credit,
                    builder: (_, c, _) => c.isEmpty || ended
                        ? const SizedBox.shrink()
                        : Text(c,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Color(0xCCD7E0EE), fontSize: 10.5, shadows: shadow)),
                  ),
                ),
                const SizedBox(height: 4),
                Row(children: [
                  Expanded(
                    child: _button(ended ? (d.close.isEmpty ? '✕' : d.close) : (d.stop.isEmpty ? '■' : d.stop), gold,
                        const Color(0xFF1A1408), widget.onStop),
                  ),
                  if (widget.onPrayed != null && d.prayed.isNotEmpty) ...[
                    const SizedBox(width: 10),
                    Expanded(child: _button('${d.prayed} ✓', const Color(0xE61B2A44), Colors.white, widget.onPrayed!)),
                  ],
                ]),
                if (d.hint.isNotEmpty && !ended)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(d.hint, textAlign: TextAlign.center, style: const TextStyle(color: hint, fontSize: 11.5, shadows: shadow)),
                  ),
              ]),
            ),
          ),
        ]),
        ),
      ),
    );
  }

  /// The dua after the adhan (Hisn al-Muslim), once the adhan has ended.
  Widget _duaCard(AdhanSceneData d, Color hint) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        decoration: BoxDecoration(
          color: const Color(0xC7060C1C),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0x59F1CF6A)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (d.duaTitle.isNotEmpty)
            Text(d.duaTitle, style: const TextStyle(color: Color(0xFFF1CF6A), fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          // Religious text: always right to left, whatever the interface language.
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(d.dua,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 19, height: 1.8, fontFamily: 'AmiriQuran')),
          ),
          const SizedBox(height: 6),
          if (d.duaSrc.isNotEmpty) Text(d.duaSrc, style: TextStyle(color: hint, fontSize: 11)),
        ]),
      );

  Widget _button(String label, Color bg, Color fg, VoidCallback onTap) => SizedBox(
        height: 50,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            shape: const StadiumBorder(),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Cairo'),
          ),
          onPressed: onTap,
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      );
}

// ───────────────────────────── the phrase ─────────────────────────────

class _PhrasePainter extends CustomPainter {
  final ValueNotifier<double> t;
  final AdhanSceneData d;
  final double total;
  _PhrasePainter(this.t, this.d, this.total) : super(repaint: t);

  static const _gold = Color(0xFFF1CF6A);
  final _cache = <String, (TextPainter, TextPainter)>{};

  /// The gold words (with their glow) and the same words without it, laid out to fit [maxW].
  (TextPainter, TextPainter) _words(String text, double maxW, double maxH) {
    final key = '$text|${maxW.round()}|${maxH.round()}';
    return _cache.putIfAbsent(key, () {
      TextPainter measure(double size) => TextPainter(
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            text: TextSpan(text: text, style: TextStyle(fontFamily: 'ArefRuqaa', fontSize: size, height: 1.3)),
          )..layout(maxWidth: maxW);

      var size = 62.0;
      final p = measure(size);
      final widest = p.computeLineMetrics().fold<double>(0, (m, l) => math.max(m, l.width));
      if (widest > maxW * 0.98 || p.height > maxH) {
        size *= math.min(maxW * 0.98 / math.max(widest, 1), maxH / p.height);
      }
      final plain = measure(size);
      // Gold from light to deep, in the words' own box.
      final shader = ui.Gradient.linear(Offset.zero, Offset(0, plain.height), const [
        Color(0xFFFFF3C4),
        Color(0xFFF1CF6A),
        Color(0xFFB9862C),
      ], const [0, 0.45, 1]);
      TextPainter gold(bool glow) => TextPainter(
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            text: TextSpan(
              text: text,
              style: TextStyle(
                fontFamily: 'ArefRuqaa',
                fontSize: size,
                height: 1.3,
                foreground: Paint()..shader = shader,
                shadows: glow ? const [Shadow(color: Color(0xCCFFC85A), blurRadius: 22)] : null,
              ),
            ),
          )..layout(maxWidth: maxW);
      return (gold(true), gold(false));
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final now = t.value;
    final c = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width * 0.36, size.height * 0.40);
    // a soft shade behind the words, so the gold reads on the brightest scene
    canvas.drawCircle(c, r * 1.35, Paint()
      ..shader = ui.Gradient.radial(c, r * 1.35, const [Color(0x73000814), Color(0x40000814), Color(0x00000814)], const [0, 0.6, 1]));
    // the eight-pointed star around the words, turning slowly
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(now * 0.06);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = _gold.withValues(alpha: 0.28);
    for (var k = 0; k < 2; k++) {
      canvas.save();
      canvas.rotate(k * math.pi / 4);
      canvas.drawRect(Rect.fromCircle(center: Offset.zero, radius: r * 0.8), line);
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, r * 0.87, line);
    canvas.restore();
    // how far the adhan has come
    final ring = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(c, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white.withValues(alpha: 0.12));
    if (total > 0) {
      canvas.drawArc(ring, -math.pi / 2, 2 * math.pi * (now / total).clamp(0.0, 1.0), false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = _gold);
    }

    final m = adhanMoment(d.cues, now);
    final maxW = size.width - 40, maxH = r * 1.5;
    String? text, src;
    String? before;
    var k = 1.0;
    if (d.words.isNotEmpty) {
      if (m.take >= 0) {
        text = d.words[m.take];
        src = m.take < d.wordSrc.length ? d.wordSrc[m.take] : null;
        before = m.take > 0 ? d.words[m.take - 1] : null;
        k = (now - m.start) / 1.6;
      }
    } else if (!d.short && d.takbir.isNotEmpty) {
      // The phrases of this recording are not known: the takbir alone, never a phrase out of time.
      text = d.takbir;
      src = d.takbirSrc;
      k = now / 1.6;
    }
    if (before != null && k < 0.35) _paintWords(canvas, c, before, maxW, maxH, 1, 1 - k / 0.35, now);
    if (text != null) _paintWords(canvas, c, text, maxW, maxH, k, (k * 2.5).clamp(0.0, 1.0), now);

    // first or second time the phrase is said
    if (m.take >= 0 && d.words.isNotEmpty) {
      final w = d.words, i = m.take;
      final first = i + 1 < w.length && w[i + 1] == w[i], second = i > 0 && w[i - 1] == w[i];
      if (first || second) {
        for (var j = 0; j < 2; j++) {
          final on = j == 0 || second;
          canvas.save();
          canvas.translate(c.dx + (j == 0 ? 9 : -9), c.dy + r * 0.8);
          canvas.rotate(math.pi / 4);
          canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: 8, height: 8),
              Paint()..color = on ? _gold : Colors.white.withValues(alpha: 0.25));
          canvas.restore();
        }
      }
    }
    if (src != null && src.isNotEmpty) {
      final p = TextPainter(
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        text: TextSpan(text: src, style: const TextStyle(color: Color(0xAADFE7F2), fontSize: 10.5, fontFamily: 'Cairo')),
      )..layout(maxWidth: size.width);
      p.paint(canvas, Offset(c.dx - p.width / 2, math.min(size.height - p.height, c.dy + r + 6)));
    }
  }

  void _paintWords(Canvas canvas, Offset c, String text, double maxW, double maxH, double k, double alpha, double now) {
    if (alpha <= 0) return;
    final (glow, plain) = _words(text, maxW, maxH);
    final w = glow.width, h = glow.height;
    final rev = _ease(k);
    canvas.save();
    canvas.translate(c.dx - w / 2, c.dy - h / 2 + 8 * (1 - rev));
    // revealed right to left, as if written
    canvas.clipRect(Rect.fromLTRB(w - (w + 60) * rev, -60, w + 30, h + 60));
    final layer = Rect.fromLTRB(-40, -40, w + 40, h + 40);
    canvas.saveLayer(layer, Paint()..color = Color.fromRGBO(0, 0, 0, alpha));
    glow.paint(canvas, Offset.zero);
    // a shine passing over the gold
    canvas.saveLayer(layer, Paint());
    plain.paint(canvas, Offset.zero);
    final sx = (now * 120) % (w * 2.4) - w * 0.7;
    canvas.drawRect(
        layer,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..shader = ui.Gradient.linear(Offset(sx - 60, 0), Offset(sx + 60, 0), const [
            Color(0x00FFFFFF),
            Color(0x8CFFFFFF),
            Color(0x00FFFFFF),
          ], const [0, 0.5, 1]));
    canvas.restore();
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PhrasePainter old) => old.d != d || old.total != total;
}

double _ease(double x) => x <= 0 ? 0 : x >= 1 ? 1 : 1 - math.pow(1 - x, 3).toDouble();

// ───────────────────────────── the scenes ─────────────────────────────

/// The sky and lights of each prayer.
class _Sky {
  final List<Color> sky;
  final Color glow;
  final double stars;
  final bool moon, night;
  const _Sky(this.sky, this.glow, this.stars, this.moon, this.night);
}

const _skies = {
  'fajr': _Sky([Color(0xFF081430), Color(0xFF1C2E63), Color(0xFF6A5A8E), Color(0xFFE7A08C)], Color(0xFFFFC9A8), 0.8, true, true),
  'dhuhr': _Sky([Color(0xFF0B3F78), Color(0xFF2B76C2), Color(0xFF73B3E6), Color(0xFFCDE9F8)], Color(0xFFFFF4D0), 0, false, false),
  'asr': _Sky([Color(0xFF173E66), Color(0xFF3F6E9E), Color(0xFFB49A7A), Color(0xFFF3C47E)], Color(0xFFFFE0A0), 0, false, false),
  'maghrib': _Sky([Color(0xFF14123A), Color(0xFF4A2A62), Color(0xFFB24E5E), Color(0xFFF59A4E)], Color(0xFFFFB070), 0.35, false, true),
  'isha': _Sky([Color(0xFF03081A), Color(0xFF08163A), Color(0xFF122C5C), Color(0xFF24467A)], Color(0xFFBFD3FF), 1, true, true),
};

class _Bld {
  final double x, w, h, win;
  final int kind; // 0 dome, 1 minaret, 2 two minarets, 3 block
  const _Bld(this.x, this.w, this.h, this.kind, this.win);
}

const _period = 900.0;

class _World {
  final stars = <(double, double, double, double, double)>[];
  final motes = <(double, double, double, double, double, bool)>[];
  final far = <_Bld>[], mid = <_Bld>[], near = <_Bld>[];
  final pilgrims = <(double, double, double, double)>[]; // ring, angle, speed, shade
  final birds = <(double, double, double)>[];

  _World() {
    final r = math.Random(7);
    for (var i = 0; i < 90; i++) {
      stars.add((r.nextDouble(), r.nextDouble() * 0.5, 0.4 + r.nextDouble() * 1.3, r.nextDouble() * 6.28, 0.6 + r.nextDouble() * 1.6));
    }
    for (var i = 0; i < 26; i++) {
      motes.add((r.nextDouble(), r.nextDouble(), 3 + r.nextDouble() * 9, 6 + r.nextDouble() * 14, r.nextDouble() * 6.28, r.nextBool()));
    }
    void layer(List<_Bld> out, double hMin, double hMax, double s) {
      var x = 0.0;
      while (x < _period) {
        final k = r.nextDouble(), w = (60 + r.nextDouble() * 90) * s;
        out.add(_Bld(x, w, (hMin + r.nextDouble() * (hMax - hMin)) * s, k < 0.42 ? 0 : k < 0.7 ? 1 : k < 0.85 ? 2 : 3, r.nextDouble()));
        x += w * (0.7 + r.nextDouble() * 0.5);
      }
    }
    layer(far, 40, 90, 0.8);
    layer(mid, 50, 110, 1.0);
    layer(near, 40, 80, 1.25);
    for (var i = 0; i < 520; i++) {
      final ring = 1.3 + math.pow(r.nextDouble(), 0.8) * 3.2;
      pilgrims.add((ring, r.nextDouble() * 6.283, 0.2 / ring + r.nextDouble() * 0.02, r.nextDouble()));
    }
    for (var i = 0; i < 6; i++) {
      birds.add((r.nextDouble(), 0.12 + r.nextDouble() * 0.3, 0.6 + r.nextDouble() * 0.6));
    }
  }
}

final _world = _World();

/// The photo of a scene: (the decoded photo, its focus), (null, 0) while it is decoded, or null for a drawn scene.
typedef _PhotoOf = (ui.Image?, double)? Function(Scene s);

class _ScenePainter extends CustomPainter {
  final ValueNotifier<double> t;
  final AdhanSceneData d;
  final bool still;
  final _PhotoOf photo;
  _ScenePainter(this.t, this.d, this.still, Listenable loaded, this.photo) : super(repaint: Listenable.merge([t, loaded]));

  late _Sky sky;
  late double w, h, u;

  @override
  void paint(Canvas canvas, Size size) {
    w = size.width;
    h = size.height;
    u = w / 393;
    sky = _skies[d.prayer] ?? _skies['dhuhr']!;
    final now = t.value;
    final m = adhanMoment(d.cues, now);
    final ts = now - m.start;
    final fade = still ? 1.0 : (ts / 1.4).clamp(0.0, 1.0);
    if (fade < 1 && m.previous != null && m.previous != m.scene) {
      _scene(canvas, m.previous!, now, ts + 14);
      canvas.saveLayer(Offset.zero & size, Paint()..color = Color.fromRGBO(0, 0, 0, _ease(fade)));
      _scene(canvas, m.scene, now, ts);
      canvas.restore();
    } else {
      _scene(canvas, m.scene, now, ts);
    }
    _motes(canvas, now);
    // darker at the top and bottom, so the texts and buttons read on every scene
    canvas.drawRect(Offset.zero & size, Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(0, h), const [
        Color(0x8C000000),
        Color(0x00000000),
        Color(0x00000000),
        Color(0xA6000000),
      ], const [0, 0.24, 0.66, 1]));
  }

  /// A scene: its photo (the Haram, the Prophet's Mosque), or its drawing.
  void _scene(Canvas c, Scene s, double t, double ts) {
    final p = photo(s);
    if (p == null) return _shot(c, s.$1, t, ts);
    final img = p.$1;
    if (img == null) return _sky(c, t, h); // its photo is on its way
    _photo(c, img, p.$2, ts, s.$2);
  }

  /// A photo slowly moving, like a camera: closer or further, across a wide photo; in the light of the prayer.
  void _photo(Canvas c, ui.Image img, double focus, double ts, int n) {
    final iw = img.width.toDouble(), ih = img.height.toDouble();
    final k = still ? 0.5 : _ease((ts / 20).clamp(0.0, 1.0)) * 0.6 + (ts / 20).clamp(0.0, 1.0) * 0.4;
    final z = n.isEven ? 1.03 + 0.09 * k : 1.12 - 0.09 * k;
    final sc = math.max(w / iw, h / ih) * z;
    final dw = iw * sc, dh = ih * sc;
    final spareX = dw - w, spareY = dh - h;
    final drift = (n % 3 == 1 ? -1 : 1) * 0.10 * (k - 0.5);
    final px = spareX <= 0 ? 0.5 : ((focus * dw - w / 2) / spareX + drift).clamp(0.0, 1.0);
    final py = (0.5 + 0.12 * (k - 0.5)).clamp(0.0, 1.0);
    c.drawImageRect(img, Rect.fromLTWH(0, 0, iw, ih), Rect.fromLTWH(-spareX * px, -spareY * py, dw, dh),
        Paint()..filterQuality = FilterQuality.medium);
    // a little darker, and the light of the prayer's time over it
    c.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0x2E000000));
    final tint = switch (d.prayer) {
      'fajr' => const Color(0x30102050),
      'asr' => const Color(0x1AC08040),
      'maghrib' => const Color(0x2EB0502A),
      'isha' => const Color(0x40061230),
      _ => const Color(0x00000000),
    };
    if (tint.a > 0) c.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = tint);
  }

  void _shot(Canvas c, Shot s, double t, double ts) {
    switch (s) {
      case Shot.exterior:
        _exterior(c, t, ts);
      case Shot.haram:
        _haram(c, t, ts);
      case Shot.hall:
        _hall(c, t, ts);
      case Shot.dome:
        _dome(c, t, ts);
      case Shot.nabawi:
        _nabawi(c, t, ts);
      case Shot.minaret:
        _minaret(c, t, ts);
      case Shot.mihrab:
        _mihrab(c, t, ts);
      case Shot.arcade:
        _arcade(c, t, ts);
    }
  }

  // ── shared pieces ──

  Color _mix(Color a, Color b, double k) => Color.lerp(a, b, k)!;

  void _sky(Canvas c, double t, double bottom) {
    final br = 0.5 + 0.5 * math.sin(t * 0.25);
    c.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(0, bottom), [
        sky.sky[0],
        sky.sky[1],
        _mix(sky.sky[2], sky.sky[3], 0.1 * br),
        sky.sky[3],
      ], const [0, 0.4, 0.72, 1]));
    if (sky.stars > 0) {
      final p = Paint();
      for (final s in _world.stars) {
        final a = sky.stars * (0.35 + 0.65 * math.sin(t * s.$5 + s.$4).abs());
        p.color = Colors.white.withValues(alpha: a.clamp(0.0, 1.0));
        c.drawCircle(Offset(s.$1 * w, s.$2 * bottom), s.$3 * u, p);
      }
    }
  }

  void _crescent(Canvas c, Offset o, double r, Color col, {double glow = 0}) {
    final p = Path.combine(PathOperation.difference, Path()..addOval(Rect.fromCircle(center: o, radius: r)),
        Path()..addOval(Rect.fromCircle(center: o + Offset(r * 0.45, -r * 0.15), radius: r * 0.85)));
    if (glow > 0) c.drawCircle(o, r * 2.2, Paint()..maskFilter = MaskFilter.blur(BlurStyle.normal, glow)..color = col.withValues(alpha: 0.35));
    c.drawPath(p, Paint()..color = col);
  }

  void _onion(Path p, double cx, double base, double dw, double dh) {
    p.moveTo(cx - dw / 2, base);
    p.cubicTo(cx - dw / 2, base - dh * 0.75, cx - dw * 0.08, base - dh * 0.8, cx, base - dh);
    p.cubicTo(cx + dw * 0.08, base - dh * 0.8, cx + dw / 2, base - dh * 0.75, cx + dw / 2, base);
    p.close();
  }

  void _minaretPath(Path p, double cx, double base, double mw, double mh) {
    p.addRect(Rect.fromLTWH(cx - mw / 2, base - mh, mw, mh));
    p.addRect(Rect.fromLTWH(cx - mw * 0.85, base - mh * 0.62, mw * 1.7, mh * 0.035));
    p.addRect(Rect.fromLTWH(cx - mw * 0.75, base - mh * 0.9, mw * 1.5, mh * 0.03));
    p.moveTo(cx - mw * 0.55, base - mh);
    p.lineTo(cx, base - mh - mw * 2.2);
    p.lineTo(cx + mw * 0.55, base - mh);
    p.close();
  }

  /// A pointed arch opening, [x0]..[x1] wide, its springing at [spring] and its foot at [foot].
  void _arch(Path p, double x0, double x1, double spring, double foot) {
    final cx = (x0 + x1) / 2, half = (x1 - x0) / 2, apex = spring - half * 1.15;
    p.moveTo(x0, foot);
    p.lineTo(x0, spring);
    p.quadraticBezierTo(x0, apex + half * 0.35, cx, apex);
    p.quadraticBezierTo(x1, apex + half * 0.35, x1, spring);
    p.lineTo(x1, foot);
    p.close();
  }

  void _glowDisc(Canvas c, Offset o, double r, Color col, double a) {
    c.drawCircle(o, r, Paint()
      ..shader = ui.Gradient.radial(o, r, [col.withValues(alpha: a), col.withValues(alpha: 0)]));
  }

  void _rays(Canvas c, Offset o, double t, double a, {int n = 14, double len = 520}) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(t * 0.04);
    for (var i = 0; i < n; i++) {
      c.rotate(math.pi * 2 / n);
      final p = Path()
        ..moveTo(-6 * u, 0)
        ..lineTo(-60 * u, -len * u)
        ..lineTo(60 * u, -len * u)
        ..lineTo(6 * u, 0)
        ..close();
      c.drawPath(p, Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, -len * u), [
          Color.fromRGBO(255, 225, 160, a * (0.10 + 0.05 * math.sin(t * 0.7 + i))),
          const Color(0x00FFE1A0),
        ]));
    }
    c.restore();
  }

  void _motes(Canvas c, double t) {
    final p = Paint()..blendMode = BlendMode.plus;
    for (final m in _world.motes) {
      final y = ((m.$2 * h - t * m.$4 * u) % h + h) % h, x = m.$1 * w + math.sin(t * 0.5 + m.$5) * 14 * u;
      final a = 0.10 + 0.10 * math.sin(t * 0.8 + m.$5);
      p.color = Color.fromRGBO(255, 220, 150, a.clamp(0.0, 1.0));
      final r = m.$3 * u;
      if (m.$6) {
        final hex = Path();
        for (var i = 0; i < 6; i++) {
          final an = i * math.pi / 3, pt = Offset(x + r * math.cos(an), y + r * math.sin(an));
          i == 0 ? hex.moveTo(pt.dx, pt.dy) : hex.lineTo(pt.dx, pt.dy);
        }
        c.drawPath(hex..close(), p);
      } else {
        c.drawCircle(Offset(x, y), r * 0.7, p);
      }
    }
  }

  void _window(Canvas c, double x, double y, double ww, double wh, double a) {
    final p = Path()
      ..moveTo(x, y + wh)
      ..lineTo(x, y + ww / 2)
      ..arcToPoint(Offset(x + ww, y + ww / 2), radius: Radius.circular(ww / 2))
      ..lineTo(x + ww, y + wh)
      ..close();
    c.drawPath(p, Paint()
      ..shader = ui.Gradient.linear(Offset(0, y), Offset(0, y + wh), [
        Color.fromRGBO(255, 214, 140, a.clamp(0.0, 1.0)),
        Color.fromRGBO(255, 170, 80, (a * 0.5).clamp(0.0, 1.0)),
      ]));
  }

  // ── 1. outside: the city's mosques, the camera moving along ──

  void _building(Canvas c, _Bld b, double x, double ground, Color col, double lit, double t) {
    final p = Path();
    final bw = b.w * u, bh = b.h * u * 0.45, hh = b.h * u;
    p.addRect(Rect.fromLTWH(x, ground - bh, bw, bh + 2));
    if (b.kind == 0 || b.kind == 2) {
      _onion(p, x + bw / 2, ground - bh, bw * 0.55, hh * 0.5);
      p.addRect(Rect.fromLTWH(x + bw / 2 - 1, ground - bh - hh * 0.5 - 8 * u, 2, 8 * u));
    }
    if (b.kind == 1 || b.kind == 2) _minaretPath(p, x + bw * 0.12, ground - 1, math.max(5 * u, bw * 0.08), hh * 1.35);
    if (b.kind == 2) _minaretPath(p, x + bw * 0.88, ground - 1, math.max(5 * u, bw * 0.08), hh * 1.35);
    c.drawPath(p, Paint()..color = col);
    if (lit > 0) {
      final n = math.max(2, (bw / (18 * u)).floor());
      for (var i = 0; i < n; i++) {
        final f = 0.55 + 0.45 * math.sin(t * 1.3 + i * 1.7 + b.win * 9);
        _window(c, x + (i + 0.5) * bw / n - 3 * u, ground - bh * 0.62, 6 * u, 10 * u, lit * (0.35 + 0.4 * f));
      }
    }
  }

  void _skyline(Canvas c, List<_Bld> items, double speed, double ground, Color col, double lit, double t) {
    final off = (t * speed * u) % (_period * u);
    for (var rep = -1; rep <= 1; rep++) {
      for (final b in items) {
        final x = b.x * u - off + rep * _period * u;
        if (x > -200 * u && x < w + 50 * u) _building(c, b, x, ground, col, lit, t);
      }
    }
  }

  void _exterior(Canvas c, double t, double ts) {
    final ground = h * 0.79;
    _sky(c, t, h * 0.75);
    if (sky.moon) _crescent(c, Offset(w * 0.8, h * 0.24), 16 * u, const Color(0xFFFFF6DA), glow: 18);
    _glowDisc(c, Offset(w / 2, ground - 160 * u), 330 * u, sky.glow, 0.66);
    _rays(c, Offset(w / 2, ground - 170 * u), t, sky.night ? 1 : 0.8);
    _skyline(c, _world.far, 4, ground - 18 * u, _mix(sky.sky[2], const Color(0xFF0A1530), 0.45), 0, t);
    _skyline(c, _world.mid, 9, ground - 6 * u, _mix(sky.sky[1], const Color(0xFF0A1530), 0.7), 0.5, t);
    // the big mosque in the middle, coming slowly closer
    c.save();
    final s = 0.9 + 0.006 * ts;
    c.translate(w / 2, ground);
    c.scale(s);
    c.translate(-w / 2, -ground);
    final p = Path();
    final cx = w / 2;
    p.addRect(Rect.fromLTWH(cx - 150 * u, ground - 70 * u, 300 * u, 72 * u));
    p.addRect(Rect.fromLTWH(cx - 62 * u, ground - 112 * u, 124 * u, 44 * u));
    _onion(p, cx, ground - 110 * u, 150 * u, 120 * u);
    p.addRect(Rect.fromLTWH(cx - 1.5 * u, ground - 250 * u, 3 * u, 22 * u));
    _onion(p, cx - 108 * u, ground - 70 * u, 58 * u, 50 * u);
    _onion(p, cx + 108 * u, ground - 70 * u, 58 * u, 50 * u);
    _minaretPath(p, cx - 168 * u, ground, 15 * u, 250 * u);
    _minaretPath(p, cx + 168 * u, ground, 15 * u, 250 * u);
    c.drawPath(p, Paint()..color = const Color(0xFF0A1530));
    _crescent(c, Offset(cx, ground - 258 * u), 9 * u, sky.glow);
    _crescent(c, Offset(cx - 168 * u, ground - 290 * u), 5 * u, sky.glow);
    _crescent(c, Offset(cx + 168 * u, ground - 290 * u), 5 * u, sky.glow);
    for (var i = 0; i < 9; i++) {
      final f = 0.6 + 0.4 * math.sin(t * 0.9 + i * 0.8);
      _window(c, cx - 128 * u + i * 31 * u, ground - 60 * u, 16 * u, 38 * u, 0.55 + 0.35 * f);
    }
    c.restore();
    c.drawRect(Rect.fromLTRB(0, ground - 1, w, h), Paint()
      ..shader = ui.Gradient.linear(Offset(0, ground), Offset(0, h), const [Color(0xFF070F22), Color(0xFF03070F)]));
    _skyline(c, _world.near, 18, ground + 26 * u, const Color(0xFF070F22), 0.9, t);
  }

  // ── 2. the Haram of Makkah: the Kaaba, the tawaf around it, the minarets and the clock tower ──

  void _haram(Canvas c, double t, double ts) {
    final horizon = h * 0.42;
    _sky(c, t, horizon + 40 * u);
    if (sky.moon) _crescent(c, Offset(w * 0.18, h * 0.2), 13 * u, const Color(0xFFFFF6DA), glow: 14);
    c.save();
    final z = 1 + 0.005 * ts; // the camera comes slowly down towards the Kaaba
    final cx = w / 2, cy = h * 0.70;
    c.translate(cx, cy);
    c.scale(z);
    c.translate(-cx, -cy);
    // the clock tower and the towers around it
    final towers = Paint()..color = _mix(sky.sky[1], const Color(0xFF0A1428), 0.55);
    for (final (x, top, tw) in [(0.12, 0.30, 40.0), (0.27, 0.25, 34.0), (0.73, 0.26, 36.0), (0.88, 0.31, 42.0)]) {
      c.drawRect(Rect.fromLTRB(w * x - tw * u / 2, h * top, w * x + tw * u / 2, horizon + 30 * u), towers);
    }
    final tower = Paint()..color = _mix(sky.sky[1], const Color(0xFF0A1428), 0.75);
    c.drawRect(Rect.fromLTRB(cx - 30 * u, h * 0.17, cx + 30 * u, horizon + 30 * u), tower);
    c.drawRect(Rect.fromLTRB(cx - 12 * u, h * 0.115, cx + 12 * u, h * 0.17), tower);
    c.drawPath(Path()
      ..moveTo(cx - 6 * u, h * 0.115)
      ..lineTo(cx, h * 0.07)
      ..lineTo(cx + 6 * u, h * 0.115)
      ..close(), tower);
    _crescent(c, Offset(cx, h * 0.062), 5 * u, const Color(0xFFF1CF6A));
    final clock = Offset(cx, h * 0.205);
    _glowDisc(c, clock, 34 * u, sky.night ? const Color(0xFF9FFFD0) : Colors.white, sky.night ? 0.55 : 0.3);
    c.drawCircle(clock, 17 * u, Paint()..color = sky.night ? const Color(0xFFDFFFF0) : const Color(0xFFF4F4EE));
    c.drawCircle(clock, 17 * u, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * u
      ..color = const Color(0xFFC9A042));
    // the Haram's minarets
    final white = sky.night ? const Color(0xFFD8CFBC) : const Color(0xFFEDE8DC);
    final mp = Path();
    for (final x in [0.06, 0.2, 0.36, 0.64, 0.8, 0.94]) {
      final big = x == 0.36 || x == 0.64;
      _minaretPath(mp, w * x, horizon + 34 * u, (big ? 11 : 8) * u, (big ? 190 : 150) * u);
    }
    c.drawPath(mp, Paint()..color = white);
    for (final x in [0.06, 0.2, 0.36, 0.64, 0.8, 0.94]) {
      final big = x == 0.36 || x == 0.64;
      final top = horizon + 34 * u - (big ? 190 : 150) * u - (big ? 11 : 8) * u * 2.2;
      _crescent(c, Offset(w * x, top - 4 * u), 3.2 * u, const Color(0xFFF1CF6A));
      if (sky.night) _glowDisc(c, Offset(w * x, horizon + 34 * u - (big ? 190 : 150) * u * 0.62), 14 * u, const Color(0xFFFFE6A8), 0.6);
    }
    // the arcades around the court, two storeys of lit arches
    final band = Rect.fromLTRB(0, horizon + 14 * u, w, horizon + 74 * u);
    c.drawRect(band, Paint()..color = white);
    for (var row = 0; row < 2; row++) {
      for (var i = 0; i < 22; i++) {
        final f = 0.65 + 0.35 * math.sin(t * 0.7 + i * 1.3 + row);
        _window(c, i * w / 21 - 4 * u, horizon + 20 * u + row * 28 * u, 11 * u, 22 * u, (sky.night ? 0.95 : 0.5) * f);
      }
    }
    // the mataf, white marble, to the bottom of the screen
    c.drawRect(Rect.fromLTRB(-w, horizon + 70 * u, w * 2, h * 2),
        Paint()..color = sky.night ? const Color(0xFFA9A396) : const Color(0xFFC9C2B4));
    final mataf = Rect.fromCenter(center: Offset(cx, cy + 10 * u), width: w * 1.8, height: h * 0.46);
    c.drawOval(mataf, Paint()
      ..shader = ui.Gradient.radial(Offset(cx, cy + 10 * u), w * 0.85,
          sky.night ? const [Color(0xFFE4E1D8), Color(0xFFA9A396)] : const [Color(0xFFEDE9E0), Color(0xFFC9C2B4)]));
    // the pilgrims behind the Kaaba, the Kaaba, then those in front of it (they go round anticlockwise)
    final k = 56 * u;
    void pilgrims(bool behind) {
      final pts = <Offset>[], shade = <Offset>[];
      for (final p in _world.pilgrims) {
        final a = p.$2 + t * p.$3;
        final s = math.sin(a);
        if ((s > 0) != behind) continue;
        final o = Offset(cx + p.$1 * k * math.cos(a) * 1.15, cy - p.$1 * k * 0.34 * s);
        (p.$4 < 0.62 ? pts : shade).add(o);
      }
      c.drawPoints(ui.PointMode.points, pts, Paint()
        ..color = const Color(0xFFFFFFFF)
        ..strokeWidth = 2.4 * u
        ..strokeCap = StrokeCap.round);
      c.drawPoints(ui.PointMode.points, shade, Paint()
        ..color = const Color(0xFF6E7688)
        ..strokeWidth = 2.4 * u
        ..strokeCap = StrokeCap.round);
    }

    pilgrims(true);
    // Hijr Ismail: the low half-round wall on the north side
    c.drawArc(Rect.fromCenter(center: Offset(cx - 26 * u, cy - 4 * u), width: 70 * u, height: 22 * u), math.pi * 0.5, math.pi,
        false, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5 * u
          ..color = const Color(0xFFF7F5EF));
    // the Kaaba, a quarter bigger than the rest of the drawing
    c.save();
    c.translate(cx, cy);
    c.scale(1.25);
    c.translate(-cx, -cy);
    final b = cy + 2 * u; // the Kaaba's foot
    final l = cx - 40 * u, r = cx + 26 * u, d = 22 * u, top = b - 70 * u;
    c.drawCircle(Offset(cx, b), 70 * u, Paint()
      ..shader = ui.Gradient.radial(Offset(cx, b), 70 * u, const [Color(0x30000000), Color(0x00000000)]));
    c.drawRect(Rect.fromLTRB(l, top, r, b), Paint()..color = const Color(0xFF151515));
    c.drawPath(Path()
      ..moveTo(r, b)
      ..lineTo(r + d, b - 9 * u)
      ..lineTo(r + d, top - 9 * u)
      ..lineTo(r, top)
      ..close(), Paint()..color = const Color(0xFF0A0A0A));
    c.drawPath(Path()
      ..moveTo(l, top)
      ..lineTo(r, top)
      ..lineTo(r + d, top - 9 * u)
      ..lineTo(l + d, top - 9 * u)
      ..close(), Paint()..color = const Color(0xFF262626));
    // the gold band of the kiswa, with a shine, and the door
    final gold = Paint()
      ..shader = ui.Gradient.linear(Offset(l, 0), Offset(r + d, 0), const [Color(0xFF9C7A2E), Color(0xFFE9C75A), Color(0xFF9C7A2E)], const [0, 0.5, 1]);
    c.drawRect(Rect.fromLTRB(l, top + 12 * u, r, top + 19 * u), gold);
    c.drawPath(Path()
      ..moveTo(r, top + 12 * u)
      ..lineTo(r + d, top + 3 * u)
      ..lineTo(r + d, top + 10 * u)
      ..lineTo(r, top + 19 * u)
      ..close(), gold);
    c.drawRect(Rect.fromLTRB(cx - 2 * u, b - 44 * u, cx + 12 * u, b - 12 * u), gold);
    c.drawRect(Rect.fromLTRB(cx - 4 * u, b - 47 * u, cx + 14 * u, b - 44 * u), gold);
    // Maqam Ibrahim
    c.drawRect(Rect.fromLTRB(cx + 34 * u, b + 18 * u, cx + 42 * u, b + 30 * u), gold);
    c.drawCircle(Offset(cx + 38 * u, b + 17 * u), 4 * u, gold);
    c.restore();
    pilgrims(false);
    if (sky.night) _glowDisc(c, Offset(cx, cy - 20 * u), 230 * u, const Color(0xFFFFE9B8), 0.16);
    c.restore();
  }

  // ── 3. inside: walking down the prayer hall, through arch after arch, towards the mihrab ──

  void _hall(Canvas c, double t, double ts) {
    final vp = Offset(w / 2, h * 0.43);
    c.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()
      ..shader = ui.Gradient.radial(vp, h * 0.7, const [Color(0xFFFFE2A6), Color(0xFF7A5228), Color(0xFF1E140B)], const [0, 0.25, 1]));
    // the carpet, its rows coming towards us
    final floor = Rect.fromLTRB(0, vp.dy, w, h);
    c.drawRect(floor, Paint()
      ..shader = ui.Gradient.linear(Offset(0, vp.dy), Offset(0, h), const [Color(0xFF8E2A2E), Color(0xFF4A0E16)]));
    final phase = (ts * 0.22) % 1;
    final rows = Paint()
      ..color = const Color(0x66E9C75A)
      ..strokeWidth = 1.2 * u;
    for (var i = 0; i < 26; i++) {
      final z = (i + 1 - phase) * 0.45;
      if (z <= 0.15) continue;
      final y = vp.dy + h * 0.10 / z;
      if (y > h) continue;
      c.drawLine(Offset(0, y), Offset(w, y), rows..color = Color.fromRGBO(233, 199, 90, (0.45 * (1 - y / h * 0.3)).clamp(0.0, 1.0)));
    }
    // the mihrab far away, glowing
    final mp = Path();
    _arch(mp, vp.dx - 10 * u, vp.dx + 10 * u, vp.dy - 6 * u, vp.dy + 14 * u);
    c.drawPath(mp, Paint()..color = const Color(0xFFFFF0C8));
    _glowDisc(c, vp, 80 * u, const Color(0xFFFFE6A8), 0.7);
    // arches, far to near
    for (var i = 9; i >= 0; i--) {
      final z = i + 1 - phase; // depth, 1 = the nearest
      if (z < 0.55) continue;
      final s = 1 / z;
      final half = w * 0.40 * s, spring = vp.dy - h * 0.14 * s, foot = vp.dy + h * 0.10 * s * 4.5;
      final outer = Rect.fromLTRB(vp.dx - w * 0.9 * s - 2, vp.dy - h * 0.62 * s, vp.dx + w * 0.9 * s + 2, foot);
      final hole = Path();
      _arch(hole, vp.dx - half, vp.dx + half, spring, foot + 1);
      final wall = Path.combine(PathOperation.difference, Path()..addRect(outer), hole);
      final near = (1 - (z - 1) / 9).clamp(0.0, 1.0); // nearer = darker, farther = lit by the haze
      final a = z > 8 ? (9.0 - z).clamp(0.0, 1.0) : z < 0.9 ? ((z - 0.55) / 0.35).clamp(0.0, 1.0) : 1.0;
      c.drawPath(wall, Paint()..color = _mix(const Color(0xFFE8C990), const Color(0xFF3A2614), near).withValues(alpha: a));
      c.drawPath(hole, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, 5 * u * s)
        ..color = _mix(const Color(0xFFF6DC8C), const Color(0xFFC99A3E), near).withValues(alpha: a));
      // a chandelier hanging in every arch
      final cy = spring - half * 0.55;
      final lamp = Offset(vp.dx, cy + 30 * u * s);
      c.drawLine(Offset(vp.dx, cy - half * 0.5), lamp, Paint()
        ..color = Color.fromRGBO(60, 40, 20, a)
        ..strokeWidth = math.max(0.6, 1.2 * u * s));
      final ring = Paint()..color = Color.fromRGBO(255, 226, 160, a);
      for (var j = 0; j < 10; j++) {
        final an = j / 10 * math.pi * 2 + t * 0.3;
        c.drawCircle(lamp + Offset(math.cos(an) * 24 * u * s, math.sin(an) * 6 * u * s), math.max(0.6, 2.2 * u * s), ring);
      }
      _glowDisc(c, lamp, 40 * u * s, const Color(0xFFFFD98A), 0.45 * a);
    }
  }

  // ── 4. inside the dome, looking up, turning slowly ──

  void _dome(Canvas c, double t, double ts) {
    final o = Offset(w / 2, h * 0.40);
    final R = w * 0.62 * (1 + 0.004 * ts);
    c.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFF07122A));
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(ts * 0.045);
    // the drum: arched windows all round, the light coming in
    c.drawCircle(Offset.zero, R * 1.6, Paint()..color = const Color(0xFF0E1C38));
    c.drawCircle(Offset.zero, R, Paint()..color = const Color(0xFF1A2E52));
    c.drawCircle(Offset.zero, R, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4 * u
      ..color = const Color(0xFFB9862C));
    for (var i = 0; i < 16; i++) {
      final an = i / 16 * math.pi * 2;
      c.save();
      c.rotate(an);
      final f = 0.75 + 0.25 * math.sin(t * 0.8 + i);
      final win = Path();
      _arch(win, -R * 0.045, R * 0.045, -R * 0.80, -R * 0.74);
      c.drawPath(win, Paint()..color = Color.fromRGBO(255, 222, 150, 0.85 * f));
      c.drawPath(Path()
        ..moveTo(-R * 0.06, -R * 0.78)
        ..lineTo(-R * 0.012, -R * 0.2)
        ..lineTo(R * 0.012, -R * 0.2)
        ..lineTo(R * 0.06, -R * 0.78)
        ..close(), Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.linear(Offset(0, -R * 0.78), Offset(0, -R * 0.2), [
          Color.fromRGBO(255, 230, 170, 0.22 * f),
          const Color(0x00FFE6AA),
        ]));
      c.restore();
    }
    c.drawCircle(Offset.zero, R * 0.72, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * u
      ..color = const Color(0xFFD9B45A));
    // the tiles: a sixteen-pointed star, a ring of rosettes, and the centre flower
    c.drawCircle(Offset.zero, R * 0.70, Paint()
      ..shader = ui.Gradient.radial(Offset.zero, R * 0.7, const [Color(0xFF1F7A8C), Color(0xFF15386A)]));
    final goldLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 * u
      ..color = const Color(0xFFE9C75A);
    final star = Path();
    for (var i = 0; i < 32; i++) {
      final rr = i.isEven ? R * 0.66 : R * 0.48;
      final an = i / 32 * math.pi * 2;
      final p = Offset(math.cos(an) * rr, math.sin(an) * rr);
      i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    c.drawPath(star..close(), goldLine);
    for (var i = 0; i < 8; i++) {
      final an = i / 8 * math.pi * 2;
      final p = Offset(math.cos(an) * R * 0.33, math.sin(an) * R * 0.33);
      for (var k = 0; k < 2; k++) {
        c.save();
        c.translate(p.dx, p.dy);
        c.rotate(an + k * math.pi / 4);
        c.drawRect(Rect.fromCenter(center: Offset.zero, width: R * 0.12, height: R * 0.12), goldLine);
        c.restore();
      }
    }
    for (var i = 0; i < 24; i++) {
      c.save();
      c.rotate(i / 24 * math.pi * 2);
      c.drawOval(Rect.fromLTRB(-R * 0.025, -R * 0.2, R * 0.025, -R * 0.02), Paint()..color = const Color(0xCCF6E2A6));
      c.restore();
    }
    c.drawCircle(Offset.zero, R * 0.05, Paint()..color = const Color(0xFFFFF1C8));
    _glowDisc(c, Offset.zero, R * 0.3, const Color(0xFFFFE6A8), 0.35);
    c.restore();
  }

  // ── 5. the Prophet's Mosque: the green dome, the minarets, the umbrellas opening ──

  void _nabawi(Canvas c, double t, double ts) {
    final ground = h * 0.80;
    _sky(c, t, ground);
    if (sky.moon) _crescent(c, Offset(w * 0.82, h * 0.22), 13 * u, const Color(0xFFFFF6DA), glow: 14);
    _glowDisc(c, Offset(w * 0.72, ground - 150 * u), 260 * u, sky.glow, 0.5);
    final pan = math.sin(ts * 0.08) * 14 * u;
    final stone = sky.night ? const Color(0xFFCBBE9F) : const Color(0xFFE9E0CC);
    final shade = sky.night ? const Color(0xFF8E8268) : const Color(0xFFC9BDA2);
    // the mosque's long walls and its minarets
    c.drawRect(Rect.fromLTRB(0, ground - 70 * u, w, ground), Paint()..color = shade);
    for (var i = 0; i < 18; i++) {
      _window(c, i * w / 17 - 5 * u + pan * 0.3, ground - 58 * u, 12 * u, 26 * u, sky.night ? 0.9 : 0.35);
    }
    final mp = Path();
    for (final x in [0.1, 0.3, 0.95]) {
      _minaretPath(mp, w * x + pan * 0.6, ground - 60 * u, 13 * u, 250 * u);
    }
    c.drawPath(mp, Paint()..color = stone);
    for (final x in [0.1, 0.3, 0.95]) {
      _crescent(c, Offset(w * x + pan * 0.6, ground - 60 * u - 250 * u - 33 * u), 4 * u, const Color(0xFFF1CF6A));
      if (sky.night) _glowDisc(c, Offset(w * x + pan * 0.6, ground - 60 * u - 250 * u * 0.62), 16 * u, const Color(0xFFFFE6A8), 0.6);
    }
    // the green dome
    final dx = w * 0.70 + pan;
    c.drawRect(Rect.fromLTRB(dx - 52 * u, ground - 120 * u, dx + 52 * u, ground - 60 * u), Paint()..color = stone);
    c.drawRect(Rect.fromLTRB(dx - 36 * u, ground - 150 * u, dx + 36 * u, ground - 118 * u), Paint()..color = const Color(0xFF2A7048));
    final dome = Path();
    _onion(dome, dx, ground - 148 * u, 84 * u, 118 * u);
    c.drawPath(dome, Paint()
      ..shader = ui.Gradient.linear(Offset(dx - 42 * u, 0), Offset(dx + 42 * u, 0), const [Color(0xFF1F6B45), Color(0xFF47B077), Color(0xFF1F6B45)], const [0, 0.4, 1]));
    for (var i = -2; i <= 2; i++) {
      c.drawLine(Offset(dx + i * 14 * u, ground - 150 * u), Offset(dx + i * 4 * u, ground - 255 * u),
          Paint()
            ..color = const Color(0x33FFFFFF)
            ..strokeWidth = 1.2 * u);
    }
    c.drawRect(Rect.fromLTRB(dx - 1.5 * u, ground - 284 * u, dx + 1.5 * u, ground - 264 * u), Paint()..color = const Color(0xFFE9C75A));
    _crescent(c, Offset(dx, ground - 290 * u), 6 * u, const Color(0xFFF1CF6A));
    // the court and its umbrellas, opening
    c.drawRect(Rect.fromLTRB(0, ground, w, h), Paint()
      ..shader = ui.Gradient.linear(Offset(0, ground), Offset(0, h), sky.night ? const [Color(0xFFB9B3A6), Color(0xFF5A564F)] : const [Color(0xFFF7F4EE), Color(0xFFC8C2B6)]));
    final open = _ease(ts / 7);
    for (var i = 0; i < 5; i++) {
      final x = w * (0.1 + i * 0.2) + pan * 1.4, top = ground + 6 * u + (i.isOdd ? 8 * u : 0);
      final pole = Paint()
        ..color = const Color(0xFF9A8C70)
        ..strokeWidth = 3 * u;
      c.drawLine(Offset(x, top), Offset(x, top + 90 * u), pole);
      final span = 46 * u * open + 6 * u;
      final canopy = Path()
        ..moveTo(x, top - 6 * u)
        ..quadraticBezierTo(x - span * 0.5, top - 8 * u * open, x - span, top - 26 * u * open + 30 * u * (1 - open))
        ..lineTo(x - span * 0.8, top + 2 * u)
        ..quadraticBezierTo(x, top + 10 * u, x + span * 0.8, top + 2 * u)
        ..lineTo(x + span, top - 26 * u * open + 30 * u * (1 - open))
        ..quadraticBezierTo(x + span * 0.5, top - 8 * u * open, x, top - 6 * u)
        ..close();
      c.drawPath(canopy, Paint()..color = sky.night ? const Color(0xFFE6E1D6) : const Color(0xFFFFFFFF));
      c.drawPath(canopy, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1 * u
        ..color = const Color(0x55786A50));
      if (sky.night) _glowDisc(c, Offset(x, top + 12 * u), 34 * u * open, const Color(0xFFFFE6A8), 0.55);
    }
  }

  // ── 6. a minaret close up, the camera tilting up to the crescent ──

  void _minaret(Canvas c, double t, double ts) {
    _sky(c, t, h);
    // clouds and birds
    final cloud = Paint()
      ..color = Colors.white.withValues(alpha: sky.night ? 0.05 : 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    for (var i = 0; i < 4; i++) {
      final x = ((i * 0.37 + t * 0.008) % 1.4 - 0.2) * w;
      c.drawOval(Rect.fromCenter(center: Offset(x, h * (0.2 + i * 0.17)), width: 220 * u, height: 50 * u), cloud);
    }
    if (!sky.night || d.prayer == 'maghrib') {
      final bird = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 * u
        ..color = const Color(0xAA1A2233);
      for (final b in _world.birds) {
        final x = ((b.$1 + t * 0.03 * b.$3) % 1.2 - 0.1) * w, y = h * b.$2 + math.sin(t * 2 + b.$1 * 9) * 4 * u;
        final flap = 4 * u * math.sin(t * 8 * b.$3 + b.$1 * 20);
        c.drawPath(Path()
          ..moveTo(x - 7 * u, y - flap)
          ..quadraticBezierTo(x - 3 * u, y - 2 * u, x, y)
          ..quadraticBezierTo(x + 3 * u, y - 2 * u, x + 7 * u, y - flap), bird);
      }
    }
    // tilt: from the middle of the minaret up to its top
    final tilt = _ease(ts / 11) * h * 0.95;
    c.save();
    c.translate(0, tilt);
    final cx = w / 2, mw = 50 * u;
    final base = h * 1.9, top = h * 0.05 - h * 0.95 + h * 0.18;
    final stone = sky.night ? const Color(0xFF3A3F55) : const Color(0xFFE3D7BE);
    final side = sky.night ? const Color(0xFF2A2E40) : const Color(0xFFC4B595);
    c.drawRect(Rect.fromLTRB(cx - mw / 2, top, cx + mw / 2, base), Paint()..color = stone);
    c.drawRect(Rect.fromLTRB(cx + mw * 0.15, top, cx + mw / 2, base), Paint()..color = side);
    for (var y = top + 60 * u; y < base; y += 120 * u) {
      _window(c, cx - 7 * u, y, 14 * u, 30 * u, sky.night ? 0.8 : 0.3);
    }
    // the balconies, with their lamps
    for (final f in [0.30, 0.62, 0.92]) {
      final y = base - (base - top) * f;
      c.drawRect(Rect.fromLTRB(cx - mw * 0.95, y - 10 * u, cx + mw * 0.95, y + 6 * u), Paint()..color = stone);
      c.drawRect(Rect.fromLTRB(cx - mw * 0.95, y + 2 * u, cx + mw * 0.95, y + 6 * u), Paint()..color = side);
      for (var i = 0; i < 8; i++) {
        final x = cx - mw * 0.85 + i * mw * 1.7 / 7;
        c.drawPath(Path()
          ..moveTo(x - 4 * u, y + 6 * u)
          ..lineTo(x, y + 14 * u)
          ..lineTo(x + 4 * u, y + 6 * u)
          ..close(), Paint()..color = side);
        final f2 = 0.6 + 0.4 * math.sin(t * 1.5 + i + f * 10);
        _glowDisc(c, Offset(x, y - 2 * u), 9 * u, const Color(0xFFFFE0A0), (sky.night ? 0.8 : 0.35) * f2);
      }
    }
    // the cone and the gold crescent
    c.drawPath(Path()
      ..moveTo(cx - mw * 0.6, top)
      ..lineTo(cx, top - mw * 2.4)
      ..lineTo(cx + mw * 0.6, top)
      ..close(), Paint()..color = sky.night ? const Color(0xFF2C5E52) : const Color(0xFF3F7F6E));
    c.drawRect(Rect.fromLTRB(cx - 1.5 * u, top - mw * 2.4 - 22 * u, cx + 1.5 * u, top - mw * 2.4), Paint()..color = const Color(0xFFE9C75A));
    _crescent(c, Offset(cx, top - mw * 2.4 - 30 * u), 9 * u, const Color(0xFFF1CF6A), glow: 12);
    c.restore();
  }

  // ── 7. the mihrab close up, a lantern swinging before it ──

  void _mihrab(Canvas c, double t, double ts) {
    final z = 1 + 0.006 * ts;
    c.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()
      ..shader = ui.Gradient.radial(Offset(w / 2, h * 0.5), h * 0.75, const [Color(0xFF8A6334), Color(0xFF2A1C10)]));
    c.save();
    final o = Offset(w / 2, h * 0.56);
    c.translate(o.dx, o.dy);
    c.scale(z);
    c.translate(-o.dx, -o.dy);
    final cx = w / 2;
    // the columns and the frame
    for (final s in [-1, 1]) {
      final x = cx + s * 132 * u;
      c.drawRect(Rect.fromLTRB(x - 9 * u, h * 0.30, x + 9 * u, h * 0.86), Paint()..color = const Color(0xFFD9C29A));
      c.drawRect(Rect.fromLTRB(x - 13 * u, h * 0.30 - 10 * u, x + 13 * u, h * 0.30), Paint()..color = const Color(0xFFE9C75A));
    }
    for (var k = 0; k < 4; k++) {
      final p = Path();
      final half = (118 - k * 12) * u;
      _arch(p, cx - half, cx + half, h * 0.36 + k * 6 * u, h * 0.86);
      c.drawPath(p, Paint()
        ..color = k.isEven ? const Color(0xFFE6D3AE) : const Color(0xFFB98E4A));
    }
    // the niche, deep blue with a pattern of stars
    final niche = Path();
    _arch(niche, cx - 70 * u, cx + 70 * u, h * 0.42, h * 0.86);
    c.drawPath(niche, Paint()
      ..shader = ui.Gradient.linear(Offset(0, h * 0.3), Offset(0, h * 0.86), const [Color(0xFF1B3F6E), Color(0xFF0D1E3A)]));
    c.save();
    c.clipPath(niche);
    final pat = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1 * u
      ..color = const Color(0x88E9C75A);
    for (var y = h * 0.30; y < h * 0.9; y += 30 * u) {
      for (var x = cx - 90 * u; x < cx + 90 * u; x += 30 * u) {
        for (var k = 0; k < 2; k++) {
          c.save();
          c.translate(x + ((y / (30 * u)).floor().isOdd ? 15 * u : 0), y);
          c.rotate(k * math.pi / 4);
          c.drawRect(Rect.fromCenter(center: Offset.zero, width: 12 * u, height: 12 * u), pat);
          c.restore();
        }
      }
    }
    // the half-dome at its top, a fan of small arches
    for (var i = 0; i < 9; i++) {
      final an = math.pi + i / 8 * math.pi;
      final p = Offset(cx + math.cos(an) * 52 * u, h * 0.42 + math.sin(an) * 40 * u);
      c.drawCircle(p, 9 * u, Paint()..color = const Color(0x55E9C75A));
    }
    c.restore();
    c.drawPath(niche, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * u
      ..color = const Color(0xFFE9C75A));
    // the lantern, swinging gently on its chain
    final swing = 0.07 * math.sin(t * 1.1);
    c.save();
    c.translate(cx, 0);
    c.rotate(swing);
    final ly = h * 0.58;
    c.drawLine(Offset.zero, Offset(0, ly - 34 * u), Paint()
      ..color = const Color(0xFF6B5230)
      ..strokeWidth = 1.5 * u);
    _glowDisc(c, Offset(0, ly), 110 * u, const Color(0xFFFFD98A), 0.55);
    final body = Path()
      ..moveTo(0, ly - 34 * u)
      ..lineTo(-16 * u, ly - 14 * u)
      ..lineTo(-12 * u, ly + 20 * u)
      ..lineTo(0, ly + 30 * u)
      ..lineTo(12 * u, ly + 20 * u)
      ..lineTo(16 * u, ly - 14 * u)
      ..close();
    c.drawPath(body, Paint()..color = const Color(0xFFFFE7A8));
    c.drawPath(body, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * u
      ..color = const Color(0xFFB98E3A));
    c.drawLine(Offset(0, ly - 30 * u), Offset(0, ly + 28 * u), Paint()
      ..color = const Color(0xFFB98E3A)
      ..strokeWidth = 1.2 * u);
    c.restore();
    // the carpet
    c.drawRect(Rect.fromLTRB(0, h * 0.86, w, h), Paint()
      ..shader = ui.Gradient.linear(Offset(0, h * 0.86), Offset(0, h), const [Color(0xFF8E2A2E), Color(0xFF3E0A12)]));
    c.restore();
  }

  // ── 8. the courtyard arcade, lanterns in every arch, the camera moving along ──

  void _arcade(Canvas c, double t, double ts) {
    final ground = h * 0.80;
    _sky(c, t, h * 0.5);
    if (sky.moon) _crescent(c, Offset(w * 0.75, h * 0.16), 12 * u, const Color(0xFFFFF6DA), glow: 12);
    final wall = sky.night ? const Color(0xFFCDBB97) : const Color(0xFFEDE2C8);
    final top = h * 0.34;
    c.drawRect(Rect.fromLTRB(0, top, w, ground), Paint()..color = wall);
    c.drawRect(Rect.fromLTRB(0, top, w, top + 10 * u), Paint()..color = const Color(0xFFC9A042));
    // battlements along the top
    for (var x = -((ts * 14 * u) % (22 * u)); x < w; x += 22 * u) {
      c.drawPath(Path()
        ..moveTo(x, top)
        ..lineTo(x + 6 * u, top - 12 * u)
        ..lineTo(x + 12 * u, top)
        ..close(), Paint()..color = wall);
    }
    final step = 130 * u, off = (ts * 14 * u) % step;
    for (var x = -step - off; x < w + step; x += step) {
      final hole = Path();
      _arch(hole, x + 16 * u, x + step - 16 * u, top + 110 * u, ground);
      c.drawPath(hole, Paint()
        ..shader = ui.Gradient.linear(Offset(0, top + 40 * u), Offset(0, ground), sky.night
            ? const [Color(0xFF5C3A1A), Color(0xFF2A190C)]
            : const [Color(0xFF8A6A44), Color(0xFF4A3420)]));
      c.drawPath(hole, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * u
        ..color = const Color(0xFFC9A042));
      // the lantern of this arch
      final cx = x + step / 2, ly = top + 120 * u;
      final swing = 0.08 * math.sin(t * 1.2 + x / step);
      c.save();
      c.translate(cx, top + 50 * u);
      c.rotate(swing);
      c.drawLine(Offset.zero, Offset(0, ly - top - 50 * u - 12 * u), Paint()
        ..color = const Color(0xFF3A2A16)
        ..strokeWidth = 1.2 * u);
      final l = Offset(0, ly - top - 50 * u);
      _glowDisc(c, l, 60 * u, const Color(0xFFFFD98A), sky.night ? 0.7 : 0.4);
      c.drawPath(Path()
        ..moveTo(l.dx, l.dy - 12 * u)
        ..lineTo(l.dx - 8 * u, l.dy - 4 * u)
        ..lineTo(l.dx - 6 * u, l.dy + 10 * u)
        ..lineTo(l.dx + 6 * u, l.dy + 10 * u)
        ..lineTo(l.dx + 8 * u, l.dy - 4 * u)
        ..close(), Paint()..color = const Color(0xFFFFE7A8));
      c.restore();
    }
    // the marble floor, the arches mirrored in it
    c.drawRect(Rect.fromLTRB(0, ground, w, h), Paint()
      ..shader = ui.Gradient.linear(Offset(0, ground), Offset(0, h), sky.night
          ? const [Color(0xFF6E6658), Color(0xFF2A2722)]
          : const [Color(0xFFE6E0D2), Color(0xFFA8A194)]));
    c.drawRect(Rect.fromLTRB(0, ground, w, ground + 3 * u), Paint()..color = const Color(0x55000000));
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.d != d || old.still != still;
}
