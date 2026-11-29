import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:url_launcher/url_launcher.dart';

import '../core/arabic.dart';
import '../data/scholars.dart';
import '../l10n/l10n.dart';
import 'theme.dart';

void _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// The direction of a text from its first strong letter (video titles may be Arabic or English).
TextDirection _dirOf(String s) =>
    RegExp(r'^[^A-Za-z؀-ۿ]*[؀-ۿ]').hasMatch(s) ? TextDirection.rtl : TextDirection.ltr;

/// علماء ودعاة: cards with each scholar's name, title and short bio; a card opens [ScholarPage].
class ScholarsPage extends StatelessWidget {
  const ScholarsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr.scholarsTitle)),
      body: FutureBuilder<ScholarsData>(
        future: ScholarsData.load(),
        builder: (context, snap) {
          final d = snap.data;
          if (d == null) return const Center(child: CircularProgressIndicator());
          return ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                decoration: hero3D(radius: 22),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Tile3D(size: 48, gold: true, child: Icon(Icons.record_voice_over_rounded, color: AppColors.current.bg, size: 26)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tr.scholarsTitle,
                            style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w700)),
                        Text(tr.scholarsCount(Arabic.digits(d.list.length)),
                            style: TextStyle(color: AppColors.goldLight, fontSize: 13)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Text(d.about.l, style: TextStyle(color: AppColors.heroText, fontSize: 13.5, height: 1.8)),
                ]),
              ),
              for (final s in d.list) _ScholarCard(s),
            ],
          );
        },
      ),
    );
  }
}

class _ScholarCard extends StatelessWidget {
  final Scholar s;
  const _ScholarCard(this.s);

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    return Card3D(
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ScholarPage(scholar: s))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Tile3D(size: 40, child: Text(s.name.l.replaceAll(RegExp(r'^(د\.|الشيخ|Dr\.|Sheikh)\s*'), '').characters.first,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.gold))),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.name.l, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(s.title.l, style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700, fontSize: 12.5)),
                ]),
              ),
              if (s.officialChannel != null)
                Tooltip(message: tr.scholarHasChannel, child: Icon(Icons.smart_display_outlined, color: AppColors.emerald, size: 22)),
              ChevronIcon(Icons.chevron_left, color: hint),
            ]),
            const SizedBox(height: 8),
            Text(Arabic.digits(s.bio.l), maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13.5, height: 1.75)),
          ]),
        ),
      ),
    );
  }
}

/// One scholar: the bio with its source, buttons to the official channel/website, and «أحدث المقاطع» from the
/// official channel's public YouTube feed (cached for offline use).
class ScholarPage extends StatefulWidget {
  final Scholar scholar;
  const ScholarPage({super.key, required this.scholar});

  @override
  State<ScholarPage> createState() => _ScholarPageState();
}

class _ScholarPageState extends State<ScholarPage> {
  FeedResult? _feed;
  bool _loading = false, _failed = false;

  Scholar get s => widget.scholar;

  @override
  void initState() {
    super.initState();
    final c = s.officialChannel;
    if (c != null) {
      ScholarFeeds.cached(c.channelId).then((r) {
        if (mounted && r != null && _feed == null) setState(() => _feed = FeedResult(r.videos, r.fetched, stale: true));
      });
      _load();
    }
  }

