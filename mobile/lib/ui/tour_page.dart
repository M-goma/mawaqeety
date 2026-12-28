import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../data/help.dart';
import '../data/whats_new.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../services/intro.dart';
import 'settings_page.dart' show CityPickerPage;
import 'theme.dart';

/// A feature on a tour page: a small chip with an emoji and a name. Most chips are a help entry
/// (assets/data/help.json): the name is its `short` name and tapping it opens its `route`, so the tour never drifts
/// from the help. A few name a part of a page (word meanings in the verse sheet, the Qibla map…) with their own
/// label and a help route.
class TourChip {
  final String emoji;
  final String? help;
  final String Function()? label;
  final String? route;
  const TourChip(this.emoji, String this.help)
      : label = null,
        route = null;
  const TourChip.part(this.emoji, String Function() this.label, String this.route) : help = null;

  String name(HelpData? h) => label?.call() ?? h?.byId(help!)?.shortL ?? '';
  String? routeIn(HelpData? h) => route ?? h?.byId(help!)?.route;
}

/// One page of the welcome tour: a large illustration (a raised medallion with its emoji and three smaller ones
/// around it, or the app's logo), a title, one short line, and the chips of the features it introduces.
class TourSlide {
  final String emoji;
  final List<String> around;
  final bool logo;
  final String Function() title, body;
  final List<TourChip> chips;
  const TourSlide(this.emoji, this.around, this.title, this.body, this.chips, {this.logo = false});
}

/// «جولة في التطبيق» (App tour): opens by itself on first launch (services/intro.dart), and from More › App tour
/// and Settings › About.
///
/// IT INTRODUCES EVERY FEATURE: test/tour_test.dart fails when a help entry (and so a «المزيد» tile, a Home
/// shortcut or section, a Settings group or a tab) is on no page. Add a [TourChip] with the entry's id to the page
/// of its group (or a new page).
class TourPage extends StatefulWidget {
  const TourPage({super.key});

