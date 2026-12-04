import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/data/repository.dart';
import 'package:mawaqeety/data/sabeel_library.dart';

/// «سبيل» knows the latest additions: the companions' lives, the prophets' lineages, the tajweed rules and the
/// tajweed-coloured Mushaf, and the nearby mosques of the qibla map.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SabeelLibrary lib;
  setUpAll(() async {
    final repo = Repository();
    await repo.load();
    lib = await SabeelLibrary.load(repo);
  });

  List<String> top(String q, [int n = 3]) => lib.search(q).entries.take(n).map((e) => e.id).toList();

  test('companions: «أبو هريرة», «خالد بن الوليد»', () {
    expect(top('أبو هريرة').first, startsWith('sahaba:'));
    expect(top('خالد بن الوليد'), contains(startsWith('sahaba:')));
  });

  test('prophets\' lineages: «نسب موسى», «نسب داود»', () {
    expect(top('نسب موسى'), contains('anbiya_nasab:musa'));
    expect(top('نسب داود'), contains('anbiya_nasab:dawud'));
  });

  test('tajweed rules: «الإخفاء», «القلقلة»', () {
    expect(top('الإخفاء'), contains('tajweed:ikhfa'));
    expect(top('قلقلة'), contains('tajweed:qalqalah'));
  });

  test('features: the coloured Mushaf and the nearby mosques', () {
    expect(top('مصحف التجويد الملون', 5), contains('feature:tajweed_mushaf'));
    expect(top('اقرب مسجد', 5), contains('feature:qibla'));
  });
}
