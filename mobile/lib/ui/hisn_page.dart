import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/arabic.dart';
import '../core/prayer_calculator.dart';
import '../data/hisn.dart';
import '../main.dart';
import 'adhkar_page.dart';
import 'share_card.dart';
import 'theme.dart';
import 'translation.dart';
import '../l10n/l10n.dart';

/// «حصن المسلم»: the book's chapters, numbered as in the book, with search and a filter by topic.
class HisnPage extends StatefulWidget {
  const HisnPage({super.key});
  @override
  State<HisnPage> createState() => _HisnPageState();
}

class _HisnPageState extends State<HisnPage> {
  final _query = TextEditingController();
  String? _topic;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _open(HisnChapter c, [HisnDhikr? d]) {
    final page = c.link == 'adhkar' ? const AdhkarPage() : HisnChapterPage(chapter: c, focus: d);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr.hisnTitle)),
      body: ArabicContent(note: true, translated: Lang.isEn, child: FutureBuilder(
        future: Hisn.load(),
        builder: (context, snap) {
          if (Hisn.chapters.isEmpty) return const Center(child: CircularProgressIndicator());
          final q = _query.text.trim();
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: TextField(
                controller: _query,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: tr.hisnSearch,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: q.isEmpty
                      ? null
                      : IconButton(icon: const Icon(Icons.close), onPressed: () => setState(_query.clear)),
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            if (q.isEmpty)
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _chip(null, tr.all),
                    for (final t in Hisn.topics) _chip(t.id, '${t.emoji} ${t.title}'),
                  ],
                ),
              ),
            Expanded(child: q.isEmpty ? _chapters() : _results(q)),
          ]);
        },
      )),
    );
  }

  Widget _chip(String? id, String label) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: ChoiceChip(
          label: Text(label, style: const TextStyle(fontSize: 12.5)),
          selected: _topic == id,
          onSelected: (_) => setState(() => _topic = id),
          visualDensity: VisualDensity.compact,
        ),
      );

  Widget _chapters() {
    final list = Hisn.chapters.where((c) => _topic == null || c.topic == _topic).toList();
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: list.length + 1,
      itemBuilder: (context, i) {
        if (i == list.length) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(tr.fromBook(Hisn.bookSource),
                textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: Theme.of(context).hintColor)),
          );
        }
        return _ChapterTile(chapter: list[i], onTap: () => _open(list[i]));
      },
    );
  }

  Widget _results(String q) {
    final hits = Hisn.search(q);
    if (hits.isEmpty) {
      return Center(child: Text(tr.noResults, style: TextStyle(color: Theme.of(context).hintColor)));
    }
    final hint = Theme.of(context).hintColor;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: hits.length,
      itemBuilder: (context, i) {
        final (c, d) = hits[i];
        if (d == null) return _ChapterTile(chapter: c, onTap: () => _open(c));
        return Card3D(
          child: InkWell(
            onTap: () => _open(c, d),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(c.heading, style: TextStyle(fontSize: 12, color: AppColors.gold, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(d.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, height: 1.7)),
                if (d.english case final en?) EnglishTranslation(en, maxLines: 2, fontSize: 13, margin: const EdgeInsets.only(top: 2, bottom: 2)),
                if (d.number != null)
                  Text(tr.dhikrNumber(Arabic.digits(d.number!)), style: TextStyle(fontSize: 11, color: hint)),
              ]),
            ),
          ),
        );
      },
    );
  }
}

class _ChapterTile extends StatelessWidget {
  final HisnChapter chapter;
  final VoidCallback onTap;
  const _ChapterTile({required this.chapter, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = chapter;
    final hint = Theme.of(context).hintColor;
    final n = c.items.length;
    return Card3D(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppColors.goldSoft, borderRadius: BorderRadius.circular(12)),
              child: Text(c.number == 0 ? '✦' : Arabic.digits(c.number),
                  style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.gold, fontSize: 14)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                if (c.titleEn case final en?)
                  Directionality(textDirection: TextDirection.ltr, child: Text(en, style: TextStyle(fontSize: 12.5, color: AppColors.gold))),
                Text(
                    c.link == 'adhkar'
                        ? tr.inAdhkarTab
                        : (n == 1 ? tr.oneDhikr : n == 2 ? tr.twoDhikr : '${Arabic.digits(n)} ${n <= 10 ? tr.adhkarPlural : tr.adhkarPlural2}'),
                    style: TextStyle(fontSize: 11.5, color: hint)),
              ]),
            ),
            ChevronIcon(Icons.chevron_left, color: hint),
          ]),
        ),
      ),
    );
  }
}

