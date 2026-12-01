import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/tajweed_mushaf.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import 'theme.dart';

/// The colour key of the tajweed-coloured Mushaf, like the strip at the foot of a printed one.
class TajweedLegend extends StatelessWidget {
  const TajweedLegend({super.key});
  @override
  Widget build(BuildContext context) => ArabicContent(
        child: Wrap(spacing: 10, runSpacing: 8, children: [
          for (final c in TajweedMushaf.legend)
            SizedBox(
              width: 150,
              child: Row(children: [
                Container(width: 16, height: 16, decoration: BoxDecoration(color: c.color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(child: Text(c.label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600))),
              ]),
            ),
        ]),
      );
}

/// «دليل ألوان التجويد»: the key, where the colours come from, and the switch for the coloured Mushaf.
void showTajweedLegend(BuildContext context) => showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Text(tr.tajweedLegendTitle, style: Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            const TajweedLegend(),
            const SizedBox(height: 14),
            ListenableBuilder(
              listenable: app,
              builder: (c, _) => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr.tajweedMushaf, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(tr.tajweedMushafSub),
                value: app.settings.mushafTajweed,
                onChanged: (v) => app.update((x) => x.mushafTajweed = v, reschedule: false),
              ),
            ),
            const SizedBox(height: 6),
            Text(tr.tajweedMushafSource, style: TextStyle(fontSize: 12, color: Theme.of(c).hintColor)),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => launchUrl(Uri.parse(TajweedMushaf.sourceUrl), mode: LaunchMode.externalApplication),
                child: Text(tr.sourceLink),
              ),
            ),
          ]),
        ),
      ),
    );

/// The Quran tab card: the coloured Mushaf on or off, and its colour key.
class TajweedMushafCard extends StatelessWidget {
  const TajweedMushafCard({super.key});
  @override
  Widget build(BuildContext context) => Card3D(
        child: ListTile(
          leading: const Tile3D(size: 40, child: Text('🎨', style: TextStyle(fontSize: 19))),
          title: Text(tr.tajweedMushaf, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(app.settings.mushafTajweed ? tr.tajweedMushafOn : tr.tajweedMushafOff),
          trailing: Switch(
            value: app.settings.mushafTajweed,
            onChanged: (v) => app.update((x) => x.mushafTajweed = v, reschedule: false),
          ),
          onTap: () => showTajweedLegend(context),
        ),
      );
}
