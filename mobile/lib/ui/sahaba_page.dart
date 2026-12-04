import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/arabic.dart';
import '../data/sahaba.dart';
import '../l10n/l10n.dart';
import 'theme.dart';

/// «سير الصحابة»: the companions (313 entries of «سير أعلام النبلاء»), searchable, each opening on the start of
/// his or her biography as al-Dhahabi wrote it, with a link to the full entry.
class SahabaPage extends StatefulWidget {
  const SahabaPage({super.key, this.openId});
  /// Opens this companion's biography (from «سبيل»).
  final String? openId;
  @override
  State<SahabaPage> createState() => _SahabaPageState();
}

class _SahabaPageState extends State<SahabaPage> {
  String _q = '';
  int _group = 0; // 0 all, 1 senior, 2 young

  static String _norm(String s) => Arabic.normalize(s);

  @override
  void initState() {
    super.initState();
    if (widget.openId != null) {
      SahabaData.load().then((d) {
        final s = d.list.where((e) => e.id == widget.openId).firstOrNull;
        if (s != null && mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => SahabiPage(s: s, data: d)));
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr.sahabaTitle)),
        body: FutureBuilder<SahabaData>(
          future: SahabaData.load(),
          builder: (context, snap) {
            final d = snap.data;
            if (d == null) return const Center(child: CircularProgressIndicator());
            final q = _norm(_q.trim());
            final list = [
              for (final s in d.list)
                if ((_group == 0 || (_group == 2) == s.young) &&
                    (q.isEmpty || _norm(s.name).contains(q) || _norm(s.head).contains(q) || _norm(s.bio.join(' ')).contains(q)))
                  s,
            ];
            return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
              Container(
                margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                padding: const EdgeInsets.all(16),
                decoration: hero3D(radius: 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr.sahabaHeroTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
                  const SizedBox(height: 6),
                  Text(tr.sahabaHeroSub(Arabic.digits(d.list.length)), style: TextStyle(color: AppColors.heroText, fontSize: 13.5, height: 1.5)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  decoration: InputDecoration(hintText: tr.sahabaSearch, prefixIcon: const Icon(Icons.search)),
                  onChanged: (v) => setState(() => _q = v),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment(value: 0, label: Text(tr.all)),
                    ButtonSegment(value: 1, label: Text(tr.sahabaSenior)),
                    ButtonSegment(value: 2, label: Text(tr.sahabaYoung)),
                  ],
                  selected: {_group},
                  showSelectedIcon: false,
                  onSelectionChanged: (v) => setState(() => _group = v.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
                child: Text(tr.sahabaCount(Arabic.digits(list.length)), style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor)),
              ),
              for (final s in list)
                ListTile(
                  leading: Tile3D(size: 40, child: Text(s.name.characters.first, style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.gold, fontSize: 18))),
                  title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: ArabicContent(child: Text(s.bio.first, maxLines: 2, overflow: TextOverflow.ellipsis)),
                  trailing: ChevronIcon(Icons.chevron_left),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SahabiPage(s: s, data: d))),
                ),
            ]);
          },
        ),
      );
}

/// One companion's biography.
class SahabiPage extends StatelessWidget {
  const SahabiPage({super.key, required this.s, required this.data});
  final Sahabi s;
  final SahabaData data;
  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    return Scaffold(
      appBar: AppBar(title: Text(s.name)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 28), children: [
        Card3D(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ArabicContent(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.name,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.gold)),
                if (s.head != s.name) Padding(padding: const EdgeInsets.only(top: 4), child: Text(s.head, style: TextStyle(color: hint))),
                const SizedBox(height: 12),
                for (final p in s.bio)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(p, style: const TextStyle(fontSize: 16.5, height: 1.85)),
                  ),
                if (s.more) Text('…', style: TextStyle(color: hint, fontSize: 18)),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card3D(
          color: AppColors.goldSoft,
          child: ListTile(
            leading: Icon(Icons.menu_book_outlined, color: AppColors.gold),
            title: Text(tr.sahabaReadFull, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text('${data.source} — إسلام ويب'),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: () => launchUrl(Uri.parse(s.url), mode: LaunchMode.externalApplication),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
          child: ArabicContent(child: Text(data.note, style: TextStyle(fontSize: 12, color: hint, height: 1.6))),
        ),
      ]),
    );
  }
}