/// One chapter: the dhikr cards. Tap a card to count, the icons copy or share it.
class HisnChapterPage extends StatefulWidget {
  final HisnChapter chapter;

  /// Scrolls to this dhikr when the page opens (from search or «سبيل»).
  final HisnDhikr? focus;
  const HisnChapterPage({super.key, required this.chapter, this.focus});
  @override
  State<HisnChapterPage> createState() => _HisnChapterPageState();
}

class _HisnChapterPageState extends State<HisnChapterPage> {
  final _left = <HisnDhikr, int>{};
  final _focusKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.focus != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _focusKey.currentContext;
        if (c != null) Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 300), alignment: 0.1);
      });
    }
  }

  void _tap(HisnDhikr d) {
    final n = _left[d] ?? d.count;
    if (n == 0) return;
    setState(() => _left[d] = n - 1);
    HapticFeedback.selectionClick();
    if (n - 1 == 0) HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.chapter;
    final hint = Theme.of(context).hintColor;
    return Scaffold(
      appBar: AppBar(
        title: Text(c.headingLocal, maxLines: 2, style: const TextStyle(fontSize: 17)),
        actions: [
          if (c.items.any((d) => d.count > 1))
            IconButton(
              tooltip: tr.startOver,
              icon: const Icon(Icons.restart_alt),
              onPressed: () => setState(_left.clear),
            ),
        ],
      ),
      // A Column in a scroll view (not a lazy list) so that [focus] can be scrolled to on any chapter length.
      body: ArabicContent(note: true, translated: c.items.any((d) => d.english != null), child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 6, bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final d in c.items)
            _HisnCard(
              key: d == widget.focus ? _focusKey : null,
              dhikr: d,
              left: _left[d] ?? d.count,
              onTap: () => _tap(d),
            ),
          if (c.sources.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
              child: Text(tr.takhrij(c.sourcesText), style: TextStyle(fontSize: 11.5, color: hint)),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(tr.fromBookTap(Hisn.bookSource),
                textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: hint)),
          ),
        ]),
      )),
    );
  }
}

class _HisnCard extends StatelessWidget {
  final HisnDhikr dhikr;
  final int left;
  final VoidCallback onTap;
  const _HisnCard({super.key, required this.dhikr, required this.left, required this.onTap});

  /// The text with the Qur'an quotations in the mushaf's script (from the app's Qur'an).
  List<InlineSpan> _spans(double size) {
    final d = dhikr;
    if (d.parts.isEmpty) return [TextSpan(text: d.text)];
    final out = <InlineSpan>[];
    final q = TextStyle(fontFamily: 'AmiriQuran', fontSize: size, height: 2.1);
    for (final p in d.parts) {
      final ref = p.quran;
      if (ref == null) {
        out.add(TextSpan(text: p.text));
      } else if (p.partial) {
        out.add(TextSpan(text: '﴿${p.text.trim()}﴾', style: q));
      } else {
        final (s, from, to) = ref;
        final verses = app.repo.surahs[s - 1].verses;
        out.add(TextSpan(text: '﴿', style: q));
        for (var a = from; a <= to; a++) {
          out.add(TextSpan(text: verses[a - 1], style: q));
          out.add(TextSpan(text: ' ﴿${Arabic.digits(a)}﴾ ', style: q.copyWith(fontSize: size * 0.8, color: AppColors.gold)));
        }
        out.add(TextSpan(text: '﴾', style: q));
      }
    }
    return out;
  }

  String get _plainText => _spans(20).map((s) => (s as TextSpan).text ?? '').join().replaceAll(RegExp(r'\s+'), ' ').trim();

