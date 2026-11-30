import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../data/tajweed.dart';
import '../l10n/l10n.dart';
import 'theme.dart';

/// «أحكام التجويد» in the ayah sheet: the ayah coloured by its tajweed rules (Dar al-Ma'rifah colours), the rules
/// found in it, and the colour key. Tapping a coloured letter or a rule shows the rule's explanation, quoted from
/// «هداية القاري» (islamweb.net). The data (assets/data/tajweed.json.gz) is loaded the first time the card is shown.
class TajweedCard extends StatefulWidget {
  final int surah, ayah;
  /// The ayah as quran.json has it (the colouring's offsets refer to this text).
  final String text;
  const TajweedCard({super.key, required this.surah, required this.ayah, required this.text});
  @override
  State<TajweedCard> createState() => _TajweedCardState();
}

class _TajweedCardState extends State<TajweedCard> {
  final _future = Tajweed.load();
  final _taps = <TapGestureRecognizer>[];

  @override
  void dispose() {
    _clearTaps();
    super.dispose();
  }

  void _clearTaps() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card3D(
      key: const ValueKey('tajweed-card'),
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: FutureBuilder<Tajweed>(
          future: _future,
          initialData: Tajweed.loaded,
          builder: (c, snap) {
            final t = snap.data;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.palette_outlined, size: 19, color: AppColors.gold),
                const SizedBox(width: 6),
                Expanded(child: Text(tr.tajweedTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5))),
                if (t != null)
                  TextButton.icon(
                    key: const ValueKey('tajweed-key'),
                    onPressed: () => _showKey(t),
                    icon: const Icon(Icons.format_color_fill_rounded, size: 17),
                    label: Text(tr.tajweedKey),
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                  ),
              ]),
              const SizedBox(height: 4),
              if (t == null)
                snap.hasError
                    ? Text(tr.tajweedLoadFailed, style: TextStyle(fontSize: 14, color: theme.hintColor))
                    : const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)))
              else
                ..._body(context, t),
            ]);
          },
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, Tajweed t) {
    final theme = Theme.of(context);
    final hint = TextStyle(fontSize: 11.5, color: theme.hintColor);
    if (!t.has(widget.surah, widget.ayah)) {
      return [
        Text(tr.tajweedUnavailable, style: TextStyle(fontSize: 14, color: theme.hintColor)),
        const SizedBox(height: 8),
        Text(tr.tajweedSource(t.data), style: hint),
      ];
    }
    final marks = t.of(widget.surah, widget.ayah);
    _clearTaps();
    final spans = <InlineSpan>[];
    for (final (s, m) in Tajweed.runs(widget.text, marks)) {
      if (m == null) {
        spans.add(TextSpan(text: s));
      } else {
        final tap = TapGestureRecognizer()..onTap = () => showTajweedRule(context, t, m.rule, _fragment(m));
        _taps.add(tap);
        spans.add(TextSpan(text: s, style: TextStyle(color: tajweedColor(context, m.rule)), recognizer: tap));
      }
    }
    // The rules of this ayah, in the order of the colour key, each with the words it colours.
    final found = <TajweedRule, List<String>>{};
    for (final m in marks) {
      (found[m.rule] ??= []).add(_fragment(m));
    }
    final rules = found.keys.toList()..sort((a, b) => a.index.compareTo(b.index));
    return [
      Text.rich(
        TextSpan(children: spans),
        key: const ValueKey('tajweed-text'),
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 22, height: 2.1, color: theme.colorScheme.onSurface),
      ),
      Text(tr.tajweedTapHint, style: hint),
      const SizedBox(height: 8),
      if (rules.isEmpty)
        Text(tr.tajweedNone, style: TextStyle(fontSize: 14, color: theme.hintColor))
      else ...[
        Text(tr.tajweedInAyah, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
        for (final r in rules)
          InkWell(
            key: ValueKey('tajweed-rule-${r.id}'),
            borderRadius: BorderRadius.circular(8),
            onTap: () => showTajweedRule(context, t, r, found[r]!.first),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(children: [
                _Dot(tajweedColor(context, r)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(
                          text: r.name,
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: tajweedColor(context, r))),
                      const TextSpan(text: '   '),
                      TextSpan(
                          text: found[r]!.toSet().join('  ،  '),
                          style: const TextStyle(fontFamily: 'AmiriQuran', fontSize: 16, height: 1.9)),
                    ]),
                    style: const TextStyle(height: 1.9),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.info_outline_rounded, size: 16, color: theme.hintColor),
              ]),
            ),
          ),
      ],
      const SizedBox(height: 8),
      Text(tr.tajweedSource(t.data), style: hint),
    ];
  }

  /// The word(s) a range touches, for the list and the explanation.
  String _fragment(TajweedMark m) {
    final text = widget.text;
    var s = m.start, e = m.end;
    while (s > 0 && text[s - 1] != ' ') {
      s--;
    }
    while (e < text.length && text[e] != ' ') {
      e++;
    }
    return text.substring(s, e).trim();
  }

  void _showKey(Tajweed t) => showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(tr.tajweedKey),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final r in t.rules)
                InkWell(
                  key: ValueKey('tajweed-key-${r.id}'),
                  onTap: () => showTajweedRule(c, t, r, null),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      _Dot(tajweedColor(c, r)),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text(r.name,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: tajweedColor(c, r)))),
                    ]),
                  ),
                ),
            ]),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr.ok))],
        ),
      );
}

/// The explanation of a tajweed rule: its name and colour, the word it colours ([fragment]), the quoted definition
/// (Arabic; with its English translation in the English interface) and the source page.
Future<void> showTajweedRule(BuildContext context, Tajweed t, TajweedRule r, String? fragment) => showDialog<void>(
      context: context,
      builder: (c) {
        final hint = TextStyle(fontSize: 11.5, color: Theme.of(c).hintColor);
        final color = tajweedColor(c, r);
        return AlertDialog(
          key: ValueKey('tajweed-rule-dialog-${r.id}'),
          title: Row(children: [
            _Dot(color, size: 14),
            const SizedBox(width: 8),
            Expanded(child: Text(r.name, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 18))),
          ]),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (fragment != null)
                Text(fragment,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontFamily: 'AmiriQuran', fontSize: 24, height: 1.9, color: color)),
              ArabicContent(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (Lang.isEn) Text(r.ar, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  Text('«${r.def}»', style: const TextStyle(fontSize: 15, height: 1.8)),
                ]),
              ),
              if (Lang.isEn) ...[
                const SizedBox(height: 8),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(r.defEn, style: const TextStyle(fontSize: 14.5, height: 1.5)),
                    const SizedBox(height: 2),
                    Text(tr.tajweedEnNote, style: hint),
                  ]),
                ),
              ],
              const SizedBox(height: 10),
              Text(tr.tajweedRuleSource(Lang.isEn ? t.bookEn : t.book), style: hint),
              SelectableText(r.url.replaceFirst('https://www.', ''), textDirection: TextDirection.ltr, style: hint),
            ]),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr.ok))],
        );
      },
    );

/// The rule's colour; on a dark background the colours (not the greys, which must stay darker than the text) are
/// lightened a little so the dark reds and greens stay readable.
Color tajweedColor(BuildContext context, TajweedRule r) {
  final c = r.color;
  final grey = c.r == c.g && c.g == c.b;
  return Theme.of(context).brightness == Brightness.dark && !grey ? Color.lerp(c, Colors.white, 0.28)! : c;
}

class _Dot extends StatelessWidget {
  final Color color;
  final double size;
  const _Dot(this.color, {this.size = 12});
  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}
