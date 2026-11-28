import '../l10n/l10n.dart';

/// Islamic occasions by Hijri date, with the sahih hadith about each (numbers checked against the bundled
/// Sahih al-Bukhari and Sahih Muslim).
enum OccasionKind { fast, event, season, noFast }

class Occasion {
  final String id, name, note, ref;
  final int month, day, days; // days: how many days it lasts
  final OccasionKind kind;
  const Occasion(this.id, this.month, this.day, this.name, this.kind, {this.days = 1, this.note = '', this.ref = ''});
  bool get isFast => kind == OccasionKind.fast;
}

List<Occasion> get occasions => <Occasion>[
  Occasion('newyear', 1, 1, tr.occHijriNewYear, OccasionKind.event, note: tr.occHijriNewYearSub),
  Occasion('tasua', 1, 9, tr.occTasua, OccasionKind.fast,
      note: '«لئن بقيتُ إلى قابلٍ لأصومنّ التاسع»', ref: tr.occMuslim1134),
  Occasion('ashura', 1, 10, tr.occAshura, OccasionKind.fast,
      note: '«صيام يوم عاشوراء أحتسب على الله أن يكفّر السنة التي قبله»', ref: tr.occMuslim1162),
  Occasion('ramadan', 9, 1, tr.occRamadanStart, OccasionKind.event, days: 30, note: tr.occRamadanSub),
  Occasion('lastten', 9, 21, tr.occLastTen, OccasionKind.season, days: 10,
      note: '«تحرّوا ليلة القدر في الوتر من العشر الأواخر من رمضان»', ref: tr.occBukhari2017),
  Occasion('fitr', 10, 1, tr.occEidFitr, OccasionKind.noFast,
      note: 'نهى النبي ﷺ عن صيام يوم الفطر ويوم الأضحى', ref: tr.occMuslim1138),
  Occasion('shawwal', 10, 2, tr.sixShawwal, OccasionKind.fast, days: 28,
      note: '«من صام رمضان ثم أتبعه ستًّا من شوال كان كصيام الدهر»', ref: tr.occMuslim1164),
  Occasion('dhulhijja', 12, 1, tr.occDhulHijjah10, OccasionKind.season, days: 10,
      note: '«ما العمل في أيامٍ العشر أفضل من العمل في هذه»', ref: tr.occBukhari969),
  Occasion('arafah', 12, 9, tr.occArafah, OccasionKind.fast,
      note: '«صيام يوم عرفة أحتسب على الله أن يكفّر السنة التي قبله والسنة التي بعده»', ref: tr.occMuslim1162),
  Occasion('adha', 12, 10, tr.occEidAdha, OccasionKind.noFast,
      note: 'نهى النبي ﷺ عن صيام يوم الفطر ويوم الأضحى', ref: tr.occMuslim1138),
  Occasion('tashreeq', 12, 11, tr.occTashreeq, OccasionKind.noFast, days: 3,
      note: '«أيام التشريق أيام أكلٍ وشرب»', ref: tr.occMuslim1141),
];

const monThuNote = 'سُئل ﷺ عن صوم يوم الاثنين فقال: «ذاك يومٌ وُلدتُ فيه، ويومٌ بُعثتُ أو أُنزل عليّ فيه»';
String get monThuRef => tr.occMuslim1162;