  @override
  Widget build(BuildContext context) {
    final d = dhikr;
    final hint = Theme.of(context).hintColor;
    final size = app.settings.quranFontSize.clamp(18, 30).toDouble();
    final done = left == 0;
    return Card3D(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Opacity(
              opacity: done ? 0.55 : 1,
              child: Text.rich(TextSpan(children: _spans(size)),
                  style: TextStyle(fontSize: size * 0.85, height: 1.9, color: Theme.of(context).colorScheme.onSurface),
                  textAlign: TextAlign.justify),
            ),
            if (d.english case final en?) EnglishTranslation(en, by: Hisn.english?.by),
            if (d.virtue.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(d.virtue, style: TextStyle(fontSize: 13, color: AppColors.emerald)),
            ],
            const SizedBox(height: 8),
            Text(d.source, style: TextStyle(fontSize: 11.5, color: hint)),
            Row(children: [
              if (d.number != null) Text(tr.dhikrN(Arabic.digits(d.number!)), style: TextStyle(fontSize: 11.5, color: hint)),
              const Spacer(),
              IconButton(
                tooltip: tr.copy,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.copy_rounded, size: 18, color: hint),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: '$_plainText\n\n${d.source}${d.english == null ? '' : '\n\n${d.english}'}'));
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr.dhikrCopied)));
                },
              ),
              IconButton(
                tooltip: tr.shareAsImage,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.share_outlined, size: 19, color: hint),
                onPressed: () => shareAsImage(context, text: _plainText, ref: d.source, title: d.chapter.title),
              ),
              Text(d.count > 1 ? tr.repeatCount(Arabic.digits(d.count)) : tr.repeatOnce, style: TextStyle(fontSize: 12, color: hint)),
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
                    : Text(Arabic.digits(left), textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.gold)),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// «أذكار بعد الصلاة»: the chapter «الأذكار بعد السلام من الصلاة» of Hisn al-Muslim, for the prayer picked above (the
/// prayer just prayed, by default). Two adhkar of the chapter name their prayers in Hisn al-Muslim's own words:
/// no. 72 «عَشْرَ مَرّاتٍ بَعْدَ صَلاةِ الْمَغْرِبِ وَالصُّبْحِ» and no. 73 «بَعْدَ السّلامِ مِنْ صَلاَةِ الفَجْرِ»; the others are
/// for every prayer.
class AfterPrayerAdhkarPage extends StatefulWidget {
  const AfterPrayerAdhkarPage({super.key});

  /// The chapter's number in hisn.json.
  static const chapter = 25;

  /// Adhkar of the chapter said after some prayers only (Hisn numbers → prayers).
  static const onlyAfter = <int, Set<Prayer>>{
    72: {Prayer.fajr, Prayer.maghrib},
    73: {Prayer.fajr},
  };

  static const prayers = [Prayer.fajr, Prayer.dhuhr, Prayer.asr, Prayer.maghrib, Prayer.isha];

  /// The adhkar to say after [p], in the book's order, each said on its own (see [split]).
  static List<HisnDhikr> itemsFor(HisnChapter c, Prayer p) =>
      [for (final d in c.items) if (onlyAfter[d.number]?.contains(p) ?? true) ...split(d)];

  /// Hisn al-Muslim writes some adhkar of this chapter together with their counts inside the text: «أستغفر الله
  /// (ثلاثاً) اللهم أنت السلام…», «لا إله إلا الله… قدير [ثلاثاً]، اللهم لا مانع…», «سبحان الله، والحمد لله، والله أكبر
  /// (ثلاثاً وثلاثين) لا إله إلا الله…», and the three surahs in one item. Each is cut out of the book's own text at
  /// those markers (no word is added or changed) and counted on its own; the first keeps the dhikr's number, the
  /// last its virtue.
  static List<HisnDhikr> split(HisnDhikr d) {
    HisnDhikr piece(String text, int count, {bool first = false, bool last = false, List<HisnPart> parts = const []}) =>
        HisnDhikr(d.chapter, first ? d.number : null, text.trim(), count, last ? d.virtue : '', d.takhrij, d.grade, parts,
            first ? d.refs : const []);
    (String, String)? cut(String marker) {
      final i = d.text.indexOf(marker);
      if (i < 0) return null;
      return (d.text.substring(0, i), d.text.substring(i + marker.length).replaceFirst(RegExp(r'^[\s،,]+'), ''));
    }

    switch (d.number) {
      case 66:
        if (cut('(ثَلاَثَاً)') case (final a, final b)) return [piece(a, 3, first: true), piece(b, 1, last: true)];
      case 67:
        if (cut('[ثلاثاً]') case (final a, final b)) return [piece(a, 3, first: true), piece(b, 1, last: true)];
      case 69:
        if (cut('(ثلاثاً وثلاثين)') case (final a, final b)) {
          final three = a.split('،').map((x) => x.trim()).where((x) => x.isNotEmpty).toList();
          if (three.length == 3) {
            return [
              piece(three[0], 33, first: true),
              piece(three[1], 33),
              piece(three[2], 33),
              piece(b, 1, last: true),
            ];
          }
        }
      case 70:
        // «بسم الله الرحمن الرحيم» + a surah, three times; the closing «بعد كل صلاة» is the chapter's subject.
        final surahs = [for (var i = 0; i < d.parts.length; i++) if (d.parts[i].quran != null) i];
        if (surahs.length == 3) {
          return [
            for (final (k, i) in surahs.indexed)
              piece(d.parts.sublist(i > 0 && d.parts[i - 1].quran == null ? i - 1 : i, i + 1).map((p) => p.text).join(), 1,
                  first: k == 0,
                  last: k == 2,
                  parts: [
                    if (i > 0 && d.parts[i - 1].quran == null)
                      HisnPart(d.parts[i - 1].text.replaceFirst(RegExp(r'^[\s،,]+'), ''), null, false),
                    d.parts[i],
                  ]),
          ];
        }
    }
    return [d];
  }

