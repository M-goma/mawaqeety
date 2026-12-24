import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/arabic.dart';

import '../core/methods.dart';
import '../core/prayer_calculator.dart';
import '../core/settings.dart';
import '../data/help.dart' show HelpData;
import '../main.dart';
import 'adhan_preview_page.dart';
import 'battery_guide_page.dart';
import 'dhikr_reminders_page.dart';
import 'quran_pages.dart' show EnglishAudioTile, ReciterTile;
import 'home_layout.dart';
import 'qiraat_page.dart';
import 'theme.dart';
import 'tour_page.dart' show openTour, showWhatsNew;
import '../l10n/l10n.dart';

class SettingsPage extends StatefulWidget {
  /// A group to scroll to («الأذان»), from a help entry (route «settings:الأذان»).
  final String? focus;
  const SettingsPage({super.key, this.focus});

  /// The groups' titles, in order (help routes «settings:…» and test/help_test.dart use them).
  static const sections = [
    'اللغة', 'الموقع', 'طريقة الحساب', 'تعديل المواقيت يدويًا (دقائق)', 'التنبيهات', 'الأذان', 'التلاوة', 'المظهر',
    'النسخ الاحتياطي', 'التحديثات', 'حول التطبيق', 'صدقة جارية',
  ];

  /// A group's title in the interface language (the Arabic title is its id).
  static String sectionLabel(String id) => switch (id) {
        'اللغة' => tr.langSection,
        'الموقع' => tr.secLocation,
        'طريقة الحساب' => tr.secMethod,
        'تعديل المواقيت يدويًا (دقائق)' => tr.secAdjust,
        'التنبيهات' => tr.secNotifications,
        'الأذان' => tr.secAdhan,
        'التلاوة' => tr.secRecitation,
        'المظهر' => tr.secAppearance,
        'النسخ الاحتياطي' => tr.secBackup,
        'التحديثات' => tr.secUpdates,
        'حول التطبيق' => tr.secAbout,
        'صدقة جارية' => tr.secSadaqah,
        _ => id,
      };

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _keys = <String, GlobalKey>{};

  /// A group's header, keyed so [SettingsPage.focus] can scroll to it.
  Widget _h(String text, IconData icon) => _Header(text, icon, key: _keys.putIfAbsent(text, GlobalKey.new));

