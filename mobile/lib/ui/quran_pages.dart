import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../core/settings.dart';
import '../data/qiraat.dart';
import '../data/repository.dart';
import '../data/translation.dart';
import '../main.dart';
import 'ayah_sheet.dart';
import 'downloads_page.dart';
import 'hifz_page.dart';
import 'khatma_page.dart';
import 'mushaf_page.dart';
import 'qiraat_page.dart';
import 'tajweed_legend.dart';
import 'theme.dart';
import '../l10n/l10n.dart';

TextStyle quranStyle(BuildContext context, double size) => TextStyle(
    fontFamily: 'AmiriQuran', fontSize: size, height: 2.1, color: Theme.of(context).colorScheme.onSurface);

class QuranIndexPage extends StatefulWidget {
  const QuranIndexPage({super.key});
  @override
  State<QuranIndexPage> createState() => _QuranIndexPageState();
}

class _QuranIndexPageState extends State<QuranIndexPage> {
  String _filter = '';
  bool _juz = false;

  @override
  Widget build(BuildContext context) {
    final idx = app.mushaf;
    final surahs = app.repo.surahs.where((s) {
      if (_filter.isEmpty) return true;
      final q = Arabic.normalize(_filter);
      return Arabic.normalize(s.name).contains(q) || s.nameEn.toLowerCase().contains(q) || '${s.number}' == _filter.trim();
    }).toList();
    Widget pageTag(int page) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(10)),
          child: Text(tr.pageShort(Arabic.digits(page)), style: TextStyle(color: AppColors.gold, fontSize: 12.5, fontWeight: FontWeight.w600)),
        );
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final last = app.settings.lastRead;
        final page = app.settings.mushafPage;
        return Scaffold(
          appBar: AppBar(
            title: Text(tr.quranTitle),
            actions: [
              IconButton(tooltip: tr.searchAyat, icon: const Icon(Icons.search),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuranSearchPage()))),
              if (app.downloads.supported)
                IconButton(tooltip: tr.offlineListen, icon: const Icon(Icons.download_for_offline_outlined),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DownloadsPage()))),
              IconButton(tooltip: tr.bookmarks, icon: const Icon(Icons.bookmarks_outlined),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarksPage()))),
            ],
          ),
          body: ListView(children: [
            Container(
              margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              decoration: hero3D(radius: 20),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                leading: const Icon(Icons.menu_book, color: Colors.white, size: 32),
                title: Text(tr.mushafTitle, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16.5)),
                subtitle: Text(tr.mushafContinue(Arabic.digits(page), app.repo.surahs[idx.surahOf(page) - 1].label),
                    style: TextStyle(color: AppColors.heroText)),
                trailing: ChevronIcon(Icons.chevron_left, color: Colors.white),
                onTap: () => openMushaf(context, page),
              ),
            ),
            Card3D(
              child: ListTile(
                leading: const Tile3D(size: 40, child: Text('📚', style: TextStyle(fontSize: 19))),
                title: Text(tr.qiraatTitle, style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(tr.qiraatCardSub(Qiraat.riwayah(app.settings.riwayah).name)),
                trailing: ChevronIcon(Icons.chevron_left),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QiraatReaderPage())),
              ),
            ),
            const TajweedMushafCard(),
            const KhatmaCard(),
            const HifzCard(),
            const ReciterTile(),
            if (last != null)
              Card3D(
                color: AppColors.goldSoft,
                child: ListTile(
                  leading: Icon(Icons.bookmark, color: AppColors.gold),
                  title: Text(tr.readingPosition, style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(tr.readingPositionSub(app.repo.surahs[last.surah - 1].label, Arabic.digits(last.ayah), Arabic.digits(idx.pageOf(last.surah, last.ayah)))),
                  trailing: IconButton(
                    tooltip: tr.removeReadingPosition,
                    icon: const Icon(Icons.close),
                    onPressed: () => app.update((x) => x.lastRead = null, reschedule: false),
                  ),
                  onTap: () => openReader(context, last.surah, last.ayah),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(tr.surahs)),
                  ButtonSegment(value: true, label: Text(tr.juzs)),
                ],
                selected: {_juz},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() => _juz = v.first),
              ),
            ),
            if (!_juz) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  decoration: InputDecoration(hintText: tr.searchSurah, prefixIcon: Icon(Icons.search)),
                  onChanged: (v) => setState(() => _filter = v),
                ),
              ),
              for (final s in surahs)
                ListTile(
                  leading: _NumberBadge(s.number),
                  title: Text(tr.surahName(s.label), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  subtitle: Text(tr.surahInfo(s.meccan ? tr.meccan : tr.medinan, Arabic.digits(s.verses.length))),
                  trailing: pageTag(idx.pageOf(s.number, 1)),
                  onTap: () => openMushaf(context, idx.pageOf(s.number, 1)),
                ),
            ] else
              for (var j = 1; j <= 30; j++)
                ListTile(
                  leading: _NumberBadge(j),
                  title: Text(tr.juzN(Arabic.digits(j)), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  subtitle: Text(tr.juzStarts(app.repo.surahs[idx.juzStart(j).$1 - 1].label, Arabic.digits(idx.juzStart(j).$2))),
                  trailing: pageTag(idx.juzStartPage(j)),
                  onTap: () => openReader(context, idx.juzStart(j).$1, idx.juzStart(j).$2),
                ),
          ]),
        );
      },
    );
  }
}

