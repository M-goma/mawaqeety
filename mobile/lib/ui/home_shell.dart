import 'dart:async';

import 'package:flutter/material.dart';

import '../main.dart';
import '../services/app_updater.dart';
import 'adhkar_page.dart';
import 'prayer_page.dart';
import 'more_page.dart';
import 'quran_pages.dart';
import 'home_page.dart';
import 'tour_page.dart';
import '../l10n/l10n.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  /// The selected tab; help entries («طريقة الاستخدام» in سبيل) switch it to open a tab.
  static final tab = ValueNotifier<int>(0);
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int get _index => HomeShell.tab.value;

  void _onTab() => setState(() {});

  @override
  void initState() {
    super.initState();
    HomeShell.tab.addListener(_onTab);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await app.notifications.requestPermissions();
      // The welcome tour on first install, or «ما الجديد» after an update (in parallel with the scheduling below).
      if (mounted) unawaited(runIntro(context));
      await _autoLocate();
      await app.reschedule();
      // Quiet check at startup: offer the update if one is available.
      final r = await app.updater.check(apply: false);
      if (!mounted || r.status != UpdateStatus.available) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        duration: const Duration(seconds: 12),
        content: Text(r.message),
        action: SnackBarAction(label: tr.update, onPressed: () => app.updater.check()),
      ));
    });
  }

  /// Follows the phone's location if «تحديث الموقع تلقائيًا» is on, and says so.
  Future<void> _autoLocate() async {
    final p = await app.autoLocate();
    if (p == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr.autoLocationMoved(p.display))));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HomeShell.tab.removeListener(_onTab);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // A notification button may have logged a prayer meanwhile, or «صلّيت» on the adhan screen.
      app.tracker.load().then((_) => app.syncPrayedFromAdhan());
      // «تحديث الموقع تلقائيًا» (setPlace reschedules by itself when the place changes).
      _autoLocate().whenComplete(app.reschedule); // keep the next days scheduled
    }
  }

  @override
  Widget build(BuildContext context) {
    const pages = [HomePage(), PrayerPage(), QuranIndexPage(), AdhkarPage(), MorePage()];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => HomeShell.tab.value = i,
        destinations: [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: tr.tabHome),
          NavigationDestination(icon: Icon(Icons.access_time_outlined), selectedIcon: Icon(Icons.access_time_filled), label: tr.tabPrayer),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: tr.tabQuran),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: tr.tabAdhkar),
          NavigationDestination(icon: Icon(Icons.menu), selectedIcon: Icon(Icons.menu_open), label: tr.tabMore),
        ],
      ),
    );
  }
}
