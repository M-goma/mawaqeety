import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/arabic.dart';
import '../core/prayer_calculator.dart';
import '../data/hisn.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import 'adhan_scene.dart';

/// Settings › الأذان › «معاينة شاشة الأذان»: the animated adhan screen now, for the coming prayer, with the
/// muezzin chosen in the settings (played by the app; Stop closes it).
class AdhanPreviewPage extends StatefulWidget {
  const AdhanPreviewPage({super.key});

  @override
  State<AdhanPreviewPage> createState() => _AdhanPreviewPageState();
}

class _AdhanPreviewPageState extends State<AdhanPreviewPage> {
  AdhanSceneData? _data;
  final _finished = ValueNotifier(false);
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = app.settings;
    final next = app.status().next;
    final p = next == Prayer.sunrise ? Prayer.dhuhr : next;
    final friday = p == Prayer.dhuhr && app.today.weekday == DateTime.friday;
    final name = friday ? tr.jumuah : p.label;
    final v = app.repo.voice(p == Prayer.fajr ? s.fajrAdhanId : s.adhanId) ?? app.repo.voices.first;
    final at = app.local(app.day(app.today)[p]);
    final h = at.hour % 12 == 0 ? 12 : at.hour % 12, mm = at.minute.toString().padLeft(2, '0');
    final time = s.use24h ? '${at.hour.toString().padLeft(2, '0')}:$mm' : '$h:$mm ${at.hour < 12 ? tr.am : tr.pm}';
    var dua = '';
    try {
      await Hisn.load();
      final d = Hisn.chapters.expand((c) => c.items).where((d) => d.number == 25).firstOrNull;
      final t = d?.text ?? '';
      final a = t.indexOf('«'), b = t.lastIndexOf('»');
      dua = a >= 0 && b > a ? t.substring(a, b + 1) : t;
    } catch (_) {}
    final words = await AdhanWords.load();
    if (!mounted) return;
    setState(() => _data = AdhanSceneData.fromJson({
          'prayer': p.name,
          'place': s.place.nameLabel,
          'time': Arabic.digits(time),
          'title': tr.prayerTimeNow(name),
          'dua': dua,
          'duaTitle': tr.duaAfterAdhan,
          'duaSrc': tr.duaAfterAdhanSrc(Arabic.digits(25)),
          'stop': tr.stopAdhan,
          'close': tr.adhanSceneClose,
          'rtl': !Lang.isEn,
          ...words.payload(v.cues, Arabic.digits),
        }));
    app.adhan.addListener(_onPlayer);
    await app.adhan.play(v);
    _started = true;
  }

  void _onPlayer() {
    if (_started && !app.adhan.isPlaying) _finished.value = true;
  }

  @override
  void dispose() {
    app.adhan.removeListener(_onPlayer);
    app.adhan.stop();
    _finished.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: const Color(0xFF07111F),
        body: d == null
            ? const Center(child: CircularProgressIndicator())
            : AdhanScene(
                data: d,
                clock: () async => app.adhan.position,
                onStop: () => Navigator.of(context).maybePop(),
                finished: _finished,
              ),
      ),
    );
  }
}

/// Settings › الأذان › «صور الحرمين»: who took each photo of the animated screen, its licence and its page.
Future<void> showAdhanPhotoCredits(BuildContext context) async {
  final photos = await AdhanPhotos.load();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.8),
        child: ListView(shrinkWrap: true, children: [
          ListTile(title: Text(tr.adhanPhotos, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(tr.adhanPhotosSub)),
          for (final p in photos.all)
            ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(p.file, width: 56, height: 56, fit: BoxFit.cover, cacheWidth: 168),
              ),
              title: Text(Lang.isEn ? p.nameEn : p.nameAr),
              subtitle: Text('${p.author} • ${p.license} • ${Lang.isEn ? photos.site : photos.siteAr}'),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => launchUrl(Uri.parse(p.page), mode: LaunchMode.externalApplication),
            ),
        ]),
      ),
    ),
  );
}
