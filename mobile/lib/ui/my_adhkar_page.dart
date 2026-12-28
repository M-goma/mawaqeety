import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../data/adhkar.dart';
import '../data/my_adhkar.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import 'theme.dart';

/// «أذكاري الخاصة»: choose which of the app's morning/evening adhkar to read, and add the user's own.
class MyAdhkarPage extends StatefulWidget {
  final bool morning;
  const MyAdhkarPage({super.key, required this.morning});

  @override
  State<MyAdhkarPage> createState() => _MyAdhkarPageState();
}

class _MyAdhkarPageState extends State<MyAdhkarPage> {
  late bool _morning = widget.morning;

  Future<void> _keep(Iterable<Dhikr> items, bool keep) async {
    await app.update((x) {
      final hidden = {...x.adhkarHidden};
      for (final d in items) {
        final k = MyAdhkar.hiddenKey(d, _morning);
        keep ? hidden.remove(k) : hidden.add(k);
      }
      x.adhkarHidden = hidden.toList()..sort();
    });
    if (mounted) setState(() {});
  }

  Future<void> _edit([int? index]) async {
    final old = index == null ? null : app.settings.adhkarCustom[index];
    final r = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => _CustomDhikrDialog(initial: old),
    );
    if (r == null) return;
    await app.update((x) {
      final l = [...x.adhkarCustom];
      index == null ? l.add(r) : l[index] = r;
      x.adhkarCustom = l;
    });
    if (mounted) setState(() {});
  }

  Future<void> _delete(int index) async {
    final removed = app.settings.adhkarCustom[index];
    await app.update((x) => x.adhkarCustom = [...x.adhkarCustom]..removeAt(index));
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr.adhkarDeleted),
        action: SnackBarAction(
          label: tr.undo,
          onPressed: () async {
            await app.update((x) {
              final l = [...x.adhkarCustom];
              l.insert(index.clamp(0, l.length), removed);
              x.adhkarCustom = l;
            });
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }

  String _when(Map<String, Object?> o) => switch ((o['m'] == true, o['e'] == true)) {
    (true, true) => tr.adhkarWhenBoth,
    (true, false) => tr.adhkarWhenMorning,
    _ => tr.adhkarWhenEvening,
  };

  @override
  Widget build(BuildContext context) {
    final s = app.settings;
    final hint = Theme.of(context).hintColor;
    final items = MyAdhkar.app(_morning);
    final written = [
      for (final (i, o) in s.adhkarCustom.indexed)
        if (MyAdhkar.written(o)?.availableAt(_morning) ?? false) (i, o),
    ];
    Widget header(String t, {List<Widget> actions = const []}) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
          ),
          ...actions,
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(tr.adhkarMineTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: Text(tr.adhkarAddCustom),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 96),
        children: [
          Text(tr.adhkarMineIntro, style: TextStyle(color: hint, fontSize: 13)),
          const SizedBox(height: 10),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, icon: const Icon(Icons.wb_sunny_outlined), label: Text(tr.morningAdhkar)),
              ButtonSegment(value: false, icon: const Icon(Icons.nights_stay_outlined), label: Text(tr.eveningAdhkar)),
            ],
            selected: {_morning},
            onSelectionChanged: (v) => setState(() => _morning = v.first),
          ),
          header(tr.adhkarWritten),
          if (written.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(tr.adhkarWrittenNone, style: TextStyle(color: hint)),
            ),
          for (final (i, o) in written)
            Card3D(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(o['text'] as String, maxLines: 3, overflow: TextOverflow.ellipsis),
                ),
                subtitle: Text(
                  '${_when(o)} • ${(o['count'] as num? ?? 1) > 1 ? tr.repeatCount(Arabic.digits(o['count']!)) : tr.repeatOnce}',
                  style: const TextStyle(fontSize: 12),
                ),
                onTap: () => _edit(i),
                trailing: IconButton(
                  tooltip: tr.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(i),
                ),
              ),
            ),
          header(
            tr.adhkarFromApp,
            actions: [
              TextButton(onPressed: () => _keep(items, true), child: Text(tr.adhkarSelectAll)),
              TextButton(onPressed: () => _keep(items, false), child: Text(tr.adhkarSelectNone)),
            ],
          ),
          Card3D(
            child: ArabicContent(
              child: Column(
                children: [
                  for (final d in items)
                    CheckboxListTile(
                      controlAffinity: ListTileControlAffinity.leading,
                      value: MyAdhkar.keeps(s, d, _morning),
                      onChanged: (v) => _keep([d], v ?? false),
                      title: Text(MyAdhkar.label(d, _morning), style: const TextStyle(fontSize: 14.5, height: 1.6)),
                      subtitle: Text(
                        '${d.count > 1 ? tr.repeatCount(Arabic.digits(d.count)) : tr.repeatOnce} • ${d.source}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, color: hint),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomDhikrDialog extends StatefulWidget {
  final Map<String, Object?>? initial;
  const _CustomDhikrDialog({required this.initial});

  @override
  State<_CustomDhikrDialog> createState() => _CustomDhikrDialogState();
}

class _CustomDhikrDialogState extends State<_CustomDhikrDialog> {
  late final _text = TextEditingController(text: widget.initial?['text'] as String? ?? '');
  late int _count = ((widget.initial?['count'] as num?) ?? 1).toInt();
  late (bool, bool) _when = widget.initial == null
      ? (true, true)
      : (widget.initial!['m'] == true, widget.initial!['e'] == true);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Widget _countButton(IconData icon, int by) => IconButton.filledTonal(
    icon: Icon(icon),
    onPressed: (_count + by).clamp(1, 1000) == _count
        ? null
        : () => setState(() => _count = (_count + by).clamp(1, 1000)),
  );

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    final ok = _text.text.trim().isNotEmpty && (_when.$1 || _when.$2);
    return AlertDialog(
      title: Text(widget.initial == null ? tr.adhkarAddCustom : tr.adhkarEditCustom),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Directionality(
              textDirection: TextDirection.rtl,
              child: TextField(
                controller: _text,
                autofocus: widget.initial == null,
                minLines: 3,
                maxLines: 8,
                maxLength: 1500,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                labelText: tr.adhkarCustomText,
                border: const OutlineInputBorder(),
                counterText: '',
              ),
              ),
            ),
            Text(tr.adhkarCustomHint, style: TextStyle(fontSize: 11.5, color: hint)),
            const SizedBox(height: 12),
            Text(tr.adhkarCustomCount, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Row(
              children: [
                _countButton(Icons.remove, -1),
                Expanded(
                  child: Text(
                    Arabic.digits(_count),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                _countButton(Icons.add, 1),
              ],
            ),
            Wrap(
              spacing: 6,
              children: [
                for (final n in const [1, 3, 7, 10, 33, 100])
                  ChoiceChip(
                    label: Text(Arabic.digits(n)),
                    selected: _count == n,
                    onSelected: (_) => setState(() => _count = n),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(tr.adhkarCustomWhen, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                for (final (w, label) in [
                  ((true, false), tr.adhkarWhenMorning),
                  ((false, true), tr.adhkarWhenEvening),
                  ((true, true), tr.adhkarWhenBoth),
                ])
                  ChoiceChip(label: Text(label), selected: _when == w, onSelected: (_) => setState(() => _when = w)),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tr.cancel)),
        FilledButton(
          onPressed: ok
              ? () => Navigator.pop(
                  context,
                  MyAdhkar.custom(text: _text.text, count: _count, morning: _when.$1, evening: _when.$2),
                )
              : null,
          child: Text(tr.save),
        ),
      ],
    );
  }
}
