import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../core/prayer_calculator.dart';
import '../main.dart';
import 'theme.dart';
import '../l10n/l10n.dart';

/// «جرّب الأذان بعد دقيقة»: schedules one test alert through the same path as a real prayer, counts down, then asks
/// «هل سمعت الأذان؟» (when the time has passed, or when the user comes back to the app) and opens the
/// battery & permissions guide on «لا».
class AdhanTest with WidgetsBindingObserver {
  AdhanTest._();
  static final instance = AdhanTest._();

  static const delay = Duration(seconds: 60);

  /// When the pending test sounds (null when none is waiting for an answer).
  DateTime? _at;
  Timer? _ask;
  bool _observing = false, _asking = false;

  bool get pending => _at != null;

  /// The prayer whose clip is used: the current one (Dhuhr outside the five).
  static Prayer get prayer {
    final p = app.status().current;
    return p != null && p.isObligatory ? p : Prayer.dhuhr;
  }

  Future<void> start(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    if (!app.settings.adhanEnabled) {
      messenger.showSnackBar(SnackBar(content: Text(tr.enableAdhanFirst)));
      return;
    }
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(tr.preparingTest), duration: Duration(seconds: 20)));
    final at = await app.notifications.scheduleTest(app, prayer, after: delay);
    _at = at;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      duration: at.difference(DateTime.now()) + const Duration(seconds: 2),
      content: _Countdown(at: at, android: android),
      action: SnackBarAction(label: tr.hide, onPressed: messenger.hideCurrentSnackBar),
    ));
    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
    _ask?.cancel();
    // Ask a little after it sounded (the spoken alert is short; the full adhan can be stopped any time).
    _ask = Timer(at.difference(DateTime.now()) + const Duration(seconds: 25), _askIfDue);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Give the screen a moment to come back before the question.
      Timer(const Duration(milliseconds: 800), _askIfDue);
    }
  }

  Future<void> _askIfDue() async {
    final at = _at;
    if (at == null || _asking || DateTime.now().isBefore(at.add(const Duration(seconds: 5)))) return;
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return;
    _asking = true;
    _at = null;
    _ask?.cancel();
    final heard = await showDialog<bool>(
      context: ctx,
      builder: (c) => AlertDialog(
        title: Text(tr.didYouHear),
        content: Text(tr.didYouHearSub),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr.no)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr.yes)),
        ],
      ),
    );
    _asking = false;
    final ctx2 = navigatorKey.currentContext;
    if (heard == null || ctx2 == null || !ctx2.mounted) return;
    if (heard) {
      ScaffoldMessenger.of(ctx2).showSnackBar(SnackBar(content: Text(tr.adhanWorks)));
    } else {
      unawaited(Navigator.push(ctx2, MaterialPageRoute(builder: (_) => const BatteryGuidePage())));
    }
  }
}

class _Countdown extends StatefulWidget {
  final DateTime at;
  final bool android;
  const _Countdown({required this.at, required this.android});
  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.at.difference(DateTime.now()).inSeconds;
    return Row(children: [
      const Icon(Icons.alarm, color: Colors.white),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          left > 0
              ? (widget.android
                  ? tr.testInClose(Arabic.digits(left))
                  : tr.testIn(Arabic.digits(left)))
              : tr.testNow,
        ),
      ),
    ]);
  }
}