  static final slides = <TourSlide>[
    TourSlide('🕌', const ['📖', '🤲', '⏰'], () => tr.tourWelcomeTitle, () => tr.tourWelcomeBody, logo: true, const [
      TourChip('🏠', 'tab_home'),
      TourChip('⏰', 'tab_prayer'),
      TourChip('📖', 'tab_quran'),
      TourChip('🤲', 'tab_adhkar'),
      TourChip('🧩', 'tab_more'),
    ]),
    TourSlide('⏰', const ['🕌', '📅', '📍'], () => tr.tourPrayerTitle, () => tr.tourPrayerBody, const [
      TourChip('⏳', 'home_prayer'),
      TourChip('📅', 'monthly'),
      TourChip('📍', 'city'),
      TourChip('🧮', 'method'),
      TourChip('⏱️', 'adjust_times'),
      TourChip('🌙', 'hijri_adjust'),
      TourChip('❓', 'faq_times'),
    ]),
    TourSlide('🔊', const ['🔔', '🎙️', '🔋'], () => tr.tourAdhanTitle, () => tr.tourAdhanBody, [
      const TourChip('🕌', 'adhan'),
      const TourChip('🎙️', 'voice_alert'),
      const TourChip('🕋', 'adhan_scene'),
      TourChip.part('▶️', () => tr.tourChipTestAdhan, 'adhan_guide'),
      const TourChip('🔋', 'faq_adhan'),
      const TourChip('🔔', 'notifications'),
      const TourChip('📭', 'faq_notifications'),
      const TourChip('📗', 'home_kahf'),
    ]),
    TourSlide('📖', const ['🎧', '📻', '🎨'], () => tr.tourQuranTitle, () => tr.tourQuranBody, [
      const TourChip('📖', 'mushaf'),
      const TourChip('🖋️', 'qiraat'),
          const TourChip('🎨', 'tajweed_mushaf'),
      TourChip.part('🎨', () => tr.tourChipMushafColors, 'tab:quran'),
      TourChip.part('🔖', () => tr.tourChipBookmarks, 'tab:quran'),
      const TourChip('🎧', 'reciter'),
      const TourChip('📻', 'radio'),
    ]),
    TourSlide('💡', const ['📚', '🔊', '🧠'], () => tr.tourAyahTitle, () => tr.tourAyahBody, [
      const TourChip('📚', 'tafsir'),
      TourChip.part('🔤', () => tr.tourChipWordMeanings, 'tab:quran'),
      const TourChip('🌈', 'tajweed'),
      TourChip.part('🌐', () => tr.tourChipTranslation, 'tab:quran'),
      TourChip.part('🎙️', () => tr.tourChipShaarawi, 'tab:quran'),
      TourChip.part('🔊', () => tr.tourChipListen, 'tab:quran'),
      TourChip.part('🧠', () => tr.tourChipMemorize, 'hifz'),
    ]),
    TourSlide('🧠', const ['📗', '✨', '📖'], () => tr.tourHifzTitle, () => tr.tourHifzBody, const [
      TourChip('🧠', 'hifz'),
      TourChip('📗', 'khatma'),
      TourChip('📖', 'asbab'),
      TourChip('✨', 'asma'),
    ]),
    TourSlide('🤲', const ['📿', '🛡️', '🌅'], () => tr.tourAdhkarTitle, () => tr.tourAdhkarBody, const [
      TourChip('🌅', 'tab_adhkar'),
      TourChip('✍️', 'my_adhkar'),
      TourChip('🤲', 'hisn'),
      TourChip('🕌', 'after_prayer'),
      TourChip('📿', 'tasbeeh'),
      TourChip('🛡️', 'ruqyah'),
    ]),
    TourSlide('🧭', const ['🕋', '🗺️', '🕌'], () => tr.tourQiblaTitle, () => tr.tourQiblaBody, [
      const TourChip('🕋', 'qibla'),
      TourChip.part('🧭', () => tr.tourChipCompass, 'qibla'),
      TourChip.part('🗺️', () => tr.tourChipMap, 'qibla'),
      TourChip.part('🕌', () => tr.tourChipMosques, 'qibla'),
    ]),
    TourSlide('🕌', const ['⚔️', '🌳', '🗺️'], () => tr.tourSeerahTitle, () => tr.tourSeerahBody, const [
      TourChip('🕌', 'seerah'),
      TourChip('⚔️', 'ghazawat'),
      TourChip('🌳', 'nasab'),
      TourChip('🗺️', 'atlas'),
    ]),
    TourSlide('🐪', const ['🌿', '👥', '🌟'], () => tr.tourProphetsCompanionsTitle, () => tr.tourProphetsCompanionsBody, const [
      TourChip('🐪', 'prophets'),
      TourChip('🌿', 'anbiya_nasab'),
      TourChip('🌟', 'companions'),
      TourChip('👥', 'sahaba'),
      TourChip('🤝', 'companions_islam'),
    ]),
    TourSlide('📜', const ['⚖️', '📚', '💬'], () => tr.tourHadithTitle, () => tr.tourHadithBody, const [
      TourChip('📚', 'hadith'),
      TourChip('📜', 'arbaeen'),
      TourChip('⚖️', 'fiqh'),
      TourChip('💬', 'home_hadith'),
    ]),
    TourSlide('🌙', const ['🕋', '💰', '🗓️'], () => tr.tourSeasonsTitle, () => tr.tourSeasonsBody, const [
      TourChip('🌙', 'ramadan'),
      TourChip('🤍', 'white_days'),
      TourChip('🗓️', 'occasions'),
      TourChip('📅', 'calendar'),
      TourChip('💰', 'zakat'),
      TourChip('🕋', 'hajj'),
      TourChip('🍽️', 'fasting_times'),
      TourChip('💚', 'dhikr_reminders'),
    ]),
    TourSlide('💬', const ['❓', '📚', '✨'], () => tr.tourSabeelTitle, () => tr.tourSabeelBody, [
      const TourChip('💬', 'sabeel'),
      TourChip.part('❓', () => tr.tourChipHowTo, 'sabeel'),
      const TourChip('📘', 'guide'),
    ]),
    TourSlide('🏆', const ['🎙️', '🗒️', '📊'], () => tr.tourLearnTitle, () => tr.tourLearnBody, const [
      TourChip('🏆', 'quiz'),
      TourChip('🎙️', 'scholars'),
      TourChip('🗒️', 'planner'),
      TourChip('⏰', 'faq_planner_reminders'),
      TourChip('📊', 'stats'),
      TourChip('🌾', 'home_harvest'),
    ]),
    TourSlide('🏠', const ['🎨', '📱', '🧩'], () => tr.tourHomeTitle, () => tr.tourHomeBody, const [
      TourChip('🏠', 'home_customize'),
      TourChip('🧩', 'home_shortcuts'),
      TourChip('🎨', 'appearance'),
      TourChip('📱', 'widgets'),
    ]),
    TourSlide('📥', const ['🎧', '💾', '📶'], () => tr.tourOfflineTitle, () => tr.tourOfflineBody, const [
      TourChip('📥', 'downloads'),
      TourChip('📶', 'faq_offline'),
      TourChip('🗂️', 'faq_storage'),
      TourChip('💾', 'backup'),
    ]),
    TourSlide('🔒', const ['🌐', '📱', '🛡️'], () => tr.tourPrivacyTitle, () => tr.tourPrivacyBody, [
      const TourChip('🌐', 'language'),
      TourChip.part('🔤', () => tr.tourChipTranslation, 'tab:quran'),
      const TourChip('🎧', 'en_audio'),
      const TourChip('🔒', 'about'),
      const TourChip('⚙️', 'settings'),
      const TourChip('🔄', 'updates'),
    ]),
    TourSlide('✨', const ['🕌', '📖', '🤲'], () => tr.tourDoneTitle, () => tr.tourDoneBody, const [
      TourChip('🧭', 'tour'),
      TourChip('📘', 'guide'),
      TourChip('💚', 'sadaqah'),
    ]),
  ];

