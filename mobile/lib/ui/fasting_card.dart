import 'dart:async';

import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../core/prayer_calculator.dart';
import '../data/hisn.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../services/tracker.dart';
import 'format.dart';
import 'theme.dart';

/// «مواقيت الصيام»: on a fasting day (see [AppState.fastingReason]) the end of the suhoor (the Fajr adhan) and the
/// iftar (the Maghrib adhan), how long the fast is, and a countdown; with the suhoor/iftar reminders and, after
/// Maghrib, the iftar dua quoted from Hisn al-Muslim (no. 176). [always]: on other days it offers «أنا صائم اليوم».
class FastingCard extends StatefulWidget {
  const FastingCard({super.key, this.always = false});
  final bool always;

  /// The iftar dua's number in Hisn al-Muslim.
  static const iftarDua = 176;

  @override
  State<FastingCard> createState() => _FastingCardState();
}

class _FastingCardState extends State<FastingCard> {
  Timer? _tick;
  HisnDhikr? _dua;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    Hisn.load().then((_) {
      if (!mounted) return;
      setState(() => _dua = Hisn.chapters.expand((c) => c.items).where((d) => d.number == FastingCard.iftarDua).firstOrNull);
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  String _left(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return Arabic.digits('${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}');
  }

  @override
  Widget build(BuildContext context) {
    final s = app.settings;
    final today = app.today;
    final reason = app.fastingReason(today);
    final hint = Theme.of(context).hintColor;
    if (reason == null) {
      if (!widget.always) return const SizedBox.shrink();
      return Card3D(
        child: ListTile(
          leading: const Text('🌙', style: TextStyle(fontSize: 24)),
          title: Text(tr.fastingTimes, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(tr.fastNotToday),
          trailing: TextButton(
            onPressed: () => app.update((x) => x.fastingToday = dayKey(today)),
            child: Text(tr.fastIamFasting),
          ),
        ),
      );
    }
    final t = app.day(today);
    final fajr = t[Prayer.fajr], maghrib = t[Prayer.maghrib];
    final now = DateTime.now().toUtc();
    final len = maghrib.difference(fajr);
    final (label, left, progress) = now.isBefore(fajr)
        ? (tr.fastUntilFajr, fajr.difference(now), 0.0)
        : now.isBefore(maghrib)
            ? (tr.fastUntilIftar, maghrib.difference(now), now.difference(fajr).inSeconds / len.inSeconds)
            : (null, Duration.zero, 1.0);
    String time(DateTime utc) => fmtTime(app.local(utc), s.use24h);
    Widget row(String icon, String a, String b, {bool strong = true}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Text(icon, style: const TextStyle(fontSize: 17)),
            const SizedBox(width: 8),
            Expanded(child: Text(a)),
            Text(b, textDirection: TextDirection.ltr,
                style: TextStyle(fontWeight: strong ? FontWeight.w700 : FontWeight.w500, color: strong ? AppColors.gold : null)),
          ]),
        );
    final manual = s.fastingToday == dayKey(today);
    return Card3D(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text('🌙 ${tr.fastingTimes}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16.5))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(border: Border.all(color: AppColors.gold), borderRadius: BorderRadius.circular(14)),
              child: Text(reason, style: TextStyle(color: AppColors.gold, fontSize: 12.5)),
            ),
          ]),
          const SizedBox(height: 6),
          row('🍽️', tr.fastSuhoorUntil, time(fajr)),
          row('🌅', tr.fastIftarAt, time(maghrib)),
          row('⏳', tr.fastLength, tr.hoursMinutes(Arabic.digits(len.inHours), Arabic.digits(len.inMinutes % 60)), strong: false),
          if (label != null) ...[
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: hint, fontSize: 12.5)),
            Text(_left(left), textAlign: TextAlign.center, textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: progress.clamp(0.0, 1.0), minHeight: 7, color: AppColors.gold,
                  backgroundColor: AppColors.goldSoft),
            ),
          ] else if (_dua case final d?) ...[
            const SizedBox(height: 8),
            Text(tr.fastAccepted, textAlign: TextAlign.center, style: TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w700)),
            ArabicContent(child: Text(d.text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.8))),
            Text('${tr.duaIftarTitle} — ${tr.hisnRef(Arabic.digits(FastingCard.iftarDua))}',
                textAlign: TextAlign.center, style: TextStyle(color: hint, fontSize: 11.5)),
          ],
          const Divider(height: 18),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(tr.suhoorReminder(Arabic.minutes(s.suhoorMinutes))),
            value: s.suhoorReminder,
            onChanged: (v) => app.update((x) => x.suhoorReminder = v),
          ),
          if (s.suhoorReminder)
            Wrap(spacing: 6, children: [
              for (final m in const [30, 45, 60, 90])
                ChoiceChip(
                  label: Text(Arabic.minutes(m)),
                  selected: s.suhoorMinutes == m,
                  onSelected: (_) => app.update((x) => x.suhoorMinutes = m),
                ),
            ]),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(tr.iftarReminder),
            value: s.iftarReminder,
            onChanged: (v) => app.update((x) => x.iftarReminder = v),
          ),
          if (manual)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(onPressed: () => app.update((x) => x.fastingToday = ''), child: Text(tr.fastNotFasting)),
            ),
        ]),
      ),
    );
  }
}
