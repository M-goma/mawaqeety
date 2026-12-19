import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../core/prayer_calculator.dart';
import '../core/settings.dart';
import '../data/hisn.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../services/dhikr_plan.dart';
import 'format.dart';
import 'theme.dart';
import 'package:timezone/timezone.dart' as tz;

/// «التذكير بالذكر»: a reminder to send the salawat on the Prophet ﷺ every so often (with the virtue in Hisn
/// al-Muslim no. 219, Muslim), and the other chosen adhkar of Hisn al-Muslim in turn, within a daily window.
class DhikrRemindersPage extends StatefulWidget {
  const DhikrRemindersPage({super.key});

  @override
  State<DhikrRemindersPage> createState() => _DhikrRemindersPageState();
}

class _DhikrRemindersPageState extends State<DhikrRemindersPage> {
  Map<int, HisnDhikr> _hisn = const {};

  @override
  void initState() {
    super.initState();
    Hisn.load().then((_) {
      if (!mounted) return;
      setState(() => _hisn = {
            for (final d in Hisn.chapters.expand((c) => c.items))
              if (d.number == salawatHisn || dhikrChoices.contains(d.number)) d.number!: d,
          });
    }).catchError((_) {});
  }

  Future<void> _set(void Function(Settings x) f) async {
    await app.update(f);
    if (mounted) setState(() {});
  }

  String _every(int m) => m >= 60 && m % 60 == 0 ? tr.everyHours(Arabic.digits(m ~/ 60)) : Arabic.minutes(m);
  String _hour(int h) => fmtTime(DateTime(2000, 1, 1, h % 24), app.settings.use24h);

  Widget _chips<T>(List<T> values, T current, String Function(T) label, void Function(T) on) => Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final v in values)
            ChoiceChip(label: Text(label(v)), selected: v == current, onSelected: (_) => on(v)),
        ],
      );

  Widget _quote(HisnDhikr? d) {
    if (d == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ArabicContent(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(d.text, style: const TextStyle(fontSize: 16, height: 1.8)),
          const SizedBox(height: 4),
          Text('${tr.hisnRef(Arabic.digits(d.number ?? 0))}${d.takhrij.isEmpty ? '' : ' — ${d.takhrij}'}',
              style: TextStyle(fontSize: 11.5, color: Theme.of(context).hintColor)),
        ]),
      ),
    );
  }

  List<DhikrReminder> _next() {
    final s = app.settings;
    return dhikrPlan(
      now: DateTime.now().toUtc(),
      days: [for (var i = 0; i < 2; i++) app.today.add(Duration(days: i))],
      at: (d, m) => tz.TZDateTime(app.location, d.year, d.month, d.day, m ~/ 60, m % 60).toUtc(),
      prayers: (d) => [for (final p in Prayer.values) app.day(d)[p]],
      salawatEvery: s.salawatEvery,
      salawatFriday: s.salawatFriday,
      items: s.dhikrItems,
      dhikrEvery: s.dhikrEvery,
      from: s.dhikrFrom,
      to: s.dhikrTo,
      skipPrayer: s.dhikrSkipPrayer,
      cap: 4,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = app.settings;
    final hint = Theme.of(context).hintColor;
    final next = _next();
    Widget title(String t, String icon) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 8),
            Expanded(child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
          ]),
        );
    return Scaffold(
      appBar: AppBar(title: Text(tr.dhikrRemindersTitle)),
      body: ListView(padding: const EdgeInsets.fromLTRB(14, 10, 14, 24), children: [
        Card3D(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              title(tr.salawatTitle, '💚'),
              Text(tr.remindEvery, style: TextStyle(color: hint)),
              const SizedBox(height: 6),
              _chips<int>([0, 15, 30, 60, 120], s.salawatEvery, (m) => m == 0 ? tr.off : _every(m),
                  (m) => _set((x) => x.salawatEvery = m)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr.salawatFriday),
                subtitle: Text(tr.salawatFridaySub, style: const TextStyle(fontSize: 12)),
                value: s.salawatFriday,
                onChanged: s.salawatEvery > 0 ? (v) => _set((x) => x.salawatFriday = v) : null,
              ),
              _quote(_hisn[salawatHisn]),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Card3D(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              title(tr.dhikrOthers, '📿'),
              Text(tr.dhikrOthersSub, style: TextStyle(color: hint, fontSize: 12.5)),
              for (final n in dhikrChoices)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(dhikrLabel(n), style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(tr.hisnRef(Arabic.digits(n)), style: const TextStyle(fontSize: 11.5)),
                  value: s.dhikrItems.contains(n),
                  onChanged: (v) => _set((x) {
                    final l = [...x.dhikrItems]..remove(n);
                    if (v == true) l.add(n);
                    l.sort((a, b) => dhikrChoices.indexOf(a).compareTo(dhikrChoices.indexOf(b)));
                    x.dhikrItems = l;
                  }),
                ),
              if (s.dhikrItems.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(tr.remindEvery, style: TextStyle(color: hint)),
                const SizedBox(height: 6),
                _chips<int>([30, 60, 120, 180], s.dhikrEvery, _every, (m) => _set((x) => x.dhikrEvery = m)),
                for (final n in s.dhikrItems) _quote(_hisn[n]),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Card3D(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              title(tr.dhikrWindow, '⏰'),
              Row(children: [
                Expanded(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: s.dhikrFrom,
                    items: [
                      for (var h = 0; h < s.dhikrTo; h++) DropdownMenuItem(value: h, child: Text(_hour(h))),
                    ],
                    onChanged: (v) => _set((x) => x.dhikrFrom = v!),
                  ),
                ),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('—')),
                Expanded(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: s.dhikrTo,
                    items: [
                      for (var h = s.dhikrFrom + 1; h <= 24; h++) DropdownMenuItem(value: h, child: Text(_hour(h))),
                    ],
                    onChanged: (v) => _set((x) => x.dhikrTo = v!),
                  ),
                ),
              ]),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr.dhikrSkipPrayer),
                value: s.dhikrSkipPrayer,
                onChanged: (v) => _set((x) => x.dhikrSkipPrayer = v),
              ),
              const SizedBox(height: 4),
              Text(tr.dhikrSound, style: TextStyle(color: hint)),
              const SizedBox(height: 6),
              _chips<String>(
                const ['vibrate', 'soft', 'silent'],
                s.dhikrSound,
                (v) => switch (v) { 'soft' => tr.dhikrSoundSoft, 'silent' => tr.dhikrSoundSilent, _ => tr.dhikrSoundVibrate },
                (v) => _set((x) => x.dhikrSound = v),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Card3D(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              title(tr.dhikrNext, '🔔'),
              if (next.isEmpty) Text(tr.dhikrNone, style: TextStyle(color: hint)),
              for (final r in next)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(children: [
                    SizedBox(
                      width: 78,
                      child: Text(fmtTime(app.local(r.at), s.use24h),
                          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.gold)),
                    ),
                    Expanded(child: Text(r.salawat ? tr.salawatTitle : dhikrLabel(r.number!))),
                  ]),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}