/// Opens the Mushaf at the page of an ayah and highlights that ayah for a moment.
void openReader(BuildContext context, int surah, int ayah) =>
    openMushaf(context, app.mushaf.pageOf(surah, ayah), highlight: Bookmark(surah, ayah));


/// Starts verse-by-verse recitation, continuing into the next surah when enabled.
void startQuranRecitation(int surah, int ayah) {
  app.narration.stop();
  app.adhan.stop();
  app.recitation.onFinished = (last) {
    if (!app.settings.continueNextSurah || last >= 114) return null;
    app.recitation.play(app.repo, app.settings.reciterId, last + 1, 1);
    return last + 1;
  };
  app.recitation.play(app.repo, app.settings.reciterId, surah, ayah);
}

void showReciterPicker(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: SizedBox(
        height: MediaQuery.of(c).size.height * 0.6,
        child: ListView(children: [
          Padding(padding: EdgeInsets.all(16), child: Text(tr.chooseReciter, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
          if (app.downloads.supported) ...[
            ListTile(
              leading: Icon(Icons.download_for_offline_outlined, color: AppColors.gold),
              title: Text(tr.offlineListenTitle),
              subtitle: Text(tr.offlineListenSub),
              trailing: ChevronIcon(Icons.chevron_left),
              onTap: () {
                Navigator.pop(c);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const DownloadsPage()));
              },
            ),
            const Divider(),
          ],
          const EnglishAudioTile(),
          for (final r in app.repo.reciters)
            ListTile(
              leading: Icon(r.id == app.settings.reciterId ? Icons.radio_button_checked : Icons.radio_button_off, color: AppColors.emerald),
              title: Text(r.name),
              onTap: () {
                final rec = app.recitation;
                final wasActive = rec.active;
                final (s, at) = (rec.surah, rec.ayah);
                app.update((x) => x.reciterId = r.id, reschedule: false);
                Navigator.pop(c);
                if (wasActive && s > 0) startQuranRecitation(s, at > 0 ? at : 1);
              },
            ),
        ]),
      ),
    ),
  );
}


class _NumberBadge extends StatelessWidget {
  final int n;
  const _NumberBadge(this.n);
  @override
  Widget build(BuildContext context) => Tile3D(
        size: 40,
        child: Text(Arabic.digits(n), style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.gold)),
      );
}

class QuranSearchPage extends StatefulWidget {
  const QuranSearchPage({super.key});
  @override
  State<QuranSearchPage> createState() => _QuranSearchPageState();
}

class _QuranSearchPageState extends State<QuranSearchPage> {
  List<SearchHit> _hits = [];
  String _q = '';

  @override
  void initState() {
    super.initState();
    if (Lang.isEn) QuranTranslation.load().ignore(); // English words also search the English meanings
  }