  @override
  State<TourPage> createState() => _TourPageState();
}

class _TourPageState extends State<TourPage> {
  final _pages = PageController();
  int _index = 0;
  HelpData? _help = HelpData.cached;

  bool get _last => _index == TourPage.slides.length - 1;

  @override
  void initState() {
    super.initState();
    if (_help == null) {
      HelpData.load().then((h) {
        if (mounted) setState(() => _help = h);
      }, onError: (_) {/* no chips: the pages still read well */});
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    // Seen (finished, skipped or closed with Back): it does not open by itself again until the tour version grows.
    if (app.ready && (!app.settings.tourSeen || app.settings.tourVersion < Intro.tourVersion)) {
      unawaited(app.update((s) {
        s.tourSeen = true;
        s.tourVersion = Intro.tourVersion;
      }, reschedule: false));
    }
    super.dispose();
  }

  void _go(int i) => _pages.animateToPage(i, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);

  void _chooseCity() {
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(MaterialPageRoute(builder: (_) => const CityPickerPage()));
  }

  /// A chip opens its feature once the tour has closed.
  void _open(String route) {
    final nav = Navigator.of(context);
    nav.pop();
    unawaited(openHelpRoute(nav.context, route));
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final p = AppColors.current;
    final n = TourPage.slides.length;
    final cityPending = app.ready && !app.settings.placeChosen;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? [Color.lerp(p.bg, p.primary, 0.16)!, p.bg]
                : [Color.lerp(p.lightBg, p.primary, 0.10)!, p.lightBg],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            // Progress (a thin bar and "3 of 17") and Skip (hidden on the last page, which has «ابدأ»).
            SizedBox(
              height: 52,
              child: Row(children: [
                const SizedBox(width: 20),
                Expanded(
                  child: Semantics(
                    label: tr.tourPageOf(Arabic.digits(_index + 1), Arabic.digits(n)),
                    excludeSemantics: true,
                    child: Row(children: [
                      Expanded(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: (_index + 1) / n),
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: v,
                              minHeight: 6,
                              color: AppColors.gold,
                              backgroundColor: dark ? Colors.white12 : Colors.black12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        tr.tourPageOf(Arabic.digits(_index + 1), Arabic.digits(n)),
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: dark ? Colors.white70 : Colors.black54),
                      ),
                    ]),
                  ),
                ),
                AnimatedOpacity(
                  opacity: _last ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4, end: 8),
                    child: TextButton(
                      onPressed: _last ? null : () => Navigator.of(context).pop(),
                      child: Text(tr.tourSkip, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ]),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: n,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _SlideView(TourPage.slides[i], help: _help, onOpen: _open),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: _last
                  ? Column(mainAxisSize: MainAxisSize.min, children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(tr.tourStart, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      if (cityPending)
                        TextButton.icon(
                          onPressed: _chooseCity,
                          icon: const Icon(Icons.location_on_outlined, size: 20),
                          label: Text(tr.tourChooseCity),
                        ),
                    ])
                  : Row(children: [
                      // Back / Next: the arrows follow the reading direction (right-to-left in Arabic).
                      AnimatedOpacity(
                        opacity: _index == 0 ? 0 : 1,
                        duration: const Duration(milliseconds: 200),
                        child: TextButton.icon(
                          onPressed: _index == 0 ? null : () => _go(_index - 1),
                          icon: const Icon(Icons.arrow_back, size: 20),
                          label: Text(tr.tourBack),
                        ),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () => _go(_index + 1),
                        icon: const Icon(Icons.arrow_forward, size: 20),
                        label: Text(tr.tourNext, style: const TextStyle(fontWeight: FontWeight.w700)),
                        iconAlignment: IconAlignment.end,
                      ),
                    ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  final TourSlide slide;
  final HelpData? help;
  final void Function(String route) onOpen;
  const _SlideView(this.slide, {required this.help, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final chips = [
      for (final c in slide.chips)
        if (c.name(help) case final name when name.isNotEmpty) (c, name),
    ];
    return LayoutBuilder(builder: (context, c) {
      final art = math.min(c.maxWidth * 0.56, c.maxHeight * 0.34).clamp(120.0, 240.0);
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            _Medallion(slide, size: art),
            SizedBox(height: art * 0.10),
            Text(
              slide.title(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.gold, height: 1.4),
            ),
            const SizedBox(height: 8),
            Text(
              slide.body(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15.5, height: 1.7, color: dark ? Colors.white.withValues(alpha: 0.88) : null),
            ),
            if (chips.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (chip, name) in chips)
                    _FeatureChip(
                      emoji: chip.emoji,
                      name: name,
                      onTap: switch (chip.routeIn(help)) {
                        final r? when r != 'tour' => () => onOpen(r),
                        _ => null,
                      },
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                tr.tourHint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: dark ? Colors.white54 : Colors.black45),
              ),
            ],
            const SizedBox(height: 8),
          ]),
        ),
      );
    });
  }
}

