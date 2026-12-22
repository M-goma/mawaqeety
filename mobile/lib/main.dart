import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/settings.dart';
import 'data/sabeel_library.dart';
import 'services/app_state.dart';
import 'services/media_controls.dart';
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