/// The «جرّب الأذان بعد دقيقة» row (Settings › الأذان and the guide).
class AdhanTestTile extends StatelessWidget {
  const AdhanTestTile({super.key});
  @override
  Widget build(BuildContext context) {
    final voice = app.settings.adhanMode == 'voice';
    return ListTile(
      leading: Tile3D(size: 40, gold: true, child: Icon(Icons.alarm_on, color: AppColors.current.bg, size: 22)),
      title: Text(tr.testAdhan, style: TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        voice
            ? tr.testVoiceSub(AdhanTest.prayer.nameAr)
            : (!kIsWeb && defaultTargetPlatform == TargetPlatform.android
                ? tr.testAdhanSubAndroid
                : tr.testAdhanSub),
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(Icons.play_circle_outline),
      onTap: () => AdhanTest.instance.start(context),
    );
  }
}

/// A phone maker and the steps that keep its battery saver from stopping the adhan.
class _Brand {
  final String key, name;
  final List<String> steps;
  final String? autostart; // label of the maker's own page, opened with the 'autostart' settings call
  const _Brand(this.key, this.name, this.steps, {this.autostart});
}

List<_Brand> get _brands => <_Brand>[
  _Brand('samsung', tr.brandSamsung, [
    tr.samsung1,
    tr.samsung2,
    tr.samsung3,
  ], autostart: tr.samsungOpen),
  _Brand('xiaomi', tr.brandXiaomi, [
    tr.xiaomi1,
    tr.xiaomi2,
    tr.xiaomi3,
    tr.xiaomi4,
  ], autostart: tr.openAutostart),
  _Brand('oppo', tr.brandOppo, [
    tr.oppo1,
    tr.oppo2,
    tr.lockRecent,
  ], autostart: tr.openAutostart),
  _Brand('vivo', tr.brandVivo, [
    tr.vivo1,
    tr.vivo2,
    tr.lockRecent,
  ], autostart: tr.openBackgroundPage),
  _Brand('huawei', tr.brandHuawei, [
    tr.huawei1,
    tr.huawei2,
    tr.lockRecent,
  ], autostart: tr.openAppLaunch),
  _Brand('oneplus', tr.brandOneplus, [
    tr.oneplus1,
    tr.oneplus2,
    tr.lockRecent,
  ], autostart: tr.openAutostart),
];

/// The maker of this phone as one of [_brands]' keys (null when unknown or another maker).
String? brandKey(String manufacturer) {
  final m = manufacturer.toLowerCase();
  if (m.contains('samsung')) return 'samsung';
  if (m.contains('xiaomi') || m.contains('redmi') || m.contains('poco')) return 'xiaomi';
  if (m.contains('oppo') || m.contains('realme')) return 'oppo';
  if (m.contains('vivo') || m.contains('iqoo')) return 'vivo';
  if (m.contains('huawei') || m.contains('honor')) return 'huawei';
  if (m.contains('oneplus')) return 'oneplus';
  return null;
}

/// «الأذان لا يعمل؟»: live checks of what the adhan needs (notifications, exact alarms, no battery optimization),
/// the steps for the phone's maker, and a new test. The same settings fix the planner reminders and the spoken alert.
class BatteryGuidePage extends StatefulWidget {
  const BatteryGuidePage({super.key});
  @override
  State<BatteryGuidePage> createState() => _BatteryGuidePageState();
}

class _BatteryGuidePageState extends State<BatteryGuidePage> with WidgetsBindingObserver {
  bool? _notes, _exact, _battery;
  String _maker = '', _model = '';
  final _android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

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
    // Back from a settings page: show what changed.
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final n = app.notifications;
    final notes = await n.notificationsEnabled();
    final exact = _android ? await n.canExactAlarms() : null;
    final battery = await n.batteryUnrestricted();
    final dev = await n.deviceInfo();
    if (!mounted) return;
    final wasExact = _exact;
    setState(() {
      _notes = notes;
      _exact = exact;
      _battery = battery;
      _maker = '${dev['manufacturer'] ?? ''}';
      _model = '${dev['model'] ?? ''}';
    });
    if (exact == true && wasExact == false) unawaited(app.reschedule()); // just allowed: plan the adhans again
  }