  @override
  void initState() {
    super.initState();
    final f = widget.focus;
    if (f == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // The list builds lazily: step down until the header is built, then bring it to the top.
      for (var i = 0; i < 12 && mounted; i++) {
        final c = _keys[f]?.currentContext;
        if (c != null && c.mounted) {
          await Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 300));
          return;
        }
        final pos = _scroll.hasClients ? _scroll.position : null;
        if (pos == null) return;
        _scroll.jumpTo((pos.pixels + pos.viewportDimension * 0.8).clamp(0, pos.maxScrollExtent));
        await Future<void>.delayed(const Duration(milliseconds: 16));
      }
    });
  }

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([app, app.adhan]),
      builder: (context, _) {
        final s = app.settings;
        return Scaffold(
          appBar: AppBar(title: Text(tr.settingsTitle)),
          body: ListView(controller: _scroll, padding: const EdgeInsets.only(bottom: 32), children: [
            _h('اللغة', Icons.translate),
            Card3D(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: 'ar', label: Text(tr.langArabic)),
                    ButtonSegment(value: 'en', label: Text(tr.langEnglish)),
                  ],
                  selected: {s.language},
                  showSelectedIcon: false,
                  onSelectionChanged: (v) => app.update((x) => x.language = v.first),
                ),
              ),
            ),
            _h('الموقع', Icons.place_outlined),
            Card3D(
              child: ListTile(
                title: Text(s.place.display, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${s.place.lat.toStringAsFixed(3)}°, ${s.place.lng.toStringAsFixed(3)}° • ${s.place.tz}',
                    textDirection: TextDirection.ltr),
                trailing: const Icon(Icons.edit_location_alt_outlined),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CityPickerPage())),
              ),
            ),
            if (!kIsWeb)
              Card3D(
                child: SwitchListTile(
                  secondary: const Icon(Icons.my_location),
                  title: Text(tr.autoLocation),
                  subtitle: Text(tr.autoLocationSub, style: TextStyle(fontSize: 12)),
                  value: s.autoLocation,
                  onChanged: (v) async {
                    await app.update((x) => x.autoLocation = v, reschedule: false);
                    if (!v) return;
                    // Turning it on asks for the permission once and takes the current location now.
                    final err = await app.detectLocation();
                    if (!context.mounted) return;
                    if (err != null) {
                      await app.update((x) => x.autoLocation = false, reschedule: false);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                    }
                  },
                ),
              ),
            _h('طريقة الحساب', Icons.calculate_outlined),
            Card3D(
              child: Column(children: [
                _Dropdown<MethodId>(
                  label: tr.calcMethod,
                  value: s.method,
                  items: {for (final m in CalculationMethod.all) m.id: m.label},
                  onChanged: (v) => app.update((x) => x.method = v),
                ),
                _Dropdown<AsrMadhab>(
                  label: tr.asr,
                  value: s.madhab,
                  items: {AsrMadhab.shafii: tr.madhabShafii, AsrMadhab.hanafi: tr.madhabHanafi},
                  onChanged: (v) => app.update((x) => x.madhab = v),
                ),
                _Dropdown<HighLatitudeRule>(
                  label: tr.highLatitudes,
                  value: s.highLat,
                  items: {
                    HighLatitudeRule.angleBased: tr.highLatAngle,
                    HighLatitudeRule.oneSeventh: tr.highLatSeventh,
                    HighLatitudeRule.middleOfNight: tr.highLatMiddle,
                    HighLatitudeRule.none: tr.none,
                  },
                  onChanged: (v) => app.update((x) => x.highLat = v),
                ),
                ListTile(
                  title: Text(tr.hijriAdjust),
                  trailing: _Stepper(value: s.hijriAdjust, min: -2, max: 2, onChanged: (v) => app.update((x) => x.hijriAdjust = v)),
                ),
              ]),
            ),
            _h('تعديل المواقيت يدويًا (دقائق)', Icons.tune),
            Card3D(
              child: Column(children: [
                for (final p in Prayer.values)
                  ListTile(
                    dense: true,
                    title: Text(p.label),
                    trailing: _Stepper(value: s.adjust[p] ?? 0, min: -30, max: 30, onChanged: (v) => app.update((x) => x.adjust[p] = v)),
                  ),
              ]),
            ),
            _h('التنبيهات', Icons.notifications_outlined),
            Card3D(
              child: Column(children: [
                for (final p in Prayer.values)
                  SwitchListTile(
                    dense: true,
                    title: Text(tr.prayerAlert(p.label)),
                    value: s.notify[p] ?? false,
                    onChanged: (v) => app.update((x) => x.notify[p] = v),
                  ),
                if (Theme.of(context).platform == TargetPlatform.android)
                  SwitchListTile(
                    title: Text(tr.ongoingCountdown),
                    subtitle: Text(tr.ongoingCountdownSub, style: TextStyle(fontSize: 12)),
                    value: s.ongoingCountdown,
                    onChanged: (v) => app.update((x) => x.ongoingCountdown = v),
                  ),
                if (Theme.of(context).platform == TargetPlatform.android)
                  SwitchListTile(
                    title: Text(tr.prayerCheck),
                    subtitle: Text(tr.prayerCheckSub, style: TextStyle(fontSize: 12)),
                    value: s.prayerCheck,
                    onChanged: (v) => app.update((x) => x.prayerCheck = v),
                  ),
                SwitchListTile(
                  title: Text(tr.kahfReminder),
                  subtitle: Text(tr.kahfReminderSub, style: TextStyle(fontSize: 12)),
                  value: s.fridayKahf,
                  onChanged: (v) => app.update((x) => x.fridayKahf = v),
                ),
                SwitchListTile(
                  title: Text(tr.fridayHourReminder),
                  subtitle: Text(tr.fridayHourSub, style: TextStyle(fontSize: 12)),
                  value: s.fridayHour,
                  onChanged: (v) => app.update((x) => x.fridayHour = v),
                ),
                ListTile(
                  leading: const Text('💚', style: TextStyle(fontSize: 22)),
                  title: Text(tr.dhikrRemindersTitle),
                  subtitle: Text(tr.dhikrRemindersSettings, style: TextStyle(fontSize: 12)),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DhikrRemindersPage()))
                      .then((_) => setState(() {})),
                ),
                SwitchListTile(
                  title: Text(tr.suhoorReminder(Arabic.minutes(s.suhoorMinutes))),
                  subtitle: Text(tr.fastingRemindersSettings, style: TextStyle(fontSize: 12)),
                  value: s.suhoorReminder,
                  onChanged: (v) => app.update((x) => x.suhoorReminder = v),
                ),
                SwitchListTile(
                  title: Text(tr.iftarReminder),
                  value: s.iftarReminder,
                  onChanged: (v) => app.update((x) => x.iftarReminder = v),
                ),
                if (Theme.of(context).platform == TargetPlatform.android)
                  _Dropdown<String>(
                    label: tr.widgetStyle,
                    value: s.widgetStyle,
                    items: {
                      'clock': tr.widgetClock,
                      'cell': tr.widgetCell,
                      'countdown': tr.widgetCountdown,
                    },
                    onChanged: (v) async {
                      await app.update((x) => x.widgetStyle = v, reschedule: false);
                      await app.widgets.update(app);
                    },
                  ),
                _Dropdown<int>(
                  label: tr.preAlert,
                  value: s.preAlertMinutes,
                  items: {0: tr.preAlertOff, 5: tr.min5, 10: tr.min10, 15: tr.min15, 20: tr.min20, 30: tr.min30},
                  onChanged: (v) => app.update((x) => x.preAlertMinutes = v),
                ),
              ]),
            ),
            _h('الأذان', Icons.volume_up_outlined),
            Card3D(
              child: Column(children: [
                SwitchListTile(
                  title: Text(Theme.of(context).platform == TargetPlatform.android ? tr.adhanAndroid : tr.adhanWeb),
                  subtitle: Theme.of(context).platform == TargetPlatform.android
                      ? Text(tr.adhanAndroidSub, style: TextStyle(fontSize: 12))
                      : null,
                  value: s.adhanEnabled,
                  // Android: re-plan the native adhans.
                  onChanged: (v) => app.update((x) => x.adhanEnabled = v),
                ),
                // What plays at prayer time: the full adhan or Mazen's short spoken alert.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(tr.atPrayerTime, style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: 'full', icon: Icon(Icons.mosque_outlined), label: Text(tr.adhanFull)),
                        ButtonSegment(value: 'voice', icon: Icon(Icons.record_voice_over_outlined), label: Text(tr.voiceAlert)),
                      ],
                      selected: {s.adhanMode},
                      onSelectionChanged: s.adhanEnabled ? (v) => app.update((x) => x.adhanMode = v.first) : null,
                    ),
                    if (s.adhanMode == 'voice') ...[
                      const SizedBox(height: 8),
                      Text(
                        s.preAlertMinutes > 0
                            ? tr.voiceAlertDescPre(Arabic.minutes(s.preAlertMinutes))
                            : tr.voiceAlertDesc,
                        style: TextStyle(fontSize: 12.5, height: 1.6, color: Theme.of(context).hintColor),
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          icon: const Icon(Icons.play_circle_outline),
                          label: Text(tr.listenAlert),
                          onPressed: () async {
                            await app.adhan.playAlert(Prayer.dhuhr, near: true);
                            await Future.delayed(const Duration(milliseconds: 2600));
                            await app.adhan.playAlert(Prayer.dhuhr, near: false);
                          },
                        ),
                      ),
                    ],
                  ]),
                ),
                if (Theme.of(context).platform == TargetPlatform.android) ...[
                  SwitchListTile(
                    secondary: const Icon(Icons.volume_off_outlined),
                    title: Text(tr.adhanSilent),
                    subtitle: Text(tr.adhanSilentSub, style: TextStyle(fontSize: 12)),
                    value: s.adhanSilent,
                    onChanged: s.adhanEnabled ? (v) => app.update((x) => x.adhanSilent = v) : null,
                  ),
                  SwitchListTile(
                    secondary: const Text('📱', style: TextStyle(fontSize: 22)),
                    title: Text(tr.adhanFlip),
                    value: s.adhanFlip,
                    onChanged: s.adhanEnabled ? (v) => app.update((x) => x.adhanFlip = v) : null,
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.power_settings_new),
                    title: Text(tr.adhanPower),
                    value: s.adhanPower,
                    onChanged: s.adhanEnabled ? (v) => app.update((x) => x.adhanPower = v) : null,
                  ),
                  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
                    SwitchListTile(
                      secondary: const Icon(Icons.fullscreen),
                      title: Text(tr.adhanFullScreen),
                      subtitle: Text(tr.adhanFullScreenSub, style: TextStyle(fontSize: 12)),
                      value: s.adhanFullScreen,
                      onChanged: s.adhanEnabled ? (v) => app.update((x) => x.adhanFullScreen = v) : null,
                    ),
                    if (s.adhanEnabled && s.adhanFullScreen) const _FullScreenPermission(),
                    SwitchListTile(
                      secondary: const Text('🕋', style: TextStyle(fontSize: 22)),
                      title: Text(tr.adhanAnimated),
                      subtitle: Text(tr.adhanAnimatedSub, style: TextStyle(fontSize: 12)),
                      value: s.adhanAnimated,
                      onChanged: s.adhanEnabled && s.adhanFullScreen ? (v) => app.update((x) => x.adhanAnimated = v) : null,
                    ),
                  ],
                  ListTile(
                    leading: const Icon(Icons.play_circle_outline),
                    title: Text(tr.adhanPreview),
                    subtitle: Text(tr.adhanPreviewSub, style: TextStyle(fontSize: 12)),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdhanPreviewPage())),
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_library_outlined),
                    title: Text(tr.adhanPhotos),
                    subtitle: Text(tr.adhanPhotosSub, style: TextStyle(fontSize: 12)),
                    onTap: () => showAdhanPhotoCredits(context),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.menu_book_outlined),
                    title: Text(tr.flipStopsAudio),
                    subtitle: Text(tr.flipStopsAudioSub, style: TextStyle(fontSize: 12)),
                    value: s.flipStopsAudio,
                    onChanged: (v) => app.update((x) => x.flipStopsAudio = v, reschedule: false),
                  ),
                ],
                const AdhanTestTile(),
                ListTile(
                  leading: const Icon(Icons.battery_alert_outlined),
                  title: Text(tr.adhanNotWorking),
                  subtitle: Text(tr.adhanNotWorkingSub, style: TextStyle(fontSize: 12)),
                  trailing: ChevronIcon(Icons.chevron_left),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BatteryGuidePage())),
                ),
                _VoiceTile(label: tr.adhanVoice, id: s.adhanId, fajr: false,
                    onChanged: (v) => app.update((x) => x.adhanId = v, reschedule: false)),
                _VoiceTile(label: tr.fajrAdhan, id: s.fajrAdhanId, fajr: true,
                    onChanged: (v) => app.update((x) => x.fajrAdhanId = v, reschedule: false)),
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text(
                      tr.webAdhanNote,
                      style: TextStyle(fontSize: 12)),
                ),
              ]),
            ),
            _h('التلاوة', Icons.record_voice_over_outlined),
            const ReciterTile(margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6)),
            const EnglishAudioTile(margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6)),
            const QiraatTile(margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6)),
            _h('المظهر', Icons.palette_outlined),
            Card3D(
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.dashboard_customize_outlined),
                  title: Text(tr.homeCustomizeTitle),
                  subtitle: Text(tr.homeCustomizeSub, style: TextStyle(fontSize: 12)),
                  trailing: ChevronIcon(Icons.chevron_left),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HomeCustomizePage())),
                ),
                _Dropdown<ThemeChoice>(
                  label: tr.themeMode,
                  value: s.theme,
                  items: {ThemeChoice.dark: tr.themeDark, ThemeChoice.light: tr.themeLight, ThemeChoice.system: tr.themeSystem},
                  onChanged: (v) => app.update((x) => x.theme = v, reschedule: false),
                ),
                _PalettePicker(
                  selected: s.palette,
                  onChanged: (id) => app.update((x) => x.palette = id, reschedule: false).then((_) => app.widgets.update(app)),
                ),
                SwitchListTile(title: Text(tr.use24h), value: s.use24h,
                    onChanged: (v) => app.update((x) => x.use24h = v)),
              ]),
            ),
            Card3D(
              child: ListTile(
                title: Text(tr.displaySize),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SegmentedButton<int>(
                    segments: [
                      ButtonSegment(value: 0, label: Text(tr.sizeSmall)),
                      ButtonSegment(value: 1, label: Text(tr.sizeMedium)),
                      ButtonSegment(value: 2, label: Text(tr.sizeLarge)),
                    ],
                    selected: {s.iconSize},
                    showSelectedIcon: false,
                    onSelectionChanged: (v) => app.update((x) => x.iconSize = v.first, reschedule: false),
                  ),
                ),
              ),
            ),
            _h('النسخ الاحتياطي', Icons.backup_outlined),
            Card3D(
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.upload_file),
                  title: Text(tr.backupSave),
                  subtitle: Text(tr.backupSaveSub, style: TextStyle(fontSize: 12)),
                  onTap: () => exportBackup(context),
                ),
                ListTile(
                  leading: const Icon(Icons.restore),
                  title: Text(tr.backupRestore),
                  subtitle: Text(tr.backupRestoreSub, style: TextStyle(fontSize: 12)),
                  onTap: () => importBackup(context),
                ),
              ]),
            ),
            _h('التحديثات', Icons.system_update_outlined),
            const _UpdateCard(),
            _h('حول التطبيق', Icons.info_outline),
            Card3D(
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.explore_outlined),
                  title: Text(tr.tourTitle),
                  subtitle: Text(tr.moreTourSub, style: const TextStyle(fontSize: 12)),
                  onTap: () => openTour(context),
                ),
                ListTile(
                  leading: const Icon(Icons.new_releases_outlined),
                  title: Text(tr.whatsNewSettings),
                  subtitle: Text(tr.whatsNewSettingsSub, style: const TextStyle(fontSize: 12)),
                  onTap: () async {
                    final version = (await app.updater.info()).version;
                    if (context.mounted) await showWhatsNew(context, version: version);
                  },
                ),
              ]),
            ),
            Card3D(
              child: ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(tr.privacyPolicy),
                subtitle: Text(tr.privacySub, style: TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.open_in_new, size: 20),
                onTap: () => launchUrl(Uri.parse(HelpData.privacyUrl), mode: LaunchMode.externalApplication),
              ),
            ),
            Card3D(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  tr.aboutText,
                  style: TextStyle(height: 1.7, fontSize: 13),
                ),
              ),
            ),
            // A dedication: the app is a sadaqah jariyah; all we ask is du'a.
            _h('صدقة جارية', Icons.volunteer_activism_outlined),
            Card3D(
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.gold.withValues(alpha: 0.14), Colors.transparent],
                  ),
                ),
                child: Column(children: [
                  const Text('🤲', style: TextStyle(fontSize: 34)),
                  const SizedBox(height: 8),
                  Text(tr.sadaqahText, textAlign: TextAlign.center, style: const TextStyle(height: 1.9, fontSize: 15)),
                  const SizedBox(height: 10),
                  Text(tr.sadaqahAsk, textAlign: TextAlign.center,
                      style: TextStyle(height: 1.7, fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.gold)),
                ]),
              ),
            ),
          ]),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  final IconData icon;
  const _Header(this.text, this.icon, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
        child: Row(children: [
          Icon(icon, color: AppColors.gold, size: 20),
          const SizedBox(width: 8),
          Text(SettingsPage.sectionLabel(text), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        ]),
      );
}

