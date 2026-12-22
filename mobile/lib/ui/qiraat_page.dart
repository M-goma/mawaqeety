import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/arabic.dart';
import '../data/qiraat.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import 'ayah_sheet.dart';
import 'mushaf_page.dart';
import 'quran_pages.dart';
import 'theme.dart';

/// «المصحف بالروايات»: the Quran as text, one surah per page, in the chosen riwayah (KFGQPC text and its own
/// KFGQPC font), or Hafs in a chosen font. Colours follow the Mushaf's (Settings › mushafMode). The image Mushaf
/// (Madinah Mushaf, Hafs) is unchanged; this is a separate page.
class QiraatReaderPage extends StatefulWidget {
  final int? surah;
  const QiraatReaderPage({super.key, this.surah});
  @override
  State<QiraatReaderPage> createState() => _QiraatReaderPageState();
}

class _QiraatReaderPageState extends State<QiraatReaderPage> {
  late int _surah = (widget.surah ?? app.settings.qiraatSurah).clamp(1, 114);
  late final _ctrl = PageController(initialPage: _surah - 1);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onPage(int i) {
    setState(() => _surah = i + 1);
    app.update((x) => x.qiraatSurah = _surah, reschedule: false);
  }

  void _openIndex() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (c) => SizedBox(
        height: MediaQuery.of(c).size.height * 0.75,
        child: ListView(children: [
          for (final s in app.repo.surahs)
            ListTile(
              dense: true,
              selected: s.number == _surah,
              leading: Text(Arabic.digits(s.number), style: const TextStyle(fontWeight: FontWeight.w700)),
              title: Text(tr.surahName(s.label), style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(c);
                _ctrl.jumpToPage(s.number - 1);
              },
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final tone = MushafTone.current(context);
        final s = app.settings;
        final riwayah = Qiraat.riwayah(s.riwayah);
        final font = Qiraat.font(s.quranFont);
        final info = TextStyle(color: tone.muted, fontSize: 13, fontWeight: FontWeight.w600);
        final c = tone.fg;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (tone.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(systemNavigationBarColor: Colors.transparent), // edge-to-edge
          child: Scaffold(
            backgroundColor: tone.bg,
            body: SafeArea(
              child: Stack(children: [
                Column(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
                    child: Row(children: [
                      IconButton(tooltip: tr.back, icon: Icon(Icons.arrow_forward, color: c), onPressed: () => Navigator.maybePop(context)),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(tr.surahName(app.repo.surahs[_surah - 1].label),
                              style: TextStyle(color: c, fontSize: 15.5, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                          Text(riwayah.isHafs ? '${riwayah.name} • ${font.name}' : riwayah.name,
                              style: info.copyWith(fontSize: 12), overflow: TextOverflow.ellipsis),
                        ]),
                      ),
                      IconButton(tooltip: tr.index, icon: Icon(Icons.list_alt, color: c), onPressed: _openIndex),
                      IconButton(
                        tooltip: tr.qiraatRiwayahFont,
                        icon: Icon(Icons.text_fields, color: c),
                        onPressed: () => showQiraatSettings(context),
                      ),
                      IconButton(
                        tooltip: tr.appearanceBrightness,
                        icon: Icon(Icons.brightness_6_outlined, color: c),
                        onPressed: () => showModalBottomSheet(context: context, builder: (_) => const MushafLookSheet(qiraat: false)),
                      ),
                    ]),
                  ),
                  Expanded(
                    child: ArabicContent(
                      child: PageView.builder(
                        controller: _ctrl,
                        itemCount: 114,
                        onPageChanged: _onPage,
                        itemBuilder: (context, i) => _SurahText(
                          key: ValueKey('${riwayah.id}/${font.id}/${i + 1}'),
                          surah: i + 1,
                          riwayah: riwayah,
                          font: font,
                          tone: tone,
                          size: s.qiraatFontSize,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4, top: 2),
                    child: Text(Arabic.digits(_surah), style: info.copyWith(fontSize: 14)),
                  ),
                ]),
                if (s.mushafDim > 0) IgnorePointer(child: Container(color: Colors.black.withValues(alpha: s.mushafDim))),
              ]),
            ),
          ),
        );
      },
    );
  }
}

/// One surah: its title, the basmala and the ayat as one justified paragraph; a long press on an ayah opens it.
class _SurahText extends StatefulWidget {
  final int surah;
  final Riwayah riwayah;
  final QuranFont font;
  final MushafTone tone;
  final double size;
  const _SurahText({super.key, required this.surah, required this.riwayah, required this.font, required this.tone, required this.size});
  @override
  State<_SurahText> createState() => _SurahTextState();
}

class _SurahTextState extends State<_SurahText> {
  late final Future<RiwayahText?> _text = _useKfgqpc ? Qiraat.load(widget.riwayah.id) : Future.value(null);
  final _recognizers = <LongPressGestureRecognizer>[];
  int? _selected;