  @override
  State<AfterPrayerAdhkarPage> createState() => _AfterPrayerAdhkarPageState();
}

class _AfterPrayerAdhkarPageState extends State<AfterPrayerAdhkarPage> {
  late Prayer _prayer = _lastPrayer();
  final _left = <(Prayer, HisnDhikr), int>{};
  late final Future<void> _loading = Hisn.load();

  /// The latest prayer whose time has come today (before Fajr: the Isha of the night).
  static Prayer _lastPrayer() {
    try {
      final t = app.day(app.today);
      final now = DateTime.now().toUtc();
      var last = Prayer.isha;
      for (final p in AfterPrayerAdhkarPage.prayers) {
        if (!now.isBefore(t[p])) last = p;
      }
      return last;
    } catch (_) {
      return Prayer.fajr;
    }
  }

  void _tap(HisnDhikr d) {
    final k = (_prayer, d);
    final n = _left[k] ?? d.count;
    if (n == 0) return;
    setState(() => _left[k] = n - 1);
    HapticFeedback.selectionClick();
    if (n - 1 == 0) HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(tr.afterPrayerTitle),
          actions: [
            IconButton(
              tooltip: tr.startOver,
              icon: const Icon(Icons.restart_alt),
              onPressed: () => setState(() => _left.removeWhere((k, _) => k.$1 == _prayer)),
            ),
          ],
        ),
        body: FutureBuilder<void>(
          future: _loading,
          builder: (context, snap) {
            final c = Hisn.chapters.where((c) => c.number == AfterPrayerAdhkarPage.chapter).firstOrNull;
            if (c == null) return const Center(child: CircularProgressIndicator());
            final items = AfterPrayerAdhkarPage.itemsFor(c, _prayer);
            final hint = Theme.of(context).hintColor;
            final finished = items.where((d) => (_left[(_prayer, d)] ?? d.count) == 0).length;
            return ArabicContent(
              note: true,
              translated: items.any((d) => d.english != null),
              child: ListView(padding: const EdgeInsets.only(top: 6, bottom: 16), children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                  child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 6, children: [
                    for (final p in AfterPrayerAdhkarPage.prayers)
                      ChoiceChip(
                        label: Text(p.label),
                        selected: _prayer == p,
                        onSelected: (_) => setState(() => _prayer = p),
                      ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
                  child: Text(tr.afterPrayerProgress(Arabic.digits(finished), _prayer.label, Arabic.digits(items.length)) /* (done, prayer, total) */,
                      textAlign: TextAlign.center, style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                ),
                for (final d in items) _HisnCard(dhikr: d, left: _left[(_prayer, d)] ?? d.count, onTap: () => _tap(d)),
                if (finished == items.length)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(tr.afterPrayerDone(_prayer.label),
                        textAlign: TextAlign.center, style: TextStyle(fontSize: 17, color: AppColors.emerald, fontWeight: FontWeight.w700)),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(tr.fromBookTap(Hisn.bookSource), textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: hint)),
                ),
              ]),
            );
          },
        ),
      );
}
