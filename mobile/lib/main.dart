import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/arabic.dart';
import 'core/settings.dart';
import 'data/sabeel_library.dart';
import 'services/app_state.dart';
import 'services/media_controls.dart';
import 'ui/adhan_scene.dart';
import 'ui/home_shell.dart';
import 'l10n/l10n.dart';
import 'ui/theme.dart';

final app = AppState();

/// Lets notification taps open a page.
final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Edge-to-edge on every Android version, as Android 15+ already does (Google Play's recommendation): the app draws
  // behind transparent system bars, and Scaffold/AppBar/NavigationBar/SafeArea keep the content clear of them.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent));
  }
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');
  runApp(const MawaqeetyApp());
  await MediaControls.init();
  await app.init();
}

/// The animated adhan screen over the lock screen (android/.../AdhanScene.kt): its own Flutter engine, without the
/// app's plugins (the app's engine keeps them), so it only draws the screen and talks to the adhan service.
@pragma('vm:entry-point')
Future<void> adhanScreenMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  const ch = MethodChannel('mawaqeety/adhanScreen');
  var o = <String, dynamic>{};
  try {
    o = jsonDecode(await ch.invokeMethod<String>('payload') ?? '{}') as Map<String, dynamic>;
  } catch (_) {}
  try {
    // The words of the adhan for this recording's phrases (assets/data/adhan_words.json).
    final cues = [for (final x in (o['cues'] as List? ?? const [])) (x as num).toDouble()];
    o = {...o, ...(await AdhanWords.load()).payload(cues, o['rtl'] == false ? (x) => x : Arabic.digitsAr)};
  } catch (_) {}
  final data = AdhanSceneData.fromJson(o);
  // The adhan has ended (AdhanScene.kt): the dua after the adhan, or close when there is none.
  final done = ValueNotifier(false);
  ch.setMethodCallHandler((c) async {
    if (c.method != 'done') return;
    if (data.dua.isEmpty) {
      await ch.invokeMethod('close');
    } else {
      done.value = true;
    }
  });
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Cairo'),
    home: AdhanScene(
      data: data,
      clock: () async {
        try {
          final p = await ch.invokeListMethod<int>('position');
          if (p == null || p.length < 2 || p[0] < 0) return null;
          return (p[0] / 1000, p[1] / 1000);
        } catch (_) {
          return null;
        }
      },
      onStop: () => ch.invokeMethod('stop'),
      onPrayed: data.prayed.isEmpty ? null : () => ch.invokeMethod('prayed'),
      finished: done,
    ),
  ));
}

class MawaqeetyApp extends StatelessWidget {
  const MawaqeetyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final mode = switch (app.settings.theme) {
          ThemeChoice.dark => ThemeMode.dark,
          ThemeChoice.light => ThemeMode.light,
          ThemeChoice.system => ThemeMode.system,
        };
        final palette = paletteById(app.settings.palette);
        AppColors.current = palette;
        UiScale.size = app.settings.iconSize;
        // Settings › Language: switch the strings now, then rebuild every widget (no restart needed).
        if (Lang.set(app.settings.language)) {
          SabeelLibrary.reset();
          WidgetsBinding.instance.addPostFrameCallback((_) => Lang.rebuildAll());
        }
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: tr.appTitle,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light, palette),
          darkTheme: buildTheme(Brightness.dark, palette),
          themeMode: mode,
          locale: Lang.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            AppColors.light = Theme.of(context).brightness == Brightness.light;
            return AppZoom(child: child ?? const SizedBox.shrink());
          },
          home: app.ready ? const HomeShell() : const _Splash(),
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.navy,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/images/logo.png', width: 96),
            const SizedBox(height: 16),
            Text(tr.appName, style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
            Text(tr.appTagline, style: TextStyle(color: AppColors.gold, fontSize: 15)),
          ]),
        ),
      );
}
