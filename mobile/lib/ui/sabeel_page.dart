import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/arabic.dart';
import '../core/settings.dart';
import '../data/sabeel.dart';
import '../data/sabeel_library.dart';
import '../main.dart';
import 'ayah_sheet.dart';
import 'hadith_page.dart';
import 'mushaf_page.dart';
import 'share_card.dart';
import 'theme.dart';
import '../l10n/l10n.dart';

/// «سبيل»: ask about an ayah's tafsir, a hadith or anything in the app; answers quote the Quran, التفسير الميسر,
/// the two Sahih collections and the app's own sections (fiqh, seerah, battles…), offline.
class SabeelPage extends StatefulWidget {
  final String? initial;
  const SabeelPage({super.key, this.initial});
  @override
  State<SabeelPage> createState() => _SabeelPageState();
}

class _SabeelPageState extends State<SabeelPage> {
  /// Example questions (English: how-to questions first, then Arabic content searches).
  static List<String> get examples => [
        tr.sabeelEx1, tr.sabeelEx2, tr.sabeelEx3, tr.sabeelEx4, tr.sabeelEx5,
        tr.sabeelEx6, tr.sabeelEx7, tr.sabeelEx8, tr.sabeelEx9, tr.sabeelEx10,
        // English interface: a topic searched in the English meanings of the Quran.
        if (Lang.isEn) tr.sabeelEx11,
      ];
  late final _ctrl = TextEditingController(text: widget.initial ?? '');
  late final Future<Sabeel> _engine = Sabeel.load(app.repo);
  SabeelAnswer? _answer;
  bool _busy = false, _allLibrary = false;

  @override
  void initState() {
    super.initState();
    if ((widget.initial ?? '').isNotEmpty) _ask(widget.initial!);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _ask(String q) async {
    _ctrl.text = q;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final e = await _engine;
    await Future<void>.delayed(const Duration(milliseconds: 16));
    final a = e.ask(q);
    if (mounted) setState(() { _answer = a; _busy = false; _allLibrary = false; });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = _answer;
    return Scaffold(
      appBar: AppBar(title: Text(tr.sabeelAppBar)),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            controller: _ctrl,
            textInputAction: TextInputAction.search,
            onSubmitted: (v) => v.trim().isEmpty ? null : _ask(v.trim()),
            decoration: InputDecoration(
              hintText: tr.sabeelHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(icon: const Icon(Icons.send_rounded), onPressed: () => _ctrl.text.trim().isEmpty ? null : _ask(_ctrl.text.trim())),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              isDense: true,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(spacing: 6, runSpacing: 0, children: [
            for (final e in examples) ActionChip(label: Text(e, style: const TextStyle(fontSize: 12.5)), onPressed: () => _ask(e), visualDensity: VisualDensity.compact),
          ]),
        ),
        if (_busy) const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
        if (!_busy && a == null) _intro(theme),
        if (!_busy && a != null) ...[
          if (a.ruling) _note(theme, Icons.gavel_rounded,
              tr.fiqhDisclaimer),
          if (a.isEmpty)
            _note(theme, Icons.search_off_rounded, tr.sabeelNoResult)
          else ...[
            if (a.title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Text(a.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.gold)),
              ),
            if (a.libraryFirst) ..._library(theme, a.library),
            if (a.ayat.isNotEmpty) _section(theme, tr.sabeelAyatHeader),
            for (final x in a.ayat) _AyahCard(x),
            if (a.more) Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(tr.sabeelMoreResults, style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
            ),
            if (a.hadith.isNotEmpty) _section(theme, tr.sabeelHadithHeader),
            for (final h in a.hadith) HadithCard(h),
            if (!a.libraryFirst) ..._library(theme, a.library),
          ],
          _disclaimer(theme),
        ],
      ]),
    );
  }

  List<Widget> _library(ThemeData theme, LibraryResult r) {
    if (r.entries.isEmpty) return const [];
    final show = _allLibrary ? r.entries : r.entries.take(SabeelLibrary.shown).toList();
    return [
      _section(theme, r.entries.first.isHelp ? tr.sabeelHowToHeader : tr.sabeelLibraryHeader),
      for (final e in show) _LibraryCard(e),
      if (show.length < r.entries.length)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextButton.icon(
              icon: const Icon(Icons.expand_more_rounded),
              label: Text(tr.moreCount(Arabic.digits(r.entries.length - show.length))),
              onPressed: () => setState(() => _allLibrary = true),
            ),
          ),
        ),
    ];
  }

  Widget _section(ThemeData theme, String t) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
        child: Text(t, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
      );

  Widget _note(ThemeData theme, IconData icon, String text) => Card3D(
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Icon(icon, color: AppColors.gold),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: const TextStyle(height: 1.6))),
          ]),
        ),
      );

  Widget _intro(ThemeData theme) => Card3D(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr.howToAsk, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.gold)),
            const SizedBox(height: 6),
            Text(
              tr.howToAskBody,
              style: TextStyle(height: 1.8),
            ),
          ]),
        ),
      );

  Widget _disclaimer(ThemeData theme) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Text(
          tr.sabeelDisclaimer,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor, height: 1.6),
        ),
      );
}

