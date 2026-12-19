import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'arbaeen_page.dart';
import 'asbab_page.dart';
import 'asma_page.dart';
import 'battery_guide_page.dart';
import 'companions_islam_page.dart';
import 'dhikr_reminders_page.dart';
import 'fiqh_page.dart';
import 'ghazawat_page.dart';
import 'hajj_page.dart';
import 'nasab_page.dart';
import 'sahaba_page.dart';
import 'anbiya_nasab_page.dart';
import 'occasions_page.dart';
import 'planner_page.dart';
import 'quiz_page.dart';
import 'ramadan_page.dart';
import 'qiraat_page.dart';
import 'ruqyah_page.dart';
import 'scholars_page.dart';
import 'seerah_page.dart';
import 'settings_page.dart';
import 'stats_page.dart';
import 'theme.dart';
import 'tile_grid.dart';
import 'tour_page.dart';
import 'zakat_page.dart';
import '../l10n/l10n.dart';

/// "More" tab: statistics, prophets' stories, Qibla and settings.
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    TileItem item(String icon, String title, String subtitle, Widget page) =>
        TileItem(icon, title, () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)), subtitle: subtitle);
    final guide = TileItem('📘', tr.moreGuide,
        () => launchUrl(Uri.parse('https://m-goma.github.io/mawaqeety/guide/'), mode: LaunchMode.externalApplication),
        subtitle: tr.moreGuideSub);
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
      appBar: AppBar(title: Text(tr.tabMore)),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        band(Icons.mosque_outlined, tr.moreBandSeerah),
        grid([
          item('🕌', tr.seerahTitle, tr.moreSeerahSub, const SeerahPage()),
          item('⚔️', tr.moreGhazawat, tr.moreGhazawatSub, const GhazawatPage()),
          item('🌳', tr.nasabTitle, tr.moreNasabSub, const NasabPage()),
          item('🤝', tr.companionsIslamTitle, tr.moreCompanionsIslamSub, const CompanionsIslamPage()),
          item('👥', tr.sahabaTitle, tr.moreSahabaSub, const SahabaPage()),
          item('🌿', tr.anbiyaNasabTitle, tr.moreAnbiyaNasabSub, const AnbiyaNasabPage()),
        ]),
        band(Icons.format_quote_outlined, tr.moreBandHadith),
        grid([
          item('📜', tr.arbaeenTitle, tr.moreArbaeenSub, const ArbaeenPage()),
          item('⚖️', tr.fiqhTitle, tr.moreFiqhSub, const FiqhPage()),
        ]),
        band(Icons.auto_stories_outlined, tr.moreBandQuran),
        grid([
          item('📖', tr.asbabTitle, tr.moreAsbabSub, const AsbabPage()),
          item('✨', tr.asmaTitle, tr.moreAsmaSub, const AsmaPage()),
          item('🛡️', tr.ruqyahTitle, tr.moreRuqyahSub, const RuqyahPage()),
          item('📚', tr.qiraatTitle, tr.moreQiraatSub, const QiraatReaderPage()),
        ]),
        band(Icons.event_note_outlined, tr.moreBandSeasons),
        grid([
          item('🌙', tr.ramadan, tr.moreRamadanSub, const RamadanPage()),
          item('🤍', tr.whiteDays, tr.moreWhiteDaysSub, const WhiteDaysPage()),
          item('🗓️', tr.occasionsTitle, tr.moreOccasionsSub, const OccasionsPage()),
          item('💰', tr.zakatTitle, tr.moreZakatSub, const ZakatPage()),
          item('🕋', tr.hajjTitle, tr.moreHajjSub, const HajjPage()),
          item('💚', tr.dhikrRemindersTitle, tr.moreDhikrRemindersSub, const DhikrRemindersPage()),
        ]),
        band(Icons.emoji_events_outlined, tr.moreBandLearn),
        grid([
          item('🏆', tr.quizTitle, tr.moreQuizSub, const QuizPage()),
          item('📊', tr.statsTitle, tr.moreStatsSub, const StatsPage()),
          item('🗒️', tr.plannerTitle, tr.morePlannerSub, const PlannerPage()),
          item('🎙️', tr.scholarsTitle, tr.moreScholarsSub, const ScholarsPage()),
        ]),
        band(Icons.tune, tr.moreBandApp),
        grid([
          item('⚙️', tr.settingsTitle, tr.moreSettingsSub, const SettingsPage()),
          item('🔋', tr.batteryTitle, tr.moreBatterySub, const BatteryGuidePage()),
          guide,
          item('🧭', tr.tourTitle, tr.moreTourSub, const TourPage()),
        ]),
      ]),
    );
  }
}