  Future<void> _load() async {
    final c = s.officialChannel;
    if (c == null) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final r = await ScholarFeeds.load(c);
      if (mounted) setState(() => _feed = r);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    final c = s.officialChannel;
    return Scaffold(
      appBar: AppBar(title: Text(s.name.l)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: const EdgeInsets.only(bottom: 28), children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            decoration: hero3D(radius: 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(s.name.l, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
              Text(s.title.l, style: TextStyle(color: AppColors.goldLight, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Text(Arabic.digits(s.bio.l), style: TextStyle(color: AppColors.heroText, fontSize: 14.5, height: 1.85)),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _open(s.bioSource.url),
                child: Row(children: [
                  Icon(Icons.link_rounded, size: 15, color: AppColors.goldLight),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(tr.scholarBioSource(s.bioSource.label),
                        style: TextStyle(color: AppColors.goldLight, fontSize: 12, decoration: TextDecoration.underline,
                            decorationColor: AppColors.goldLight)),
                  ),
                ]),
              ),
            ]),
          ),
          if (c != null || s.officialLinks.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                if (c != null)
                  FilledButton.icon(
                    onPressed: () => _open(c.url),
                    icon: const Icon(Icons.smart_display_rounded),
                    label: Text(tr.scholarOfficialChannel),
                  ),
                for (final l in s.officialLinks)
                  OutlinedButton.icon(
                    onPressed: () => _open(l.url),
                    icon: Icon(l.kind == 'website' ? Icons.language_rounded : Icons.open_in_new_rounded),
                    label: Text(l.label),
                  ),
              ]),
            ),
          if (s.officialPlaylists.isNotEmpty) ...[
            _Header(tr.scholarPlaylists),
            for (final p in s.officialPlaylists)
              Card3D(
                child: ListTile(
                  leading: Icon(Icons.playlist_play_rounded, color: AppColors.gold),
                  title: Text(p.label),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _open(p.url),
                ),
              ),
          ],
          if (s.references.isNotEmpty) ...[
            _Header(tr.scholarReferences, sub: tr.scholarReferencesSub),
            for (final r in s.references)
              Card3D(
                child: ListTile(
                  leading: Icon(
                      r.kind == 'book' ? Icons.menu_book_rounded : r.kind == 'search' ? Icons.search_rounded : Icons.open_in_new_rounded,
                      color: AppColors.gold),
                  title: Text(r.label),
                  subtitle: r.note.isEmpty ? null : Text(r.note, style: const TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () => _open(r.url),
                ),
              ),
          ],
          _Header(tr.scholarLatestVideos, sub: c == null ? null : tr.scholarLatestFrom),
          if (c == null)
            _Note(tr.scholarNoChannel)
          else ...[
            if (_loading && (_feed?.videos.isEmpty ?? true))
              const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
            if (_failed && _feed == null) _Error(onRetry: _load),
            if (_feed case final f? when f.stale && !_loading)
              _Note(f.fetched == null
                  ? tr.scholarVideosError
                  : tr.scholarVideosCached(Arabic.digits(DateFormat('d MMM y – HH:mm', Lang.code).format(f.fetched!))),
                  action: TextButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: Text(tr.retry))),
            if (_feed case final f? when f.videos.isEmpty && !f.stale) _Note(tr.scholarNoVideos),
            for (final v in _feed?.videos ?? const <FeedVideo>[]) _VideoTile(v),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text(tr.scholarsCopyright, style: TextStyle(fontSize: 11.5, color: hint, height: 1.6)),
          ),
        ]),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  final String? sub;
  const _Header(this.text, {this.sub});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(text, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.gold)),
          if (sub != null) Text(sub!, style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
        ]),
      );
}

class _Note extends StatelessWidget {
  final String text;
  final Widget? action;
  const _Note(this.text, {this.action});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
        child: Row(children: [
          Icon(Icons.info_outline, size: 18, color: Theme.of(context).hintColor),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 13, color: Theme.of(context).hintColor, height: 1.6))),
          ?action,
        ]),
      );
}

class _Error extends StatelessWidget {
  final VoidCallback onRetry;
  const _Error({required this.onRetry});
  @override
  Widget build(BuildContext context) => Card3D(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Icon(Icons.wifi_off_rounded, size: 34, color: Theme.of(context).hintColor),
            const SizedBox(height: 8),
            Text(tr.scholarVideosError, textAlign: TextAlign.center, style: const TextStyle(height: 1.6)),
            const SizedBox(height: 10),
            FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: Text(tr.retry)),
          ]),
        ),
      );
}

class _VideoTile extends StatelessWidget {
  final FeedVideo v;
  const _VideoTile(this.v);
  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    return Card3D(
      child: InkWell(
        onTap: () => _open(v.url),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 120,
                height: 68,
                child: v.thumbnail.isEmpty
                    ? ColoredBox(color: hint.withValues(alpha: 0.15), child: Icon(Icons.smart_display_outlined, color: hint))
                    : Image.network(v.thumbnail, fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            ColoredBox(color: hint.withValues(alpha: 0.15), child: Icon(Icons.smart_display_outlined, color: hint))),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(v.title, maxLines: 3, overflow: TextOverflow.ellipsis, textDirection: _dirOf(v.title),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, height: 1.5)),
                if (v.published != null)
                  Text(Arabic.digits(DateFormat('d MMMM y', Lang.code).format(v.published!.toLocal())),
                      style: TextStyle(fontSize: 12, color: hint)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