class _Dropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;
  const _Dropdown({required this.label, required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) => ListTile(
        title: Text(label),
        subtitle: DropdownButton<T>(
          isExpanded: true,
          value: items.containsKey(value) ? value : items.keys.first,
          underline: const SizedBox.shrink(),
          items: [for (final e in items.entries) DropdownMenuItem(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis))],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      );
}

class _Stepper extends StatelessWidget {
  final int value, min, max;
  final ValueChanged<int> onChanged;
  const _Stepper({required this.value, required this.min, required this.max, required this.onChanged});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: value > min ? () => onChanged(value - 1) : null),
        SizedBox(width: 32, child: Text(value > 0 ? '+$value' : '$value', textAlign: TextAlign.center, textDirection: TextDirection.ltr)),
        IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: value < max ? () => onChanged(value + 1) : null),
      ]);
}

class _VoiceTile extends StatelessWidget {
  final String label, id;
  final bool fajr;
  final ValueChanged<String> onChanged;
  const _VoiceTile({required this.label, required this.id, required this.fajr, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final v = app.repo.voice(id);
    final playing = app.adhan.playingId == id;
    return ListTile(
      title: Text(label),
      subtitle: Text(v?.label ?? '-', style: TextStyle(color: AppColors.gold)),
      onTap: () async {
        final picked = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => VoicePickerPage(selected: id, fajrFirst: fajr)));
        if (picked != null) onChanged(picked);
      },
      trailing: IconButton(
        icon: Icon(playing ? Icons.stop_circle_outlined : Icons.play_circle_outline, color: AppColors.emerald),
        onPressed: v == null ? null : () => playing ? app.adhan.stop() : app.adhan.play(v),
      ),
    );
  }
}