  /// The KFGQPC text (every riwayah, and Hafs in the KFGQPC font) or the app's Hafs text (Amiri / Scheherazade).
  bool get _useKfgqpc => !widget.riwayah.isHafs || widget.font.kfgqpc;
  String get _family => widget.riwayah.isHafs ? widget.font.family : widget.riwayah.family;

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  void _open(RiwayahText? text, int ayah) async {
    setState(() => _selected = ayah);
    final s = widget.surah;
    if (text == null || widget.riwayah.isHafs) {
      await showAyahSheet(context, s, ayah, extra: (c) => [_listen(c, s, ayah)]);
    } else {
      final h = text.hafsAyah(s, ayah);
      if (h != null) {
        await showAyahSheet(context, s, h, extra: (c) => [
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(tr.qiraatHafsNote(widget.riwayah.name, Arabic.digits(ayah), Arabic.digits(h)),
                    style: const TextStyle(fontSize: 13)),
              ),
            ]);
      } else {
        await showModalBottomSheet(context: context, builder: (c) => _NoMatchSheet(text: text, surah: s, ayah: ayah));
      }
    }
    if (mounted) setState(() => _selected = null);
  }

  Widget _listen(BuildContext c, int s, int a) => ListTile(
        leading: Icon(Icons.play_circle_outline, color: AppColors.emerald),
        title: Text(tr.listenFromAyah),
        onTap: () {
          Navigator.pop(c);
          startQuranRecitation(s, a);
        },
      );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<RiwayahText?>(
      future: _text,
      builder: (context, snap) {
        final tone = widget.tone;
        if (snap.connectionState != ConnectionState.done) {
          return Center(child: CircularProgressIndicator(strokeWidth: 2.5, color: tone.muted));
        }
        if (snap.hasError) return Center(child: Text(tr.qiraatLoadFailed, style: TextStyle(color: tone.fg)));
        final text = snap.data;
        final s = widget.surah;
        final List<String> ayat;
        final String basmala;
        final bool basmalaIsAyah;
        if (text != null) {
          ayat = text.surahs[s - 1];
          basmala = text.basmala;
          basmalaIsAyah = s == 1 && text.fatihaBasmalaIsAyah;
        } else {
          // Hafs in Amiri Quran / Scheherazade New: the app's text (quran.json); its basmala is al-Fatihah 1:1.
          // Amiri draws the number inside the end-of-ayah sign (U+06DD); Scheherazade gets ornate brackets.
          String mark(int n) =>
              widget.font.id == 'amiri' ? '\u00a0\u06dd${Arabic.digitsAr(n)}' : '\u00a0\ufd3f${Arabic.digitsAr(n)}\ufd3e';
          ayat = [for (final (i, v) in app.repo.surahs[s - 1].verses.indexed) '$v${mark(i + 1)}'];
          basmala = app.repo.surahs[0].verses[0];
          basmalaIsAyah = s == 1;
        }
        final style = TextStyle(fontFamily: _family, fontSize: widget.size, height: 2.0, color: tone.fg);
        final hl = tone.dark ? const Color(0xFFE9C75A).withValues(alpha: 0.22) : const Color(0xFF10966A).withValues(alpha: 0.16);
        while (_recognizers.length < ayat.length) {
          _recognizers.add(LongPressGestureRecognizer());
        }
        final spans = <TextSpan>[
          for (final (i, a) in ayat.indexed)
            TextSpan(
              text: '$a ',
              style: _selected == i + 1 ? TextStyle(backgroundColor: hl) : null,
              recognizer: _recognizers[i]..onLongPress = () => _open(text, i + 1),
            ),
        ];
        final name = app.repo.surahs[s - 1].name;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.7), width: 1.5),
                borderRadius: BorderRadius.circular(12),
                color: Color.lerp(tone.bg, AppColors.gold, 0.08),
              ),
              child: Text(name,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 22, height: 1.6, color: tone.fg)),
            ),
            if (s != 9 && !basmalaIsAyah)
              Text(basmala, textAlign: TextAlign.center, style: style.copyWith(height: 1.9)),
            Text.rich(TextSpan(children: spans), textAlign: TextAlign.justify, style: style),
          ],
        );
      },
    );
  }
}

/// An ayah whose start or end differs from Hafs's: the tafsir and translations (numbered by Hafs) cannot be matched.
class _NoMatchSheet extends StatelessWidget {
  final RiwayahText text;
  final int surah, ayah;
  const _NoMatchSheet({required this.text, required this.surah, required this.ayah});
  @override
  Widget build(BuildContext context) {
    final r = text.riwayah;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${app.repo.surahs[surah - 1].label} • ${tr.ayahShort(Arabic.digits(ayah))} • ${r.name}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ArabicContent(
            child: Text(text.surahs[surah - 1][ayah - 1],
                style: TextStyle(fontFamily: r.family, fontSize: 24, height: 2)),
          ),
          const SizedBox(height: 8),
          Text(tr.qiraatNoHafsMatch(r.name), style: TextStyle(fontSize: 13, height: 1.6, color: Theme.of(context).hintColor)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(tr.qiraatOpenHafsMushaf),
            onPressed: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.push(MaterialPageRoute(builder: (_) => MushafPage(initialPage: app.mushaf.pageOf(surah, 1))));
            },
          ),
        ]),
      ),
    );
  }
}

