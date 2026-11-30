import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/arabic.dart';
import '../data/ruqyah.dart';
import '../data/translation.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import 'quran_pages.dart';
import 'share_card.dart';
import 'theme.dart';
import 'translation.dart';

/// «الرقية الشرعية» (More › القرآن والعقيدة): the ayat listed by the fatwa pages (text from the app's Qur'an), the
/// Prophetic duas (from the app's Sahihs and «حصن المسلم») and the etiquette notes quoted from those pages. Tap a
/// card to count; copy and share under it; «استمع» plays the ayat in order with the chosen reciter.
class RuqyahPage extends StatefulWidget {
  /// The tab to open: 0 the ayat, 1 the duas, 2 the etiquette.
  final int initialTab;
  const RuqyahPage({super.key, this.initialTab = 0});

  @override
  State<RuqyahPage> createState() => _RuqyahPageState();
}

class _RuqyahPageState extends State<RuqyahPage> {
  late final Future<RuqyahResolved> _data = RuqyahData.load().then((d) => d.resolveAll());
  final _left = <String, int>{};

  /// The ayat item playing in the «استمع» sequence (null when stopped).
  int? _playing;

  void _tap(String key, int count) {
    final n = _left[key] ?? count;
    if (n == 0) return;
    setState(() => _left[key] = n - 1);
    HapticFeedback.selectionClick();
    if (n - 1 == 0) HapticFeedback.mediumImpact();
  }

  /// Plays the ayat items one after the other with the user's reciter (Settings › القارئ).
  void _playFrom(List<RuqyahAyat> list, int i) {
    if (i >= list.length) {
      _stop();
      return;
    }
    app.narration.stop();
    app.adhan.stop();
    final a = list[i];
    app.recitation.onFinished = (_) {
      if (i + 1 >= list.length) {
        if (mounted) setState(() => _playing = null);
        return null;
      }
      _playFrom(list, i + 1);
      return list[i + 1].surah;
    };
    app.recitation.play(app.repo, app.settings.reciterId, a.surah, a.from, a.to);
    if (mounted) setState(() => _playing = i);
  }

  void _stop() {
    app.recitation.onFinished = null;
    app.recitation.stop();
    if (mounted) setState(() => _playing = null);
  }

  @override
  void dispose() {
    if (_playing != null) {
      app.recitation.onFinished = null;
      app.recitation.stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: widget.initialTab.clamp(0, 2),
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr.ruqyahTitle),
          actions: [
            IconButton(tooltip: tr.startOver, icon: const Icon(Icons.restart_alt), onPressed: () => setState(_left.clear)),
          ],
          bottom: TabBar(isScrollable: false, tabs: [
            Tab(text: tr.ruqyahTabAyat),
            Tab(text: tr.ruqyahTabDuas),
            Tab(text: tr.ruqyahTabAdab),
          ]),
        ),
        body: FutureBuilder<RuqyahResolved>(
          future: _data,
          builder: (context, snap) {
            if (snap.hasError) return Center(child: Text(tr.ruqyahLoadError));
            final r = snap.data;
            if (r == null) return const Center(child: CircularProgressIndicator());
            return ArabicContent(
              note: true,
              translated: Lang.isEn,
              child: TabBarView(children: [_ayatTab(r), _duasTab(r), _adabTab(r)]),
            );
          },
        ),
      ),
    );
  }

  Widget _hint(String text) => _InterfaceText(Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
        child: Text(text, style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor)),
      ));

  Widget _ayatTab(RuqyahResolved r) {
    final list = r.data.ayat;
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      ListenableBuilder(
        listenable: app.recitation,
        builder: (context, _) {
          final on = _playing != null && app.recitation.active;
          final now = on ? list[_playing!] : null;
          return _InterfaceText(Card3D(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: ListTile(
              leading: Icon(on ? Icons.stop_circle_outlined : Icons.play_circle_outline, color: AppColors.gold, size: 34),
              title: Text(on ? tr.stop : tr.ruqyahListen, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(now == null
                  ? tr.ruqyahListenSub(app.repo.reciter(app.settings.reciterId).name)
                  : tr.surahRange(app.repo.surahs[now.surah - 1].label, Arabic.digits(now.from),
                      now.to > now.from ? '–${Arabic.digits(now.to)}' : '')),
              onTap: on ? _stop : () => _playFrom(list, 0),
            ),
          ));
        },
      ),
      if (app.recitation.error case final e?) _hint(e),
      _hint(tr.ruqyahTapHint),
      for (final (i, a) in list.indexed) _ayatCard(r, a, i),
    ]);
  }

  Widget _ayatCard(RuqyahResolved r, RuqyahAyat a, int i) {
    final s = app.repo.surahs[a.surah - 1];
    final size = app.settings.quranFontSize.clamp(18, 30).toDouble();
    final style = quranStyle(context, size);
    final ref = tr.surahRange(s.label, Arabic.digits(a.from), a.to > a.from ? '–${Arabic.digits(a.to)}' : '');
    final arabic = [for (var n = a.from; n <= a.to; n++) '${s.verses[n - 1]} ﴿${Arabic.digitsAr(n)}﴾'].join(' ');
    final t = Lang.isEn ? QuranTranslation.loaded : null;
    final english = t == null ? null : [for (var n = a.from; n <= a.to; n++) '${t.of(a.surah, n)} (${Arabic.digits(n)})'].join(' ');
    final proof = r.proofs[a.id];
    final key = 'a:${a.id}';
    return _RuqyahCard(
      highlight: _playing == i && app.recitation.active,
      body: Text.rich(
        TextSpan(children: [
          if (a.from == 1 && a.surah != 1 && a.surah != 9)
            TextSpan(text: '${app.repo.surahs[0].verses[0]}\n', style: style),
          for (var n = a.from; n <= a.to; n++) ...[
            TextSpan(text: '${s.verses[n - 1]} '),
            TextSpan(text: '﴿${Arabic.digitsAr(n)}﴾ ', style: style.copyWith(color: AppColors.gold, fontSize: size * 0.85)),
          ],
        ]),
        style: style,
        textAlign: TextAlign.justify,
      ),
      english: english,
      englishBy: t?.name,
      title: ref,
      source: tr.ruqyahListedBy(RuqyahData.sourcesLabel(a.sources)),
      proof: proof,
      count: a.count,
      left: _left[key] ?? a.count,
      onTap: () => _tap(key, a.count),
      copyText: '$arabic\n\n$ref${english == null ? '' : '\n\n$english'}',
      shareText: arabic,
      shareRef: ref,
    );
  }

  Widget _duasTab(RuqyahResolved r) => ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        _hint(tr.ruqyahTapHint),
        for (final (i, d) in r.duas.indexed)
          _RuqyahCard(
            body: Text(d.text, style: TextStyle(fontSize: app.settings.quranFontSize.clamp(18, 30) * 0.85, height: 1.9),
                textAlign: TextAlign.justify),
            english: d.english,
            englishBy: d.englishBy,
            source: d.source,
            count: d.count,
            left: _left['d:$i'] ?? d.count,
            onTap: () => _tap('d:$i', d.count),
            copyText: '${d.text}\n\n${d.source}${d.english == null ? '' : '\n\n${d.english}'}',
            shareText: d.text,
            shareRef: d.source,
          ),
      ]);

  Widget _adabTab(RuqyahResolved r) {
    final hint = Theme.of(context).hintColor;
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      for (final n in r.adab)
        _RuqyahCard(
          body: Text(n.text, style: const TextStyle(fontSize: 16, height: 1.8), textAlign: TextAlign.justify),
          english: n.english,
          englishBy: n.englishBy,
          source: n.source,
          copyText: '${n.text}\n\n${n.source}',
          shareText: n.text,
          shareRef: n.source,
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
        child: _InterfaceText(Text(tr.sources, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.gold))),
      ),
      _hint(tr.ruqyahSourcesNote),
      for (final s in r.data.sources.values)
        _InterfaceText(ListTile(
          dense: true,
          leading: Icon(Icons.open_in_new, size: 18, color: hint),
          title: Text(s.label, style: const TextStyle(fontSize: 13.5)),
          subtitle: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(Uri.parse(s.url).host, style: TextStyle(fontSize: 11.5, color: hint)),
          ),
          onTap: () => launchUrl(Uri.parse(s.url), mode: LaunchMode.externalApplication),
        )),
    ]);
  }
}