/// A feature on a tour page: a raised pill with its emoji and short name; tapping it closes the tour and opens it.
class _FeatureChip extends StatelessWidget {
  final String emoji, name;
  final VoidCallback? onTap;
  const _FeatureChip({required this.emoji, required this.name, this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = AppColors.current;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final top = dark ? Color.lerp(p.surface2, Colors.white, 0.10)! : p.lightSurface;
    final bottom = dark ? Color.lerp(p.surface, Colors.black, 0.18)! : Color.lerp(p.lightSurface, p.primary, 0.07)!;
    final r = BorderRadius.circular(20);
    return Semantics(
      button: onTap != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, bottom]),
          border: Border.all(color: AppColors.gold.withValues(alpha: dark ? 0.35 : 0.45)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: dark ? 0.45 : 0.12), blurRadius: 6, offset: const Offset(0, 3)),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: r,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 12, 6),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.3)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// The page's illustration: a raised gradient disc with a gold rim, its big emoji (or the logo), and three small
/// raised tiles around it.
class _Medallion extends StatelessWidget {
  final TourSlide slide;
  final double size;
  const _Medallion(this.slide, {required this.size});

  @override
  Widget build(BuildContext context) {
    final disc = size * 0.68;
    final p = AppColors.current;
    // Where the small tiles sit (fractions of the box), clockwise from the top end.
    const spots = [Alignment(0.92, -0.78), Alignment(-0.96, -0.30), Alignment(0.80, 0.86)];
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        // Soft glow behind the disc.
        Container(
          width: size * 0.95,
          height: size * 0.95,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [p.accent.withValues(alpha: 0.22), p.accent.withValues(alpha: 0)]),
          ),
        ),
        Container(
          width: disc,
          height: disc,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: p.hero),
            border: Border.all(color: AppColors.goldLight, width: 3),
            boxShadow: const [
              BoxShadow(color: Color(0x99000000), blurRadius: 26, offset: Offset(0, 14)),
              BoxShadow(color: Color(0x4D000000), blurRadius: 0, offset: Offset(0, 4)),
            ],
          ),
          child: Stack(alignment: Alignment.center, fit: StackFit.expand, children: [
            // A shine on the upper half.
            Positioned(
              top: disc * 0.05,
              left: disc * 0.15,
              right: disc * 0.15,
              child: Container(
                height: disc * 0.34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(disc),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white.withValues(alpha: 0.22), Colors.white.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
            Center(
              child: slide.logo
                  ? Image.asset('assets/images/logo.png', width: disc * 0.56)
                  : Text(slide.emoji, style: TextStyle(fontSize: disc * 0.42)),
            ),
          ]),
        ),
        for (var i = 0; i < slide.around.length && i < spots.length; i++)
          Align(
            alignment: spots[i],
            child: Tile3D(gold: i == 1, size: size * 0.22, child: Text(slide.around[i], style: TextStyle(fontSize: size * 0.11))),
          ),
      ]),
    );
  }
}

