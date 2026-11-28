import 'package:flutter/material.dart';

import 'theme.dart';

/// One tile of a [TileGrid]: an emoji, a name that is always shown in full, and an optional short description.
class TileItem {
  final String emoji, title;
  final String? subtitle;
  final VoidCallback onTap;
  const TileItem(this.emoji, this.title, this.onTap, {this.subtitle});
}

/// How a tile's name is laid out: the text (with a line break where it was balanced), its font size and size.
class TileLabelFit {
  final String text;
  final double fontSize;
  final int lines;
  final Size size;
  const TileLabelFit(this.text, this.fontSize, this.lines, this.size);
}

/// Lays out a name so it is never cut or ellipsized: one line if it fits, else two balanced lines (split at the
/// word that evens them best), else the same at a slightly smaller size (down to [minScale]); a single word that
/// still does not fit is shrunk until it does.
TileLabelFit fitTileLabel(
  String text,
  TextStyle style, {
  required double maxWidth,
  TextScaler textScaler = TextScaler.noScaling,
  TextDirection textDirection = TextDirection.rtl,
  double minScale = 0.82,
}) {
  final base = style.fontSize ?? 14;
  Size measure(String t, double size) {
    final p = TextPainter(
      text: TextSpan(text: t, style: style.copyWith(fontSize: size)),
      textDirection: textDirection,
      textScaler: textScaler,
      textAlign: TextAlign.center,
    )..layout();
    final s = p.size;
    p.dispose();
    return s;
  }

  final words = text.trim().split(RegExp(r'\s+'));
  // The two-line split whose longer line is the shortest.
  String? balanced(double size) {
    if (words.length < 2) return null;
    final two = _bestSplit(words, (t) => measure(t, size).width);
    return two.split('\n').every((l) => measure(l, size).width <= maxWidth) ? two : null;
  }

  final steps = <double>[1, 0.94, 0.88, minScale];
  for (final f in steps) {
    final size = base * f;
    final one = measure(text, size);
    if (one.width <= maxWidth) return TileLabelFit(text, size, 1, one);
    if (balanced(size) case final two?) return TileLabelFit(two, size, 2, measure(two, size));
  }
  // Still too wide at the smallest size (a very long word, or a huge text scale): keep the balanced lines and shrink
  // them until the longest one fits.
  final size = base * minScale;
  final lines = words.length < 2 ? text : (_bestSplit(words, (t) => measure(t, size).width));
  final w = lines.split('\n').map((l) => measure(l, size).width).reduce((a, b) => a > b ? a : b);
  final shrunk = size * (maxWidth / w) * 0.98;
  return TileLabelFit(lines, shrunk, lines.split('\n').length, measure(lines, shrunk));
}

String _bestSplit(List<String> words, double Function(String) width) {
  var best = words.join(' ');
  var bestWidth = double.infinity;
  for (var i = 1; i < words.length; i++) {
    final a = words.sublist(0, i).join(' '), b = words.sublist(i).join(' ');
    final w = width(a) > width(b) ? width(a) : width(b);
    if (w < bestWidth) {
      bestWidth = w;
      best = '$a\n$b';
    }
  }
  return best;
}

/// Tiles in rows of [columns] (3D cards with an emoji and a name, plus a short description if given).
/// Every name is shown in full ([fitTileLabel]); all the tiles of a row share the height of the tallest one, and
/// the heights follow the system text size and the app's display size setting.
class TileGrid extends StatelessWidget {
  final List<TileItem> items;
  final int columns;
  final double spacing, runSpacing, emojiSize, minHeight;
  final TextStyle titleStyle;
  final TextStyle? subtitleStyle;
  final int subtitleLines;
  final EdgeInsets padding, tilePadding;
  final double gap;

  /// Minimum tile height as a share of the tile width (a row is never lower than `width / minAspect`).
  final double? minAspect;

  const TileGrid({
    super.key,
    required this.items,
    this.columns = 3,
    this.spacing = 10,
    this.runSpacing = 8,
    this.emojiSize = 26,
    this.minHeight = 0,
    this.minAspect,
    this.titleStyle = const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
    this.subtitleStyle,
    this.subtitleLines = 2,
    this.padding = EdgeInsets.zero,
    this.tilePadding = const EdgeInsets.fromLTRB(6, 8, 6, 8),
    this.gap = 4,
  });

  static const _emojiShadow = [Shadow(color: Colors.black54, blurRadius: 5, offset: Offset(0, 3))];

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);
    final base = DefaultTextStyle.of(context).style;
    final title = base.merge(titleStyle);
    final sub = base.merge(subtitleStyle ?? TextStyle(fontSize: 11.5, color: Theme.of(context).hintColor));
    final emoji = base.merge(TextStyle(fontSize: emojiSize, shadows: _emojiShadow));
    return Padding(
      padding: padding,
      child: LayoutBuilder(builder: (context, c) {
        final tileW = (c.maxWidth - spacing * (columns - 1)) / columns;
        final textW = tileW - tilePadding.horizontal;
        double h(String t, TextStyle s, {int? maxLines}) {
          final p = TextPainter(
              text: TextSpan(text: t, style: s), textDirection: dir, textScaler: scaler, maxLines: maxLines,
              textAlign: TextAlign.center, ellipsis: maxLines == null ? null : '…')
            ..layout(maxWidth: textW);
          final r = p.height;
          p.dispose();
          return r;
        }

        final emojiH = h('🕌', emoji);
        final fits = [for (final i in items) fitTileLabel(i.title, title, maxWidth: textW - 1, textScaler: scaler, textDirection: dir)];
        final subH = [for (final i in items) i.subtitle == null ? 0.0 : h(i.subtitle!, sub, maxLines: subtitleLines)];
        double tileH(int k) =>
            tilePadding.vertical + emojiH + gap + fits[k].size.height + (items[k].subtitle == null ? 0 : 2 + subH[k]) + 2;
        final floor = [minHeight, if (minAspect != null) tileW / minAspect!].reduce((a, b) => a > b ? a : b);

        Widget tile(int k) {
          final it = items[k];
          final fit = fits[k];
          return Card3D(
            margin: EdgeInsets.zero,
            child: InkWell(
              onTap: it.onTap,
              child: Padding(
                padding: tilePadding,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(it.emoji, textAlign: TextAlign.center, style: emoji),
                  SizedBox(height: gap),
                  Text(fit.text, textAlign: TextAlign.center, softWrap: false, style: title.copyWith(fontSize: fit.fontSize)),
                  if (it.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(it.subtitle!, textAlign: TextAlign.center, maxLines: subtitleLines, overflow: TextOverflow.ellipsis, style: sub),
                  ],
                ]),
              ),
            ),
          );
        }

        return Column(children: [
          for (var r = 0; r < items.length; r += columns) ...[
            if (r > 0) SizedBox(height: runSpacing),
            SizedBox(
              height: [floor, for (var k = r; k < r + columns && k < items.length; k++) tileH(k)].reduce((a, b) => a > b ? a : b),
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var k = r; k < r + columns; k++) ...[
                  if (k > r) SizedBox(width: spacing),
                  Expanded(child: k < items.length ? tile(k) : const SizedBox.shrink()),
                ],
              ]),
            ),
          ],
        ]);
      }),
    );
  }
}