class _AyahCard extends StatelessWidget {
  final SabeelAyah a;
  const _AyahCard(this.a);
  @override
  Widget build(BuildContext context) => ArabicContent(child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    return Card3D(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SelectableText('${a.text} ﴿${Arabic.digits(a.ayah)}﴾',
              style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 20, height: 2.1)),
          // English interface only: the meaning in English under the ayah.
          AyahTranslation(surah: a.surah.number, ayah: a.ayah, source: true, selectable: true, fontSize: 14.5,
              padding: const EdgeInsets.only(top: 2)),
          const Divider(height: 14),
          // The user's chosen tafsir (ayah sheet); «سبيل» itself searches التفسير الميسر.
          FutureBuilder<Tafsir>(
            future: Tafsir.load(app.settings.tafsirId),
            builder: (c, snap) {
              // Fall back to التفسير الميسر when the chosen book has nothing on this ayah.
              final text = snap.data?.of(a.surah.number, a.ayah) ?? '';
              final t = text.isEmpty ? null : snap.data;
              return Directionality(
                textDirection: t?.book.en ?? false ? TextDirection.ltr : TextDirection.rtl,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(t?.name ?? tr.tafsirMuyassar,
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.gold)),
                  SelectableText(t == null ? a.tafsir : text, style: const TextStyle(fontSize: 14.5, height: 1.8)),
                ]),
              );
            },
          ),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppColors.emerald.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
              child: Text('${a.surah.name} • ${Arabic.digits(a.ayah)}',
                  style: TextStyle(fontSize: 12, color: AppColors.emerald, fontWeight: FontWeight.w600)),
            ),
            const Spacer(),
            TextButton.icon(
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: Text(tr.inMushaf),
              onPressed: () => openMushaf(context, app.mushaf.pageOf(a.surah.number, a.ayah), highlight: Bookmark(a.surah.number, a.ayah)),
            ),
            IconButton(
              tooltip: tr.shareAsImage,
              icon: const Icon(Icons.share_outlined, size: 20),
              onPressed: () => shareAsImage(context, text: '﴿${a.text}﴾', ref: '${a.surah.name} • ${Arabic.digits(a.ayah)}'),
            ),
            IconButton(
              tooltip: tr.copy,
              icon: const Icon(Icons.copy_rounded, size: 20),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                var t = await Tafsir.load(app.settings.tafsirId).then<Tafsir?>((t) => t, onError: (_) => null);
                if (t != null && t.of(a.surah.number, a.ayah).isEmpty) t = null;
                await Clipboard.setData(ClipboardData(
                    text: '﴿${a.text}﴾ [${a.surah.name}: ${a.ayah}]${await translationForCopy(a.surah.number, a.ayah)}\n\n'
                        '${t?.name ?? 'التفسير الميسر'}: ${t?.of(a.surah.number, a.ayah) ?? a.tafsir}'));
                messenger.showSnackBar(SnackBar(content: Text(tr.ayahTafsirCopied)));
              },
            ),
          ]),
        ]),
      ),
    );
  }
}

/// A help entry: where the page is, its numbered steps and «افتح».
extension on _LibraryCard {
  Widget _help(BuildContext context, Color hint, Color color) => Card3D(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
                child: Text(e.section, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5, height: 1.5)),
            if ((e.where ?? '').isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(children: [
                  Icon(Icons.place_outlined, size: 15, color: hint),
                  const SizedBox(width: 4),
                  Expanded(child: Text(e.where!, style: TextStyle(fontSize: 12.5, color: hint, height: 1.5))),
                ]),
              ),
            const SizedBox(height: 6),
            for (final (i, step) in e.steps.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 22, height: 22, margin: const EdgeInsetsDirectional.only(end: 8, top: 2),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: Text(Arabic.digits(i + 1), style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w700)),
                  ),
                  Expanded(child: Text(step, style: const TextStyle(fontSize: 14, height: 1.7))),
                ]),
              ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: Text(tr.openBtn),
                onPressed: () => e.open(context),
              ),
            ),
          ]),
        ),
      );
}

/// An entry «من محتوى التطبيق»: its section, title and a short quote; a tap opens it in its page.
class _LibraryCard extends StatelessWidget {
  final LibraryEntry e;
  const _LibraryCard(this.e);
  @override
  Widget build(BuildContext context) => e.isHelp ? _build(context) : ArabicContent(child: Builder(builder: _build));

  Widget _build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    final color = e.feature ? AppColors.gold : AppColors.emerald;
    if (e.steps.isNotEmpty) return _help(context, hint, color);
    return Card3D(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => e.open(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
                child: Text(e.section, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
              ),
              const Spacer(),
              Text(e.feature ? tr.openPage : tr.readInSection, style: TextStyle(fontSize: 12, color: hint)),
              ChevronIcon(Icons.chevron_left_rounded, size: 20, color: hint),
            ]),
            const SizedBox(height: 6),
            Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5, height: 1.5)),
            if (e.snippet.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(e.snippet, style: const TextStyle(fontSize: 14, height: 1.7)),
            ],
            if (e.source != null && e.source!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(tr.sourceLabel(e.source ?? ''), maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: hint, height: 1.5)),
            ],
          ]),
        ),
      ),
    );
  }
}