/// Opens the tour; it is marked as seen when it closes.
Future<void> openTour(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const TourPage()));

/// «ما الجديد» (What's new): the latest features ([WhatsNew.items]), with a link to the tour.
Future<void> showWhatsNew(BuildContext context, {String version = ''}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheet) => _WhatsNewSheet(version: version, onTour: () {
      Navigator.of(sheet).pop();
      openTour(context);
    }),
  );
}

class _WhatsNewSheet extends StatelessWidget {
  final String version;
  final VoidCallback onTour;
  const _WhatsNewSheet({required this.version, required this.onTour});

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.sizeOf(context).height * 0.82;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(children: [
            Tile3D(gold: true, size: 48, child: const Text('✨', style: TextStyle(fontSize: 24))),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr.whatsNewTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                if (version.isNotEmpty)
                  Text(tr.whatsNewVersion(version), style: TextStyle(fontSize: 13, color: AppColors.gold)),
              ]),
            ),
          ]),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            children: [
              for (final it in WhatsNew.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tile3D(size: 40, child: Text(it.emoji, style: const TextStyle(fontSize: 20))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(it.title(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                        Text(it.body(), style: const TextStyle(fontSize: 13, height: 1.6)),
                      ]),
                    ),
                  ]),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: Row(children: [
            TextButton.icon(
              onPressed: onTour,
              icon: const Icon(Icons.explore_outlined, size: 20),
              label: Text(tr.whatsNewShowTour),
            ),
            const Spacer(),
            FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr.whatsNewOk)),
          ]),
        ),
      ]),
    );
  }
}

/// At launch (from HomeShell, after the notification permission request): the tour on first install, or
/// «ما الجديد» once after an update; then the running version is remembered. Never in the way of the prayer times:
/// Home is already built and the alarms are scheduled meanwhile.
Future<void> runIntro(BuildContext context) async {
  if (!app.ready) return;
  String current = '';
  try {
    current = (await app.updater.info()).version;
  } catch (_) {/* unknown version: only the tour logic applies */}
  if (!context.mounted) return;
  final s = app.settings;
  final step = Intro.next(s, current);
  if (current.isNotEmpty && s.lastSeenVersion != current) {
    await app.update((x) => x.lastSeenVersion = current, reschedule: false);
  }
  if (!context.mounted) return;
  switch (step) {
    case IntroStep.tour:
      await openTour(context);
    case IntroStep.whatsNew:
      await showWhatsNew(context, version: current);
    case IntroStep.none:
      break;
  }
}
