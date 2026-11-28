import 'package:flutter_test/flutter_test.dart';
import 'package:mawaqeety/core/settings.dart';
import 'package:mawaqeety/data/repository.dart';
import 'package:mawaqeety/services/quran_downloads.dart';
import 'package:mawaqeety/services/recitation.dart';

/// Settings › التلاوة › «تلاوة الترجمة الإنجليزية»: the English meaning (Saheeh International read by Ibrahim Walk,
/// everyayah.com) after each Arabic ayah, or alone.
void main() {
  const ar = 'Minshawy_Murattal_128kbps';
  RecitationItem a(int s, int n, {bool b = false}) => RecitationItem(s, n, basmala: b);
  RecitationItem e(int s, int n, {bool b = false}) => RecitationItem(s, n, basmala: b, english: true);

  test('everyayah.com URLs: the Arabic reciter and the English meanings', () {
    expect(Recitation.url(ar, 2, 255), 'https://everyayah.com/data/Minshawy_Murattal_128kbps/002255.mp3');
    expect(Reciter.englishId, 'English/Sahih_Intnl_Ibrahim_Walk_192kbps');
    expect(Recitation.url(Reciter.englishId, 1, 1),
        'https://everyayah.com/data/English/Sahih_Intnl_Ibrahim_Walk_192kbps/001001.mp3');
    expect(Recitation.url(Reciter.englishId, 114, 6),
        'https://everyayah.com/data/English/Sahih_Intnl_Ibrahim_Walk_192kbps/114006.mp3');
    expect(Recitation.folderOf(e(2, 1), ar), Reciter.englishId);
    expect(Recitation.folderOf(a(2, 1), ar), ar);
  });

  test('off: the Arabic only, with the basmala before a surah', () {
    expect(Recitation.queueFor(112, 1, 4, 'off'), [a(1, 1, b: true), a(112, 1), a(112, 2), a(112, 3), a(112, 4)]);
    expect(Recitation.queueFor(2, 255, 255, 'off'), [a(2, 255)]);
    expect(Recitation.queueFor(9, 1, 2, 'off'), [a(9, 1), a(9, 2)]); // no basmala before at-Tawbah
  });

  test('after: each Arabic ayah followed by its English meaning (same numbering)', () {
    expect(Recitation.queueFor(112, 1, 2, 'after'),
        [a(1, 1, b: true), e(1, 1, b: true), a(112, 1), e(112, 1), a(112, 2), e(112, 2)]);
    expect(Recitation.queueFor(2, 255, 255, 'after'), [a(2, 255), e(2, 255)]);
    expect(Recitation.queueFor(1, 1, 7, 'after').length, 14); // al-Fatiha: its first ayah is the basmala
  });

  test('only: the English meanings alone', () {
    expect(Recitation.queueFor(112, 1, 2, 'only'), [e(1, 1, b: true), e(112, 1), e(112, 2)]);
    expect(Recitation.queueFor(36, 5, 6, 'only'), [e(36, 5), e(36, 6)]);
  });

  test('downloads keep the English meanings in one folder', () {
    expect(QuranDownloads.folderOf(Reciter.englishId), 'English+Sahih_Intnl_Ibrahim_Walk_192kbps');
    expect(QuranDownloads.reciterOf(QuranDownloads.folderOf(Reciter.englishId)), Reciter.englishId);
    expect(QuranDownloads.folderOf(ar), ar);
  });

  test('the setting is saved and defaults to off', () {
    expect(Settings().enAudio, 'off');
    for (final m in ['off', 'after', 'only']) {
      final s = Settings()..enAudio = m;
      expect(Settings.fromJsonString(s.toJsonString()).enAudio, m);
    }
    expect(Settings.fromJsonString('{"enAudio":"bogus"}').enAudio, 'off');
  });
}
