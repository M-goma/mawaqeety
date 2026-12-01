import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../data/repository.dart' show Reciter;
import '../main.dart';
import '../services/quran_downloads.dart';
import 'theme.dart';
import '../l10n/l10n.dart';

/// Download recitations to listen without internet.
class DownloadsPage extends StatefulWidget {
  const DownloadsPage({super.key});
  @override
  State<DownloadsPage> createState() => _DownloadsPageState();
}

class _DownloadsPageState extends State<DownloadsPage> {
  final _sizes = <String, int>{};

  @override
  void initState() {
    super.initState();
    _refreshSizes();
  }

  Future<void> _refreshSizes() async {
    for (final id in [...app.repo.reciters.map((r) => r.id), Reciter.englishId]) {
      final n = await app.downloads.sizeOnDisk(id);
      if (n > 0) _sizes[id] = n;
      else _sizes.remove(id);
    }
    if (mounted) setState(() {});
  }

  static String _mb(int bytes) => bytes >= 1e9
      ? tr.gigabytes(Arabic.digits((bytes / 1e9).toStringAsFixed(1)))
      : tr.megabytesE(Arabic.digits((bytes / 1e6).round()));

  Future<void> _confirmDelete(String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr.deleteRecitations),
        content: Text(tr.deleteRecitationsWarn(name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr.delete)),
        ],
      ),
    );
    if (ok == true) {
      await app.downloads.delete(id);
      await _refreshSizes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr.offlineListenTitle)),
      body: ListenableBuilder(
        listenable: app.downloads,
        builder: (context, _) {
          final current = app.repo.reciter(app.settings.reciterId);
          bool saved(String id) =>
              app.downloads.readyCount(id) > 0 || app.downloads.job(id) != null || (_sizes[id] ?? 0) > 0;
          final others = app.repo.reciters.where((r) => r.id != current.id && saved(r.id));
          // The English meanings, when they are played (Settings › التلاوة) or were saved.
          final english = app.settings.enAudio != 'off' || saved(Reciter.englishId)
              ? app.repo.reciter(Reciter.englishId)
              : null;
          if (!app.downloads.supported) {
            return Padding(
              padding: EdgeInsets.all(24),
              child: Text(tr.downloadsAppOnly, textAlign: TextAlign.center),
            );
          }
          return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Text(tr.downloadsIntro, style: TextStyle(fontSize: 13)),
            ),
            const _MushafPagesCard(),
            if (app.settings.mushafTajweed || app.tajweedStore.savedCount > 0) const _MushafPagesCard(tajweed: true),
            _ReciterCard(id: current.id, name: current.name, isCurrent: true, size: _sizes[current.id],
                onDelete: () => _confirmDelete(current.id, current.name), onChanged: _refreshSizes),
            if (others.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text(tr.otherRecitations, style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            for (final r in others)
              _ReciterCard(id: r.id, name: r.name, isCurrent: false, size: _sizes[r.id],
                  onDelete: () => _confirmDelete(r.id, r.name), onChanged: _refreshSizes),
            if (english != null) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text(tr.enAudioTitle, style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              _ReciterCard(id: english.id, name: english.name, isCurrent: false, size: _sizes[english.id],
                  onDelete: () => _confirmDelete(english.id, english.name), onChanged: _refreshSizes),
            ],
          ]);
        },
      ),
    );
  }
}

