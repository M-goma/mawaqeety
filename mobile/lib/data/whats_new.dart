import '../l10n/l10n.dart';

/// One line of «ما الجديد» (What's new): an emoji, a short title and one line on where to find it.
class WhatsNewItem {
  final String emoji;
  final String Function() title, body;
  const WhatsNewItem(this.emoji, this.title, this.body);
}

/// «ما الجديد»: the sheet shown once after the app updates (ui/tour_page.dart, services/intro.dart).
///
/// TO UPDATE IT FOR A RELEASE: edit [items] (texts in app_ar.arb and app_en.arb) and set [release] to that
/// release's version. The sheet opens by itself only for users whose last launch was on a version below [release],
/// so a release that leaves this list alone does not show the same list again.
class WhatsNew {
  static const release = '1.39.0';

  static final items = <WhatsNewItem>[
    WhatsNewItem('✍️', () => tr.wnMyAdhkarTitle, () => tr.wnMyAdhkarBody),
    WhatsNewItem('📖', () => tr.wnBaqarahEveningTitle, () => tr.wnBaqarahEveningBody),
    WhatsNewItem('🕋', () => tr.wnAnimatedAdhanTitle, () => tr.wnAnimatedAdhanBody),
    WhatsNewItem('📍', () => tr.wnAutoLocationTitle, () => tr.wnAutoLocationBody),
    WhatsNewItem('📱', () => tr.wnAdhanScreenTitle, () => tr.wnAdhanScreenBody),
    WhatsNewItem('🍽️', () => tr.wnFastingTitle, () => tr.wnFastingBody),
    WhatsNewItem('💚', () => tr.wnDhikrRemindTitle, () => tr.wnDhikrRemindBody),
    WhatsNewItem('🕌', () => tr.wnAfterPrayerTitle, () => tr.wnAfterPrayerBody),
    WhatsNewItem('👥', () => tr.wnSahabaTitle, () => tr.wnSahabaBody),
    WhatsNewItem('🌿', () => tr.wnAnbiyaNasabTitle, () => tr.wnAnbiyaNasabBody),
    WhatsNewItem('🎨', () => tr.wnTajweedMushafTitle, () => tr.wnTajweedMushafBody),
    WhatsNewItem('🖋️', () => tr.wnQiraatTitle, () => tr.wnQiraatBody),
    WhatsNewItem('🧭', () => tr.wnTourFullTitle, () => tr.wnTourFullBody),
    WhatsNewItem('🎨', () => tr.wnTajweedTitle, () => tr.wnTajweedBody),
  ];
}
