import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/anbiya_nasab.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import 'nasab_page.dart';
import 'prophets_page.dart';
import 'theme.dart';

/// «أنساب الأنبياء»: the prophets in one tree, from Adam: each lineage as Ibn Kathir quotes it in al-Bidaya wa
/// al-Nihaya (with its «ويقال» and «وقيل»), and the ayat that state the relation. Tap a prophet for the quote.
class AnbiyaNasabPage extends StatefulWidget {
  const AnbiyaNasabPage({super.key, this.openId});
  /// Opens this prophet's lineage once the tree is shown (from «سبيل»).
  final String? openId;
  @override
  State<AnbiyaNasabPage> createState() => _AnbiyaNasabPageState();
}

class _AnbiyaNasabPageState extends State<AnbiyaNasabPage> {
  bool _opened = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr.anbiyaNasabTitle)),
        body: FutureBuilder<AnbiyaNasab>(
          future: AnbiyaNasab.load(),
          builder: (context, snap) {
            final d = snap.data;
            if (d == null) return const Center(child: CircularProgressIndicator());
            if (widget.openId != null && !_opened) {
              _opened = true;
              final p = d.prophets.where((e) => e.id == widget.openId).firstOrNull;
              if (p != null) WidgetsBinding.instance.addPostFrameCallback((_) => showProphetNasab(context, p));
            }
            final hint = Theme.of(context).hintColor;
            final roots = d.childrenOf(null);
            return ListView(padding: const EdgeInsets.fromLTRB(12, 10, 12, 28), children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: hero3D(radius: 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr.anbiyaNasabHero, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
                  const SizedBox(height: 6),
                  Text(tr.anbiyaNasabHeroSub, style: TextStyle(color: AppColors.heroText, fontSize: 13.5, height: 1.5)),
                ]),
              ),
              const SizedBox(height: 12),
              for (final r in roots.where((r) => d.childrenOf(r.id).isNotEmpty)) _Branch(d: d, p: r, depth: 0),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(tr.anbiyaUnlinked, style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.gold)),
              ),
              for (final r in roots.where((r) => d.childrenOf(r.id).isEmpty)) _Node(p: r),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(tr.anbiyaNasabNote, style: TextStyle(fontSize: 12, color: hint, height: 1.6)),
              ),
            ]);
          },
        ),
      );
}

/// A prophet and, under him, the prophets whose lineage goes back to him, joined by a line.
class _Branch extends StatelessWidget {
  const _Branch({required this.d, required this.p, required this.depth});
  final AnbiyaNasab d;
  final ProphetNasab p;
  final int depth;
  @override
  Widget build(BuildContext context) {
    final kids = d.childrenOf(p.id);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Node(p: p),
      if (kids.isNotEmpty)
        Container(
          margin: const EdgeInsetsDirectional.only(start: 12),
          padding: const EdgeInsetsDirectional.only(start: 6),
          decoration: BoxDecoration(
            border: BorderDirectional(start: BorderSide(color: AppColors.gold.withValues(alpha: 0.55), width: 2)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final k in kids) _Branch(d: d, p: k, depth: depth + 1),
          ]),
        ),
    ]);
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.p});
  final ProphetNasab p;
  @override
  Widget build(BuildContext context) => Card3D(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          dense: true,
          leading: Tile3D(size: 34, child: Text(p.name.characters.first, style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.gold))),
          title: Text(p.id == 'muhammad' ? p.name : '${p.name} عليه السلام', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
          subtitle: p.lineage == null && p.quran.isEmpty
              ? null
              : ArabicContent(child: Text(p.lineage ?? p.quran.first.text, maxLines: 1, overflow: TextOverflow.ellipsis)),
          trailing: ChevronIcon(Icons.chevron_left),
          onTap: () => showProphetNasab(context, p),
        ),
      );
}

/// The quotes of one prophet's lineage, with its sources, his story and (for the Prophet ﷺ) النسب الشريف.
void showProphetNasab(BuildContext context, ProphetNasab p) {
  final story = app.repo.prophets.where((x) => x.id == p.id).firstOrNull;
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(c).size.height * 0.85),
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(18, 0, 18, 18), children: [
          Text(p.id == 'muhammad' ? p.name : '${p.name} عليه السلام',
              style: Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: AppColors.gold)),
          const SizedBox(height: 10),
          if (p.lineage != null) ...[
            ArabicContent(child: Text('«${p.lineage}»', style: const TextStyle(fontSize: 16.5, height: 1.85))),
            if (p.sourceLabel != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(p.sourceLabel!, style: const TextStyle(fontSize: 12.5)),
                  onPressed: () => launchUrl(Uri.parse(p.sourceUrl!), mode: LaunchMode.externalApplication),
                ),
              ),
          ],
          for (final q in p.quran) ...[
            const SizedBox(height: 6),
            ArabicContent(
              child: Text('﴿${q.text}﴾ [${q.ref}]', style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 18, height: 2)),
            ),
          ],
          const SizedBox(height: 12),
          if (p.id == 'muhammad')
            FilledButton.icon(
              icon: const Text('🌳'),
              label: Text(tr.nasabTitle),
              onPressed: () {
                Navigator.pop(c);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const NasabPage()));
              },
            )
          else if (story != null)
            FilledButton.icon(
              icon: const Text('🐪'),
              label: Text(tr.anbiyaStory),
              onPressed: () {
                Navigator.pop(c);
                Navigator.push(context, MaterialPageRoute(builder: (_) => ProphetPage(prophet: story)));
              },
            ),
        ]),
      ),
    ),
  );
}