class VoicePickerPage extends StatefulWidget {
  final String selected;
  final bool fajrFirst;
  const VoicePickerPage({super.key, required this.selected, required this.fajrFirst});
  @override
  State<VoicePickerPage> createState() => _VoicePickerPageState();
}

class _VoicePickerPageState extends State<VoicePickerPage> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    var voices = app.repo.voices.toList();
    if (widget.fajrFirst) voices = [...voices.where((v) => v.fajr), ...voices.where((v) => !v.fajr)];
    if (_q.isNotEmpty) voices = voices.where((v) => (v.nameAr.contains(_q) || v.nameEn.toLowerCase().contains(_q.toLowerCase()))).toList();
    return ListenableBuilder(
      listenable: app.adhan,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(widget.fajrFirst ? tr.chooseFajrAdhan : tr.chooseAdhan)),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(decoration: InputDecoration(hintText: tr.searchMuezzin, prefixIcon: Icon(Icons.search)),
                onChanged: (v) => setState(() => _q = v.trim())),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: voices.length,
              itemBuilder: (c, i) {
                final v = voices[i];
                final playing = app.adhan.playingId == v.id;
                return ListTile(
                  leading: Icon(v.id == widget.selected ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: v.id == widget.selected ? AppColors.emerald : null),
                  title: Text(v.label),
                  subtitle: v.fajr ? Text(tr.fajrAdhan, style: TextStyle(color: AppColors.gold, fontSize: 12)) : null,
                  trailing: IconButton(
                    icon: Icon(playing ? Icons.stop_circle_outlined : Icons.play_circle_outline),
                    onPressed: () => playing ? app.adhan.stop() : app.adhan.play(v),
                  ),
                  onTap: () {
                    app.adhan.stop();
                    Navigator.pop(context, v.id);
                  },
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

class CityPickerPage extends StatefulWidget {
  const CityPickerPage({super.key});
  @override
  State<CityPickerPage> createState() => _CityPickerPageState();
}

class _CityPickerPageState extends State<CityPickerPage> {
  String _q = '';
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final List<Place> results = app.repo.searchCities(_q);
    return Scaffold(
      appBar: AppBar(title: Text(tr.chooseCity)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
            onPressed: _busy
                ? null
                : () async {
                    setState(() { _busy = true; _error = null; });
                    final err = await app.detectLocation();
                    if (!context.mounted) return;
                    setState(() { _busy = false; _error = err; });
                    if (err == null) Navigator.pop(context);
                  },
            icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.my_location),
            label: Text(tr.locateMe),
          ),
        ),
        if (_error != null) Padding(padding: const EdgeInsets.all(8), child: Text(_error!, style: const TextStyle(color: Colors.redAccent))),
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: InputDecoration(hintText: tr.searchCity, prefixIcon: Icon(Icons.search)),
            onChanged: (v) => setState(() => _q = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: results.length,
            itemBuilder: (c, i) {
              final p = results[i];
              return ListTile(
                leading: Icon(Icons.location_city, color: AppColors.emerald),
                title: Text(p.nameLabel),
                subtitle: Text(p.countryLabel),
                trailing: Text(Lang.isEn ? p.nameAr : p.nameEn, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
                onTap: () async {
                  await app.setPlace(p);
                  if (context.mounted) Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _UpdateCard extends StatefulWidget {
  const _UpdateCard();
  @override
  State<_UpdateCard> createState() => _UpdateCardState();
}

class _UpdateCardState extends State<_UpdateCard> {
  String _version = '';
  String _status = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    app.updater.versionLabel().then((v) {
      if (mounted) setState(() => _version = v);
    });
  }

  @override
  Widget build(BuildContext context) => Card3D(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(tr.currentVersion(_version)),
            const SizedBox(height: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
              onPressed: _busy
                  ? null
                  : () async {
                      setState(() { _busy = true; _status = tr.checkingUpdates; });
                      final r = await app.updater.check();
                      if (mounted) setState(() { _busy = false; _status = r.message; });
                    },
              icon: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.system_update),
              label: Text(tr.checkUpdates),
            ),
            if (_status.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_status, style: TextStyle(color: AppColors.gold))),
          ]),
        ),
      );
}


/// Ten colour styles shown as tappable swatches.
class _PalettePicker extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  const _PalettePicker({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final current = paletteById(selected);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(tr.colors, style: TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(current.name, style: TextStyle(color: AppColors.gold)),
        ]),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 5,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            for (final p in palettes)
              Tooltip(
                message: p.name,
                child: InkWell(
                  borderRadius: BorderRadius.circular(40),
                  onTap: () => onChanged(p.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [p.primary, p.hero[1], p.bg],
                          begin: Alignment.topRight, end: Alignment.bottomLeft),
                      border: Border.all(color: p.id == selected ? p.accent : Colors.white24, width: p.id == selected ? 3 : 1),
                    ),
                    child: Center(
                      child: p.id == selected
                          ? Icon(Icons.check, color: p.accent, size: 22)
                          : Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: p.accent)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ]),
    );
  }
}

