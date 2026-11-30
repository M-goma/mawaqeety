import '../core/settings.dart';
import '../data/whats_new.dart';

/// What opens by itself at launch, on top of Home.
enum IntroStep { none, tour, whatsNew }

/// When the welcome tour and «ما الجديد» open by themselves (ui/tour_page.dart shows them).
///
/// - First install: the tour (Settings.tourVersion is 0), never «ما الجديد».
/// - The tour opens again only when [tourVersion] grows (a revised tour); it is always in More › App tour.
/// - After an update (the stored version is older than the running one): «ما الجديد», once, if the user has not seen
///   its list yet ([WhatsNew.release]). Users from before the tour get it too (Settings marks them with '0').
class Intro {
  /// Raise it when the tour changes enough to show it again to everyone.
  static const tourVersion = 1;

  static bool shouldShowTour(Settings s) => s.tourVersion < tourVersion;

  static bool shouldShowWhatsNew(Settings s, String current) {
    final last = s.lastSeenVersion;
    if (last.isEmpty || current.isEmpty) return false; // first install, or the version is unknown
    return compareVersions(current, last) > 0 && compareVersions(last, WhatsNew.release) < 0;
  }

  /// The one thing to show at this launch (the tour wins over «ما الجديد»).
  static IntroStep next(Settings s, String current) {
    if (shouldShowTour(s)) return IntroStep.tour;
    if (shouldShowWhatsNew(s, current)) return IntroStep.whatsNew;
    return IntroStep.none;
  }

  /// Compares "1.31.2" with "1.32.0" (a "+build" suffix and missing parts are ignored): negative, 0 or positive.
  static int compareVersions(String a, String b) {
    List<int> parts(String v) => [for (final p in v.split('+').first.trim().split('.')) int.tryParse(p.trim()) ?? 0];
    final x = parts(a), y = parts(b);
    for (var i = 0; i < 3; i++) {
      final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
      if (d != 0) return d.sign;
    }
    return 0;
  }
}