/// «الرواية» and «الخط»: chosen here (from the text Mushaf, the image Mushaf's colours sheet and Settings › التلاوة).
Future<void> showQiraatSettings(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (c) => SizedBox(height: MediaQuery.of(c).size.height * 0.8, child: const QiraatSettingsSheet()),
    );

class QiraatSettingsSheet extends StatelessWidget {
  const QiraatSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final s = app.settings;
        final hint = TextStyle(fontSize: 12, height: 1.5, color: Theme.of(context).hintColor);
        Widget check(bool on) => Icon(on ? Icons.check_circle : Icons.circle_outlined, color: on ? AppColors.emerald : Theme.of(context).hintColor);
        final hafs = s.riwayah == 'hafs';
        return ListView(padding: const EdgeInsets.fromLTRB(8, 12, 8, 16), children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(tr.qiraatRiwayah, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          for (final r in Qiraat.riwayat)
            ListTile(
              key: ValueKey('riwayah-${r.id}'),
              leading: check(s.riwayah == r.id),
              title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(tr.qiraatCount(Arabic.digits(r.count), r.counting), style: const TextStyle(fontSize: 12)),
              onTap: () => app.update((x) => x.riwayah = r.id, reschedule: false),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(tr.qiraatFont, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          if (!hafs)
            Padding(padding: const EdgeInsets.fromLTRB(12, 4, 12, 4), child: Text(tr.qiraatFontFixed, style: hint)),
          for (final f in Qiraat.fonts)
            ListTile(
              key: ValueKey('font-${f.id}'),
              enabled: hafs,
              leading: check(hafs && s.quranFont == f.id),
              title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: _FontSample(f),
              onTap: () => app.update((x) => x.quranFont = f.id, reschedule: false),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(tr.qiraatTextSize, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          Slider(
            min: 18, max: 44, divisions: 13,
            value: s.qiraatFontSize.clamp(18, 44),
            label: Arabic.digits(s.qiraatFontSize.round()),
            onChanged: (v) => app.update((x) => x.qiraatFontSize = v, reschedule: false),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(12, 4, 12, 0), child: Text(tr.qiraatSourceNote, style: hint)),
        ]);
      },
    );
  }
}

/// al-Fatihah 1:2 in a Hafs font: KFGQPC's Hafs text for its font, the app's text (quran.json) for the others.
class _FontSample extends StatelessWidget {
  final QuranFont font;
  const _FontSample(this.font);
  @override
  Widget build(BuildContext context) {
    Widget sample(String t) => SizedBox(
          width: 150,
          child: ArabicContent(
            child: Text(t,
                style: TextStyle(fontFamily: font.family, fontSize: 19, height: 1.5),
                maxLines: 1, softWrap: false, overflow: TextOverflow.fade),
          ),
        );
    if (!font.kfgqpc) return sample(app.repo.surahs[0].verses[1]);
    return FutureBuilder<RiwayahText>(
      future: Qiraat.load('hafs'),
      builder: (c, snap) => snap.hasData ? sample(RiwayahText.bare(snap.data!.surahs[0][1])) : const SizedBox(width: 24),
    );
  }
}

/// Settings › التلاوة: the riwayah and font of the text Mushaf, and a way into it.
class QiraatTile extends StatelessWidget {
  final EdgeInsetsGeometry? margin;
  const QiraatTile({super.key, this.margin});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final s = app.settings;
        return Card3D(
          margin: margin ?? const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.auto_stories_outlined),
              title: Text(tr.qiraatRiwayah, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(Qiraat.riwayah(s.riwayah).name),
              trailing: ChevronIcon(Icons.chevron_left),
              onTap: () => showQiraatSettings(context),
            ),
            ListTile(
              leading: const Icon(Icons.text_fields),
              title: Text(tr.qiraatFont, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(s.riwayah == 'hafs' ? Qiraat.font(s.quranFont).name : tr.qiraatFontOfRiwayah),
              trailing: ChevronIcon(Icons.chevron_left),
              onTap: () => showQiraatSettings(context),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(tr.qiraatOpen),
              subtitle: Text(tr.qiraatOpenSub, style: const TextStyle(fontSize: 12)),
              trailing: ChevronIcon(Icons.chevron_left),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QiraatReaderPage())),
            ),
          ]),
        );
      },
    );
  }
}