class _ReciterCard extends StatelessWidget {
  final String id, name;
  final bool isCurrent;
  final int? size;
  final VoidCallback onDelete;
  final Future<void> Function() onChanged;
  const _ReciterCard({required this.id, required this.name, required this.isCurrent, required this.size,
      required this.onDelete, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final d = app.downloads;
    final job = d.job(id);
    final ready = d.readyCount(id);
    final err = d.lastError[id];
    return Card3D(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Icon(ready == 114 ? Icons.offline_pin : Icons.record_voice_over_outlined,
                color: ready == 114 ? AppColors.emerald : AppColors.gold),
            const SizedBox(width: 10),
            Expanded(child: Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
            if (isCurrent) Text(tr.currentReciter, style: TextStyle(fontSize: 12, color: AppColors.gold)),
          ]),
          const SizedBox(height: 8),
          Text(
            ready == 114
                ? tr.fullMushafSaved
                : tr.savedSurahs(Arabic.digits(ready)),
            style: const TextStyle(fontSize: 13),
          ),
          if (size != null) Text(tr.spaceUsed(_DownloadsPageState._mb(size!)), style: const TextStyle(fontSize: 13)),
          if (job != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: job.progress, minHeight: 8, backgroundColor: AppColors.goldSoft, color: AppColors.gold),
            ),
            const SizedBox(height: 4),
            Text(job.cancelled
                ? tr.stopping
                : tr.downloadingSurah(app.repo.surahs[(job.currentSurah.clamp(1, 114)) - 1].label, Arabic.digits((job.progress * 100).round())),
                style: const TextStyle(fontSize: 12)),
          ],
          if (err != null && job == null)
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(err, style: const TextStyle(fontSize: 12, color: Colors.redAccent))),
          const SizedBox(height: 12),
          Row(children: [
            if (job != null)
              Expanded(child: OutlinedButton.icon(onPressed: () => d.cancel(id), icon: const Icon(Icons.pause), label: Text(tr.stop)))
            else if (ready < 114)
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    await d.download(app.repo, id);
                    await onChanged();
                  },
                  icon: const Icon(Icons.download),
                  label: Text(ready == 0 ? tr.downloadFullMushaf(QuranDownloads.estimateFullSize(id)) : tr.completeDownload,
                      style: const TextStyle(fontSize: 13)),
                ),
              ),
            if ((size ?? 0) > 0 || ready > 0) ...[
              const SizedBox(width: 8),
              IconButton(tooltip: tr.delete, onPressed: onDelete, icon: const Icon(Icons.delete_outline)),
            ],
          ]),
        ]),
      ),
    );
  }
}

/// Printed Mushaf pages for reading without internet.
class _MushafPagesCard extends StatelessWidget {
  const _MushafPagesCard({this.tajweed = false});
  /// The tajweed-coloured pages instead of the plain ones.
  final bool tajweed;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: tajweed ? app.tajweedStore : app.mushafStore,
        builder: (context, _) {
          final m = tajweed ? app.tajweedStore : app.mushafStore;
          return Card3D(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(tajweed ? Icons.palette_outlined : Icons.menu_book, color: AppColors.emerald),
                  const SizedBox(width: 8),
                  Expanded(child: Text(tajweed ? tr.tajweedPagesForReading : tr.mushafPagesForReading, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5))),
                  if (m.complete) Icon(Icons.offline_pin, color: AppColors.emerald),
                ]),
                const SizedBox(height: 6),
                Text(m.complete
                    ? tr.mushafPagesSaved
                    : tr.mushafPagesProgress(Arabic.digits(m.savedCount)),
                    style: const TextStyle(fontSize: 13)),
                if (m.downloading) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: m.progress, color: AppColors.emerald),
                ],
                if (m.error != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(m.error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12.5))),
                const SizedBox(height: 8),
                Row(children: [
                  if (m.downloading)
                    OutlinedButton.icon(onPressed: m.cancel, icon: const Icon(Icons.stop), label: Text(tr.stop))
                  else if (!m.complete)
                    FilledButton.icon(onPressed: m.downloadAll, icon: const Icon(Icons.download), label: Text(tajweed ? tr.downloadWholeTajweedMushaf : tr.downloadWholeMushaf)),
                  const Spacer(),
                  if (m.savedCount > 0 && !m.downloading)
                    TextButton(onPressed: m.deleteAll, child: Text(tr.deletePages)),
                ]),
              ]),
            ),
          );
        },
      );
}