Future<void> exportBackup(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final now = DateTime.now();
    final name = 'sabeel-backup-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.json';
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(utf8.encode(app.exportBackup()), mimeType: 'application/json', name: name)],
      fileNameOverrides: [name],
      subject: tr.backupShareTitle,
    ));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(tr.backupFailed)));
  }
}

Future<void> importBackup(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final picked = await FilePicker.pickFiles(type: FileType.any);
  if (picked.isEmpty) return;
  final bytes = await picked.first.readAsBytes();
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(tr.restoreQ),
      content: Text(tr.restoreWarn),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr.cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr.restore)),
      ],
    ),
  );
  if (ok != true) return;
  final done = await app.importBackup(utf8.decode(bytes, allowMalformed: true));
  messenger.showSnackBar(SnackBar(content: Text(done ? tr.restored : tr.notABackup)));
}


/// النسخ الاحتياطي as its own page (from «المزيد»).
class BackupPage extends StatelessWidget {
  const BackupPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(SettingsPage.sectionLabel('النسخ الاحتياطي'))),
        body: ListView(padding: const EdgeInsets.only(top: 8), children: [
          Card3D(
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.upload_file),
                title: Text(tr.backupSave),
                subtitle: Text(tr.backupSaveSub, style: TextStyle(fontSize: 12)),
                onTap: () => exportBackup(context),
              ),
              ListTile(
                leading: const Icon(Icons.restore),
                title: Text(tr.backupRestore),
                subtitle: Text(tr.backupRestoreSub, style: TextStyle(fontSize: 12)),
                onTap: () => importBackup(context),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(tr.backupHint,
                style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor, height: 1.6)),
          ),
        ]),
      );
}

/// Android 14+: the full adhan screen needs «الإشعارات بملء الشاشة»; shown only while it is not allowed.
class _FullScreenPermission extends StatefulWidget {
  const _FullScreenPermission();
  @override
  State<_FullScreenPermission> createState() => _FullScreenPermissionState();
}

class _FullScreenPermissionState extends State<_FullScreenPermission> with WidgetsBindingObserver {
  bool _allowed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final ok = await app.notifications.canFullScreen();
    if (mounted) setState(() => _allowed = ok);
  }

  @override
  Widget build(BuildContext context) => _allowed
      ? const SizedBox.shrink()
      : ListTile(
          leading: const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
          title: Text(tr.adhanFullScreenNeeded),
          trailing: TextButton(onPressed: app.notifications.requestFullScreen, child: Text(tr.allow)),
        );
}
