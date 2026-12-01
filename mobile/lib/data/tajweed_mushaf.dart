import 'dart:ui' show Color;

/// One colour of the tajweed-coloured Mushaf and what it marks.
class TajweedColor {
  final Color color;
  final String label;
  const TajweedColor(this.color, this.label);
}

/// «مصحف التجويد الملوّن»: the Madinah Mushaf in the King Fahd Complex's QPC V4 fonts with the tajweed colours.
///
/// The colours are those of «مصحف التجويد» by Dar Al-Maarifa (Damascus, Dr. Eng. Subhi Taha), on which the colour
/// feature of these fonts is based (https://quranwbw.com/about). The labels are the colour key printed in that
/// Mushaf, word for word. The colours are the exact inks of the fonts; which rule each marks was checked against
/// the app's tajweed data (cpfair/quran-tajweed) on 2,708 words of 23 pages (madd 6: 100%, madd 4–5: 100%,
/// madd 2/4/6: 86%, madd 2: 100%, qalqalah: 95%); tafkheem has no counterpart there and follows the printed key.
class TajweedMushaf {
  static const legend = [
    TajweedColor(Color(0xFFB50000), 'مدّ ٦ حركات لزومًا'),
    TajweedColor(Color(0xFFF40000), 'مدّ واجب ٤ أو ٥ حركات'),
    TajweedColor(Color(0xFFFF7B00), 'مدّ ٢ أو ٤ أو ٦ جوازًا'),
    TajweedColor(Color(0xFFCE9E00), 'مدّ حركتان'),
    TajweedColor(Color(0xFF09B000), 'إخفاء، ومواقع الغنّة (حركتان)'),
    TajweedColor(Color(0xFFA3A5A5), 'إدغام، وما لا يُلفظ'),
    TajweedColor(Color(0xFF3F48E6), 'تفخيم'),
    TajweedColor(Color(0xFF2FADFF), 'قلقلة'),
  ];

  static const sourceUrl = 'https://quranwbw.com/about';
}