  Future<void> _open(String page, {String? brand}) async {
    final ok = await app.notifications.openSystemSettings(page, brand: brand);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr.openSettingsManually)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final key = brandKey(_maker);
    final mine = [for (final b in _brands) if (b.key == key) b];
    final others = [for (final b in _brands) if (b.key != key) b];
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final s = app.settings;
        return Scaffold(
          appBar: AppBar(title: Text(tr.batteryTitle), actions: [
            IconButton(tooltip: tr.recheck, icon: const Icon(Icons.refresh), onPressed: _check),
          ]),
          body: ListView(padding: const EdgeInsets.only(bottom: 28), children: [
            Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.all(16),
              decoration: hero3D(radius: 22),
              child: Row(children: [
                const Text('🔋', style: TextStyle(fontSize: 34)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tr.batteryPermissions,
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      tr.batteryIntro,
                      style: TextStyle(color: AppColors.goldLight, fontSize: 12.5, height: 1.5),
                    ),
                  ]),
                ),
              ]),
            ),
            Card3D(child: const AdhanTestTile()),
            _header(context, tr.check, Icons.fact_check_outlined),
            Card3D(
              child: Column(children: [
                _status(
                  context,
                  title: tr.adhanEnabledInApp,
                  ok: s.adhanEnabled,
                  help: tr.adhanEnabledHow,
                  action: s.adhanEnabled ? null : (tr.enable, () => app.update((x) => x.adhanEnabled = true)),
                ),
                _status(
                  context,
                  title: tr.notificationsAllowed,
                  ok: _notes,
                  help: tr.notificationsWhy,
                  action: _android ? (tr.open, () => _open('notifications')) : null,
                ),
                _status(
                  context,
                  title: tr.exactAlarms,
                  ok: _exact,
                  help: tr.exactAlarmsWhy,
                  action: _android && _exact != true ? (tr.allow, app.notifications.requestExactAlarms) : null,
                ),
                _status(
                  context,
                  title: tr.batteryUnrestricted,
                  ok: _battery,
                  help: tr.batteryUnrestrictedHow,
                  action: _android ? (tr.open, () => _open('battery')) : null,
                ),
                _status(
                  context,
                  title: tr.adhanWhenSilent,
                  ok: s.adhanSilent,
                  okText: tr.on,
                  badText: tr.off,
                  help: s.adhanSilent
                      ? tr.adhanSilentOnHint
                      : tr.adhanSilentOffHint,
                  action: s.adhanSilent ? null : (tr.enable, () => app.update((x) => x.adhanSilent = true)),
                ),
                if (_android && _maker.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Text(tr.yourPhone(_maker, _model), textDirection: TextDirection.ltr,
                        style: TextStyle(fontSize: 12, color: theme.hintColor)),
                  ),
              ]),
            ),
            _header(context, mine.isEmpty ? tr.stepsByPhone : tr.stepsForYourPhone, Icons.phone_android),
            for (final b in mine) _brandCard(context, b, expanded: true),
            if (mine.isEmpty)
              Card3D(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    tr.mostPhones,
                    style: const TextStyle(fontSize: 13, height: 1.6),
                  ),
                ),
              ),
            if (mine.isNotEmpty) _header(context, tr.otherModels, Icons.devices_other),
            for (final b in others) _brandCard(context, b, expanded: false),
            Card3D(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.info_outline, color: AppColors.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tr.batteryFooter,
                      style: TextStyle(fontSize: 13, height: 1.6),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        );
      },
    );
  }

  Widget _header(BuildContext context, String text, IconData icon) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
        child: Row(children: [
          Icon(icon, color: AppColors.gold, size: 20),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        ]),
      );

  Widget _status(BuildContext context,
      {required String title,
      required bool? ok,
      required String help,
      (String, VoidCallback)? action,
      String? okText,
      String? badText}) {
    okText ??= tr.ready;
    badText ??= tr.needsSetup;
    final hint = Theme.of(context).hintColor;
    final color = ok == null ? hint : (ok ? Colors.green.shade500 : Colors.orange.shade700);
    return ListTile(
      leading: Icon(ok == null ? Icons.help_outline : (ok ? Icons.check_circle : Icons.warning_amber_rounded), color: color, size: 28),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(ok == null ? tr.cannotCheck : (ok ? okText : badText),
            style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12.5)),
        Text(help, style: TextStyle(fontSize: 12, color: hint, height: 1.5)),
      ]),
      trailing: action == null ? null : OutlinedButton(onPressed: action.$2, child: Text(action.$1)),
    );
  }

  Widget _brandCard(BuildContext context, _Brand b, {required bool expanded}) => Card3D(
        child: ExpansionTile(
          initiallyExpanded: expanded,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w700)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < b.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatar(
                    radius: 11,
                    backgroundColor: AppColors.gold.withValues(alpha: 0.2),
                    child: Text(Arabic.digits(i + 1), style: TextStyle(fontSize: 11.5, color: AppColors.gold, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(b.steps[i], style: const TextStyle(fontSize: 13, height: 1.6))),
                ]),
              ),
            if (_android)
              Wrap(spacing: 8, runSpacing: 8, children: [
                if (b.autostart != null)
                  FilledButton.tonal(onPressed: () => _open('autostart', brand: b.key), child: Text(b.autostart!)),
                OutlinedButton(onPressed: () => _open('app'), child: Text(tr.appInfo)),
              ]),
          ],
        ),
      );
}
