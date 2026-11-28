import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/ui/battery_guide_page.dart' show brandKey;
import 'package:mawaqeety/ui/tile_grid.dart';

void main() {
  const style = TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700);
  const names = ['العشرة المبشرون', 'الأربعون النووية', 'المناسبات والصيام', 'دليل الحج والعمرة', 'كيف أسلم الصحابة', 'رمضان'];

  test('tile names are never cut: whole words, at most two balanced lines, within the width', () {
    for (final scale in [1.0, 1.3]) {
      for (final width in [70.0, 100.0, 160.0]) {
        for (final n in names) {
          final f = fitTileLabel(n, style, maxWidth: width, textScaler: TextScaler.linear(scale));
          expect(f.text.replaceAll('\n', ' '), n, reason: 'words kept in order');
          expect(f.text.contains('…'), isFalse);
          expect(f.lines, lessThanOrEqualTo(2));
          expect(f.size.width, lessThanOrEqualTo(width + 0.5), reason: '$n @ $width x$scale');
        }
      }
    }
    // Fits on one line: unchanged, full size.
    final one = fitTileLabel('رمضان', style, maxWidth: 200);
    expect((one.text, one.fontSize, one.lines), ('رمضان', 12.5, 1));
  });

  testWidgets('a row of tiles shares one height and grows with the text scale', (tester) async {
    // Names may be split onto two lines, so look the tiles up by their InkWell instead.
    Future<List<double>> rowHeights(double scale) async {
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: const Size(393, 805), textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: Directionality(
              textDirection: TextDirection.rtl,
              child: SizedBox(width: 360, child: TileGrid(items: [for (final n in names) TileItem('🌟', n, () {})], minHeight: 76)),
            ),
          ),
        ),
      ));
      return [for (final e in find.byType(InkWell).evaluate()) tester.getSize(find.byWidget(e.widget)).height];
    }

    final a = await rowHeights(1.0);
    expect(a.length, names.length);
    expect(a.sublist(0, 3).toSet().length, 1);
    expect(a.sublist(3, 6).toSet().length, 1);
    expect(a.first, greaterThanOrEqualTo(76));
    final b = await rowHeights(1.3);
    expect(b.first, greaterThan(a.first));
    expect(tester.takeException(), isNull);
  });

  test('phone makers map to their guide', () {
    expect(brandKey('samsung'), 'samsung');
    expect(brandKey('Xiaomi'), 'xiaomi');
    expect(brandKey('POCO'), 'xiaomi');
    expect(brandKey('realme'), 'oppo');
    expect(brandKey('HONOR'), 'huawei');
    expect(brandKey('OnePlus'), 'oneplus');
    expect(brandKey('vivo'), 'vivo');
    expect(brandKey('Google'), isNull);
  });
}
