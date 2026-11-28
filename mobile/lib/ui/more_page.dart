import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'arbaeen_page.dart';
import 'asbab_page.dart';
import 'asma_page.dart';
import 'battery_guide_page.dart';
import 'companions_islam_page.dart';
import 'fiqh_page.dart';
import 'ghazawat_page.dart';
import 'hajj_page.dart';
import 'nasab_page.dart';
import 'occasions_page.dart';
import 'planner_page.dart';
import 'quiz_page.dart';
import 'ramadan_page.dart';
import 'seerah_page.dart';
import 'settings_page.dart';
import 'stats_page.dart';
import 'theme.dart';
import 'tile_grid.dart';
import 'zakat_page.dart';

/// "More" tab: statistics, prophets' stories, Qibla and settings.
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    TileItem item(String icon, String title, String subtitle, Widget page) =>
        TileItem(icon, title, () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)), subtitle: subtitle);
    final guide = TileItem('📘', 'دليل الاستخدام',
        () => launchUrl(Uri.parse('https://m-goma.github.io/mawaqeety/guide/'), mode: LaunchMode.externalApplication),
        subtitle: 'شرح مصوّر وفيديو قصير');
    // A band with the group's name, then its tiles two per row.
    Widget band(IconData icon, String title) => Container(
          margin: const EdgeInsets.fromLTRB(14, 18, 14, 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: hero3D(radius: 14),
          child: Row(children: [
            Icon(icon, color: AppColors.goldLight, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ]),
        );
    // Two per row; names are never cut (two balanced lines if needed) and a row takes its tallest tile's height.
    Widget grid(List<TileItem> tiles) => TileGrid(
          items: tiles,
          columns: 2,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          spacing: 12,
          runSpacing: 12,
          minAspect: 1.45,
          emojiSize: 34 * UiScale.icon,
          gap: 8,
          tilePadding: EdgeInsets.fromLTRB(6, 12 * UiScale.icon, 6, 10 * UiScale.icon),
          titleStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('المزيد')),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        band(Icons.mosque_outlined, 'السيرة النبوية'),
        grid([
          item('🕌', 'السيرة النبوية', 'من المولد إلى الوفاة على خط زمني', const SeerahPage()),
          item('⚔️', 'غزوات النبي ﷺ', 'بدر وأحد والخندق وفتح مكة…', const GhazawatPage()),
          item('🌳', 'النسب الشريف', 'نسب النبي ﷺ وملتقى أنساب العشرة', const NasabPage()),
          item('🤝', 'كيف أسلم الصحابة', 'قصة إسلام العشرة المبشرين', const CompanionsIslamPage()),
        ]),
        band(Icons.format_quote_outlined, 'الحديث والفقه'),
        grid([
          item('📜', 'الأربعون النووية', 'جوامع الكلم مع فوائدها وتتبّع حفظك', const ArbaeenPage()),
          item('⚖️', 'فقه العبادات', 'من فتاوى إسلام ويب والأزهر ودار الإفتاء', const FiqhPage()),
        ]),
        band(Icons.auto_stories_outlined, 'القرآن والعقيدة'),
        grid([
          item('📖', 'أسباب النزول', 'الصحيحة من البخاري ومسلم، والمكي والمدني', const AsbabPage()),
          item('✨', 'أسماء الله الحسنى', 'تسعة وتسعون اسمًا بمعانيها', const AsmaPage()),
        ]),
        band(Icons.event_note_outlined, 'المواسم والعبادات'),
        grid([
          item('🌙', 'رمضان', 'الصيام والتراويح والتهجد', const RamadanPage()),
          item('🤍', 'الأيام البيض', '١٣ و١٤ و١٥ من كل شهر', const WhiteDaysPage()),
          item('🗓️', 'المناسبات والصيام', 'عرفة وعاشوراء والعيدان والاثنين والخميس', const OccasionsPage()),
          item('💰', 'حاسبة الزكاة', 'المال والذهب والفضة', const ZakatPage()),
          item('🕋', 'دليل الحج والعمرة', 'خطوة بخطوة مع الأدعية والمواقيت والخريطة', const HajjPage()),
        ]),
        band(Icons.emoji_events_outlined, 'تعلّم وتابع تقدّمك'),
        grid([
          item('🏆', 'مسابقات', 'أسئلة قصيرة من محتوى التطبيق بمصادرها', const QuizPage()),
          item('📊', 'إحصائياتي', 'صلواتك وأذكارك ووردك', const StatsPage()),
          item('🗒️', 'مخطط اليوم', 'مهامك مرتّبة تلقائيًا حول الصلوات', const PlannerPage()),
        ]),
        band(Icons.tune, 'التطبيق'),
        grid([
          item('⚙️', 'الإعدادات', 'المدينة والأذان والألوان', const SettingsPage()),
          item('🔋', 'الأذان لا يعمل؟', 'جرّب الأذان، وإعدادات البطارية والأذونات', const BatteryGuidePage()),
          guide,
        ]),
      ]),
    );
  }
}