/// One item: its Arabic, the published English (English interface), where it is from, copy/share and, for an
/// item to repeat, the tap counter.
class _RuqyahCard extends StatelessWidget {
  final Widget body;
  final String? english, englishBy, title;
  final String source, copyText, shareText, shareRef;
  final RuqyahText? proof;
  final int? count, left;
  final VoidCallback? onTap;
  final bool highlight;
  const _RuqyahCard({
    required this.body,
    required this.source,
    required this.copyText,
    required this.shareText,
    required this.shareRef,
    this.english,
    this.englishBy,
    this.title,
    this.proof,
    this.count,
    this.left,
    this.onTap,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    final done = left == 0;
    return Card3D(
      shape: highlight ? RoundedRectangleBorder(side: BorderSide(color: AppColors.gold, width: 1.5)) : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _InterfaceText(Text(title!, style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700))),
              ),
            Opacity(
              opacity: done ? 0.55 : 1,
              child: DefaultTextStyle.merge(style: TextStyle(color: Theme.of(context).colorScheme.onSurface), child: body),
            ),
            if (english case final en?) EnglishTranslation(en, by: englishBy),
            if (proof case final p?) ...[
              const SizedBox(height: 8),
              Text('«${p.text}»', style: TextStyle(fontSize: 13.5, height: 1.7, color: AppColors.emerald)),
              Text(p.source, style: TextStyle(fontSize: 11.5, color: hint)),
              if (p.english case final en?) EnglishTranslation(en, by: p.englishBy, fontSize: 13, maxLines: 4),
            ],
            const SizedBox(height: 8),
            _InterfaceText(Text(source, style: TextStyle(fontSize: 11.5, color: hint))),
            Row(children: [
              const Spacer(),
              IconButton(
                tooltip: tr.copy,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.copy_rounded, size: 18, color: hint),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: copyText));
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr.ruqyahCopied)));
                },
              ),
              IconButton(
                tooltip: tr.shareAsImage,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.share_outlined, size: 19, color: hint),
                onPressed: () => shareAsImage(context, text: shareText, ref: shareRef, title: tr.ruqyahTitle),
              ),
              if (count != null) ...[
                Text(count! > 1 ? tr.repeatCount(Arabic.digits(count!)) : tr.repeatOnce,
                    style: TextStyle(fontSize: 12, color: hint)),
                const SizedBox(width: 8),
                Container(
                  constraints: const BoxConstraints(minWidth: 46),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: done ? AppColors.emerald : AppColors.goldSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: done
                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                      : Text(Arabic.digits(left ?? count!), textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.gold)),
                ),
              ],
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Interface text (hints, references, sources) inside the right-to-left [ArabicContent]: left-to-right in English.
class _InterfaceText extends StatelessWidget {
  final Widget child;
  const _InterfaceText(this.child);

  @override
  Widget build(BuildContext context) =>
      Directionality(textDirection: Lang.isEn ? TextDirection.ltr : TextDirection.rtl, child: child);
}