  /// Arabic text searches the Quran; in the English interface, English words search the English meanings (in
  /// Mushaf order, every word).
  List<SearchHit> _search(String v) {
    final en = QuranTranslation.loaded;
    if (Lang.isEn && en != null && RegExp('[a-zA-Z]').hasMatch(v) && !RegExp('[\u0600-\u06FF]').hasMatch(v)) {
      if (v.trim().length < 2) return [];
      return [for (final h in en.search(v).full.take(200)) SearchHit(app.repo.surahs[h.$2 - 1], h.$3)];
    }
    return app.repo.searchQuran(v);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr.quranSearch)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            autofocus: true,
            decoration: InputDecoration(hintText: tr.quranSearchHint, prefixIcon: Icon(Icons.search)),
            onChanged: (v) => setState(() {
              _q = v;
              _hits = _search(v);
            }),
          ),
        ),
        if (_q.trim().length >= 2)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(alignment: AlignmentDirectional.centerStart,
                  child: Text(_hits.length >= 200 ? tr.moreThan200 : tr.resultsCount(Arabic.digits(_hits.length))))),
        Expanded(
          child: ListView.separated(
            itemCount: _hits.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (c, i) {
              final h = _hits[i];
              return ListTile(
                title: Text(h.text, textDirection: TextDirection.rtl, style: quranStyle(context, 20).copyWith(height: 1.8)),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  AyahTranslation(surah: h.surah.number, ayah: h.ayah, fontSize: 13.5, padding: const EdgeInsets.only(bottom: 4)),
                  Text(tr.surahAyah(h.surah.label, Arabic.digits(h.ayah)), style: TextStyle(color: AppColors.gold)),
                ]),
                onTap: () => openReader(context, h.surah.number, h.ayah),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class BookmarksPage extends StatelessWidget {
  const BookmarksPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final list = app.settings.bookmarks;
          return Scaffold(
            appBar: AppBar(title: Text(tr.bookmarks)),
            body: list.isEmpty
                ? Center(child: Padding(padding: EdgeInsets.all(24),
                    child: Text(tr.noBookmarks, textAlign: TextAlign.center)))
                : ListView(children: [
                    for (final b in list)
                      ListTile(
                        title: Text(app.repo.surahs[b.surah - 1].verses[b.ayah - 1],
                            maxLines: 2, overflow: TextOverflow.ellipsis, textDirection: TextDirection.rtl, style: quranStyle(context, 19).copyWith(height: 1.8)),
                        subtitle: Text(tr.surahAyah(app.repo.surahs[b.surah - 1].label, Arabic.digits(b.ayah))),
                        trailing: IconButton(icon: const Icon(Icons.delete_outline),
                            onPressed: () => app.update((x) => x.bookmarks.remove(b), reschedule: false)),
                        onTap: () => openReader(context, b.surah, b.ayah),
                      ),
                  ]),
          );
        },
      );
}


/// "القارئ" row: the current reciter, tap to choose another (Quran tab and Settings).
class ReciterTile extends StatelessWidget {
  final EdgeInsetsGeometry? margin;
  const ReciterTile({super.key, this.margin});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Card3D(
        margin: margin ?? const EdgeInsets.fromLTRB(14, 6, 14, 6),
        child: ListTile(
          leading: const Tile3D(size: 40, child: Text('🎙️', style: TextStyle(fontSize: 19))),
          title: Text(tr.reciter, style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(app.repo.reciter(app.settings.reciterId).name),
          trailing: ChevronIcon(Icons.chevron_left),
          onTap: () => showReciterPicker(context),
        ),
      ),
    );
  }
}

/// «تلاوة الترجمة الإنجليزية»: the English meaning of each ayah (Saheeh International read by Ibrahim Walk) after the
/// Arabic, or alone (Settings › التلاوة and the reciter picker).
class EnglishAudioTile extends StatelessWidget {
  final EdgeInsetsGeometry? margin;
  const EnglishAudioTile({super.key, this.margin});

  static void _set(String mode) {
    final rec = app.recitation;
    final wasActive = rec.active;
    final (s, at) = (rec.surah, rec.ayah);
    app.update((x) => x.enAudio = mode, reschedule: false);
    if (wasActive && s > 0) startQuranRecitation(s, at > 0 ? at : 1);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Card3D(
        margin: margin ?? const EdgeInsets.fromLTRB(14, 6, 14, 6),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              const Tile3D(size: 40, child: Text('🎧', style: TextStyle(fontSize: 19))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr.enAudioTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(tr.enAudioSub, style: const TextStyle(fontSize: 12)),
                ]),
              ),
            ]),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'off', label: Text(tr.enAudioOff)),
                ButtonSegment(value: 'after', label: Text(tr.enAudioAfter)),
                ButtonSegment(value: 'only', label: Text(tr.enAudioOnly)),
              ],
              selected: {app.settings.enAudio},
              showSelectedIcon: false,
              onSelectionChanged: (v) => _set(v.first),
            ),
            const SizedBox(height: 6),
            Text(tr.enAudioSource, style: TextStyle(fontSize: 11.5, color: AppColors.gold)),
          ]),
        ),
      ),
    );
  }
}
