import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'theme.dart';

/// A published English translation, shown under the Arabic in the English interface only (never instead of it):
/// left-to-right, set off by a side rule, with who translated it ([by], e.g. «Muhammad Muhsin Khan»).
///
/// Every text shown here comes from the translation files built by tools/build_translations_en.py.
class EnglishTranslation extends StatelessWidget {
  final String text;
  final String? by;
  final int? maxLines;
  final double fontSize;
  final EdgeInsetsGeometry margin;
  const EnglishTranslation(this.text,
      {super.key, this.by, this.maxLines, this.fontSize = 14.5, this.margin = const EdgeInsets.only(top: 8)});

  @override
  Widget build(BuildContext context) {
    if (Lang.isAr || text.isEmpty) return const SizedBox.shrink();
    final hint = Theme.of(context).hintColor;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        margin: margin,
        padding: const EdgeInsetsDirectional.only(start: 10),
        decoration: BoxDecoration(
          border: BorderDirectional(start: BorderSide(color: AppColors.gold.withValues(alpha: 0.55), width: 2.5)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          maxLines == null
              ? SelectableText(text, style: TextStyle(fontSize: fontSize, height: 1.55))
              : Text(text, maxLines: maxLines, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: fontSize, height: 1.5)),
          if (by != null && by!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(tr.translationBy(by!), style: TextStyle(fontSize: 11, color: hint)),
            ),
        ]),
      ),
    );
  }
}
