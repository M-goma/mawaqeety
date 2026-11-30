import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../data/whats_new.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../services/intro.dart';
import 'settings_page.dart' show CityPickerPage;
import 'theme.dart';

/// One page of the welcome tour: a large illustration (a raised medallion with its emoji and three smaller ones
/// around it, or the app's logo), a title and one or two short lines.
class TourSlide {
  final String emoji;
  final List<String> around;
  final bool logo;
  final String Function() title, body;
  const TourSlide(this.emoji, this.around, this.title, this.body, {this.logo = false});
}

/// «جولة في التطبيق» (App tour): opens by itself on first launch (services/intro.dart), and from More › App tour
/// and Settings › About.
class TourPage extends StatefulWidget {
  const TourPage({super.key});

  static final slides = <TourSlide>[
    TourSlide('🕌', const ['📖', '🤲', '⏰'], () => tr.tourWelcomeTitle, () => tr.tourWelcomeBody, logo: true),
    TourSlide('⏰', const ['🔊', '🔔', '🌙'], () => tr.tourPrayerTitle, () => tr.tourPrayerBody),
    TourSlide('📖', const ['🎧', '💡', '🧠'], () => tr.tourQuranTitle, () => tr.tourQuranBody),
    TourSlide('💬', const ['❓', '📚', '✨'], () => tr.tourSabeelTitle, () => tr.tourSabeelBody),
    TourSlide('🕋', const ['🕌', '🗒️', '🎙️'], () => tr.tourMoreTitle, () => tr.tourMoreBody),
    TourSlide('🏠', const ['🛡️', '📿', '🧭'], () => tr.tourHomeTitle, () => tr.tourHomeBody),
    TourSlide('🔒', const ['🌐', '📱', '🛡️'], () => tr.tourPrivacyTitle, () => tr.tourPrivacyBody),
    TourSlide('✨', const ['🕌', '📖', '🤲'], () => tr.tourDoneTitle, () => tr.tourDoneBody),
  ];

  @override
  State<TourPage> createState() => _TourPageState();
}

class _TourPageState extends State<TourPage> {
  final _pages = PageController();
  int _index = 0;

  bool get _last => _index == TourPage.slides.length - 1;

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
            // Skip (hidden on the last page, which has «ابدأ»).
            SizedBox(
              height: 52,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AnimatedOpacity(
                  opacity: _last ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: TextButton(
                      onPressed: _last ? null : () => Navigator.of(context).pop(),
                      child: Text(tr.tourSkip, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: n,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _SlideView(TourPage.slides[i]),
              ),
            ),
            Semantics(
              label: tr.tourPageOf(Arabic.digits(_index + 1), Arabic.digits(n)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < n; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: i == _index ? AppColors.gold : (dark ? Colors.white24 : Colors.black26),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 18),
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
  const _SlideView(this.slide);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(builder: (context, c) {
      final art = math.min(c.maxWidth * 0.72, c.maxHeight * 0.52).clamp(150.0, 300.0);
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            _Medallion(slide, size: art),
            SizedBox(height: art * 0.14),
            Text(
              slide.title(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700, color: AppColors.gold, height: 1.4),
            ),
            const SizedBox(height: 12),
            Text(
              slide.body(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.8, color: dark ? Colors.white.withValues(alpha: 0.88) : null),
            ),
          ]),
        ),
      );
    });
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
