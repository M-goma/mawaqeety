import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get tabPrayer;

  /// No description provided for @tabQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get tabQuran;

  /// No description provided for @tabAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Adhkar'**
  String get tabAdhkar;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Sabeel – The Muslim\'s Companion'**
  String get appTitle;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Sabeel'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'The Muslim\'s Companion'**
  String get appTagline;

  /// No description provided for @am.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get am;

  /// No description provided for @pm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get pm;

  /// No description provided for @moreGuide.
  ///
  /// In en, this message translates to:
  /// **'User Guide'**
  String get moreGuide;

  /// No description provided for @moreGuideSub.
  ///
  /// In en, this message translates to:
  /// **'Illustrated guide and a short video'**
  String get moreGuideSub;

  /// No description provided for @moreBandSeerah.
  ///
  /// In en, this message translates to:
  /// **'Seerah'**
  String get moreBandSeerah;

  /// No description provided for @seerahTitle.
  ///
  /// In en, this message translates to:
  /// **'The Prophet\'s Seerah'**
  String get seerahTitle;

  /// No description provided for @moreSeerahSub.
  ///
  /// In en, this message translates to:
  /// **'From his birth to his passing, on a timeline'**
  String get moreSeerahSub;

  /// No description provided for @moreGhazawat.
  ///
  /// In en, this message translates to:
  /// **'The Prophet\'s Battles ﷺ'**
  String get moreGhazawat;

  /// No description provided for @moreGhazawatSub.
  ///
  /// In en, this message translates to:
  /// **'Badr, Uhud, the Trench, the Conquest of Makkah…'**
  String get moreGhazawatSub;

  /// No description provided for @nasabTitle.
  ///
  /// In en, this message translates to:
  /// **'The Noble Lineage'**
  String get nasabTitle;

  /// No description provided for @moreNasabSub.
  ///
  /// In en, this message translates to:
  /// **'The Prophet\'s ﷺ lineage and where the Ten\'s lineages meet it'**
  String get moreNasabSub;

  /// No description provided for @companionsIslamTitle.
  ///
  /// In en, this message translates to:
  /// **'How the Companions Embraced Islam'**
  String get companionsIslamTitle;

  /// No description provided for @moreCompanionsIslamSub.
  ///
  /// In en, this message translates to:
  /// **'How the Ten Promised Paradise embraced Islam'**
  String get moreCompanionsIslamSub;

  /// No description provided for @moreBandHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith & Fiqh'**
  String get moreBandHadith;

  /// No description provided for @arbaeenTitle.
  ///
  /// In en, this message translates to:
  /// **'An-Nawawi\'s Forty Hadith'**
  String get arbaeenTitle;

  /// No description provided for @moreArbaeenSub.
  ///
  /// In en, this message translates to:
  /// **'Concise sayings with their lessons, and track your memorization'**
  String get moreArbaeenSub;

  /// No description provided for @fiqhTitle.
  ///
  /// In en, this message translates to:
  /// **'Fiqh of Worship'**
  String get fiqhTitle;

  /// No description provided for @moreFiqhSub.
  ///
  /// In en, this message translates to:
  /// **'From the fatwas of IslamWeb, Al-Azhar and Dar al-Ifta'**
  String get moreFiqhSub;

  /// No description provided for @moreBandQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran & Creed'**
  String get moreBandQuran;

  /// No description provided for @asbabTitle.
  ///
  /// In en, this message translates to:
  /// **'Reasons for Revelation'**
  String get asbabTitle;

  /// No description provided for @moreAsbabSub.
  ///
  /// In en, this message translates to:
  /// **'The authentic ones from Bukhari and Muslim; Makki and Madani'**
  String get moreAsbabSub;

  /// No description provided for @asmaTitle.
  ///
  /// In en, this message translates to:
  /// **'The Most Beautiful Names of Allah'**
  String get asmaTitle;

  /// No description provided for @moreAsmaSub.
  ///
  /// In en, this message translates to:
  /// **'Ninety-nine names with their meanings'**
  String get moreAsmaSub;

  /// No description provided for @moreBandSeasons.
  ///
  /// In en, this message translates to:
  /// **'Seasons & Worship'**
  String get moreBandSeasons;

  /// No description provided for @ramadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get ramadan;

  /// No description provided for @moreRamadanSub.
  ///
  /// In en, this message translates to:
  /// **'Fasting, Taraweeh and Tahajjud'**
  String get moreRamadanSub;

  /// No description provided for @whiteDays.
  ///
  /// In en, this message translates to:
  /// **'The White Days'**
  String get whiteDays;

  /// No description provided for @moreWhiteDaysSub.
  ///
  /// In en, this message translates to:
  /// **'The 13th, 14th and 15th of every month'**
  String get moreWhiteDaysSub;

  /// No description provided for @occasionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Occasions & Fasting'**
  String get occasionsTitle;

  /// No description provided for @moreOccasionsSub.
  ///
  /// In en, this message translates to:
  /// **'Arafah, Ashura, the two Eids, Mondays and Thursdays'**
  String get moreOccasionsSub;

  /// No description provided for @zakatTitle.
  ///
  /// In en, this message translates to:
  /// **'Zakat Calculator'**
  String get zakatTitle;

  /// No description provided for @moreZakatSub.
  ///
  /// In en, this message translates to:
  /// **'Money, gold and silver'**
  String get moreZakatSub;

  /// No description provided for @hajjTitle.
  ///
  /// In en, this message translates to:
  /// **'Hajj & Umrah Guide'**
  String get hajjTitle;

  /// No description provided for @moreHajjSub.
  ///
  /// In en, this message translates to:
  /// **'Step by step, with the duas, miqats and map'**
  String get moreHajjSub;

  /// No description provided for @moreBandLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn & Track Your Progress'**
  String get moreBandLearn;

  /// No description provided for @quizTitle.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get quizTitle;

  /// No description provided for @moreQuizSub.
  ///
  /// In en, this message translates to:
  /// **'Short questions from the app\'s content, with sources'**
  String get moreQuizSub;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Statistics'**
  String get statsTitle;

  /// No description provided for @moreStatsSub.
  ///
  /// In en, this message translates to:
  /// **'Your prayers, adhkar and daily wird'**
  String get moreStatsSub;

  /// No description provided for @plannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Day Planner'**
  String get plannerTitle;

  /// No description provided for @morePlannerSub.
  ///
  /// In en, this message translates to:
  /// **'Your tasks, arranged around the prayers automatically'**
  String get morePlannerSub;

  /// No description provided for @moreBandApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get moreBandApp;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @moreSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'City, adhan and colors'**
  String get moreSettingsSub;

  /// No description provided for @batteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Adhan not working?'**
  String get batteryTitle;

  /// No description provided for @moreBatterySub.
  ///
  /// In en, this message translates to:
  /// **'Test the adhan, battery settings and permissions'**
  String get moreBatterySub;

  /// No description provided for @salam.
  ///
  /// In en, this message translates to:
  /// **'Assalamu Alaikum'**
  String get salam;

  /// No description provided for @askSabeel.
  ///
  /// In en, this message translates to:
  /// **'Ask Sabeel'**
  String get askSabeel;

  /// No description provided for @askSabeelSub.
  ///
  /// In en, this message translates to:
  /// **'A verse, hadith, ruling, battle… from the app\'s content'**
  String get askSabeelSub;

  /// No description provided for @hadithOfPrayer.
  ///
  /// In en, this message translates to:
  /// **'{hadithSlotName} Hadith'**
  String hadithOfPrayer(Object hadithSlotName);

  /// No description provided for @hadithOfPrayerBadge.
  ///
  /// In en, this message translates to:
  /// **'✦ {hadithSlotName} Hadith'**
  String hadithOfPrayerBadge(Object hadithSlotName);

  /// No description provided for @secPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next prayer and countdown'**
  String get secPrayer;

  /// No description provided for @secRadio.
  ///
  /// In en, this message translates to:
  /// **'Holy Quran Radio'**
  String get secRadio;

  /// No description provided for @secHarvest.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Harvest'**
  String get secHarvest;

  /// No description provided for @secPlanner.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tasks (from the Day Planner)'**
  String get secPlanner;

  /// No description provided for @secKahf.
  ///
  /// In en, this message translates to:
  /// **'Al-Kahf reminder on Friday'**
  String get secKahf;

  /// No description provided for @secHadith.
  ///
  /// In en, this message translates to:
  /// **'Prayer hadith'**
  String get secHadith;

  /// No description provided for @secShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts'**
  String get secShortcuts;

  /// No description provided for @prophetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories of the Prophets'**
  String get prophetsTitle;

  /// No description provided for @companionsTitle.
  ///
  /// In en, this message translates to:
  /// **'The Ten Promised Paradise'**
  String get companionsTitle;

  /// No description provided for @hadithTitle.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get hadithTitle;

  /// No description provided for @hisnTitle.
  ///
  /// In en, this message translates to:
  /// **'Hisn al-Muslim'**
  String get hisnTitle;

  /// No description provided for @tasbeehTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbeeh'**
  String get tasbeehTitle;

  /// No description provided for @qiblaTitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qiblaTitle;

  /// No description provided for @ghazawatTitle.
  ///
  /// In en, this message translates to:
  /// **'The Battles'**
  String get ghazawatTitle;

  /// No description provided for @hifzTitle.
  ///
  /// In en, this message translates to:
  /// **'Memorization Helper'**
  String get hifzTitle;

  /// No description provided for @khatmaTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Wird & Khatma'**
  String get khatmaTitle;

  /// No description provided for @radioTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran Radio'**
  String get radioTitle;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Gregorian Calendar'**
  String get calendarTitle;

  /// No description provided for @atlasTitle.
  ///
  /// In en, this message translates to:
  /// **'Atlas of the Prophets'**
  String get atlasTitle;

  /// No description provided for @homeCustomizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize the Home Page'**
  String get homeCustomizeTitle;

  /// No description provided for @resetDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get resetDefault;

  /// No description provided for @sections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get sections;

  /// No description provided for @homeSectionsHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on what you want to see, and drag ☰ to reorder.'**
  String get homeSectionsHint;

  /// No description provided for @shortcutsCount.
  ///
  /// In en, this message translates to:
  /// **'Shortcuts ({count} of {maxShortcuts})'**
  String shortcutsCount(Object count, Object maxShortcuts);

  /// No description provided for @homeShortcutsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the pages you want on Home; they appear in the order you pick them.'**
  String get homeShortcutsHint;

  /// No description provided for @shortcutsMax.
  ///
  /// In en, this message translates to:
  /// **'At most 9 shortcuts; remove one first'**
  String get shortcutsMax;

  /// No description provided for @stopAdhan.
  ///
  /// In en, this message translates to:
  /// **'Stop the adhan'**
  String get stopAdhan;

  /// No description provided for @monthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly Timetable'**
  String get monthlyTitle;

  /// No description provided for @jumuah.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah'**
  String get jumuah;

  /// No description provided for @webNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'Note: the web version doesn\'t send background notifications. For adhan alerts use the Android app or the desktop program.'**
  String get webNoNotifications;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @logPrayer.
  ///
  /// In en, this message translates to:
  /// **'＋ Log your prayer'**
  String get logPrayer;

  /// No description provided for @disableAlert.
  ///
  /// In en, this message translates to:
  /// **'Turn off the alert'**
  String get disableAlert;

  /// No description provided for @enableAlert.
  ///
  /// In en, this message translates to:
  /// **'Turn on the alert'**
  String get enableAlert;

  /// No description provided for @howDidYouPray.
  ///
  /// In en, this message translates to:
  /// **'{name} prayer — how did you pray it?'**
  String howDidYouPray(Object name);

  /// No description provided for @prayerStreak.
  ///
  /// In en, this message translates to:
  /// **'🔥 Well done! {streak} days in a row of all five prayers.'**
  String prayerStreak(Object streak);

  /// No description provided for @allPrayersDone.
  ///
  /// In en, this message translates to:
  /// **'You completed all five prayers today. May Allah accept from you 🤍'**
  String get allPrayersDone;

  /// No description provided for @unlog.
  ///
  /// In en, this message translates to:
  /// **'Remove the log'**
  String get unlog;

  /// No description provided for @dataOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored on your device only'**
  String get dataOnDevice;

  /// No description provided for @prayersLeft.
  ///
  /// In en, this message translates to:
  /// **'{prayersDone} prayers'**
  String prayersLeft(Object prayersDone);

  /// No description provided for @morningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Morning Adhkar'**
  String get morningAdhkar;

  /// No description provided for @eveningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Evening Adhkar'**
  String get eveningAdhkar;

  /// No description provided for @wird.
  ///
  /// In en, this message translates to:
  /// **'Wird'**
  String get wird;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{x}%'**
  String percent(Object x);

  /// No description provided for @statsLink.
  ///
  /// In en, this message translates to:
  /// **'My Statistics ›'**
  String get statsLink;

  /// No description provided for @dayComplete.
  ///
  /// In en, this message translates to:
  /// **'You completed your day. May Allah accept from you 🤍'**
  String get dayComplete;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Left: {left}'**
  String remaining(Object left);

  /// No description provided for @prayersOfFive.
  ///
  /// In en, this message translates to:
  /// **'🕌 {prayersDone}/5'**
  String prayersOfFive(Object prayersDone);

  /// No description provided for @morningShort.
  ///
  /// In en, this message translates to:
  /// **'☀️ Morning'**
  String get morningShort;

  /// No description provided for @eveningShort.
  ///
  /// In en, this message translates to:
  /// **'🌙 Evening'**
  String get eveningShort;

  /// No description provided for @kahfFriday.
  ///
  /// In en, this message translates to:
  /// **'Surat al-Kahf — Friday'**
  String get kahfFriday;

  /// No description provided for @kahfDone.
  ///
  /// In en, this message translates to:
  /// **'✓ Done. May Allah accept from you'**
  String get kahfDone;

  /// No description provided for @kahfStart.
  ///
  /// In en, this message translates to:
  /// **'Tap to start reading'**
  String get kahfStart;

  /// No description provided for @kahfContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off'**
  String get kahfContinue;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next Prayer'**
  String get nextPrayer;

  /// No description provided for @timeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get timeLeft;

  /// No description provided for @sunnahPrayers.
  ///
  /// In en, this message translates to:
  /// **'Sunnah & Voluntary Prayers'**
  String get sunnahPrayers;

  /// No description provided for @adhanMayBeLate.
  ///
  /// In en, this message translates to:
  /// **'The adhan may be late or not work'**
  String get adhanMayBeLate;

  /// No description provided for @exactAlarmHint.
  ///
  /// In en, this message translates to:
  /// **'Allow the app \"Alarms & reminders\" so it calls the adhan exactly on time, even in battery-saver mode.'**
  String get exactAlarmHint;

  /// No description provided for @allowNow.
  ///
  /// In en, this message translates to:
  /// **'Allow now'**
  String get allowNow;

  /// No description provided for @listSep.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get listSep;

  /// No description provided for @calcMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get calcMethod;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @madhabShafii.
  ///
  /// In en, this message translates to:
  /// **'Majority (Shafi\'i, Maliki, Hanbali)'**
  String get madhabShafii;

  /// No description provided for @madhabHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get madhabHanafi;

  /// No description provided for @highLatitudes.
  ///
  /// In en, this message translates to:
  /// **'High latitudes'**
  String get highLatitudes;

  /// No description provided for @highLatAngle.
  ///
  /// In en, this message translates to:
  /// **'Angle-based (recommended)'**
  String get highLatAngle;

  /// No description provided for @highLatSeventh.
  ///
  /// In en, this message translates to:
  /// **'One-seventh of the night'**
  String get highLatSeventh;

  /// No description provided for @highLatMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle of the night'**
  String get highLatMiddle;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @hijriAdjust.
  ///
  /// In en, this message translates to:
  /// **'Hijri date adjustment'**
  String get hijriAdjust;

  /// No description provided for @prayerAlert.
  ///
  /// In en, this message translates to:
  /// **'{nameAr} alert'**
  String prayerAlert(Object nameAr);

  /// No description provided for @ongoingCountdown.
  ///
  /// In en, this message translates to:
  /// **'Persistent notification with the time left to the next prayer'**
  String get ongoingCountdown;

  /// No description provided for @ongoingCountdownSub.
  ///
  /// In en, this message translates to:
  /// **'A silent countdown in the notification bar'**
  String get ongoingCountdownSub;

  /// No description provided for @prayerCheck.
  ///
  /// In en, this message translates to:
  /// **'Ask \"Did you pray?\" after each prayer'**
  String get prayerCheck;

  /// No description provided for @prayerCheckSub.
  ///
  /// In en, this message translates to:
  /// **'Half an hour after the adhan; log your prayer right from the notification for your statistics'**
  String get prayerCheckSub;

  /// No description provided for @kahfReminder.
  ///
  /// In en, this message translates to:
  /// **'Surat al-Kahf reminder on Friday'**
  String get kahfReminder;

  /// No description provided for @kahfReminderSub.
  ///
  /// In en, this message translates to:
  /// **'Thursday night after Maghrib and Friday morning, with a \"Read now\" button'**
  String get kahfReminderSub;

  /// No description provided for @fridayHourReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder of the hour of response on Friday'**
  String get fridayHourReminder;

  /// No description provided for @fridayHourSub.
  ///
  /// In en, this message translates to:
  /// **'One hour before Maghrib'**
  String get fridayHourSub;

  /// No description provided for @widgetStyle.
  ///
  /// In en, this message translates to:
  /// **'Home-screen widget style'**
  String get widgetStyle;

  /// No description provided for @widgetClock.
  ///
  /// In en, this message translates to:
  /// **'Clock + countdown next to the next prayer'**
  String get widgetClock;

  /// No description provided for @widgetCell.
  ///
  /// In en, this message translates to:
  /// **'Clock + countdown inside the prayer cell'**
  String get widgetCell;

  /// No description provided for @widgetCountdown.
  ///
  /// In en, this message translates to:
  /// **'Big countdown (previous style)'**
  String get widgetCountdown;

  /// No description provided for @preAlert.
  ///
  /// In en, this message translates to:
  /// **'Reminder before the prayer'**
  String get preAlert;

  /// No description provided for @preAlertOff.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get preAlertOff;

  /// No description provided for @min5.
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get min5;

  /// No description provided for @min10.
  ///
  /// In en, this message translates to:
  /// **'10 minutes'**
  String get min10;

  /// No description provided for @min15.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get min15;

  /// No description provided for @min20.
  ///
  /// In en, this message translates to:
  /// **'20 minutes'**
  String get min20;

  /// No description provided for @min30.
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get min30;

  /// No description provided for @adhanAndroid.
  ///
  /// In en, this message translates to:
  /// **'Adhan or voice alert at each prayer time'**
  String get adhanAndroid;

  /// No description provided for @adhanWeb.
  ///
  /// In en, this message translates to:
  /// **'Play the adhan at prayer time while the app is open'**
  String get adhanWeb;

  /// No description provided for @adhanAndroidSub.
  ///
  /// In en, this message translates to:
  /// **'Even when the app is closed. It doesn\'t interrupt a recitation or radio you\'re listening to'**
  String get adhanAndroidSub;

  /// No description provided for @atPrayerTime.
  ///
  /// In en, this message translates to:
  /// **'When the prayer time begins'**
  String get atPrayerTime;

  /// No description provided for @adhanFull.
  ///
  /// In en, this message translates to:
  /// **'Full adhan'**
  String get adhanFull;

  /// No description provided for @voiceAlert.
  ///
  /// In en, this message translates to:
  /// **'Voice alert'**
  String get voiceAlert;

  /// No description provided for @voiceAlertDescPre.
  ///
  /// In en, this message translates to:
  /// **'In Mazen\'s voice (Arabic): \"The Dhuhr prayer is near\" {preAlertMinutes} before the time, then \"It is now time for the Dhuhr prayer\" when it begins.'**
  String voiceAlertDescPre(Object preAlertMinutes);

  /// No description provided for @voiceAlertDesc.
  ///
  /// In en, this message translates to:
  /// **'In Mazen\'s voice (Arabic): \"It is now time for the Dhuhr prayer\" when it begins. Set \"Reminder before the prayer\" to also hear \"The Dhuhr prayer is near\".'**
  String get voiceAlertDesc;

  /// No description provided for @listenAlert.
  ///
  /// In en, this message translates to:
  /// **'Listen to the alert'**
  String get listenAlert;

  /// No description provided for @adhanSilent.
  ///
  /// In en, this message translates to:
  /// **'Adhan even when the phone is silent'**
  String get adhanSilent;

  /// No description provided for @adhanSilentSub.
  ///
  /// In en, this message translates to:
  /// **'Uses the alarm volume; set it in the sound settings'**
  String get adhanSilentSub;

  /// No description provided for @adhanFlip.
  ///
  /// In en, this message translates to:
  /// **'Silence the adhan by turning the phone face down'**
  String get adhanFlip;

  /// No description provided for @adhanPower.
  ///
  /// In en, this message translates to:
  /// **'Silence the adhan with the power button'**
  String get adhanPower;

  /// No description provided for @flipStopsAudio.
  ///
  /// In en, this message translates to:
  /// **'Turning the phone over stops recitations, stories and the radio'**
  String get flipStopsAudio;

  /// No description provided for @flipStopsAudioSub.
  ///
  /// In en, this message translates to:
  /// **'The power button doesn\'t stop them, so you can listen with the screen off'**
  String get flipStopsAudioSub;

  /// No description provided for @adhanNotWorking.
  ///
  /// In en, this message translates to:
  /// **'Adhan not working or late?'**
  String get adhanNotWorking;

  /// No description provided for @adhanNotWorkingSub.
  ///
  /// In en, this message translates to:
  /// **'Check permissions, battery and the steps for your phone model'**
  String get adhanNotWorkingSub;

  /// No description provided for @adhanVoice.
  ///
  /// In en, this message translates to:
  /// **'Adhan voice'**
  String get adhanVoice;

  /// No description provided for @fajrAdhan.
  ///
  /// In en, this message translates to:
  /// **'Fajr adhan'**
  String get fajrAdhan;

  /// No description provided for @webAdhanNote.
  ///
  /// In en, this message translates to:
  /// **'A notification with a short tone arrives at each prayer time even if the app is closed. Tap it to hear the full adhan. Phone systems don\'t allow a notification sound longer than 30 seconds.'**
  String get webAdhanNote;

  /// No description provided for @homeCustomizeSub.
  ///
  /// In en, this message translates to:
  /// **'Choose and arrange the sections and shortcuts'**
  String get homeCustomizeSub;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get themeMode;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @use24h.
  ///
  /// In en, this message translates to:
  /// **'24-hour clock'**
  String get use24h;

  /// No description provided for @displaySize.
  ///
  /// In en, this message translates to:
  /// **'Display size (text, icons and cards)'**
  String get displaySize;

  /// No description provided for @sizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// No description provided for @sizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sizeMedium;

  /// No description provided for @sizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// No description provided for @backupSave.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get backupSave;

  /// No description provided for @backupSaveSub.
  ///
  /// In en, this message translates to:
  /// **'Your statistics and settings in one file; save it or send it to yourself'**
  String get backupSaveSub;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get backupRestore;

  /// No description provided for @backupRestoreSub.
  ///
  /// In en, this message translates to:
  /// **'From a file you saved before (replaces the current data)'**
  String get backupRestoreSub;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @privacySub.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on your device: no accounts, no ads, no tracking'**
  String get privacySub;

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'Sabeel – The Muslim\'s Companion (from Mawaqeety)\n\nPrayer times are calculated on your device without internet, with the same engine as the desktop program.\nQuran text: the Uthmani script from the Noble Quran Encyclopedia (quranenc.com) via the quran-json project – CC BY-SA 4.0 license.\nMushaf pages: the Madinah Mushaf (Hafs narration) from the King Fahd Glorious Quran Printing Complex, via the Quran-PNG project on GitHub.\nMushaf font: Amiri Quran (OFL). Adhan recordings from a public collection on GitHub; rights belong to their owners.\nThe stories of the Prophets are based on the Quran and the authentic Sunnah; we welcome notes from scholars.'**
  String get aboutText;

  /// No description provided for @chooseFajrAdhan.
  ///
  /// In en, this message translates to:
  /// **'Choose the Fajr adhan'**
  String get chooseFajrAdhan;

  /// No description provided for @chooseAdhan.
  ///
  /// In en, this message translates to:
  /// **'Choose the adhan voice'**
  String get chooseAdhan;

  /// No description provided for @searchMuezzin.
  ///
  /// In en, this message translates to:
  /// **'Search by muezzin name'**
  String get searchMuezzin;

  /// No description provided for @chooseCity.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get chooseCity;

  /// No description provided for @locateMe.
  ///
  /// In en, this message translates to:
  /// **'Detect my location automatically'**
  String get locateMe;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search for a city or country'**
  String get searchCity;

  /// No description provided for @currentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current version: {version}'**
  String currentVersion(Object version);

  /// No description provided for @checkingUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get checkingUpdates;

  /// No description provided for @checkUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkUpdates;

  /// No description provided for @colors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get colors;

  /// No description provided for @backupShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Sabeel backup'**
  String get backupShareTitle;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the backup'**
  String get backupFailed;

  /// No description provided for @restoreQ.
  ///
  /// In en, this message translates to:
  /// **'Restore the backup?'**
  String get restoreQ;

  /// No description provided for @restoreWarn.
  ///
  /// In en, this message translates to:
  /// **'Your current statistics and settings will be replaced with the file\'s data.'**
  String get restoreWarn;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Restored'**
  String get restored;

  /// No description provided for @notABackup.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a Sabeel backup'**
  String get notABackup;

  /// No description provided for @backupHint.
  ///
  /// In en, this message translates to:
  /// **'Save a backup before changing your phone or deleting the app, then restore it on the new phone.'**
  String get backupHint;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// No description provided for @adhkarDone.
  ///
  /// In en, this message translates to:
  /// **'You completed the {morning}. May Allah accept from you 🤍'**
  String adhkarDone(Object morning);

  /// No description provided for @shareAsImage.
  ///
  /// In en, this message translates to:
  /// **'Share as image'**
  String get shareAsImage;

  /// No description provided for @repeatCount.
  ///
  /// In en, this message translates to:
  /// **'Repeat: {count}'**
  String repeatCount(Object count);

  /// No description provided for @repeatOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get repeatOnce;

  /// No description provided for @adhkarModeAll.
  ///
  /// In en, this message translates to:
  /// **'All adhkar'**
  String get adhkarModeAll;

  /// No description provided for @adhkarModeMine.
  ///
  /// In en, this message translates to:
  /// **'My adhkar'**
  String get adhkarModeMine;

  /// No description provided for @adhkarMineEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit my adhkar'**
  String get adhkarMineEdit;

  /// No description provided for @adhkarMineTitle.
  ///
  /// In en, this message translates to:
  /// **'My own adhkar'**
  String get adhkarMineTitle;

  /// No description provided for @adhkarMineIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose which morning and evening adhkar you read, and add your own. They show in the Adhkar tab when you pick \"My adhkar\".'**
  String get adhkarMineIntro;

  /// No description provided for @adhkarFromApp.
  ///
  /// In en, this message translates to:
  /// **'From the app\'s adhkar'**
  String get adhkarFromApp;

  /// No description provided for @adhkarSelectAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adhkarSelectAll;

  /// No description provided for @adhkarSelectNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get adhkarSelectNone;

  /// No description provided for @adhkarWritten.
  ///
  /// In en, this message translates to:
  /// **'Adhkar you added'**
  String get adhkarWritten;

  /// No description provided for @adhkarWrittenNone.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any for this time yet.'**
  String get adhkarWrittenNone;

  /// No description provided for @adhkarAddCustom.
  ///
  /// In en, this message translates to:
  /// **'Add a dhikr'**
  String get adhkarAddCustom;

  /// No description provided for @adhkarEditCustom.
  ///
  /// In en, this message translates to:
  /// **'Edit the dhikr'**
  String get adhkarEditCustom;

  /// No description provided for @adhkarCustomText.
  ///
  /// In en, this message translates to:
  /// **'The dhikr'**
  String get adhkarCustomText;

  /// No description provided for @adhkarCustomCount.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get adhkarCustomCount;

  /// No description provided for @adhkarCustomWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get adhkarCustomWhen;

  /// No description provided for @adhkarWhenMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get adhkarWhenMorning;

  /// No description provided for @adhkarWhenEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get adhkarWhenEvening;

  /// No description provided for @adhkarWhenBoth.
  ///
  /// In en, this message translates to:
  /// **'Morning and evening'**
  String get adhkarWhenBoth;

  /// No description provided for @adhkarCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Write the dhikr as it is in its source. Only you see it; it isn\'t shared or quoted by Sabeel.'**
  String get adhkarCustomHint;

  /// No description provided for @adhkarMineLabel.
  ///
  /// In en, this message translates to:
  /// **'✍️ Added by you'**
  String get adhkarMineLabel;

  /// No description provided for @adhkarMineEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t chosen any adhkar for this time.'**
  String get adhkarMineEmpty;

  /// No description provided for @adhkarDeleted.
  ///
  /// In en, this message translates to:
  /// **'Dhikr deleted'**
  String get adhkarDeleted;

  /// No description provided for @pageShort.
  ///
  /// In en, this message translates to:
  /// **'p. {page}'**
  String pageShort(Object page);

  /// No description provided for @quranTitle.
  ///
  /// In en, this message translates to:
  /// **'The Noble Quran'**
  String get quranTitle;

  /// No description provided for @searchAyat.
  ///
  /// In en, this message translates to:
  /// **'Search the verses'**
  String get searchAyat;

  /// No description provided for @offlineListen.
  ///
  /// In en, this message translates to:
  /// **'Listen and read offline'**
  String get offlineListen;

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @mushafTitle.
  ///
  /// In en, this message translates to:
  /// **'The Mushaf'**
  String get mushafTitle;

  /// No description provided for @mushafContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue from page {page} • Surah {name}'**
  String mushafContinue(Object page, Object name);

  /// No description provided for @readingPosition.
  ///
  /// In en, this message translates to:
  /// **'Reading position'**
  String get readingPosition;

  /// No description provided for @readingPositionSub.
  ///
  /// In en, this message translates to:
  /// **'Surah {name} • Verse {ayah} (page {ayah2})'**
  String readingPositionSub(Object name, Object ayah, Object ayah2);

  /// No description provided for @removeReadingPosition.
  ///
  /// In en, this message translates to:
  /// **'Remove the reading position'**
  String get removeReadingPosition;

  /// No description provided for @surahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get surahs;

  /// No description provided for @juzs.
  ///
  /// In en, this message translates to:
  /// **'Juz\''**
  String get juzs;

  /// No description provided for @searchSurah.
  ///
  /// In en, this message translates to:
  /// **'Search for a surah by name or number'**
  String get searchSurah;

  /// No description provided for @surahName.
  ///
  /// In en, this message translates to:
  /// **'Surah {name}'**
  String surahName(Object name);

  /// No description provided for @surahInfo.
  ///
  /// In en, this message translates to:
  /// **'{meccan} • {count} verses'**
  String surahInfo(Object meccan, Object count);

  /// No description provided for @meccan.
  ///
  /// In en, this message translates to:
  /// **'Makki'**
  String get meccan;

  /// No description provided for @medinan.
  ///
  /// In en, this message translates to:
  /// **'Madani'**
  String get medinan;

  /// No description provided for @juzN.
  ///
  /// In en, this message translates to:
  /// **'Juz\' {j}'**
  String juzN(Object j);

  /// No description provided for @juzStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts at Surah {name} • verse {j}'**
  String juzStarts(Object name, Object j);

  /// No description provided for @chooseReciter.
  ///
  /// In en, this message translates to:
  /// **'Choose the reciter'**
  String get chooseReciter;

  /// No description provided for @offlineListenTitle.
  ///
  /// In en, this message translates to:
  /// **'Listen offline'**
  String get offlineListenTitle;

  /// No description provided for @offlineListenSub.
  ///
  /// In en, this message translates to:
  /// **'Download the Mushaf or surahs to the phone'**
  String get offlineListenSub;

  /// No description provided for @quranSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the Quran'**
  String get quranSearch;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Type a word (without diacritics)'**
  String get quranSearchHint;

  /// No description provided for @moreThan200.
  ///
  /// In en, this message translates to:
  /// **'More than 200 results'**
  String get moreThan200;

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String resultsCount(Object count);

  /// No description provided for @surahAyah.
  ///
  /// In en, this message translates to:
  /// **'Surah {name} • Verse {ayah}'**
  String surahAyah(Object name, Object ayah);

  /// No description provided for @noBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet.\nTap any verse while reading to add a bookmark.'**
  String get noBookmarks;

  /// No description provided for @reciter.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get reciter;

  /// No description provided for @hisnSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the chapters and adhkar'**
  String get hisnSearch;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @fromBook.
  ///
  /// In en, this message translates to:
  /// **'From the book «{bookSource}», with its chapter and dhikr numbering.'**
  String fromBook(Object bookSource);

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @dhikrNumber.
  ///
  /// In en, this message translates to:
  /// **'Dhikr no. {number}'**
  String dhikrNumber(Object number);

  /// No description provided for @inAdhkarTab.
  ///
  /// In en, this message translates to:
  /// **'In the \"Adhkar\" tab'**
  String get inAdhkarTab;

  /// No description provided for @oneDhikr.
  ///
  /// In en, this message translates to:
  /// **'1 dhikr'**
  String get oneDhikr;

  /// No description provided for @twoDhikr.
  ///
  /// In en, this message translates to:
  /// **'2 adhkar'**
  String get twoDhikr;

  /// No description provided for @adhkarPlural.
  ///
  /// In en, this message translates to:
  /// **'adhkar'**
  String get adhkarPlural;

  /// No description provided for @adhkarPlural2.
  ///
  /// In en, this message translates to:
  /// **'adhkar'**
  String get adhkarPlural2;

  /// No description provided for @takhrij.
  ///
  /// In en, this message translates to:
  /// **'Sources: {sourcesText}'**
  String takhrij(Object sourcesText);

  /// No description provided for @fromBookTap.
  ///
  /// In en, this message translates to:
  /// **'From the book «{bookSource}»\nTap a dhikr to count it.'**
  String fromBookTap(Object bookSource);

  /// No description provided for @dhikrN.
  ///
  /// In en, this message translates to:
  /// **'Dhikr {number}'**
  String dhikrN(Object number);

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @dhikrCopied.
  ///
  /// In en, this message translates to:
  /// **'Dhikr copied'**
  String get dhikrCopied;

  /// No description provided for @customDhikr.
  ///
  /// In en, this message translates to:
  /// **'Custom dhikr'**
  String get customDhikr;

  /// No description provided for @typeDhikr.
  ///
  /// In en, this message translates to:
  /// **'Type the dhikr'**
  String get typeDhikr;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @dailyTasbeehGoal.
  ///
  /// In en, this message translates to:
  /// **'Your daily tasbeeh goal'**
  String get dailyTasbeehGoal;

  /// No description provided for @goalHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 500 (type 0 to turn it off)'**
  String get goalHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @resetCounter.
  ///
  /// In en, this message translates to:
  /// **'Reset the counter'**
  String get resetCounter;

  /// No description provided for @n33.
  ///
  /// In en, this message translates to:
  /// **'33'**
  String get n33;

  /// No description provided for @n100.
  ///
  /// In en, this message translates to:
  /// **'100'**
  String get n100;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @afterPrayerSeq.
  ///
  /// In en, this message translates to:
  /// **'After prayer 33+33+34'**
  String get afterPrayerSeq;

  /// No description provided for @ofTarget.
  ///
  /// In en, this message translates to:
  /// **'of {target}'**
  String ofTarget(Object target);

  /// No description provided for @freeCount.
  ///
  /// In en, this message translates to:
  /// **'Free count'**
  String get freeCount;

  /// No description provided for @afterPrayerStep.
  ///
  /// In en, this message translates to:
  /// **'Step {tasbeehStep} of 3 • Tasbeeh after prayer'**
  String afterPrayerStep(Object tasbeehStep);

  /// No description provided for @tapAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Tap the circle or anywhere on the screen'**
  String get tapAnywhere;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @allTime.
  ///
  /// In en, this message translates to:
  /// **'All-time total'**
  String get allTime;

  /// No description provided for @dailyWird.
  ///
  /// In en, this message translates to:
  /// **'Your daily wird'**
  String get dailyWird;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @wirdDone.
  ///
  /// In en, this message translates to:
  /// **'✓ You completed your wird today. May Allah accept from you'**
  String get wirdDone;

  /// No description provided for @palEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald & Gold'**
  String get palEmerald;

  /// No description provided for @palRoyal.
  ///
  /// In en, this message translates to:
  /// **'Royal Blue'**
  String get palRoyal;

  /// No description provided for @palViolet.
  ///
  /// In en, this message translates to:
  /// **'Night Violet'**
  String get palViolet;

  /// No description provided for @palMaroon.
  ///
  /// In en, this message translates to:
  /// **'Maroon'**
  String get palMaroon;

  /// No description provided for @palDesert.
  ///
  /// In en, this message translates to:
  /// **'Desert Sand'**
  String get palDesert;

  /// No description provided for @palTurquoise.
  ///
  /// In en, this message translates to:
  /// **'Turquoise'**
  String get palTurquoise;

  /// No description provided for @palAmoled.
  ///
  /// In en, this message translates to:
  /// **'Charcoal Black'**
  String get palAmoled;

  /// No description provided for @palSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get palSunset;

  /// No description provided for @palOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get palOlive;

  /// No description provided for @palSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get palSilver;

  /// No description provided for @palMocha.
  ///
  /// In en, this message translates to:
  /// **'Mocha'**
  String get palMocha;

  /// No description provided for @palLatte.
  ///
  /// In en, this message translates to:
  /// **'Latte'**
  String get palLatte;

  /// No description provided for @palCocoa.
  ///
  /// In en, this message translates to:
  /// **'Cocoa'**
  String get palCocoa;

  /// No description provided for @palCaramel.
  ///
  /// In en, this message translates to:
  /// **'Caramel'**
  String get palCaramel;

  /// No description provided for @palRose.
  ///
  /// In en, this message translates to:
  /// **'Dusty Rose'**
  String get palRose;

  /// No description provided for @palMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get palMint;

  /// No description provided for @palNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get palNavy;

  /// No description provided for @palLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get palLavender;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @hMuharram.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get hMuharram;

  /// No description provided for @hSafar.
  ///
  /// In en, this message translates to:
  /// **'Safar'**
  String get hSafar;

  /// No description provided for @hRabi1.
  ///
  /// In en, this message translates to:
  /// **'Rabi\' al-Awwal'**
  String get hRabi1;

  /// No description provided for @hRabi2.
  ///
  /// In en, this message translates to:
  /// **'Rabi\' al-Akhir'**
  String get hRabi2;

  /// No description provided for @hJumada1.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Ula'**
  String get hJumada1;

  /// No description provided for @hJumada2.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Akhirah'**
  String get hJumada2;

  /// No description provided for @hRajab.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get hRajab;

  /// No description provided for @hShaban.
  ///
  /// In en, this message translates to:
  /// **'Sha\'ban'**
  String get hShaban;

  /// No description provided for @hShawwal.
  ///
  /// In en, this message translates to:
  /// **'Shawwal'**
  String get hShawwal;

  /// No description provided for @hDhulQadah.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Qa\'dah'**
  String get hDhulQadah;

  /// No description provided for @hDhulHijjah.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Hijjah'**
  String get hDhulHijjah;

  /// No description provided for @hijriSuffix.
  ///
  /// In en, this message translates to:
  /// **'AH'**
  String get hijriSuffix;

  /// No description provided for @hijriDate.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year} AH'**
  String hijriDate(Object day, Object month, Object year);

  /// No description provided for @minuteOne.
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get minuteOne;

  /// No description provided for @minutesN.
  ///
  /// In en, this message translates to:
  /// **'{n} minutes'**
  String minutesN(Object n);

  /// No description provided for @pageOne.
  ///
  /// In en, this message translates to:
  /// **'1 page'**
  String get pageOne;

  /// No description provided for @pagesN.
  ///
  /// In en, this message translates to:
  /// **'{n} pages'**
  String pagesN(Object n);

  /// No description provided for @langSection.
  ///
  /// In en, this message translates to:
  /// **'Language / اللغة'**
  String get langSection;

  /// No description provided for @langArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية (Arabic)'**
  String get langArabic;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @contentInArabic.
  ///
  /// In en, this message translates to:
  /// **'Content is in Arabic'**
  String get contentInArabic;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off on this device'**
  String get locationOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access was not allowed'**
  String get locationDenied;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t determine the location'**
  String get locationFailed;

  /// No description provided for @chPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get chPrayerTimes;

  /// No description provided for @chPrayerTimesDesc.
  ///
  /// In en, this message translates to:
  /// **'Alert when the prayer time begins'**
  String get chPrayerTimesDesc;

  /// No description provided for @chPreAlert.
  ///
  /// In en, this message translates to:
  /// **'Reminder before the prayer'**
  String get chPreAlert;

  /// No description provided for @chPreAlertDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminder before the time begins'**
  String get chPreAlertDesc;

  /// No description provided for @chCountdown.
  ///
  /// In en, this message translates to:
  /// **'Time left to the prayer'**
  String get chCountdown;

  /// No description provided for @chCountdownDesc.
  ///
  /// In en, this message translates to:
  /// **'Persistent notification showing the countdown to the next prayer'**
  String get chCountdownDesc;

  /// No description provided for @sunriseAt.
  ///
  /// In en, this message translates to:
  /// **'Sunrise • {use24h}'**
  String sunriseAt(Object use24h);

  /// No description provided for @prayerAt.
  ///
  /// In en, this message translates to:
  /// **'{nameAr} prayer • {use24h}'**
  String prayerAt(Object nameAr, Object use24h);

  /// No description provided for @countdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Time left to the next prayer • {nameAr}'**
  String countdownTitle(Object nameAr);

  /// No description provided for @prayerNear.
  ///
  /// In en, this message translates to:
  /// **'{name} prayer is near'**
  String prayerNear(Object name);

  /// No description provided for @preAlertBody.
  ///
  /// In en, this message translates to:
  /// **'{preAlertMinutes} left • {name} {timeText}'**
  String preAlertBody(Object preAlertMinutes, Object name, Object timeText);

  /// No description provided for @prayerTimeNow.
  ///
  /// In en, this message translates to:
  /// **'It is now time for the {name} prayer'**
  String prayerTimeNow(Object name);

  /// No description provided for @adhanTestAt.
  ///
  /// In en, this message translates to:
  /// **'Adhan test from Sabeel • {use24h}'**
  String adhanTestAt(Object use24h);

  /// No description provided for @adhanTest.
  ///
  /// In en, this message translates to:
  /// **'Adhan test from Sabeel'**
  String get adhanTest;

  /// No description provided for @leftToSunrise.
  ///
  /// In en, this message translates to:
  /// **'{left} left until sunrise'**
  String leftToSunrise(Object left);

  /// No description provided for @leftToPrayer.
  ///
  /// In en, this message translates to:
  /// **'{left} left until {name}'**
  String leftToPrayer(Object left, Object name);

  /// No description provided for @sunriseNow.
  ///
  /// In en, this message translates to:
  /// **'It is sunrise time'**
  String get sunriseNow;

  /// No description provided for @whiteDaysTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow is the first of the White Days'**
  String get whiteDaysTomorrow;

  /// No description provided for @whiteDaysBody.
  ///
  /// In en, this message translates to:
  /// **'Fasting the 13th, 14th and 15th of {m} is a Sunnah the Prophet ﷺ recommended'**
  String whiteDaysBody(Object m);

  /// No description provided for @tomorrowOccasion.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow is {name}'**
  String tomorrowOccasion(Object name);

  /// No description provided for @tomorrowOccasion2.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {name}'**
  String tomorrowOccasion2(Object name);

  /// No description provided for @tomorrowMonday.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow is Monday'**
  String get tomorrowMonday;

  /// No description provided for @tomorrowThursday.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow is Thursday'**
  String get tomorrowThursday;

  /// No description provided for @monThuBody.
  ///
  /// In en, this message translates to:
  /// **'Fasting Mondays and Thursdays is from the Sunnah of the Prophet ﷺ'**
  String get monThuBody;

  /// No description provided for @khatmaNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'📖 Your Quran wird today'**
  String get khatmaNotifTitle;

  /// No description provided for @khatmaNotifBody.
  ///
  /// In en, this message translates to:
  /// **'{pages} • open the Mushaf and continue your khatma'**
  String khatmaNotifBody(Object pages);

  /// No description provided for @chPlannerDesc.
  ///
  /// In en, this message translates to:
  /// **'Reminders of today\'s tasks, your plan and its summary'**
  String get chPlannerDesc;

  /// No description provided for @taskNow.
  ///
  /// In en, this message translates to:
  /// **'Time for your task • {time} • {minutes}'**
  String taskNow(Object time, Object minutes);

  /// No description provided for @taskSoon.
  ///
  /// In en, this message translates to:
  /// **'Starts in {remind} • {time}'**
  String taskSoon(Object remind, Object time);

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'🗒️ Your day\'s plan: {n}'**
  String planTitle(Object n);

  /// No description provided for @planBody.
  ///
  /// In en, this message translates to:
  /// **'Open the Day Planner to see your schedule between the prayers'**
  String get planBody;

  /// No description provided for @daySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'📋 Your day\'s summary'**
  String get daySummaryTitle;

  /// No description provided for @daySummaryBody.
  ///
  /// In en, this message translates to:
  /// **'You completed {done} of {total}{minutes}'**
  String daySummaryBody(Object done, Object total, Object minutes);

  /// No description provided for @focusMinutes.
  ///
  /// In en, this message translates to:
  /// **' • {minutes} of focus'**
  String focusMinutes(Object minutes);

  /// No description provided for @daySummaryHint.
  ///
  /// In en, this message translates to:
  /// **'Review what you did today, and plan tomorrow'**
  String get daySummaryHint;

  /// No description provided for @taskOne.
  ///
  /// In en, this message translates to:
  /// **'1 task'**
  String get taskOne;

  /// No description provided for @taskTwo.
  ///
  /// In en, this message translates to:
  /// **'2 tasks'**
  String get taskTwo;

  /// No description provided for @tasksFew.
  ///
  /// In en, this message translates to:
  /// **'{n} tasks'**
  String tasksFew(Object n);

  /// No description provided for @tasksMany.
  ///
  /// In en, this message translates to:
  /// **'{n} tasks'**
  String tasksMany(Object n);

  /// No description provided for @chFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday reminder'**
  String get chFriday;

  /// No description provided for @chFridayDesc.
  ///
  /// In en, this message translates to:
  /// **'Surat al-Kahf and the hour of response on Friday'**
  String get chFridayDesc;

  /// No description provided for @readNow.
  ///
  /// In en, this message translates to:
  /// **'Read now'**
  String get readNow;

  /// No description provided for @remindInHour.
  ///
  /// In en, this message translates to:
  /// **'Remind me in an hour'**
  String get remindInHour;

  /// No description provided for @kahfNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'📖 Don\'t forget Surat al-Kahf'**
  String get kahfNotifTitle;

  /// No description provided for @fridayNightBegan.
  ///
  /// In en, this message translates to:
  /// **'Friday night has begun. {kahfBody}'**
  String fridayNightBegan(Object kahfBody);

  /// No description provided for @fridayHourTitle.
  ///
  /// In en, this message translates to:
  /// **'🤲 The hour of response'**
  String get fridayHourTitle;

  /// No description provided for @fridayHourBody.
  ///
  /// In en, this message translates to:
  /// **'The last hour of Friday: make plenty of dua and send blessings upon the Prophet ﷺ.'**
  String get fridayHourBody;

  /// No description provided for @didYouPray.
  ///
  /// In en, this message translates to:
  /// **'Did you pray?'**
  String get didYouPray;

  /// No description provided for @chPrayerCheckDesc.
  ///
  /// In en, this message translates to:
  /// **'A question after each prayer to log it in your statistics'**
  String get chPrayerCheckDesc;

  /// No description provided for @prayedMosque.
  ///
  /// In en, this message translates to:
  /// **'🕌 At the mosque'**
  String get prayedMosque;

  /// No description provided for @prayedJamaah.
  ///
  /// In en, this message translates to:
  /// **'👥 In congregation'**
  String get prayedJamaah;

  /// No description provided for @prayedAlone.
  ///
  /// In en, this message translates to:
  /// **'🧍 Alone'**
  String get prayedAlone;

  /// No description provided for @didYouPrayName.
  ///
  /// In en, this message translates to:
  /// **'Did you pray {nameAr}? 🤍'**
  String didYouPrayName(Object nameAr);

  /// No description provided for @logToComplete.
  ///
  /// In en, this message translates to:
  /// **'Log your prayer to complete today\'s statistics.'**
  String get logToComplete;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'You\'re using the latest version.'**
  String get upToDate;

  /// No description provided for @updateOnPlay.
  ///
  /// In en, this message translates to:
  /// **'A new version is available on Google Play.'**
  String get updateOnPlay;

  /// No description provided for @updatingPlay.
  ///
  /// In en, this message translates to:
  /// **'Updating from Google Play...'**
  String get updatingPlay;

  /// No description provided for @updateCheckFailedNet.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for updates. Make sure you\'re connected to the internet.'**
  String get updateCheckFailedNet;

  /// No description provided for @updateAvailableSabeel.
  ///
  /// In en, this message translates to:
  /// **'A new version of Sabeel is available.'**
  String get updateAvailableSabeel;

  /// No description provided for @downloadingLatest.
  ///
  /// In en, this message translates to:
  /// **'Downloading the latest version...'**
  String get downloadingLatest;

  /// No description provided for @downloadingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Downloading the update. Open the file when it finishes and tap \"Install\".'**
  String get downloadingUpdate;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version is available.'**
  String get updateAvailable;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for updates.'**
  String get updateCheckFailed;

  /// No description provided for @adhanSilenceHint.
  ///
  /// In en, this message translates to:
  /// **'Turn the phone face down or press the power button to silence the adhan.'**
  String get adhanSilenceHint;

  /// No description provided for @wdMon.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get wdMon;

  /// No description provided for @wdTue.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get wdTue;

  /// No description provided for @wdWed.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wdWed;

  /// No description provided for @wdThu.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get wdThu;

  /// No description provided for @wdFri.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get wdFri;

  /// No description provided for @wdSat.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get wdSat;

  /// No description provided for @wdSun.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get wdSun;

  /// No description provided for @durMin.
  ///
  /// In en, this message translates to:
  /// **'{m} min'**
  String durMin(Object m);

  /// No description provided for @durHours.
  ///
  /// In en, this message translates to:
  /// **'{h} h'**
  String durHours(Object h);

  /// No description provided for @durHoursMin.
  ///
  /// In en, this message translates to:
  /// **'{h} h {r} min'**
  String durHoursMin(Object h, Object r);

  /// No description provided for @plannerSettings.
  ///
  /// In en, this message translates to:
  /// **'Planner settings'**
  String get plannerSettings;

  /// No description provided for @plannerSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get plannerSchedule;

  /// No description provided for @plannerTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get plannerTasks;

  /// No description provided for @plannerSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get plannerSummary;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @plannerDaySpan.
  ///
  /// In en, this message translates to:
  /// **'From {dayStart} to {dayEnd} • prayers are reserved'**
  String plannerDaySpan(Object dayStart, Object dayEnd);

  /// No description provided for @plannerArranged.
  ///
  /// In en, this message translates to:
  /// **'Your day is arranged around the prayers'**
  String get plannerArranged;

  /// No description provided for @arrangeMyDay.
  ///
  /// In en, this message translates to:
  /// **'Arrange my day'**
  String get arrangeMyDay;

  /// No description provided for @plannerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks for this day yet.\nAdd a task and the planner will place it in your free time between the prayers.'**
  String get plannerEmpty;

  /// No description provided for @swipeTaskHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe a task to complete or delete it'**
  String get swipeTaskHint;

  /// No description provided for @quickTaskHint.
  ///
  /// In en, this message translates to:
  /// **'Add a quick task…'**
  String get quickTaskHint;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @prayerName.
  ///
  /// In en, this message translates to:
  /// **'{name} prayer'**
  String prayerName(Object name);

  /// No description provided for @freeTime.
  ///
  /// In en, this message translates to:
  /// **'Free time • {from}  ({from2} – {to})'**
  String freeTime(Object from, Object from2, Object to);

  /// No description provided for @atStart.
  ///
  /// In en, this message translates to:
  /// **'At the start'**
  String get atStart;

  /// No description provided for @minBefore.
  ///
  /// In en, this message translates to:
  /// **'{remind} min before'**
  String minBefore(Object remind);

  /// No description provided for @postponedFromYesterday.
  ///
  /// In en, this message translates to:
  /// **'↩ Postponed from yesterday'**
  String get postponedFromYesterday;

  /// No description provided for @conflicts.
  ///
  /// In en, this message translates to:
  /// **'⚠ Conflicts with a prayer or a task'**
  String get conflicts;

  /// No description provided for @notDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get notDone;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get markDone;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @dropIt.
  ///
  /// In en, this message translates to:
  /// **'Drop it'**
  String get dropIt;

  /// No description provided for @taskDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted «{title}»'**
  String taskDeleted(Object title);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @didNotFit.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t fit today ({count})'**
  String didNotFit(Object count);

  /// No description provided for @moveToTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Move it to tomorrow'**
  String get moveToTomorrow;

  /// No description provided for @percentR.
  ///
  /// In en, this message translates to:
  /// **'{ratio}%'**
  String percentR(Object ratio);

  /// No description provided for @noTasksToday.
  ///
  /// In en, this message translates to:
  /// **'No tasks today yet'**
  String get noTasksToday;

  /// No description provided for @doneOfTotal.
  ///
  /// In en, this message translates to:
  /// **'You completed {done} of {total}'**
  String doneOfTotal(Object done, Object total);

  /// No description provided for @focusToday.
  ///
  /// In en, this message translates to:
  /// **'⏱ {minutes} of focus today'**
  String focusToday(Object minutes);

  /// No description provided for @focusWeek.
  ///
  /// In en, this message translates to:
  /// **'📅 {weekMinutes} in the last 7 days'**
  String focusWeek(Object weekMinutes);

  /// No description provided for @doneThisWeek.
  ///
  /// In en, this message translates to:
  /// **'✅ {weekDone} completed this week'**
  String doneThisWeek(Object weekDone);

  /// No description provided for @weekProgress.
  ///
  /// In en, this message translates to:
  /// **'This week\'s progress'**
  String get weekProgress;

  /// No description provided for @weekProgressSub.
  ///
  /// In en, this message translates to:
  /// **'The share of tasks completed each day, with focus minutes below'**
  String get weekProgressSub;

  /// No description provided for @todayByPriority.
  ///
  /// In en, this message translates to:
  /// **'Today\'s tasks by priority'**
  String get todayByPriority;

  /// No description provided for @plannerPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Tasks are stored on your device only, and included in the backup.'**
  String get plannerPrivacy;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String minutesShort(Object minutes);

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTask;

  /// No description provided for @taskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get taskTitle;

  /// No description provided for @expectedDuration.
  ///
  /// In en, this message translates to:
  /// **'Expected duration'**
  String get expectedDuration;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @minutesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of minutes'**
  String get minutesCountLabel;

  /// No description provided for @minuteUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minuteUnit;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get automatic;

  /// No description provided for @fixedTime.
  ///
  /// In en, this message translates to:
  /// **'Fixed time'**
  String get fixedTime;

  /// No description provided for @startsEnds.
  ///
  /// In en, this message translates to:
  /// **'Starts {fixed}, ends {minutes}'**
  String startsEnds(Object fixed, Object minutes);

  /// No description provided for @autoPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'The planner puts it in the first free slot that fits between the prayers'**
  String get autoPlaceHint;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @noReminder.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get noReminder;

  /// No description provided for @minBeforeR.
  ///
  /// In en, this message translates to:
  /// **'{r} min before'**
  String minBeforeR(Object r);

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @dayStart.
  ///
  /// In en, this message translates to:
  /// **'Start of the day'**
  String get dayStart;

  /// No description provided for @fromFajrAt.
  ///
  /// In en, this message translates to:
  /// **'From Fajr ({fajr})'**
  String fromFajrAt(Object fajr);

  /// No description provided for @fromFajr.
  ///
  /// In en, this message translates to:
  /// **'From Fajr'**
  String get fromFajr;

  /// No description provided for @dayEnd.
  ///
  /// In en, this message translates to:
  /// **'End of the day (bedtime)'**
  String get dayEnd;

  /// No description provided for @prayerBuffer.
  ///
  /// In en, this message translates to:
  /// **'Time for each prayer: {buffer}'**
  String prayerBuffer(Object buffer);

  /// No description provided for @jumuahBuffer.
  ///
  /// In en, this message translates to:
  /// **'Jumu\'ah prayer: {jumuaBuffer}'**
  String jumuahBuffer(Object jumuaBuffer);

  /// No description provided for @carryOver.
  ///
  /// In en, this message translates to:
  /// **'Carry unfinished tasks over to tomorrow'**
  String get carryOver;

  /// No description provided for @taskReminders.
  ///
  /// In en, this message translates to:
  /// **'Task reminders'**
  String get taskReminders;

  /// No description provided for @taskRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'According to the reminder you choose for each task'**
  String get taskRemindersSub;

  /// No description provided for @morningPlan.
  ///
  /// In en, this message translates to:
  /// **'Your day\'s plan after Fajr'**
  String get morningPlan;

  /// No description provided for @eveningSummary.
  ///
  /// In en, this message translates to:
  /// **'Your day\'s summary after Isha'**
  String get eveningSummary;

  /// No description provided for @plannerStart.
  ///
  /// In en, this message translates to:
  /// **'Start planning your day around the prayers'**
  String get plannerStart;

  /// No description provided for @todayTasksCard.
  ///
  /// In en, this message translates to:
  /// **'🗒️ Today\'s tasks'**
  String get todayTasksCard;

  /// No description provided for @plannerCardCount.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} • Day Planner ›'**
  String plannerCardCount(Object done, Object total);

  /// No description provided for @allTasksDone.
  ///
  /// In en, this message translates to:
  /// **'You completed all of today\'s tasks. May Allah bless your time 🤍'**
  String get allTasksDone;

  /// No description provided for @leftoverHint.
  ///
  /// In en, this message translates to:
  /// **'What\'s left didn\'t fit today: move it to tomorrow'**
  String get leftoverHint;

  /// No description provided for @nextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextLabel;

  /// No description provided for @plannerNoTasks.
  ///
  /// In en, this message translates to:
  /// **'Day Planner: no tasks today'**
  String get plannerNoTasks;

  /// No description provided for @plannerDoneOf.
  ///
  /// In en, this message translates to:
  /// **'Day Planner: {done} of {total}'**
  String plannerDoneOf(Object done, Object total);

  /// No description provided for @focusLast7.
  ///
  /// In en, this message translates to:
  /// **'{minutes} of focus in the last 7 days'**
  String focusLast7(Object minutes);

  /// No description provided for @timesOnce.
  ///
  /// In en, this message translates to:
  /// **'once'**
  String get timesOnce;

  /// No description provided for @timesTwice.
  ///
  /// In en, this message translates to:
  /// **'twice'**
  String get timesTwice;

  /// No description provided for @timesFew.
  ///
  /// In en, this message translates to:
  /// **'{n} times'**
  String timesFew(Object n);

  /// No description provided for @timesMany.
  ///
  /// In en, this message translates to:
  /// **'{n} times'**
  String timesMany(Object n);

  /// No description provided for @ayahOne.
  ///
  /// In en, this message translates to:
  /// **'1 verse'**
  String get ayahOne;

  /// No description provided for @ayahTwo.
  ///
  /// In en, this message translates to:
  /// **'2 verses'**
  String get ayahTwo;

  /// No description provided for @ayatFew.
  ///
  /// In en, this message translates to:
  /// **'{n} verses'**
  String ayatFew(Object n);

  /// No description provided for @ayatMany.
  ///
  /// In en, this message translates to:
  /// **'{n} verses'**
  String ayatMany(Object n);

  /// No description provided for @dayOne.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get dayOne;

  /// No description provided for @dayTwo.
  ///
  /// In en, this message translates to:
  /// **'2 days'**
  String get dayTwo;

  /// No description provided for @daysFew.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String daysFew(Object n);

  /// No description provided for @daysMany.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String daysMany(Object n);

  /// No description provided for @noPause.
  ///
  /// In en, this message translates to:
  /// **'No pause'**
  String get noPause;

  /// No description provided for @secondOne.
  ///
  /// In en, this message translates to:
  /// **'1 second'**
  String get secondOne;

  /// No description provided for @secondTwo.
  ///
  /// In en, this message translates to:
  /// **'2 seconds'**
  String get secondTwo;

  /// No description provided for @secondsN.
  ///
  /// In en, this message translates to:
  /// **'{n} seconds'**
  String secondsN(Object n);

  /// No description provided for @surahAyahFrom.
  ///
  /// In en, this message translates to:
  /// **'Surah {name} • verse {from}'**
  String surahAyahFrom(Object name, Object from);

  /// No description provided for @surahAyatRange.
  ///
  /// In en, this message translates to:
  /// **'Surah {name} • verses {from}–{to}'**
  String surahAyatRange(Object name, Object from, Object to);

  /// No description provided for @hifzSub.
  ///
  /// In en, this message translates to:
  /// **'Repeat the verses in the reciter\'s voice, test your memorization and review it on time'**
  String get hifzSub;

  /// No description provided for @hifzMemorized.
  ///
  /// In en, this message translates to:
  /// **'Memorized {memorized}{due}'**
  String hifzMemorized(Object memorized, Object due);

  /// No description provided for @hifzDueToday.
  ///
  /// In en, this message translates to:
  /// **' • {due} to review today'**
  String hifzDueToday(Object due);

  /// No description provided for @hifzNoReview.
  ///
  /// In en, this message translates to:
  /// **' • no review today'**
  String get hifzNoReview;

  /// No description provided for @hifzPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing • Surah {name} verse {ayah}'**
  String hifzPlaying(Object name, Object ayah);

  /// No description provided for @hifzRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repetition {rep} of {each}{rounds}'**
  String hifzRepeat(Object rep, Object each, Object rounds);

  /// No description provided for @hifzRound.
  ///
  /// In en, this message translates to:
  /// **' • round {player} of {rounds}'**
  String hifzRound(Object player, Object rounds);

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @hifzRepeatTab.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get hifzRepeatTab;

  /// No description provided for @hifzTestTab.
  ///
  /// In en, this message translates to:
  /// **'Test yourself'**
  String get hifzTestTab;

  /// No description provided for @hifzProgressTab.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get hifzProgressTab;

  /// No description provided for @hifzRangeInfo.
  ///
  /// In en, this message translates to:
  /// **'{count} of {count2} • memorized {number}'**
  String hifzRangeInfo(Object count, Object count2, Object number);

  /// No description provided for @fromAyah.
  ///
  /// In en, this message translates to:
  /// **'From verse'**
  String get fromAyah;

  /// No description provided for @toAyah.
  ///
  /// In en, this message translates to:
  /// **'To verse'**
  String get toAyah;

  /// No description provided for @chooseSurah.
  ///
  /// In en, this message translates to:
  /// **'Choose the surah'**
  String get chooseSurah;

  /// No description provided for @memorizedN.
  ///
  /// In en, this message translates to:
  /// **'Memorized {number}'**
  String memorizedN(Object number);

  /// No description provided for @repeatEachAyah.
  ///
  /// In en, this message translates to:
  /// **'Repeat each verse'**
  String get repeatEachAyah;

  /// No description provided for @thenWholeRange.
  ///
  /// In en, this message translates to:
  /// **'Then repeat the whole passage'**
  String get thenWholeRange;

  /// No description provided for @pauseBetween.
  ///
  /// In en, this message translates to:
  /// **'Pause between repetitions'**
  String get pauseBetween;

  /// No description provided for @ayahN.
  ///
  /// In en, this message translates to:
  /// **'Verse {ayah}'**
  String ayahN(Object ayah);

  /// No description provided for @prevAyah.
  ///
  /// In en, this message translates to:
  /// **'Previous verse'**
  String get prevAyah;

  /// No description provided for @nextAyah.
  ///
  /// In en, this message translates to:
  /// **'Next verse'**
  String get nextAyah;

  /// No description provided for @startRepeat.
  ///
  /// In en, this message translates to:
  /// **'Start repeating'**
  String get startRepeat;

  /// No description provided for @hifzEachHint.
  ///
  /// In en, this message translates to:
  /// **'Each verse {each}, then the next{rounds} • tap a verse to start from it'**
  String hifzEachHint(Object each, Object rounds);

  /// No description provided for @hifzWholeTimes.
  ///
  /// In en, this message translates to:
  /// **', and the whole passage {rounds}'**
  String hifzWholeTimes(Object rounds);

  /// No description provided for @hifzReciter.
  ///
  /// In en, this message translates to:
  /// **'Memorization reciter'**
  String get hifzReciter;

  /// No description provided for @statusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get statusNew;

  /// No description provided for @needsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get needsReview;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Memorized • due for review today'**
  String get dueToday;

  /// No description provided for @dueIn.
  ///
  /// In en, this message translates to:
  /// **'Memorized • review in {inDays}'**
  String dueIn(Object inDays);

  /// No description provided for @hideAll.
  ///
  /// In en, this message translates to:
  /// **'Hide all'**
  String get hideAll;

  /// No description provided for @firstLetters.
  ///
  /// In en, this message translates to:
  /// **'First letter of each word'**
  String get firstLetters;

  /// No description provided for @ayahOfRange.
  ///
  /// In en, this message translates to:
  /// **'Verse {a} ({from} of {count})'**
  String ayahOfRange(Object a, Object from, Object count);

  /// No description provided for @listenAyah.
  ///
  /// In en, this message translates to:
  /// **'Listen to the verse'**
  String get listenAyah;

  /// No description provided for @nextWord.
  ///
  /// In en, this message translates to:
  /// **'Next word'**
  String get nextWord;

  /// No description provided for @showAyah.
  ///
  /// In en, this message translates to:
  /// **'Show the verse'**
  String get showAyah;

  /// No description provided for @mastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get mastered;

  /// No description provided for @hideAgain.
  ///
  /// In en, this message translates to:
  /// **'Hide it again'**
  String get hideAgain;

  /// No description provided for @hifzTestHint.
  ///
  /// In en, this message translates to:
  /// **'Recite the verse from memory, and tap any word to reveal it if you get stuck. Then rate yourself: \"Mastered\" puts it on the review schedule (after 1 day, then 3, 7, 14, then every 30 days), and \"Needs review\" keeps it in today\'s list.'**
  String get hifzTestHint;

  /// No description provided for @rangeDone.
  ///
  /// In en, this message translates to:
  /// **'You completed {range} • may Allah bless you'**
  String rangeDone(Object range);

  /// No description provided for @hifzMemorizedTotal.
  ///
  /// In en, this message translates to:
  /// **'Memorized {memorized}'**
  String hifzMemorizedTotal(Object memorized);

  /// No description provided for @hifzOfTotal.
  ///
  /// In en, this message translates to:
  /// **'of {x} verses • in {count} {count2}'**
  String hifzOfTotal(Object x, Object count, Object count2);

  /// No description provided for @surahsWord.
  ///
  /// In en, this message translates to:
  /// **'surahs'**
  String get surahsWord;

  /// No description provided for @surahWord.
  ///
  /// In en, this message translates to:
  /// **'surahs'**
  String get surahWord;

  /// No description provided for @noReviewToday.
  ///
  /// In en, this message translates to:
  /// **'No review today'**
  String get noReviewToday;

  /// No description provided for @dueTodayCount.
  ///
  /// In en, this message translates to:
  /// **'{dueCount} to review today{weakCount}'**
  String dueTodayCount(Object dueCount, Object weakCount);

  /// No description provided for @weakCount.
  ///
  /// In en, this message translates to:
  /// **' • {weakCount} of them need review'**
  String weakCount(Object weakCount);

  /// No description provided for @forReviewToday.
  ///
  /// In en, this message translates to:
  /// **'To review today'**
  String get forReviewToday;

  /// No description provided for @notStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get notStarted;

  /// No description provided for @reviewDone.
  ///
  /// In en, this message translates to:
  /// **'You finished today\'s review'**
  String get reviewDone;

  /// No description provided for @hifzEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a passage, repeat it, then test yourself and rate your memorization so it appears here when it\'s due for review.'**
  String get hifzEmpty;

  /// No description provided for @hifzEmptyDue.
  ///
  /// In en, this message translates to:
  /// **'Verses appear here when they\'re due for review.'**
  String get hifzEmptyDue;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @hifzBySurah.
  ///
  /// In en, this message translates to:
  /// **'Your memorization by surah'**
  String get hifzBySurah;

  /// No description provided for @hifzScheduleNote.
  ///
  /// In en, this message translates to:
  /// **'Review schedule: a verse is reviewed 1 day after you master it, then after 3 days, then 7, 14, then every 30 days. If you rate it \"Needs review\" it goes back to the start of the schedule.'**
  String get hifzScheduleNote;

  /// No description provided for @enableAdhanFirst.
  ///
  /// In en, this message translates to:
  /// **'Turn on \"Adhan or voice alert at each prayer time\" first, then test'**
  String get enableAdhanFirst;

  /// No description provided for @preparingTest.
  ///
  /// In en, this message translates to:
  /// **'Preparing the test…'**
  String get preparingTest;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @didYouHear.
  ///
  /// In en, this message translates to:
  /// **'Did you hear the adhan?'**
  String get didYouHear;

  /// No description provided for @didYouHearSub.
  ///
  /// In en, this message translates to:
  /// **'If it didn\'t play on time with the app closed and the screen off, your phone\'s battery saver is most likely stopping it.'**
  String get didYouHearSub;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @adhanWorks.
  ///
  /// In en, this message translates to:
  /// **'Alhamdulillah, the adhan works on your phone ✓'**
  String get adhanWorks;

  /// No description provided for @testInClose.
  ///
  /// In en, this message translates to:
  /// **'The test will play in {left} seconds — close the app and turn off the screen'**
  String testInClose(Object left);

  /// No description provided for @testIn.
  ///
  /// In en, this message translates to:
  /// **'The test will play in {left} seconds'**
  String testIn(Object left);

  /// No description provided for @testNow.
  ///
  /// In en, this message translates to:
  /// **'Test time…'**
  String get testNow;

  /// No description provided for @testAdhan.
  ///
  /// In en, this message translates to:
  /// **'Test the adhan in a minute'**
  String get testAdhan;

  /// No description provided for @testVoiceSub.
  ///
  /// In en, this message translates to:
  /// **'The alert \"It is now time for the {nameAr} prayer\" with your current settings, exactly as at prayer time'**
  String testVoiceSub(Object nameAr);

  /// No description provided for @testAdhanSubAndroid.
  ///
  /// In en, this message translates to:
  /// **'The adhan with your current settings (silent mode, flip and power button), exactly as at prayer time'**
  String get testAdhanSubAndroid;

  /// No description provided for @testAdhanSub.
  ///
  /// In en, this message translates to:
  /// **'The adhan with your current settings, exactly as at prayer time'**
  String get testAdhanSub;

  /// No description provided for @brandSamsung.
  ///
  /// In en, this message translates to:
  /// **'Samsung'**
  String get brandSamsung;

  /// No description provided for @samsung1.
  ///
  /// In en, this message translates to:
  /// **'Settings → Apps → Sabeel → Battery → choose \"Unrestricted\".'**
  String get samsung1;

  /// No description provided for @samsung2.
  ///
  /// In en, this message translates to:
  /// **'Settings → Device care → Battery → Background usage limits: remove Sabeel from \"Sleeping apps\" and \"Deep sleeping apps\", and add it to \"Never sleeping apps\".'**
  String get samsung2;

  /// No description provided for @samsung3.
  ///
  /// In en, this message translates to:
  /// **'Turn off \"Put unused apps to sleep\" if present.'**
  String get samsung3;

  /// No description provided for @samsungOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Samsung\'s battery settings'**
  String get samsungOpen;

  /// No description provided for @brandXiaomi.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi / Redmi / POCO'**
  String get brandXiaomi;

  /// No description provided for @xiaomi1.
  ///
  /// In en, this message translates to:
  /// **'Settings → Apps → Manage apps → Sabeel → turn on \"Autostart\".'**
  String get xiaomi1;

  /// No description provided for @xiaomi2.
  ///
  /// In en, this message translates to:
  /// **'On the same page: Battery saver → choose \"No restrictions\".'**
  String get xiaomi2;

  /// No description provided for @xiaomi3.
  ///
  /// In en, this message translates to:
  /// **'Other permissions: allow \"Display pop-up windows while running in the background\" and \"Lock screen\".'**
  String get xiaomi3;

  /// No description provided for @xiaomi4.
  ///
  /// In en, this message translates to:
  /// **'Open recent apps and pull Sabeel\'s card down to lock it 🔒 so the system doesn\'t close it.'**
  String get xiaomi4;

  /// No description provided for @openAutostart.
  ///
  /// In en, this message translates to:
  /// **'Open the autostart page'**
  String get openAutostart;

  /// No description provided for @brandOppo.
  ///
  /// In en, this message translates to:
  /// **'OPPO / realme'**
  String get brandOppo;

  /// No description provided for @oppo1.
  ///
  /// In en, this message translates to:
  /// **'Settings → Apps → App management → Sabeel → Battery usage: turn on \"Allow background activity\" and \"Allow auto launch\".'**
  String get oppo1;

  /// No description provided for @oppo2.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery → More settings: turn off \"Optimize standby\" if possible.'**
  String get oppo2;

  /// No description provided for @lockRecent.
  ///
  /// In en, this message translates to:
  /// **'Lock Sabeel in recent apps 🔒.'**
  String get lockRecent;

  /// No description provided for @brandVivo.
  ///
  /// In en, this message translates to:
  /// **'vivo / iQOO'**
  String get brandVivo;

  /// No description provided for @vivo1.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery → Background power consumption: choose Sabeel → \"Allow high background power consumption\".'**
  String get vivo1;

  /// No description provided for @vivo2.
  ///
  /// In en, this message translates to:
  /// **'iManager → App manager → Autostart: turn on Sabeel.'**
  String get vivo2;

  /// No description provided for @openBackgroundPage.
  ///
  /// In en, this message translates to:
  /// **'Open the background-running page'**
  String get openBackgroundPage;

  /// No description provided for @brandHuawei.
  ///
  /// In en, this message translates to:
  /// **'Huawei / Honor'**
  String get brandHuawei;

  /// No description provided for @huawei1.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery → App launch → Sabeel: turn off \"Manage automatically\".'**
  String get huawei1;

  /// No description provided for @huawei2.
  ///
  /// In en, this message translates to:
  /// **'In the window that appears, turn on all three: Auto-launch, Secondary launch and Run in background.'**
  String get huawei2;

  /// No description provided for @openAppLaunch.
  ///
  /// In en, this message translates to:
  /// **'Open the app launch page'**
  String get openAppLaunch;

  /// No description provided for @brandOneplus.
  ///
  /// In en, this message translates to:
  /// **'OnePlus'**
  String get brandOneplus;

  /// No description provided for @oneplus1.
  ///
  /// In en, this message translates to:
  /// **'Settings → Battery → Battery optimization → All apps → Sabeel → \"Don\'t optimize\".'**
  String get oneplus1;

  /// No description provided for @oneplus2.
  ///
  /// In en, this message translates to:
  /// **'Settings → Apps → Sabeel → Battery usage: turn on \"Allow background activity\".'**
  String get oneplus2;

  /// No description provided for @openSettingsManually.
  ///
  /// In en, this message translates to:
  /// **'Open the phone settings manually and follow the steps'**
  String get openSettingsManually;

  /// No description provided for @recheck.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get recheck;

  /// No description provided for @batteryPermissions.
  ///
  /// In en, this message translates to:
  /// **'Battery & permissions'**
  String get batteryPermissions;

  /// No description provided for @batteryIntro.
  ///
  /// In en, this message translates to:
  /// **'Battery savers can stop the adhan while the app is closed. Check the following, then test the adhan again.'**
  String get batteryIntro;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @adhanEnabledInApp.
  ///
  /// In en, this message translates to:
  /// **'The adhan is turned on in the app'**
  String get adhanEnabledInApp;

  /// No description provided for @adhanEnabledHow.
  ///
  /// In en, this message translates to:
  /// **'Settings → Adhan → \"Adhan or voice alert at each prayer time\".'**
  String get adhanEnabledHow;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get enable;

  /// No description provided for @notificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications are allowed'**
  String get notificationsAllowed;

  /// No description provided for @notificationsWhy.
  ///
  /// In en, this message translates to:
  /// **'Without them the adhan notification and its stop button don\'t appear.'**
  String get notificationsWhy;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @exactAlarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms & reminders (to the exact minute)'**
  String get exactAlarms;

  /// No description provided for @exactAlarmsWhy.
  ///
  /// In en, this message translates to:
  /// **'Without it the adhan may be minutes late or blocked by the system.'**
  String get exactAlarmsWhy;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @batteryUnrestricted.
  ///
  /// In en, this message translates to:
  /// **'Battery: unrestricted (not optimized)'**
  String get batteryUnrestricted;

  /// No description provided for @batteryUnrestrictedHow.
  ///
  /// In en, this message translates to:
  /// **'On the page that opens: choose \"All apps\", then Sabeel → \"Don\'t optimize\" or \"Unrestricted\".'**
  String get batteryUnrestrictedHow;

  /// No description provided for @adhanWhenSilent.
  ///
  /// In en, this message translates to:
  /// **'Adhan while the phone is silent'**
  String get adhanWhenSilent;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @adhanSilentOnHint.
  ///
  /// In en, this message translates to:
  /// **'Uses the alarm volume: make sure the \"Alarm\" volume in the sound settings isn\'t zero.'**
  String get adhanSilentOnHint;

  /// No description provided for @adhanSilentOffHint.
  ///
  /// In en, this message translates to:
  /// **'In silent or vibrate mode only the notification appears, without sound.'**
  String get adhanSilentOffHint;

  /// No description provided for @yourPhone.
  ///
  /// In en, this message translates to:
  /// **'Your phone: {maker} {model}'**
  String yourPhone(Object maker, Object model);

  /// No description provided for @stepsByPhone.
  ///
  /// In en, this message translates to:
  /// **'Steps by phone model'**
  String get stepsByPhone;

  /// No description provided for @stepsForYourPhone.
  ///
  /// In en, this message translates to:
  /// **'Steps for your phone'**
  String get stepsForYourPhone;

  /// No description provided for @mostPhones.
  ///
  /// In en, this message translates to:
  /// **'Most phones: Settings → Apps → Sabeel → Battery → \"Unrestricted\". If your phone is one of the following, follow its steps too.'**
  String get mostPhones;

  /// No description provided for @otherModels.
  ///
  /// In en, this message translates to:
  /// **'Other models'**
  String get otherModels;

  /// No description provided for @batteryFooter.
  ///
  /// In en, this message translates to:
  /// **'These same settings also fix the \"Day Planner\" reminders and the \"prayer is near\" voice alert, since they use the same adhan alarms. After setting them, tap \"Test the adhan in a minute\", close the app and turn off the screen.'**
  String get batteryFooter;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @needsSetup.
  ///
  /// In en, this message translates to:
  /// **'Needs setting'**
  String get needsSetup;

  /// No description provided for @cannotCheck.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be checked on this device'**
  String get cannotCheck;

  /// No description provided for @appInfo.
  ///
  /// In en, this message translates to:
  /// **'App info'**
  String get appInfo;

  /// No description provided for @quizLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the quizzes: {error}'**
  String quizLoadFailed(Object error);

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timer;

  /// No description provided for @secondsPerQuestion.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds per question'**
  String secondsPerQuestion(Object seconds);

  /// No description provided for @mixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get mixed;

  /// No description provided for @mixedSub.
  ///
  /// In en, this message translates to:
  /// **'Questions from all sections'**
  String get mixedSub;

  /// No description provided for @quizHeader.
  ///
  /// In en, this message translates to:
  /// **'Sabeel Quizzes'**
  String get quizHeader;

  /// No description provided for @quizHeaderSub.
  ///
  /// In en, this message translates to:
  /// **'{roundSize} questions per round, each answer with its source in the app'**
  String quizHeaderSub(Object roundSize);

  /// No description provided for @rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get rounds;

  /// No description provided for @accuracyPct.
  ///
  /// In en, this message translates to:
  /// **'{accuracy}%'**
  String accuracyPct(Object accuracy);

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get accuracy;

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get dayStreak;

  /// No description provided for @longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get longestStreak;

  /// No description provided for @quizCatInfo.
  ///
  /// In en, this message translates to:
  /// **'{desc} • {count} questions'**
  String quizCatInfo(Object desc, Object count);

  /// No description provided for @notPlayed.
  ///
  /// In en, this message translates to:
  /// **'Not played'**
  String get notPlayed;

  /// No description provided for @bestScore.
  ///
  /// In en, this message translates to:
  /// **'Best {best}/{roundSize}'**
  String bestScore(Object best, Object roundSize);

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get result;

  /// No description provided for @quizNamed.
  ///
  /// In en, this message translates to:
  /// **'Quiz: {name}'**
  String quizNamed(Object name);

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {i} of {count}'**
  String questionOf(Object i, Object count);

  /// No description provided for @runStreak.
  ///
  /// In en, this message translates to:
  /// **'🔥 {run} in a row'**
  String runStreak(Object run);

  /// No description provided for @optionLetters.
  ///
  /// In en, this message translates to:
  /// **'ABCD'**
  String get optionLetters;

  /// No description provided for @correctAnswer.
  ///
  /// In en, this message translates to:
  /// **'Well done! Correct answer'**
  String get correctAnswer;

  /// No description provided for @timeUp.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up'**
  String get timeUp;

  /// No description provided for @wrongAnswer.
  ///
  /// In en, this message translates to:
  /// **'Incorrect answer'**
  String get wrongAnswer;

  /// No description provided for @theCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'The correct answer: {answer}'**
  String theCorrectAnswer(Object answer);

  /// No description provided for @sourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String sourceLabel(Object source);

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @next2.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next2;

  /// No description provided for @scoreExcellent.
  ///
  /// In en, this message translates to:
  /// **'Masha\'Allah! An excellent score'**
  String get scoreExcellent;

  /// No description provided for @scoreVeryGood.
  ///
  /// In en, this message translates to:
  /// **'Well done, a very good score'**
  String get scoreVeryGood;

  /// No description provided for @scoreGood.
  ///
  /// In en, this message translates to:
  /// **'Good, and it grows with review'**
  String get scoreGood;

  /// No description provided for @scoreLow.
  ///
  /// In en, this message translates to:
  /// **'No problem, review the sources and try again'**
  String get scoreLow;

  /// No description provided for @quizNamedQ.
  ///
  /// In en, this message translates to:
  /// **'Quiz «{name}»'**
  String quizNamedQ(Object name);

  /// No description provided for @newRecord.
  ///
  /// In en, this message translates to:
  /// **'🏆 New record'**
  String get newRecord;

  /// No description provided for @best.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get best;

  /// No description provided for @longestRun.
  ///
  /// In en, this message translates to:
  /// **'Longest run'**
  String get longestRun;

  /// No description provided for @anotherRound.
  ///
  /// In en, this message translates to:
  /// **'Another round'**
  String get anotherRound;

  /// No description provided for @shareResult.
  ///
  /// In en, this message translates to:
  /// **'Share the result'**
  String get shareResult;

  /// No description provided for @shareQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Sabeel Quizzes • {name}'**
  String shareQuizTitle(Object name);

  /// No description provided for @shareQuizBody.
  ///
  /// In en, this message translates to:
  /// **'{stars}{stars2}\nI answered {score} of {total} questions'**
  String shareQuizBody(Object stars, Object stars2, Object score, Object total);

  /// No description provided for @shareQuizSub.
  ///
  /// In en, this message translates to:
  /// **'Questions from the app\'s content with their sources'**
  String get shareQuizSub;

  /// No description provided for @reviewMissed.
  ///
  /// In en, this message translates to:
  /// **'Review what you missed'**
  String get reviewMissed;

  /// No description provided for @answerSource.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}\n{source}'**
  String answerSource(Object answer, Object source);

  /// No description provided for @umrah.
  ///
  /// In en, this message translates to:
  /// **'Umrah'**
  String get umrah;

  /// No description provided for @hajj.
  ///
  /// In en, this message translates to:
  /// **'Hajj'**
  String get hajj;

  /// No description provided for @ihramMiqats.
  ///
  /// In en, this message translates to:
  /// **'Ihram & Miqats'**
  String get ihramMiqats;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @dataLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the data'**
  String get dataLoadFailed;

  /// No description provided for @stepsInOrder.
  ///
  /// In en, this message translates to:
  /// **'{count} steps in order'**
  String stepsInOrder(Object count);

  /// No description provided for @doneNofCount.
  ///
  /// In en, this message translates to:
  /// **'Done {n} of {count}'**
  String doneNofCount(Object n, Object count);

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @collectedOn.
  ///
  /// In en, this message translates to:
  /// **'{note}\nCollected on {replaceAll}.'**
  String collectedOn(Object note, Object replaceAll);

  /// No description provided for @clearChecklistQ.
  ///
  /// In en, this message translates to:
  /// **'Clear the checklist?'**
  String get clearChecklistQ;

  /// No description provided for @clearChecklistWarn.
  ///
  /// In en, this message translates to:
  /// **'All the marks of {name} will be removed.'**
  String clearChecklistWarn(Object name);

  /// No description provided for @hajjPhaseUmrah.
  ///
  /// In en, this message translates to:
  /// **'Before the days of Hajj: Umrah'**
  String get hajjPhaseUmrah;

  /// No description provided for @hajjPhaseTarwiyah.
  ///
  /// In en, this message translates to:
  /// **'Day of Tarwiyah • 8 Dhu al-Hijjah'**
  String get hajjPhaseTarwiyah;

  /// No description provided for @hajjPhaseArafah.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah and the night at Muzdalifah • 9 Dhu al-Hijjah'**
  String get hajjPhaseArafah;

  /// No description provided for @hajjPhaseNahr.
  ///
  /// In en, this message translates to:
  /// **'Day of Sacrifice • 10 Dhu al-Hijjah'**
  String get hajjPhaseNahr;

  /// No description provided for @hajjPhaseTashreeq.
  ///
  /// In en, this message translates to:
  /// **'Days of Tashreeq • 11–13 Dhu al-Hijjah'**
  String get hajjPhaseTashreeq;

  /// No description provided for @beforeTravel.
  ///
  /// In en, this message translates to:
  /// **'Before traveling'**
  String get beforeTravel;

  /// No description provided for @rukunWajibSunnah.
  ///
  /// In en, this message translates to:
  /// **'Pillar, obligation and Sunnah'**
  String get rukunWajibSunnah;

  /// No description provided for @khilaf.
  ///
  /// In en, this message translates to:
  /// **'Differing views'**
  String get khilaf;

  /// No description provided for @khilafNote.
  ///
  /// In en, this message translates to:
  /// **'Scholars differ on the ruling of this step; what is given is the majority view or the strongest view according to the source.'**
  String get khilafNote;

  /// No description provided for @nusukTypes.
  ///
  /// In en, this message translates to:
  /// **'Types of rites: Tamattu\', Qiran, Ifrad'**
  String get nusukTypes;

  /// No description provided for @nusukTypesSub.
  ///
  /// In en, this message translates to:
  /// **'The guide follows Tamattu\', noting the differences'**
  String get nusukTypesSub;

  /// No description provided for @bestKhilaf.
  ///
  /// In en, this message translates to:
  /// **'Scholars differ on which is best'**
  String get bestKhilaf;

  /// No description provided for @hadyRequired.
  ///
  /// In en, this message translates to:
  /// **'Must offer a sacrifice (hady)'**
  String get hadyRequired;

  /// No description provided for @noHady.
  ///
  /// In en, this message translates to:
  /// **'No sacrifice (hady) required'**
  String get noHady;

  /// No description provided for @wajib.
  ///
  /// In en, this message translates to:
  /// **'Obligatory'**
  String get wajib;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @issueKhilaf.
  ///
  /// In en, this message translates to:
  /// **'Scholars differ on this issue'**
  String get issueKhilaf;

  /// No description provided for @onTheMap.
  ///
  /// In en, this message translates to:
  /// **'{name} on the map'**
  String onTheMap(Object name);

  /// No description provided for @miqatsOnMap.
  ///
  /// In en, this message translates to:
  /// **'The miqats on the map'**
  String get miqatsOnMap;

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get whatToDo;

  /// No description provided for @forQiranIfrad.
  ///
  /// In en, this message translates to:
  /// **'For Qiran and Ifrad'**
  String get forQiranIfrad;

  /// No description provided for @duasEvidence.
  ///
  /// In en, this message translates to:
  /// **'Adhkar, duas and evidence'**
  String get duasEvidence;

  /// No description provided for @commonMistakes.
  ///
  /// In en, this message translates to:
  /// **'Common mistakes'**
  String get commonMistakes;

  /// No description provided for @checklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get checklist;

  /// No description provided for @sources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sources;

  /// No description provided for @quranRef.
  ///
  /// In en, this message translates to:
  /// **'The Noble Quran • {surah} {ayah}'**
  String quranRef(Object surah, Object ayah);

  /// No description provided for @fullHadith.
  ///
  /// In en, this message translates to:
  /// **'The full hadith'**
  String get fullHadith;

  /// No description provided for @takhrijTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get takhrijTitle;

  /// No description provided for @hadithNotFound.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find the hadith.'**
  String get hadithNotFound;

  /// No description provided for @sBaqarah.
  ///
  /// In en, this message translates to:
  /// **'Al-Baqarah'**
  String get sBaqarah;

  /// No description provided for @sMaidah.
  ///
  /// In en, this message translates to:
  /// **'Al-Ma\'idah'**
  String get sMaidah;

  /// No description provided for @sHajj.
  ///
  /// In en, this message translates to:
  /// **'Al-Hajj'**
  String get sHajj;

  /// No description provided for @sFath.
  ///
  /// In en, this message translates to:
  /// **'Al-Fath'**
  String get sFath;

  /// No description provided for @surahN.
  ///
  /// In en, this message translates to:
  /// **'Surah {n}'**
  String surahN(Object n);

  /// No description provided for @ihramProhibitions.
  ///
  /// In en, this message translates to:
  /// **'Prohibitions of Ihram'**
  String get ihramProhibitions;

  /// No description provided for @permitted.
  ///
  /// In en, this message translates to:
  /// **'Permitted'**
  String get permitted;

  /// No description provided for @miqatsPlaces.
  ///
  /// In en, this message translates to:
  /// **'The miqats (places)'**
  String get miqatsPlaces;

  /// No description provided for @miqatFor.
  ///
  /// In en, this message translates to:
  /// **'For {forWhom} • about {km} km from Makkah'**
  String miqatFor(Object forWhom, Object km);

  /// No description provided for @latLngApprox.
  ///
  /// In en, this message translates to:
  /// **'{lat}° N, {lng}° E{approx}'**
  String latLngApprox(Object lat, Object lng, Object approx);

  /// No description provided for @approx.
  ///
  /// In en, this message translates to:
  /// **' (approximate)'**
  String get approx;

  /// No description provided for @onMap.
  ///
  /// In en, this message translates to:
  /// **'On the map'**
  String get onMap;

  /// No description provided for @hajjBag.
  ///
  /// In en, this message translates to:
  /// **'The pilgrim\'s bag'**
  String get hajjBag;

  /// No description provided for @mashairMap.
  ///
  /// In en, this message translates to:
  /// **'Map of the holy sites and miqats'**
  String get mashairMap;

  /// No description provided for @miqatName.
  ///
  /// In en, this message translates to:
  /// **'Miqat {name}'**
  String miqatName(Object name);

  /// No description provided for @mashair.
  ///
  /// In en, this message translates to:
  /// **'Holy sites'**
  String get mashair;

  /// No description provided for @miqatsMadinah.
  ///
  /// In en, this message translates to:
  /// **'Miqats and Madinah'**
  String get miqatsMadinah;

  /// No description provided for @satellite.
  ///
  /// In en, this message translates to:
  /// **'Satellite'**
  String get satellite;

  /// No description provided for @toVisit.
  ///
  /// In en, this message translates to:
  /// **'To visit'**
  String get toVisit;

  /// No description provided for @ofMashair.
  ///
  /// In en, this message translates to:
  /// **'One of the holy sites'**
  String get ofMashair;

  /// No description provided for @latLng.
  ///
  /// In en, this message translates to:
  /// **'{lat}° N, {lng}° E'**
  String latLng(Object lat, Object lng);

  /// No description provided for @forWhom.
  ///
  /// In en, this message translates to:
  /// **'For {forWhom}'**
  String forWhom(Object forWhom);

  /// No description provided for @toneCream.
  ///
  /// In en, this message translates to:
  /// **'Cream paper'**
  String get toneCream;

  /// No description provided for @toneWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get toneWhite;

  /// No description provided for @toneNavy.
  ///
  /// In en, this message translates to:
  /// **'Night navy'**
  String get toneNavy;

  /// No description provided for @toneBrown.
  ///
  /// In en, this message translates to:
  /// **'Night brown'**
  String get toneBrown;

  /// No description provided for @toneCharcoal.
  ///
  /// In en, this message translates to:
  /// **'Night charcoal'**
  String get toneCharcoal;

  /// No description provided for @mushafHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press any verse to read its tafsir, listen to it or bookmark it'**
  String get mushafHint;

  /// No description provided for @readingPosRemoved.
  ///
  /// In en, this message translates to:
  /// **'Reading position removed'**
  String get readingPosRemoved;

  /// No description provided for @readingPosSavedPage.
  ///
  /// In en, this message translates to:
  /// **'Reading position saved: page {page}'**
  String readingPosSavedPage(Object page);

  /// No description provided for @listenFromPageStart.
  ///
  /// In en, this message translates to:
  /// **'Listen from the start of the page'**
  String get listenFromPageStart;

  /// No description provided for @saveReadingPosHere.
  ///
  /// In en, this message translates to:
  /// **'Save the reading position here'**
  String get saveReadingPosHere;

  /// No description provided for @removePageBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove the page bookmark'**
  String get removePageBookmark;

  /// No description provided for @addPageBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark the page'**
  String get addPageBookmark;

  /// No description provided for @listenFromAyah.
  ///
  /// In en, this message translates to:
  /// **'Listen from this verse'**
  String get listenFromAyah;

  /// No description provided for @readingPosSaved.
  ///
  /// In en, this message translates to:
  /// **'Reading position saved'**
  String get readingPosSaved;

  /// No description provided for @removeBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove the bookmark'**
  String get removeBookmark;

  /// No description provided for @addAyahBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark the verse'**
  String get addAyahBookmark;

  /// No description provided for @juzHizb.
  ///
  /// In en, this message translates to:
  /// **'Juz\' {page} • {quarter}Hizb {hizb}'**
  String juzHizb(Object page, Object quarter, Object hizb);

  /// No description provided for @quarterOf.
  ///
  /// In en, this message translates to:
  /// **'quarter of '**
  String get quarterOf;

  /// No description provided for @halfOf.
  ///
  /// In en, this message translates to:
  /// **'half of '**
  String get halfOf;

  /// No description provided for @threeQuartersOf.
  ///
  /// In en, this message translates to:
  /// **'three quarters of '**
  String get threeQuartersOf;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @index.
  ///
  /// In en, this message translates to:
  /// **'Index'**
  String get index;

  /// No description provided for @saveReadingPos.
  ///
  /// In en, this message translates to:
  /// **'Save the reading position'**
  String get saveReadingPos;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @appearanceBrightness.
  ///
  /// In en, this message translates to:
  /// **'Appearance & brightness'**
  String get appearanceBrightness;

  /// No description provided for @basmala.
  ///
  /// In en, this message translates to:
  /// **'Basmala'**
  String get basmala;

  /// No description provided for @ayahShort.
  ///
  /// In en, this message translates to:
  /// **'Verse {ayah}'**
  String ayahShort(Object ayah);

  /// No description provided for @pageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load page {page}\nMake sure you\'re connected to the internet'**
  String pageLoadFailed(Object page);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @mushafColors.
  ///
  /// In en, this message translates to:
  /// **'Mushaf colors'**
  String get mushafColors;

  /// No description provided for @mushafAutoDesc.
  ///
  /// In en, this message translates to:
  /// **'Day: cream paper • Night: {label} (follows the app\'s mode)'**
  String mushafAutoDesc(Object label);

  /// No description provided for @mushafDimPct.
  ///
  /// In en, this message translates to:
  /// **'{mushafDim}%'**
  String mushafDimPct(Object mushafDim);

  /// No description provided for @pageBrightness.
  ///
  /// In en, this message translates to:
  /// **'Page brightness (doesn\'t change the phone\'s brightness)'**
  String get pageBrightness;

  /// No description provided for @pages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get pages;

  /// No description provided for @pageShortN.
  ///
  /// In en, this message translates to:
  /// **'p. {number}'**
  String pageShortN(Object number);

  /// No description provided for @startsAtSurah.
  ///
  /// In en, this message translates to:
  /// **'Starts at Surah {name}'**
  String startsAtSurah(Object name);

  /// No description provided for @pageShortJ.
  ///
  /// In en, this message translates to:
  /// **'p. {j}'**
  String pageShortJ(Object j);

  /// No description provided for @pageN.
  ///
  /// In en, this message translates to:
  /// **'Page {p}'**
  String pageN(Object p);

  /// No description provided for @surahJuz.
  ///
  /// In en, this message translates to:
  /// **'Surah {name} • Juz\' {p}'**
  String surahJuz(Object name, Object p);

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get goToPage;

  /// No description provided for @prophetsAtlas.
  ///
  /// In en, this message translates to:
  /// **'Atlas of the Prophets\' Stories'**
  String get prophetsAtlas;

  /// No description provided for @downloadStoriesOffline.
  ///
  /// In en, this message translates to:
  /// **'Download the stories to listen offline'**
  String get downloadStoriesOffline;

  /// No description provided for @storiesComingSoon.
  ///
  /// In en, this message translates to:
  /// **'The stories will be added soon'**
  String get storiesComingSoon;

  /// No description provided for @prophetsAtlasSub.
  ///
  /// In en, this message translates to:
  /// **'The stories\' places on the map: Makkah, Jerusalem, Egypt, Madyan…'**
  String get prophetsAtlasSub;

  /// No description provided for @savedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved on the phone'**
  String get savedOnPhone;

  /// No description provided for @downloadThisStory.
  ///
  /// In en, this message translates to:
  /// **'Download this story'**
  String get downloadThisStory;

  /// No description provided for @andSep.
  ///
  /// In en, this message translates to:
  /// **' and '**
  String get andSep;

  /// No description provided for @downloadingStories.
  ///
  /// In en, this message translates to:
  /// **'Downloading the stories in {voices}\'s voice'**
  String downloadingStories(Object voices);

  /// No description provided for @storyProgress.
  ///
  /// In en, this message translates to:
  /// **'{nameAr}{progress}%'**
  String storyProgress(Object nameAr, Object progress);

  /// No description provided for @storyOfBullet.
  ///
  /// In en, this message translates to:
  /// **'Story of {nameAr} • '**
  String storyOfBullet(Object nameAr);

  /// No description provided for @storiesSaved.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {male} stories saved'**
  String storiesSaved(Object saved, Object male);

  /// No description provided for @megabytes.
  ///
  /// In en, this message translates to:
  /// **'{mb} MB'**
  String megabytes(Object mb);

  /// No description provided for @storiesDownloadHint.
  ///
  /// In en, this message translates to:
  /// **'25 recorded stories. Downloading over Wi-Fi is recommended; the download continues if you leave the app.'**
  String get storiesDownloadHint;

  /// No description provided for @voiceMaleNabil.
  ///
  /// In en, this message translates to:
  /// **'Male voice (Nabil)'**
  String get voiceMaleNabil;

  /// No description provided for @voiceFemaleAreen.
  ///
  /// In en, this message translates to:
  /// **'Female voice (Areen)'**
  String get voiceFemaleAreen;

  /// No description provided for @bothVoices.
  ///
  /// In en, this message translates to:
  /// **'Both voices'**
  String get bothVoices;

  /// No description provided for @downloadAllStories.
  ///
  /// In en, this message translates to:
  /// **'Download all the stories'**
  String get downloadAllStories;

  /// No description provided for @deleteSavedStories.
  ///
  /// In en, this message translates to:
  /// **'Delete the saved stories'**
  String get deleteSavedStories;

  /// No description provided for @deleteSavedStoriesWarn.
  ///
  /// In en, this message translates to:
  /// **'The story recordings will be deleted from the phone; you can download them again at any time.'**
  String get deleteSavedStoriesWarn;

  /// No description provided for @storyPlacesMap.
  ///
  /// In en, this message translates to:
  /// **'The story\'s places on the map'**
  String get storyPlacesMap;

  /// No description provided for @nextStory.
  ///
  /// In en, this message translates to:
  /// **'Next story: {nameAr}'**
  String nextStory(Object nameAr);

  /// No description provided for @startsInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Starts in {secondsLeft} seconds'**
  String startsInSeconds(Object secondsLeft);

  /// No description provided for @stopReading.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get stopReading;

  /// No description provided for @listenStory.
  ///
  /// In en, this message translates to:
  /// **'Listen to the story'**
  String get listenStory;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @autoplayOn.
  ///
  /// In en, this message translates to:
  /// **'Autoplay on: the next story starts when the current one ends'**
  String get autoplayOn;

  /// No description provided for @autoplayOff.
  ///
  /// In en, this message translates to:
  /// **'Autoplay turned off'**
  String get autoplayOff;

  /// No description provided for @recordedVoice.
  ///
  /// In en, this message translates to:
  /// **'🎙 Recorded in {narrationVoice}\'s voice'**
  String recordedVoice(Object narrationVoice);

  /// No description provided for @voiceSettings.
  ///
  /// In en, this message translates to:
  /// **'Voice settings'**
  String get voiceSettings;

  /// No description provided for @fromQuranAyat.
  ///
  /// In en, this message translates to:
  /// **'From the verses of the Noble Quran'**
  String get fromQuranAyat;

  /// No description provided for @lessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessons;

  /// No description provided for @surahRange.
  ///
  /// In en, this message translates to:
  /// **'Surah {name} ({from}{to})'**
  String surahRange(Object name, Object from, Object to);

  /// No description provided for @listenRecitation.
  ///
  /// In en, this message translates to:
  /// **'Listen to the recitation'**
  String get listenRecitation;

  /// No description provided for @maleSuffix.
  ///
  /// In en, this message translates to:
  /// **' • male'**
  String get maleSuffix;

  /// No description provided for @femaleSuffix.
  ///
  /// In en, this message translates to:
  /// **' • female'**
  String get femaleSuffix;

  /// No description provided for @storyVoiceSettings.
  ///
  /// In en, this message translates to:
  /// **'Story reading voice settings'**
  String get storyVoiceSettings;

  /// No description provided for @maleVoice.
  ///
  /// In en, this message translates to:
  /// **'Male voice'**
  String get maleVoice;

  /// No description provided for @femaleVoice.
  ///
  /// In en, this message translates to:
  /// **'Female voice'**
  String get femaleVoice;

  /// No description provided for @deviceVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice from the device voices'**
  String get deviceVoice;

  /// No description provided for @oneArabicVoice.
  ///
  /// In en, this message translates to:
  /// **'Your device has one Arabic voice. For more voices (including male voices): Settings → Text-to-speech → Google engine → Install voice data → Arabic.'**
  String get oneArabicVoice;

  /// No description provided for @pitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get pitch;

  /// No description provided for @pitchDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get pitchDeep;

  /// No description provided for @pitchHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get pitchHigh;

  /// No description provided for @pitchNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get pitchNormal;

  /// No description provided for @deeper.
  ///
  /// In en, this message translates to:
  /// **'Deeper'**
  String get deeper;

  /// No description provided for @higher.
  ///
  /// In en, this message translates to:
  /// **'Higher'**
  String get higher;

  /// No description provided for @readingSpeed.
  ///
  /// In en, this message translates to:
  /// **'Reading speed'**
  String get readingSpeed;

  /// No description provided for @slower.
  ///
  /// In en, this message translates to:
  /// **'Slower'**
  String get slower;

  /// No description provided for @faster.
  ///
  /// In en, this message translates to:
  /// **'Faster'**
  String get faster;

  /// No description provided for @tryIt.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get tryIt;

  /// No description provided for @restoreDefaults.
  ///
  /// In en, this message translates to:
  /// **'Restore the default settings'**
  String get restoreDefaults;

  /// No description provided for @mJan.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get mJan;

  /// No description provided for @mFeb.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get mFeb;

  /// No description provided for @mMar.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get mMar;

  /// No description provided for @mApr.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get mApr;

  /// No description provided for @mMay.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get mMay;

  /// No description provided for @mJun.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get mJun;

  /// No description provided for @mJul.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get mJul;

  /// No description provided for @mAug.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get mAug;

  /// No description provided for @mSep.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get mSep;

  /// No description provided for @mOct.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get mOct;

  /// No description provided for @mNov.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get mNov;

  /// No description provided for @mDec.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get mDec;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// No description provided for @fivePrayerDays.
  ///
  /// In en, this message translates to:
  /// **'Days with all five prayers'**
  String get fivePrayerDays;

  /// No description provided for @fajrInMosque.
  ///
  /// In en, this message translates to:
  /// **'Fajr at the mosque'**
  String get fajrInMosque;

  /// No description provided for @completeDays.
  ///
  /// In en, this message translates to:
  /// **'Complete days'**
  String get completeDays;

  /// No description provided for @completeDaysSub.
  ///
  /// In en, this message translates to:
  /// **'The five prayers + morning and evening adhkar + your tasbeeh wird'**
  String get completeDaysSub;

  /// No description provided for @loggedPrayers.
  ///
  /// In en, this message translates to:
  /// **'Your logged prayers ({total} prayers)'**
  String loggedPrayers(Object total);

  /// No description provided for @logPrayersHint.
  ///
  /// In en, this message translates to:
  /// **'Log your prayers from the Prayer Times tab to see them here.'**
  String get logPrayersHint;

  /// No description provided for @percentT.
  ///
  /// In en, this message translates to:
  /// **'{total}%'**
  String percentT(Object total);

  /// No description provided for @tasbeehCount.
  ///
  /// In en, this message translates to:
  /// **'{today} tasbeeh'**
  String tasbeehCount(Object today);

  /// No description provided for @sunanOf.
  ///
  /// In en, this message translates to:
  /// **'{sunan} of {count} Sunnah prayers'**
  String sunanOf(Object sunan, Object count);

  /// No description provided for @sunanSub.
  ///
  /// In en, this message translates to:
  /// **'The regular Sunnahs, Duha and Witr'**
  String get sunanSub;

  /// No description provided for @readFromMushaf.
  ///
  /// In en, this message translates to:
  /// **'Read from the Mushaf'**
  String get readFromMushaf;

  /// No description provided for @statsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your data is stored on your device only, and is never sent anywhere.'**
  String get statsPrivacy;

  /// No description provided for @dayWord.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get dayWord;

  /// No description provided for @daysInRow.
  ///
  /// In en, this message translates to:
  /// **'days in a row'**
  String get daysInRow;

  /// No description provided for @memorizedOf.
  ///
  /// In en, this message translates to:
  /// **'Memorized {n} of {total}'**
  String memorizedOf(Object n, Object total);

  /// No description provided for @arbaeenIntro.
  ///
  /// In en, this message translates to:
  /// **'Forty-two hadiths compiled by An-Nawawi (d. 676 AH), known as \"the Forty\" by approximation.'**
  String get arbaeenIntro;

  /// No description provided for @arbaeenSourceNote.
  ///
  /// In en, this message translates to:
  /// **'The text is from a vocalized edition of the Forty (the hadith-json repository), checked in full against the Dar al-Minhaj edition (OpenITI copy) and the wording of the two Sahihs included in the app, with differences corrected. The lessons are quoted verbatim from Ibn Rajab al-Hanbali\'s «Jami\' al-\'Ulum wal-Hikam» in the Islamic Library on IslamWeb, with a link for each hadith.'**
  String get arbaeenSourceNote;

  /// No description provided for @hadithNum.
  ///
  /// In en, this message translates to:
  /// **'Hadith {number}'**
  String hadithNum(Object number);

  /// No description provided for @arbaeenShareTitle.
  ///
  /// In en, this message translates to:
  /// **'An-Nawawi\'s Forty • {number} • {takhrij}'**
  String arbaeenShareTitle(Object number, Object takhrij);

  /// No description provided for @narratedBy.
  ///
  /// In en, this message translates to:
  /// **'Narrated by {narrator}'**
  String narratedBy(Object narrator);

  /// No description provided for @gradeByNawawi.
  ///
  /// In en, this message translates to:
  /// **'Its grade according to An-Nawawi: {grade}'**
  String gradeByNawawi(Object grade);

  /// No description provided for @nawawiSaid.
  ///
  /// In en, this message translates to:
  /// **'An-Nawawi said'**
  String get nawawiSaid;

  /// No description provided for @memorizedThis.
  ///
  /// In en, this message translates to:
  /// **'I memorized this hadith'**
  String get memorizedThis;

  /// No description provided for @hadithCopied.
  ///
  /// In en, this message translates to:
  /// **'Hadith copied'**
  String get hadithCopied;

  /// No description provided for @chainDiscussed.
  ///
  /// In en, this message translates to:
  /// **'Its chain has been discussed'**
  String get chainDiscussed;

  /// No description provided for @inSahihayn.
  ///
  /// In en, this message translates to:
  /// **'In the two Sahihs'**
  String get inSahihayn;

  /// No description provided for @originInSahihayn.
  ///
  /// In en, this message translates to:
  /// **'Its origin is in the two Sahihs'**
  String get originInSahihayn;

  /// No description provided for @sahihaynNumbering.
  ///
  /// In en, this message translates to:
  /// **'With Muhammad Fu\'ad Abd al-Baqi\'s numbering for Sahih Muslim and the well-known numbering for Sahih al-Bukhari; the wording may differ slightly from An-Nawawi\'s.'**
  String get sahihaynNumbering;

  /// No description provided for @hadithLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons from the hadith'**
  String get hadithLessons;

  /// No description provided for @ibnRajabSource.
  ///
  /// In en, this message translates to:
  /// **'Ibn Rajab, Jami\' al-\'Ulum wal-Hikam — IslamWeb'**
  String get ibnRajabSource;

  /// No description provided for @hadithOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the hadith'**
  String get hadithOpenFailed;

  /// No description provided for @sabeelAppBar.
  ///
  /// In en, this message translates to:
  /// **'Sabeel — ask about a verse, hadith or ruling'**
  String get sabeelAppBar;

  /// No description provided for @sabeelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. how do I change the adhan voice, تفسير آية الكرسي, غزوة بدر'**
  String get sabeelHint;

  /// No description provided for @fiqhDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Your question is about a religious ruling: these are texts and quotes from published fatwas with their sources, for information only — not a fatwa for your case. Ask scholars or the Dar al-Ifta in your country.'**
  String get fiqhDisclaimer;

  /// No description provided for @sabeelNoResult.
  ///
  /// In en, this message translates to:
  /// **'No results. Try a word from the verse or hadith (in Arabic), or the surah name and verse number (e.g. البقرة 255).'**
  String get sabeelNoResult;

  /// No description provided for @sabeelAyatHeader.
  ///
  /// In en, this message translates to:
  /// **'📖 Verses and their tafsir (Al-Tafsir Al-Muyassar)'**
  String get sabeelAyatHeader;

  /// No description provided for @sabeelMoreResults.
  ///
  /// In en, this message translates to:
  /// **'There are more results; add a word to narrow the search.'**
  String get sabeelMoreResults;

  /// No description provided for @sabeelHadithHeader.
  ///
  /// In en, this message translates to:
  /// **'📜 From the authentic hadiths (Bukhari and Muslim)'**
  String get sabeelHadithHeader;

  /// No description provided for @sabeelHowToHeader.
  ///
  /// In en, this message translates to:
  /// **'🧭 How to use the app'**
  String get sabeelHowToHeader;

  /// No description provided for @sabeelLibraryHeader.
  ///
  /// In en, this message translates to:
  /// **'📚 From the app\'s content'**
  String get sabeelLibraryHeader;

  /// No description provided for @moreCount.
  ///
  /// In en, this message translates to:
  /// **'More ({count})'**
  String moreCount(Object count);

  /// No description provided for @howToAsk.
  ///
  /// In en, this message translates to:
  /// **'How do you ask Sabeel?'**
  String get howToAsk;

  /// No description provided for @howToAskBody.
  ///
  /// In en, this message translates to:
  /// **'• How to use the app: ask in English, e.g. \"how do I change the adhan voice\", \"adhan not working\", \"monthly timetable\", and you get the steps with an \"Open\" button.\n• Content (in Arabic): the Quran, tafsir, hadith and the app\'s sections are in Arabic, so search them in Arabic:\n  – A verse\'s tafsir: its name (آية الكرسي) or the surah and verse number (الكهف 10).\n  – A topic: one or more words (الصبر، بر الوالدين) to see the verses, their tafsir and hadiths.\n  – A hadith: part of its text (إنما الأعمال بالنيات).\n  – Or a topic in English (patience, mercy): the verses whose English meaning (Saheeh International) has it.\n  – A fiqh question (المسح على الجوارب), an event of the Seerah or a battle (غزوة بدر), a Companion (كيف أسلم أبو بكر), a Prophet or a dua.\nIt works offline, and quotes the texts from their sources as they are.'**
  String get howToAskBody;

  /// No description provided for @sabeelDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Sabeel is an automatic text search, not a mufti. Sources: the Mushaf (Hafs narration), Al-Tafsir Al-Muyassar — King Fahd Glorious Quran Printing Complex, Saheeh International (Tanzil.net) for the English meanings, Sahih al-Bukhari and Sahih Muslim, and the app\'s sections with the sources given in each section.'**
  String get sabeelDisclaimer;

  /// No description provided for @tafsirMuyassar.
  ///
  /// In en, this message translates to:
  /// **'Al-Tafsir Al-Muyassar'**
  String get tafsirMuyassar;

  /// No description provided for @inMushaf.
  ///
  /// In en, this message translates to:
  /// **'In the Mushaf'**
  String get inMushaf;

  /// No description provided for @ayahTafsirCopied.
  ///
  /// In en, this message translates to:
  /// **'Verse and tafsir copied'**
  String get ayahTafsirCopied;

  /// No description provided for @openBtn.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openBtn;

  /// No description provided for @openPage.
  ///
  /// In en, this message translates to:
  /// **'Open the page'**
  String get openPage;

  /// No description provided for @readInSection.
  ///
  /// In en, this message translates to:
  /// **'Read in its section'**
  String get readInSection;

  /// No description provided for @dayOneR.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get dayOneR;

  /// No description provided for @dayTwoR.
  ///
  /// In en, this message translates to:
  /// **'2 days'**
  String get dayTwoR;

  /// No description provided for @nightOne.
  ///
  /// In en, this message translates to:
  /// **'1 night'**
  String get nightOne;

  /// No description provided for @nightTwo.
  ///
  /// In en, this message translates to:
  /// **'2 nights'**
  String get nightTwo;

  /// No description provided for @nightsFew.
  ///
  /// In en, this message translates to:
  /// **'{n} nights'**
  String nightsFew(Object n);

  /// No description provided for @nightsMany.
  ///
  /// In en, this message translates to:
  /// **'{n} nights'**
  String nightsMany(Object n);

  /// No description provided for @ramadanYear.
  ///
  /// In en, this message translates to:
  /// **'Ramadan {hYear} AH'**
  String ramadanYear(Object hYear);

  /// No description provided for @dayOfLen.
  ///
  /// In en, this message translates to:
  /// **'Day {hDay} of {len}'**
  String dayOfLen(Object hDay, Object len);

  /// No description provided for @ramadanNextYear.
  ///
  /// In en, this message translates to:
  /// **'Ramadan {nextYear} AH'**
  String ramadanNextYear(Object nextYear);

  /// No description provided for @inDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{inDays} left'**
  String inDaysLeft(Object inDays);

  /// No description provided for @startsApprox.
  ///
  /// In en, this message translates to:
  /// **'Starts around {nextStart}'**
  String startsApprox(Object nextStart);

  /// No description provided for @qiyam.
  ///
  /// In en, this message translates to:
  /// **'Night prayer'**
  String get qiyam;

  /// No description provided for @fastedToday.
  ///
  /// In en, this message translates to:
  /// **'I fasted today'**
  String get fastedToday;

  /// No description provided for @taraweeh.
  ///
  /// In en, this message translates to:
  /// **'Taraweeh prayer'**
  String get taraweeh;

  /// No description provided for @didntPray.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t pray'**
  String get didntPray;

  /// No description provided for @rakahsN.
  ///
  /// In en, this message translates to:
  /// **'{r} rak\'ahs'**
  String rakahsN(Object r);

  /// No description provided for @qiyamTahajjud.
  ///
  /// In en, this message translates to:
  /// **'I prayed at night (Tahajjud)'**
  String get qiyamTahajjud;

  /// No description provided for @thisMonthN.
  ///
  /// In en, this message translates to:
  /// **'This month: {qiyamMonth}'**
  String thisMonthN(Object qiyamMonth);

  /// No description provided for @ramadanStats.
  ///
  /// In en, this message translates to:
  /// **'Ramadan {shownYear} AH statistics'**
  String ramadanStats(Object shownYear);

  /// No description provided for @fastDays.
  ///
  /// In en, this message translates to:
  /// **'Fasting days'**
  String get fastDays;

  /// No description provided for @taraweehNights.
  ///
  /// In en, this message translates to:
  /// **'Taraweeh nights\n{rakahs} rak\'ahs'**
  String taraweehNights(Object rakahs);

  /// No description provided for @tahajjudNights.
  ///
  /// In en, this message translates to:
  /// **'Tahajjud nights'**
  String get tahajjudNights;

  /// No description provided for @ramadanLegend.
  ///
  /// In en, this message translates to:
  /// **'🍽️ Fast  •  🕌 Taraweeh  •  ✨ Tahajjud  •  Gold frame: the last ten nights'**
  String get ramadanLegend;

  /// No description provided for @nextWhiteDays.
  ///
  /// In en, this message translates to:
  /// **'The next White Days'**
  String get nextWhiteDays;

  /// No description provided for @startsToday.
  ///
  /// In en, this message translates to:
  /// **'Start today'**
  String get startsToday;

  /// No description provided for @afterDays.
  ///
  /// In en, this message translates to:
  /// **'In {inDays}'**
  String afterDays(Object inDays);

  /// No description provided for @didYouFast.
  ///
  /// In en, this message translates to:
  /// **'{d} • did you fast it?'**
  String didYouFast(Object d);

  /// No description provided for @remindEveningBefore.
  ///
  /// In en, this message translates to:
  /// **'Remind me the evening before'**
  String get remindEveningBefore;

  /// No description provided for @remindEveningBeforeSub.
  ///
  /// In en, this message translates to:
  /// **'The night before each set of White Days'**
  String get remindEveningBeforeSub;

  /// No description provided for @statsYear.
  ///
  /// In en, this message translates to:
  /// **'{hYear} AH statistics • {total}'**
  String statsYear(Object hYear, Object total);

  /// No description provided for @onAtlas.
  ///
  /// In en, this message translates to:
  /// **'On the atlas'**
  String get onAtlas;

  /// No description provided for @downloadGhazawatOffline.
  ///
  /// In en, this message translates to:
  /// **'Download the battles to listen offline'**
  String get downloadGhazawatOffline;

  /// No description provided for @dataLoadFailedE.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the data: {error}'**
  String dataLoadFailedE(Object error);

  /// No description provided for @downloadingGhazawat.
  ///
  /// In en, this message translates to:
  /// **'Downloading the battles • {doneFiles} of {totalFiles}'**
  String downloadingGhazawat(Object doneFiles, Object totalFiles);

  /// No description provided for @ghazawatDownloadHint.
  ///
  /// In en, this message translates to:
  /// **'{count} battles in Mazen\'s voice (Arabic), about {totalMB} MB. Downloading over Wi-Fi is recommended.'**
  String ghazawatDownloadHint(Object count, Object totalMB);

  /// No description provided for @noGhazawatSaved.
  ///
  /// In en, this message translates to:
  /// **'No battles saved yet'**
  String get noGhazawatSaved;

  /// No description provided for @savedNofCount.
  ///
  /// In en, this message translates to:
  /// **'Saved {n} of {count}'**
  String savedNofCount(Object n, Object count);

  /// No description provided for @allGhazawatSaved.
  ///
  /// In en, this message translates to:
  /// **'All the battles are saved'**
  String get allGhazawatSaved;

  /// No description provided for @downloadAllGhazawat.
  ///
  /// In en, this message translates to:
  /// **'Download all the battles'**
  String get downloadAllGhazawat;

  /// No description provided for @downloadRest.
  ///
  /// In en, this message translates to:
  /// **'Download the rest'**
  String get downloadRest;

  /// No description provided for @deleteSavedGhazawat.
  ///
  /// In en, this message translates to:
  /// **'Delete the saved battles'**
  String get deleteSavedGhazawat;

  /// No description provided for @deleteSavedGhazawatWarn.
  ///
  /// In en, this message translates to:
  /// **'The battle recordings will be deleted from the phone; you can download them again at any time.'**
  String get deleteSavedGhazawatWarn;

  /// No description provided for @yearAH.
  ///
  /// In en, this message translates to:
  /// **'{year} AH'**
  String yearAH(Object year);

  /// No description provided for @truceNotBattle.
  ///
  /// In en, this message translates to:
  /// **'A truce, not a battle'**
  String get truceNotBattle;

  /// No description provided for @muslims.
  ///
  /// In en, this message translates to:
  /// **'The Muslims'**
  String get muslims;

  /// No description provided for @opposingSide.
  ///
  /// In en, this message translates to:
  /// **'Opposing side'**
  String get opposingSide;

  /// No description provided for @otherSide.
  ///
  /// In en, this message translates to:
  /// **'The other side'**
  String get otherSide;

  /// No description provided for @outcome.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get outcome;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @fromQuran.
  ///
  /// In en, this message translates to:
  /// **'From the Noble Quran'**
  String get fromQuran;

  /// No description provided for @fromSahihayn.
  ///
  /// In en, this message translates to:
  /// **'From the two Sahihs'**
  String get fromSahihayn;

  /// No description provided for @datesRefs.
  ///
  /// In en, this message translates to:
  /// **'References for dates and numbers'**
  String get datesRefs;

  /// No description provided for @datesNote.
  ///
  /// In en, this message translates to:
  /// **'Dates and numbers follow the best-known view among the Seerah scholars; historians may differ.'**
  String get datesNote;

  /// No description provided for @audioSoon.
  ///
  /// In en, this message translates to:
  /// **'Audio recording coming soon'**
  String get audioSoon;

  /// No description provided for @listenShort.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listenShort;

  /// No description provided for @surahNameRange.
  ///
  /// In en, this message translates to:
  /// **'Surah {name} {range}'**
  String surahNameRange(Object name, Object range);

  /// No description provided for @seerahSourceNote.
  ///
  /// In en, this message translates to:
  /// **'We relied on the Encyclopedia of the Prophet\'s Seerah in the Islamic Library on IslamWeb, and on the fatwas of IslamWeb, Ibn Baz and IslamQA, which quote Ibn Hisham\'s Seerah, Al-Bidayah wan-Nihayah, Ar-Raheeq Al-Makhtum and Zad al-Ma\'ad. Each event links to its sources.'**
  String get seerahSourceNote;

  /// No description provided for @eventsWord.
  ///
  /// In en, this message translates to:
  /// **'events'**
  String get eventsWord;

  /// No description provided for @stagesWord.
  ///
  /// In en, this message translates to:
  /// **'stages'**
  String get stagesWord;

  /// No description provided for @yearsWord.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get yearsWord;

  /// No description provided for @eventsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} events'**
  String eventsCount(Object count);

  /// No description provided for @mostKnownView.
  ///
  /// In en, this message translates to:
  /// **'Best-known view'**
  String get mostKnownView;

  /// No description provided for @ayahWord.
  ///
  /// In en, this message translates to:
  /// **'Verse'**
  String get ayahWord;

  /// No description provided for @approxPlace.
  ///
  /// In en, this message translates to:
  /// **' (approximate location)'**
  String get approxPlace;

  /// No description provided for @mostKnownViewColon.
  ///
  /// In en, this message translates to:
  /// **'Best-known view: '**
  String get mostKnownViewColon;

  /// No description provided for @readBattle.
  ///
  /// In en, this message translates to:
  /// **'Read the battle'**
  String get readBattle;

  /// No description provided for @agreedPart.
  ///
  /// In en, this message translates to:
  /// **'The agreed-upon part'**
  String get agreedPart;

  /// No description provided for @maternalLineage.
  ///
  /// In en, this message translates to:
  /// **'His ﷺ lineage on his mother\'s side'**
  String get maternalLineage;

  /// No description provided for @familyTree.
  ///
  /// In en, this message translates to:
  /// **'Family tree'**
  String get familyTree;

  /// No description provided for @familyTreeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any name to read about him, or choose a Companion to see where his lineage meets.'**
  String get familyTreeHint;

  /// No description provided for @aboveAdnan.
  ///
  /// In en, this message translates to:
  /// **'… Above Adnan the genealogists differ, and there is no disagreement that he is a descendant of Isma\'il son of Ibrahim, peace be upon them.'**
  String get aboveAdnan;

  /// No description provided for @tenMeeting.
  ///
  /// In en, this message translates to:
  /// **'Where the lineages of the Ten Promised Paradise meet'**
  String get tenMeeting;

  /// No description provided for @tenMeetingSub.
  ///
  /// In en, this message translates to:
  /// **'All of them are from Quraysh, and each one\'s lineage meets the Prophet\'s ﷺ at one of his ancestors.'**
  String get tenMeetingSub;

  /// No description provided for @nasabChainInfo.
  ///
  /// In en, this message translates to:
  /// **'From Muhammad ﷺ to Adnan • {count} forefathers'**
  String nasabChainInfo(Object count);

  /// No description provided for @messengerOfAllah.
  ///
  /// In en, this message translates to:
  /// **'The Messenger of Allah'**
  String get messengerOfAllah;

  /// No description provided for @hisFather.
  ///
  /// In en, this message translates to:
  /// **'His father ﷺ'**
  String get hisFather;

  /// No description provided for @quraysh.
  ///
  /// In en, this message translates to:
  /// **'Quraysh'**
  String get quraysh;

  /// No description provided for @motherMeets.
  ///
  /// In en, this message translates to:
  /// **'Where his mother\'s ﷺ lineage meets'**
  String get motherMeets;

  /// No description provided for @meetsHere.
  ///
  /// In en, this message translates to:
  /// **'Meets here: {name}'**
  String meetsHere(Object name);

  /// No description provided for @radiyAllah.
  ///
  /// In en, this message translates to:
  /// **'{name} (may Allah be pleased with him)'**
  String radiyAllah(Object name);

  /// No description provided for @meetsProphetAt.
  ///
  /// In en, this message translates to:
  /// **'Meets the Prophet ﷺ at:'**
  String get meetsProphetAt;

  /// No description provided for @nasabSourceNote.
  ///
  /// In en, this message translates to:
  /// **'The chain of lineage as given by Al-Bukhari in the chapter on the Prophet\'s ﷺ mission; the notes on the forefathers are summarized from Ibn Hajar\'s commentary on that chapter in Fath al-Bari, and what is introduced with \"it was said\" is among the views he quotes from linguists and genealogists. Where the Companions\' lineages meet is taken from Fath al-Bari, Siyar A\'lam an-Nubala\' and Ibn Hisham\'s Seerah.'**
  String get nasabSourceNote;

  /// No description provided for @storyPlaces.
  ///
  /// In en, this message translates to:
  /// **'Places of the story of {nameAr}'**
  String storyPlaces(Object nameAr);

  /// No description provided for @ghazawatOnMap.
  ///
  /// In en, this message translates to:
  /// **'The Prophet\'s ﷺ battles on the map'**
  String get ghazawatOnMap;

  /// No description provided for @seerahPlaces.
  ///
  /// In en, this message translates to:
  /// **'Places of the Seerah'**
  String get seerahPlaces;

  /// No description provided for @prophetsWord.
  ///
  /// In en, this message translates to:
  /// **'Prophets'**
  String get prophetsWord;

  /// No description provided for @ghazawatWord.
  ///
  /// In en, this message translates to:
  /// **'Battles'**
  String get ghazawatWord;

  /// No description provided for @seerahWord.
  ///
  /// In en, this message translates to:
  /// **'Seerah'**
  String get seerahWord;

  /// No description provided for @sourceSurah.
  ///
  /// In en, this message translates to:
  /// **'Source: Surah {source}'**
  String sourceSurah(Object source);

  /// No description provided for @storyOf.
  ///
  /// In en, this message translates to:
  /// **'Story of {nameAr}'**
  String storyOf(Object nameAr);

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get place;

  /// No description provided for @placeApprox.
  ///
  /// In en, this message translates to:
  /// **'{place} — the location on the map is approximate'**
  String placeApprox(Object place);

  /// No description provided for @asbabMethodNote.
  ///
  /// In en, this message translates to:
  /// **'Here we limited ourselves to the narrations of Sahih al-Bukhari and Sahih Muslim that state the verse was revealed about a specific event (\"so it was revealed\", \"so Allah revealed\", \"it was revealed about…\") and mention the verse itself. A verse may have another authentic reason outside the two Sahihs, a single verse may have several reasons, and some scholars hold that a Companion\'s saying \"it was revealed about such-and-such\" may mean tafsir rather than a reason. The Makki/Madani classification follows the Madinah Mushaf (King Fahd Complex); some surahs are disputed among scholars.'**
  String get asbabMethodNote;

  /// No description provided for @narrationOne.
  ///
  /// In en, this message translates to:
  /// **'1 narration'**
  String get narrationOne;

  /// No description provided for @narrationTwo.
  ///
  /// In en, this message translates to:
  /// **'2 narrations'**
  String get narrationTwo;

  /// No description provided for @narrationsFew.
  ///
  /// In en, this message translates to:
  /// **'{n} narrations'**
  String narrationsFew(Object n);

  /// No description provided for @narrationsMany.
  ///
  /// In en, this message translates to:
  /// **'{n} narrations'**
  String narrationsMany(Object n);

  /// No description provided for @asbabFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Reasons for Revelation, Makki and Madani'**
  String get asbabFullTitle;

  /// No description provided for @meccanSurah.
  ///
  /// In en, this message translates to:
  /// **'Makki surah'**
  String get meccanSurah;

  /// No description provided for @medinanSurah.
  ///
  /// In en, this message translates to:
  /// **'Madani surah'**
  String get medinanSurah;

  /// No description provided for @sahihNarration.
  ///
  /// In en, this message translates to:
  /// **'Authentic narration'**
  String get sahihNarration;

  /// No description provided for @asbabHeader.
  ///
  /// In en, this message translates to:
  /// **'Reasons for revelation from Sahih al-Bukhari and Muslim in {count} surahs'**
  String asbabHeader(Object count);

  /// No description provided for @hasSabab.
  ///
  /// In en, this message translates to:
  /// **'Has an authentic reason for revelation'**
  String get hasSabab;

  /// No description provided for @asbabSurahInfo.
  ///
  /// In en, this message translates to:
  /// **'{count} • {count2} about the reason for revelation'**
  String asbabSurahInfo(Object count, Object count2);

  /// No description provided for @asbabSurahInfo2.
  ///
  /// In en, this message translates to:
  /// **'{meccan} • {count} • its order in the Mushaf {number}'**
  String asbabSurahInfo2(Object meccan, Object count, Object number);

  /// No description provided for @noSababHere.
  ///
  /// In en, this message translates to:
  /// **'No narration about it in the two Sahihs among what\'s collected here'**
  String get noSababHere;

  /// No description provided for @asbabCountSahihayn.
  ///
  /// In en, this message translates to:
  /// **'{count} about the reason for revelation from the two Sahihs'**
  String asbabCountSahihayn(Object count);

  /// No description provided for @noSababNote.
  ///
  /// In en, this message translates to:
  /// **'We didn\'t find a narration in Sahih al-Bukhari or Sahih Muslim stating a reason for the revelation of a verse of this surah and mentioning it. That doesn\'t mean it has none: most of the Quran was revealed without a specific occasion, and a reason may be authentic outside the two Sahihs.'**
  String get noSababNote;

  /// No description provided for @pageTwo.
  ///
  /// In en, this message translates to:
  /// **'2 pages'**
  String get pageTwo;

  /// No description provided for @pagesFew.
  ///
  /// In en, this message translates to:
  /// **'{n} pages'**
  String pagesFew(Object n);

  /// No description provided for @aWeek.
  ///
  /// In en, this message translates to:
  /// **'a week'**
  String get aWeek;

  /// No description provided for @aMonth.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get aMonth;

  /// No description provided for @twoMonths.
  ///
  /// In en, this message translates to:
  /// **'two months'**
  String get twoMonths;

  /// No description provided for @dDays.
  ///
  /// In en, this message translates to:
  /// **'{d} days'**
  String dDays(Object d);

  /// No description provided for @khatmaTitle2.
  ///
  /// In en, this message translates to:
  /// **'Daily Wird & Khatma'**
  String get khatmaTitle2;

  /// No description provided for @khatmaSub.
  ///
  /// In en, this message translates to:
  /// **'Set your khatma\'s duration and we\'ll work out your daily wird'**
  String get khatmaSub;

  /// No description provided for @yourWirdToday.
  ///
  /// In en, this message translates to:
  /// **'Your wird today'**
  String get yourWirdToday;

  /// No description provided for @onPlan.
  ///
  /// In en, this message translates to:
  /// **'You\'re on plan • khatma {mushafPages}%'**
  String onPlan(Object mushafPages);

  /// No description provided for @behindPlan.
  ///
  /// In en, this message translates to:
  /// **'{left} left to catch up with your plan'**
  String behindPlan(Object left);

  /// No description provided for @khatmaInfo.
  ///
  /// In en, this message translates to:
  /// **'Khatma in {khatmaDays} • day {khatmaDay}'**
  String khatmaInfo(Object khatmaDays, Object khatmaDay);

  /// No description provided for @reachedPage.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached page {khatmaPage}'**
  String reachedPage(Object khatmaPage);

  /// No description provided for @khatmaDailyInfo.
  ///
  /// In en, this message translates to:
  /// **'Your daily wird {khatmaDaily} • needed by today: page {khatmaTarget}'**
  String khatmaDailyInfo(Object khatmaDaily, Object khatmaTarget);

  /// No description provided for @continueFromPage.
  ///
  /// In en, this message translates to:
  /// **'Continue from page {next}'**
  String continueFromPage(Object next);

  /// No description provided for @khatmaIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the khatma\'s duration; we\'ll work out each day\'s wird and follow your progress automatically from the Mushaf pages you read.'**
  String get khatmaIntro;

  /// No description provided for @changeDuration.
  ///
  /// In en, this message translates to:
  /// **'Change the duration (starts a new khatma)'**
  String get changeDuration;

  /// No description provided for @khatmaDuration.
  ///
  /// In en, this message translates to:
  /// **'Khatma duration'**
  String get khatmaDuration;

  /// No description provided for @khatmasDone.
  ///
  /// In en, this message translates to:
  /// **'Khatmas completed'**
  String get khatmasDone;

  /// No description provided for @pagesToday.
  ///
  /// In en, this message translates to:
  /// **'Pages today'**
  String get pagesToday;

  /// No description provided for @pagesWeek.
  ///
  /// In en, this message translates to:
  /// **'Pages this week'**
  String get pagesWeek;

  /// No description provided for @remindWird.
  ///
  /// In en, this message translates to:
  /// **'Remind me of my wird every day'**
  String get remindWird;

  /// No description provided for @remindWirdSub.
  ///
  /// In en, this message translates to:
  /// **'Half an hour after the Fajr prayer'**
  String get remindWirdSub;

  /// No description provided for @stopPlan.
  ///
  /// In en, this message translates to:
  /// **'Stop the plan'**
  String get stopPlan;

  /// No description provided for @khatmaNote.
  ///
  /// In en, this message translates to:
  /// **'A page counts as read when you open it in the Mushaf. The khatma is complete when you reach the last page after reading the Mushaf in order.'**
  String get khatmaNote;

  /// No description provided for @newKhatmaQ.
  ///
  /// In en, this message translates to:
  /// **'A new khatma?'**
  String get newKhatmaQ;

  /// No description provided for @newKhatmaWarn.
  ///
  /// In en, this message translates to:
  /// **'A new khatma in {days} will start from the first page.'**
  String newKhatmaWarn(Object days);

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @gigabytes.
  ///
  /// In en, this message translates to:
  /// **'{e9} GB'**
  String gigabytes(Object e9);

  /// No description provided for @megabytesE.
  ///
  /// In en, this message translates to:
  /// **'{e6} MB'**
  String megabytesE(Object e6);

  /// No description provided for @deleteRecitations.
  ///
  /// In en, this message translates to:
  /// **'Delete the saved recitations'**
  String get deleteRecitations;

  /// No description provided for @deleteRecitationsWarn.
  ///
  /// In en, this message translates to:
  /// **'What you downloaded in {name}\'s voice will be deleted from the phone. You can download it again at any time.'**
  String deleteRecitationsWarn(Object name);

  /// No description provided for @downloadsAppOnly.
  ///
  /// In en, this message translates to:
  /// **'Downloading is available in the Android and iPhone app.'**
  String get downloadsAppOnly;

  /// No description provided for @downloadsIntro.
  ///
  /// In en, this message translates to:
  /// **'Download the whole Mushaf or selected surahs to listen without an internet connection. Downloading over Wi-Fi is recommended, keeping the app open until it finishes.'**
  String get downloadsIntro;

  /// No description provided for @otherRecitations.
  ///
  /// In en, this message translates to:
  /// **'Other saved recitations'**
  String get otherRecitations;

  /// No description provided for @currentReciter.
  ///
  /// In en, this message translates to:
  /// **'Current reciter'**
  String get currentReciter;

  /// No description provided for @fullMushafSaved.
  ///
  /// In en, this message translates to:
  /// **'The whole Mushaf is saved on the phone'**
  String get fullMushafSaved;

  /// No description provided for @savedSurahs.
  ///
  /// In en, this message translates to:
  /// **'Saved: {ready} of 114 surahs'**
  String savedSurahs(Object ready);

  /// No description provided for @spaceUsed.
  ///
  /// In en, this message translates to:
  /// **'Space used: {size}'**
  String spaceUsed(Object size);

  /// No description provided for @stopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping…'**
  String get stopping;

  /// No description provided for @downloadingSurah.
  ///
  /// In en, this message translates to:
  /// **'Downloading Surah {name} • {progress}%'**
  String downloadingSurah(Object name, Object progress);

  /// No description provided for @downloadFullMushaf.
  ///
  /// In en, this message translates to:
  /// **'Download the whole Mushaf (≈ {id})'**
  String downloadFullMushaf(Object id);

  /// No description provided for @completeDownload.
  ///
  /// In en, this message translates to:
  /// **'Complete the download'**
  String get completeDownload;

  /// No description provided for @mushafPagesForReading.
  ///
  /// In en, this message translates to:
  /// **'Mushaf pages for reading'**
  String get mushafPagesForReading;

  /// No description provided for @mushafPagesSaved.
  ///
  /// In en, this message translates to:
  /// **'The whole Mushaf is saved on the phone (604 pages).'**
  String get mushafPagesSaved;

  /// No description provided for @mushafPagesProgress.
  ///
  /// In en, this message translates to:
  /// **'Saved {savedCount} of 604 pages • the full size is about 66 MB'**
  String mushafPagesProgress(Object savedCount);

  /// No description provided for @downloadWholeMushaf.
  ///
  /// In en, this message translates to:
  /// **'Download the whole Mushaf'**
  String get downloadWholeMushaf;

  /// No description provided for @deletePages.
  ///
  /// In en, this message translates to:
  /// **'Delete the pages'**
  String get deletePages;

  /// No description provided for @decimalSep.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get decimalSep;

  /// No description provided for @enterPriceFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter the price of a gram of {bySilver} first'**
  String enterPriceFirst(Object bySilver);

  /// No description provided for @silver.
  ///
  /// In en, this message translates to:
  /// **'silver'**
  String get silver;

  /// No description provided for @gold24.
  ///
  /// In en, this message translates to:
  /// **'24k gold'**
  String get gold24;

  /// No description provided for @zakatDue.
  ///
  /// In en, this message translates to:
  /// **'Zakat due'**
  String get zakatDue;

  /// No description provided for @belowNisab.
  ///
  /// In en, this message translates to:
  /// **'Your wealth hasn\'t reached the nisab'**
  String get belowNisab;

  /// No description provided for @zakatTotal.
  ///
  /// In en, this message translates to:
  /// **'Your zakatable wealth: {total} • Nisab: {nisab}'**
  String zakatTotal(Object total, Object nisab);

  /// No description provided for @pricesToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prices (per gram)'**
  String get pricesToday;

  /// No description provided for @gold24k.
  ///
  /// In en, this message translates to:
  /// **'24k gold'**
  String get gold24k;

  /// No description provided for @pureSilver.
  ///
  /// In en, this message translates to:
  /// **'Pure silver'**
  String get pureSilver;

  /// No description provided for @nisabGold.
  ///
  /// In en, this message translates to:
  /// **'Nisab by gold (85 grams)'**
  String get nisabGold;

  /// No description provided for @nisabSilver.
  ///
  /// In en, this message translates to:
  /// **'By silver (595 grams)'**
  String get nisabSilver;

  /// No description provided for @heldYear.
  ///
  /// In en, this message translates to:
  /// **'Your wealth held for a full lunar year'**
  String get heldYear;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash (in hand, in the bank and savings)'**
  String get cash;

  /// No description provided for @debtsOwed.
  ///
  /// In en, this message translates to:
  /// **'Debts owed to you that you expect to be repaid'**
  String get debtsOwed;

  /// No description provided for @tradeGoods.
  ///
  /// In en, this message translates to:
  /// **'Value of trade goods (merchandise for sale)'**
  String get tradeGoods;

  /// No description provided for @goldSilverGrams.
  ///
  /// In en, this message translates to:
  /// **'Gold and silver (in grams)'**
  String get goldSilverGrams;

  /// No description provided for @k24.
  ///
  /// In en, this message translates to:
  /// **'24k'**
  String get k24;

  /// No description provided for @k21.
  ///
  /// In en, this message translates to:
  /// **'21k'**
  String get k21;

  /// No description provided for @k18.
  ///
  /// In en, this message translates to:
  /// **'18k'**
  String get k18;

  /// No description provided for @silverCap.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get silverCap;

  /// No description provided for @deducted.
  ///
  /// In en, this message translates to:
  /// **'Deducted'**
  String get deducted;

  /// No description provided for @debtsDue.
  ///
  /// In en, this message translates to:
  /// **'Debts you owe that are due now'**
  String get debtsDue;

  /// No description provided for @howCalculated.
  ///
  /// In en, this message translates to:
  /// **'How is it calculated?'**
  String get howCalculated;

  /// No description provided for @zakatHow.
  ///
  /// In en, this message translates to:
  /// **'• Zakat is due when wealth reaches the nisab and a full Hijri year has passed over it.\n• It is a quarter of a tenth (2.5%) of the total zakatable wealth.\n• Gold is converted to its 24k equivalent and valued at today\'s price.\n• «ليس فيما دون خمس أواقٍ صدقة» — Sahih al-Bukhari 1405, Sahih Muslim 979.'**
  String get zakatHow;

  /// No description provided for @zakatDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'An approximate calculation to help you. Scholars differ about gold jewelry in use; in special cases ask scholars or the Dar al-Ifta.'**
  String get zakatDisclaimer;

  /// No description provided for @sahihHadiths.
  ///
  /// In en, this message translates to:
  /// **'Authentic Hadiths'**
  String get sahihHadiths;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @savedHadiths.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedHadiths;

  /// No description provided for @bukhari.
  ///
  /// In en, this message translates to:
  /// **'Sahih al-Bukhari'**
  String get bukhari;

  /// No description provided for @muslim.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim'**
  String get muslim;

  /// No description provided for @booksCount.
  ///
  /// In en, this message translates to:
  /// **'Books ({count})'**
  String booksCount(Object count);

  /// No description provided for @sahihaynIntro.
  ///
  /// In en, this message translates to:
  /// **'By scholarly consensus the two Sahihs are the most authentic hadith books. The full Arabic text with the standard hadith numbers.'**
  String get sahihaynIntro;

  /// No description provided for @hadithText.
  ///
  /// In en, this message translates to:
  /// **'Hadith text'**
  String get hadithText;

  /// No description provided for @withIsnad.
  ///
  /// In en, this message translates to:
  /// **'With the chain'**
  String get withIsnad;

  /// No description provided for @removeSaved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get removeSaved;

  /// No description provided for @hadithCopyText.
  ///
  /// In en, this message translates to:
  /// **'{matn}\n\n[{name}, no. {number}]'**
  String hadithCopyText(Object matn, Object name, Object number);

  /// No description provided for @searchHadith.
  ///
  /// In en, this message translates to:
  /// **'Search the hadiths'**
  String get searchHadith;

  /// No description provided for @searchHadithHint.
  ///
  /// In en, this message translates to:
  /// **'Type one or more words (in Arabic), e.g. الكلمة الطيبة'**
  String get searchHadithHint;

  /// No description provided for @bukhariShort.
  ///
  /// In en, this message translates to:
  /// **'Bukhari'**
  String get bukhariShort;

  /// No description provided for @muslimShort.
  ///
  /// In en, this message translates to:
  /// **'Muslim'**
  String get muslimShort;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @first150.
  ///
  /// In en, this message translates to:
  /// **' (first 150)'**
  String get first150;

  /// No description provided for @savedHadithsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Hadiths'**
  String get savedHadithsTitle;

  /// No description provided for @noSavedHadiths.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t saved any hadiths yet. Tap 🔖 on any hadith to save it.'**
  String get noSavedHadiths;

  /// No description provided for @sixShawwal.
  ///
  /// In en, this message translates to:
  /// **'Six days of Shawwal'**
  String get sixShawwal;

  /// No description provided for @mondayFast.
  ///
  /// In en, this message translates to:
  /// **'Monday fast'**
  String get mondayFast;

  /// No description provided for @thursdayFast.
  ///
  /// In en, this message translates to:
  /// **'Thursday fast'**
  String get thursdayFast;

  /// No description provided for @inTwoDays.
  ///
  /// In en, this message translates to:
  /// **'In 2 days'**
  String get inTwoDays;

  /// No description provided for @inNDaysFew.
  ///
  /// In en, this message translates to:
  /// **'In {n} days'**
  String inNDaysFew(Object n);

  /// No description provided for @inNDaysMany.
  ///
  /// In en, this message translates to:
  /// **'In {n} days'**
  String inNDaysMany(Object n);

  /// No description provided for @occasionsFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Occasions & Sunnah Fasts'**
  String get occasionsFullTitle;

  /// No description provided for @nextOccasion.
  ///
  /// In en, this message translates to:
  /// **'Next occasion'**
  String get nextOccasion;

  /// No description provided for @todayIs.
  ///
  /// In en, this message translates to:
  /// **'Today: {fastToday}'**
  String todayIs(Object fastToday);

  /// No description provided for @didYouFastToday.
  ///
  /// In en, this message translates to:
  /// **'Did you fast today?'**
  String get didYouFastToday;

  /// No description provided for @fastedThisYear.
  ///
  /// In en, this message translates to:
  /// **'Voluntary fasts this Hijri year: {count} {count2}'**
  String fastedThisYear(Object count, Object count2);

  /// No description provided for @daysWord.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysWord;

  /// No description provided for @daysWord2.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysWord2;

  /// No description provided for @monThuFast.
  ///
  /// In en, this message translates to:
  /// **'Monday & Thursday fasts'**
  String get monThuFast;

  /// No description provided for @remindOccasions.
  ///
  /// In en, this message translates to:
  /// **'Remind me of occasions and fasting days'**
  String get remindOccasions;

  /// No description provided for @remindOccasionsSub.
  ///
  /// In en, this message translates to:
  /// **'Arafah, Ashura, Tasu\'a and others, the evening before'**
  String get remindOccasionsSub;

  /// No description provided for @remindMonThu.
  ///
  /// In en, this message translates to:
  /// **'Remind me to fast Mondays and Thursdays'**
  String get remindMonThu;

  /// No description provided for @hijriAstroNote.
  ///
  /// In en, this message translates to:
  /// **'Dates are by astronomical calculation and may differ by a day from the moon sighting in your country; you can adjust them in Settings (Hijri date adjustment).'**
  String get hijriAstroNote;

  /// No description provided for @hajjStepByStep.
  ///
  /// In en, this message translates to:
  /// **'Hajj & Umrah guide, step by step'**
  String get hajjStepByStep;

  /// No description provided for @wdSatS.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get wdSatS;

  /// No description provided for @wdSunS.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get wdSunS;

  /// No description provided for @wdMonS.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get wdMonS;

  /// No description provided for @wdTueS.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get wdTueS;

  /// No description provided for @wdWedS.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wdWedS;

  /// No description provided for @wdThuS.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get wdThuS;

  /// No description provided for @wdFriS.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get wdFriS;

  /// No description provided for @newYear.
  ///
  /// In en, this message translates to:
  /// **'New Year'**
  String get newYear;

  /// No description provided for @startOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Start of {hMonth}'**
  String startOfMonth(Object hMonth);

  /// No description provided for @hijriMonthYear.
  ///
  /// In en, this message translates to:
  /// **'{hMonth} {hYear} AH'**
  String hijriMonthYear(Object hMonth, Object hYear);

  /// No description provided for @hijriMonthsYear.
  ///
  /// In en, this message translates to:
  /// **'{hMonth} – {hMonth2} {hYear} AH'**
  String hijriMonthsYear(Object hMonth, Object hMonth2, Object hYear);

  /// No description provided for @backToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get backToToday;

  /// No description provided for @inThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get inThisMonth;

  /// No description provided for @hijriCalcNote.
  ///
  /// In en, this message translates to:
  /// **'The Hijri date is by astronomical calculation; you can adjust it by a day or two in Settings according to the moon sighting in your country.'**
  String get hijriCalcNote;

  /// No description provided for @startOfPrefix.
  ///
  /// In en, this message translates to:
  /// **'Start of '**
  String get startOfPrefix;

  /// No description provided for @noOccasionToday.
  ///
  /// In en, this message translates to:
  /// **'No occasion on this day'**
  String get noOccasionToday;

  /// No description provided for @compassDenied.
  ///
  /// In en, this message translates to:
  /// **'Compass access wasn\'t allowed. Allow access to \"Motion & Orientation\" and try again.'**
  String get compassDenied;

  /// No description provided for @noCompassBrowser.
  ///
  /// In en, this message translates to:
  /// **'No compass sensor is available on this device or browser.'**
  String get noCompassBrowser;

  /// No description provided for @noCompassPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone has no compass sensor.'**
  String get noCompassPhone;

  /// No description provided for @compass.
  ///
  /// In en, this message translates to:
  /// **'Compass'**
  String get compass;

  /// No description provided for @qiblaDirection.
  ///
  /// In en, this message translates to:
  /// **'Qibla direction'**
  String get qiblaDirection;

  /// No description provided for @qiblaInfo.
  ///
  /// In en, this message translates to:
  /// **'The Qibla is {q}° from north • distance to Makkah {km} km'**
  String qiblaInfo(Object q, Object km);

  /// No description provided for @startCompass.
  ///
  /// In en, this message translates to:
  /// **'Start the compass'**
  String get startCompass;

  /// No description provided for @iphoneMotionHint.
  ///
  /// In en, this message translates to:
  /// **'On iPhone the browser will ask for \"Motion & Orientation\" permission; tap \"Allow\".'**
  String get iphoneMotionHint;

  /// No description provided for @alignNorthHint.
  ///
  /// In en, this message translates to:
  /// **'Point the north in the drawing to true north; the arrow points to the Qibla.'**
  String get alignNorthHint;

  /// No description provided for @facingQibla.
  ///
  /// In en, this message translates to:
  /// **'You\'re facing the Qibla ✓'**
  String get facingQibla;

  /// No description provided for @turnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right {turn}°'**
  String turnRight(Object turn);

  /// No description provided for @turnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left {turn}°'**
  String turnLeft(Object turn);

  /// No description provided for @lowAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Low compass accuracy: move the phone in a figure 8 several times, away from metal and electrical devices.'**
  String get lowAccuracy;

  /// No description provided for @layFlat.
  ///
  /// In en, this message translates to:
  /// **'Lay the phone flat on a level surface for the most accurate direction.'**
  String get layFlat;

  /// No description provided for @northShort.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get northShort;

  /// No description provided for @eastShort.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get eastShort;

  /// No description provided for @southShort.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get southShort;

  /// No description provided for @westShort.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get westShort;

  /// No description provided for @mosque.
  ///
  /// In en, this message translates to:
  /// **'Mosque'**
  String get mosque;

  /// No description provided for @noMosquesFound.
  ///
  /// In en, this message translates to:
  /// **'We didn\'t find any mosques on the map around you'**
  String get noMosquesFound;

  /// No description provided for @mosquesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the mosques, make sure you\'re connected to the internet'**
  String get mosquesLoadFailed;

  /// No description provided for @meters.
  ///
  /// In en, this message translates to:
  /// **'{m} m'**
  String meters(Object m);

  /// No description provided for @kilometers.
  ///
  /// In en, this message translates to:
  /// **'{m} km'**
  String kilometers(Object m);

  /// No description provided for @goldLineKaaba.
  ///
  /// In en, this message translates to:
  /// **'The gold line points to the Kaaba • {q}° from north'**
  String goldLineKaaba(Object q);

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @mapCityWeb.
  ///
  /// In en, this message translates to:
  /// **'Your location isn\'t known yet; allow the browser to detect it, or move the map to your area before searching for mosques.'**
  String get mapCityWeb;

  /// No description provided for @mapCity.
  ///
  /// In en, this message translates to:
  /// **'Your location isn\'t known yet; turn on location (GPS), or move the map to your area before searching for mosques.'**
  String get mapCity;

  /// No description provided for @nearbyMosques.
  ///
  /// In en, this message translates to:
  /// **'Nearby mosques'**
  String get nearbyMosques;

  /// No description provided for @refreshMosques.
  ///
  /// In en, this message translates to:
  /// **'Refresh the mosques'**
  String get refreshMosques;

  /// No description provided for @osmNote.
  ///
  /// In en, this message translates to:
  /// **'Mosque data is from OpenStreetMap and may not include every mosque.'**
  String get osmNote;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @live.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// No description provided for @tapToListen.
  ///
  /// In en, this message translates to:
  /// **'Tap to listen'**
  String get tapToListen;

  /// No description provided for @radio.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get radio;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @radioBackground.
  ///
  /// In en, this message translates to:
  /// **'Works in the background and on the lock screen'**
  String get radioBackground;

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'⏲  Sleep timer'**
  String get sleepTimer;

  /// No description provided for @afterLeft.
  ///
  /// In en, this message translates to:
  /// **'In {left}'**
  String afterLeft(Object left);

  /// No description provided for @min152.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get min152;

  /// No description provided for @min302.
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get min302;

  /// No description provided for @oneHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get oneHour;

  /// No description provided for @radioNote.
  ///
  /// In en, this message translates to:
  /// **'The radio doesn\'t stop when notifications arrive. If the connection drops it reconnects by itself.'**
  String get radioNote;

  /// No description provided for @pageAyah.
  ///
  /// In en, this message translates to:
  /// **'Page {ayah}'**
  String pageAyah(Object ayah);

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @bookmarkAyah.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this verse'**
  String get bookmarkAyah;

  /// No description provided for @gharibSource.
  ///
  /// In en, this message translates to:
  /// **'Al-Muyassar fi Gharib al-Quran — King Fahd Complex'**
  String get gharibSource;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @tafsir.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get tafsir;

  /// No description provided for @tafsirLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the tafsir'**
  String get tafsirLoadFailed;

  /// No description provided for @tafsirTogether.
  ///
  /// In en, this message translates to:
  /// **'Tafsir of verses {from}–{to} together'**
  String tafsirTogether(Object from, Object to);

  /// No description provided for @noTafsirHere.
  ///
  /// In en, this message translates to:
  /// **'This source has no comment on this verse.'**
  String get noTafsirHere;

  /// No description provided for @wordMeanings.
  ///
  /// In en, this message translates to:
  /// **'Word meanings'**
  String get wordMeanings;

  /// No description provided for @wordsSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {name} — {source}. Only what two copies of it agree on is shown.'**
  String wordsSource(Object name, Object source);

  /// No description provided for @fiqhShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Concise Fiqh of Worship'**
  String get fiqhShortTitle;

  /// No description provided for @noMatchingIssue.
  ///
  /// In en, this message translates to:
  /// **'No matching issue; try another word.'**
  String get noMatchingIssue;

  /// No description provided for @collectedFrom.
  ///
  /// In en, this message translates to:
  /// **'Collected on {replaceAll} from: {name}.'**
  String collectedFrom(Object replaceAll, Object name);

  /// No description provided for @fiqhCount.
  ///
  /// In en, this message translates to:
  /// **'{count} issues on purification, prayer, fasting, zakat and Hajj'**
  String fiqhCount(Object count);

  /// No description provided for @fiqhSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search (in Arabic): التيمم، القصر، زكاة الذهب…'**
  String get fiqhSearchHint;

  /// No description provided for @islamweb.
  ///
  /// In en, this message translates to:
  /// **'IslamWeb'**
  String get islamweb;

  /// No description provided for @darIfta.
  ///
  /// In en, this message translates to:
  /// **'Egyptian Dar al-Ifta'**
  String get darIfta;

  /// No description provided for @readFullFatwa.
  ///
  /// In en, this message translates to:
  /// **'Read the full fatwa'**
  String get readFullFatwa;

  /// No description provided for @tenBiographies.
  ///
  /// In en, this message translates to:
  /// **'The Ten Promised Paradise • {count} biographies'**
  String tenBiographies(Object count);

  /// No description provided for @byAbuBakr.
  ///
  /// In en, this message translates to:
  /// **'{count} through Abu Bakr\'s invitation'**
  String byAbuBakr(Object count);

  /// No description provided for @withBukhariHadith.
  ///
  /// In en, this message translates to:
  /// **'{count} with a hadith from Al-Bukhari'**
  String withBukhariHadith(Object count);

  /// No description provided for @aboutSources.
  ///
  /// In en, this message translates to:
  /// **'About the sources'**
  String get aboutSources;

  /// No description provided for @ageWhenMuslim.
  ///
  /// In en, this message translates to:
  /// **'His age when he embraced Islam: {age}'**
  String ageWhenMuslim(Object age);

  /// No description provided for @historiansDiffer.
  ///
  /// In en, this message translates to:
  /// **'Historians differ about it'**
  String get historiansDiffer;

  /// No description provided for @bukhariN.
  ///
  /// In en, this message translates to:
  /// **'Sahih al-Bukhari {number}'**
  String bukhariN(Object number);

  /// No description provided for @tenPromised.
  ///
  /// In en, this message translates to:
  /// **'The Ten Promised Paradise'**
  String get tenPromised;

  /// No description provided for @twoSituations.
  ///
  /// In en, this message translates to:
  /// **'2 stories'**
  String get twoSituations;

  /// No description provided for @nSituations.
  ///
  /// In en, this message translates to:
  /// **'{count} stories'**
  String nSituations(Object count);

  /// No description provided for @nameOfDay.
  ///
  /// In en, this message translates to:
  /// **'Name of the day'**
  String get nameOfDay;

  /// No description provided for @searchNameMeaning.
  ///
  /// In en, this message translates to:
  /// **'Search for a name or meaning'**
  String get searchNameMeaning;

  /// No description provided for @asmaNote.
  ///
  /// In en, this message translates to:
  /// **'«إن لله تسعةً وتسعين اسمًا، مائةً إلا واحدًا، من أحصاها دخل الجنة» — Sahih al-Bukhari 2736, Sahih Muslim 2677.\nThis list is the well-known one in Jami\' at-Tirmidhi, and scholars differ on which names it includes. Paired names (Al-Qabid Al-Basit, Al-Khafid Ar-Rafi\', Al-Mu\'izz Al-Mudhill, Ad-Darr An-Nafi\', Al-Mu\'ti Al-Mani\') are mentioned together. The meanings are summarized from scholars\' explanations as on IslamQA and Ibn Baz\'s website.'**
  String get asmaNote;

  /// No description provided for @asmaDisputed.
  ///
  /// In en, this message translates to:
  /// **'Scholars differ on counting it among the Names; the meaning is established for Allah the Exalted'**
  String get asmaDisputed;

  /// No description provided for @fromAsma.
  ///
  /// In en, this message translates to:
  /// **'From the Most Beautiful Names of Allah'**
  String get fromAsma;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share'**
  String get shareFailed;

  /// No description provided for @downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloads;

  /// No description provided for @downloadsChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Progress of downloading recitations, Mushaf pages and stories'**
  String get downloadsChannelDesc;

  /// No description provided for @downloadingRecitation.
  ///
  /// In en, this message translates to:
  /// **'Downloading the recitation • {name}'**
  String downloadingRecitation(Object name);

  /// No description provided for @surahBullet.
  ///
  /// In en, this message translates to:
  /// **'Surah {name} • '**
  String surahBullet(Object name);

  /// No description provided for @recitationProgress.
  ///
  /// In en, this message translates to:
  /// **'{s}{pct}% ({doneFiles} of {totalFiles} verses)'**
  String recitationProgress(
    Object s,
    Object pct,
    Object doneFiles,
    Object totalFiles,
  );

  /// No description provided for @downloadingMushafPages.
  ///
  /// In en, this message translates to:
  /// **'Downloading the Mushaf pages'**
  String get downloadingMushafPages;

  /// No description provided for @pagesProgress.
  ///
  /// In en, this message translates to:
  /// **'{pages} of {pageCount} pages'**
  String pagesProgress(Object pages, Object pageCount);

  /// No description provided for @downloadingStoriesG.
  ///
  /// In en, this message translates to:
  /// **'Downloading the Prophets\' stories • {jobGenders}'**
  String downloadingStoriesG(Object jobGenders);

  /// No description provided for @downloadingGhazawatMazen.
  ///
  /// In en, this message translates to:
  /// **'Downloading the Prophet\'s ﷺ battles • Mazen'**
  String get downloadingGhazawatMazen;

  /// No description provided for @ghazwaProgress.
  ///
  /// In en, this message translates to:
  /// **'{n}{progress}%'**
  String ghazwaProgress(Object n, Object progress);

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get downloading;

  /// No description provided for @downloadPaused.
  ///
  /// In en, this message translates to:
  /// **'Download paused'**
  String get downloadPaused;

  /// No description provided for @downloadPausedBody.
  ///
  /// In en, this message translates to:
  /// **'What\'s downloaded is saved on the phone, and the download continues where it stopped.'**
  String get downloadPausedBody;

  /// No description provided for @downloadStopped.
  ///
  /// In en, this message translates to:
  /// **'Download stopped'**
  String get downloadStopped;

  /// No description provided for @wholeQuran.
  ///
  /// In en, this message translates to:
  /// **'The whole Quran'**
  String get wholeQuran;

  /// No description provided for @nSurahs.
  ///
  /// In en, this message translates to:
  /// **'{count} surahs'**
  String nSurahs(Object count);

  /// No description provided for @whatByVoice.
  ///
  /// In en, this message translates to:
  /// **'{what} in {name}\'s voice'**
  String whatByVoice(Object what, Object name);

  /// No description provided for @mushafPagesCount.
  ///
  /// In en, this message translates to:
  /// **'Mushaf pages ({savedCount} pages)'**
  String mushafPagesCount(Object savedCount);

  /// No description provided for @storiesByVoice.
  ///
  /// In en, this message translates to:
  /// **'The Prophets\' stories in {g}\'s voice'**
  String storiesByVoice(Object g);

  /// No description provided for @ghazawatByMazen.
  ///
  /// In en, this message translates to:
  /// **'The Prophet\'s ﷺ battles in Mazen\'s voice'**
  String get ghazawatByMazen;

  /// No description provided for @downloadComplete.
  ///
  /// In en, this message translates to:
  /// **'✓ Download complete'**
  String get downloadComplete;

  /// No description provided for @readyOffline.
  ///
  /// In en, this message translates to:
  /// **'{parts} ready offline.'**
  String readyOffline(Object parts);

  /// No description provided for @downloadsDone.
  ///
  /// In en, this message translates to:
  /// **'Downloads completed'**
  String get downloadsDone;

  /// No description provided for @downloadsDoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Alert when recitations or Mushaf pages finish downloading'**
  String get downloadsDoneDesc;

  /// No description provided for @resumeDownload.
  ///
  /// In en, this message translates to:
  /// **'Resume download'**
  String get resumeDownload;

  /// No description provided for @areen.
  ///
  /// In en, this message translates to:
  /// **'Areen'**
  String get areen;

  /// No description provided for @nabil.
  ///
  /// In en, this message translates to:
  /// **'Nabil'**
  String get nabil;

  /// No description provided for @storyPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play the story. Make sure you\'re connected to the internet the first time you listen to it.'**
  String get storyPlayFailed;

  /// No description provided for @noArabicVoice.
  ///
  /// In en, this message translates to:
  /// **'There\'s no Arabic voice on the device. Install one from the phone settings → Language → Text-to-speech.'**
  String get noArabicVoice;

  /// No description provided for @ttsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start speech on this device.'**
  String get ttsFailed;

  /// No description provided for @alayhiSalam.
  ///
  /// In en, this message translates to:
  /// **'(peace be upon him)'**
  String get alayhiSalam;

  /// No description provided for @storyTitleHonor.
  ///
  /// In en, this message translates to:
  /// **'Story of {storyTitle} {honor}'**
  String storyTitleHonor(Object storyTitle, Object honor);

  /// No description provided for @byVoiceParts.
  ///
  /// In en, this message translates to:
  /// **'In {gender}\'s voice{parts}'**
  String byVoiceParts(Object gender, Object parts);

  /// No description provided for @partOf.
  ///
  /// In en, this message translates to:
  /// **' • part {part} of {parts}'**
  String partOf(Object part, Object parts);

  /// No description provided for @logNone.
  ///
  /// In en, this message translates to:
  /// **'Not logged'**
  String get logNone;

  /// No description provided for @logMosque.
  ///
  /// In en, this message translates to:
  /// **'Congregation at the mosque'**
  String get logMosque;

  /// No description provided for @logJamaah.
  ///
  /// In en, this message translates to:
  /// **'Congregation'**
  String get logJamaah;

  /// No description provided for @logAlone.
  ///
  /// In en, this message translates to:
  /// **'Alone'**
  String get logAlone;

  /// No description provided for @logQada.
  ///
  /// In en, this message translates to:
  /// **'Made up'**
  String get logQada;

  /// No description provided for @logJamaahLong.
  ///
  /// In en, this message translates to:
  /// **'Congregation (at home or work)'**
  String get logJamaahLong;

  /// No description provided for @logAloneLong.
  ///
  /// In en, this message translates to:
  /// **'Alone, on time'**
  String get logAloneLong;

  /// No description provided for @logQadaLong.
  ///
  /// In en, this message translates to:
  /// **'Made up (after the time ended)'**
  String get logQadaLong;

  /// No description provided for @sunnahFajr.
  ///
  /// In en, this message translates to:
  /// **'Sunnah of Fajr'**
  String get sunnahFajr;

  /// No description provided for @sunnahDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Sunnah of Dhuhr'**
  String get sunnahDhuhr;

  /// No description provided for @sunnahMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Sunnah of Maghrib'**
  String get sunnahMaghrib;

  /// No description provided for @sunnahIsha.
  ///
  /// In en, this message translates to:
  /// **'Sunnah of Isha'**
  String get sunnahIsha;

  /// No description provided for @duha.
  ///
  /// In en, this message translates to:
  /// **'Duha'**
  String get duha;

  /// No description provided for @witr.
  ///
  /// In en, this message translates to:
  /// **'Witr'**
  String get witr;

  /// No description provided for @sunnahFajrSub.
  ///
  /// In en, this message translates to:
  /// **'2 rak\'ahs before Fajr'**
  String get sunnahFajrSub;

  /// No description provided for @sunnahDhuhrSub.
  ///
  /// In en, this message translates to:
  /// **'4 before Dhuhr and 2 after'**
  String get sunnahDhuhrSub;

  /// No description provided for @sunnahMaghribSub.
  ///
  /// In en, this message translates to:
  /// **'2 rak\'ahs after Maghrib'**
  String get sunnahMaghribSub;

  /// No description provided for @sunnahIshaSub.
  ///
  /// In en, this message translates to:
  /// **'2 rak\'ahs after Isha'**
  String get sunnahIshaSub;

  /// No description provided for @duhaSub.
  ///
  /// In en, this message translates to:
  /// **'2 rak\'ahs or more'**
  String get duhaSub;

  /// No description provided for @witrSub.
  ///
  /// In en, this message translates to:
  /// **'1 rak\'ah or more'**
  String get witrSub;

  /// No description provided for @fromCairo.
  ///
  /// In en, this message translates to:
  /// **'From Cairo'**
  String get fromCairo;

  /// No description provided for @radioConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to the radio. Check the internet and try again.'**
  String get radioConnectFailed;

  /// No description provided for @radioReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Connection lost… reconnecting'**
  String get radioReconnecting;

  /// No description provided for @cityLive.
  ///
  /// In en, this message translates to:
  /// **'{city} • Live'**
  String cityLive(Object city);

  /// No description provided for @recitationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play the recitation. Make sure you\'re connected to the internet, or download the surah to listen offline.'**
  String get recitationFailed;

  /// No description provided for @surahBulletAyah.
  ///
  /// In en, this message translates to:
  /// **'Surah {name} • {ayah}'**
  String surahBulletAyah(Object name, Object ayah);

  /// No description provided for @hifzMediaTitle.
  ///
  /// In en, this message translates to:
  /// **'Memorization helper • Surah {surahName} verse {ayah} (repetition {rep}/{each})'**
  String hifzMediaTitle(Object surahName, Object ayah, Object rep, Object each);

  /// No description provided for @roundOf.
  ///
  /// In en, this message translates to:
  /// **'Round {x} of {rounds}'**
  String roundOf(Object x, Object rounds);

  /// No description provided for @ghazawatMazen.
  ///
  /// In en, this message translates to:
  /// **'The Prophet\'s Battles ﷺ • Mazen'**
  String get ghazawatMazen;

  /// No description provided for @gigabytesMb.
  ///
  /// In en, this message translates to:
  /// **'{mb} GB'**
  String gigabytesMb(Object mb);

  /// No description provided for @quranDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Some verses couldn\'t be downloaded. Check the internet and try again; the download continues where it stopped.'**
  String get quranDownloadFailed;

  /// No description provided for @mediaChannel.
  ///
  /// In en, this message translates to:
  /// **'Recitation & Prophets\' stories'**
  String get mediaChannel;

  /// No description provided for @mediaChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Control the recitation and stories from notifications and the lock screen'**
  String get mediaChannelDesc;

  /// No description provided for @ghazwaDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'{failed} battles couldn\'t be downloaded. Check the connection and try again.'**
  String ghazwaDownloadFailed(Object failed);

  /// No description provided for @mushafDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Some Mushaf pages couldn\'t be downloaded. Check the connection and try again; what\'s downloaded is saved.'**
  String get mushafDownloadFailed;

  /// No description provided for @storyDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'{failed} story parts couldn\'t be downloaded. Check the connection and try again.'**
  String storyDownloadFailed(Object failed);

  /// No description provided for @prioUrgentImportant.
  ///
  /// In en, this message translates to:
  /// **'Important & urgent'**
  String get prioUrgentImportant;

  /// No description provided for @prioImportant.
  ///
  /// In en, this message translates to:
  /// **'Important, not urgent'**
  String get prioImportant;

  /// No description provided for @prioUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent, not important'**
  String get prioUrgent;

  /// No description provided for @prioNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get prioNormal;

  /// No description provided for @catWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get catWork;

  /// No description provided for @catStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get catStudy;

  /// No description provided for @catFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get catFamily;

  /// No description provided for @catWorship.
  ///
  /// In en, this message translates to:
  /// **'Worship'**
  String get catWorship;

  /// No description provided for @catPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get catPersonal;

  /// No description provided for @tafsirMuyassarShort.
  ///
  /// In en, this message translates to:
  /// **'Al-Muyassar'**
  String get tafsirMuyassarShort;

  /// No description provided for @tafsirSaadi.
  ///
  /// In en, this message translates to:
  /// **'As-Sa\'di'**
  String get tafsirSaadi;

  /// No description provided for @tafsirMukhtasar.
  ///
  /// In en, this message translates to:
  /// **'Al-Mukhtasar'**
  String get tafsirMukhtasar;

  /// No description provided for @bookN.
  ///
  /// In en, this message translates to:
  /// **'Book {n}'**
  String bookN(Object n);

  /// No description provided for @hadithOne.
  ///
  /// In en, this message translates to:
  /// **'1 hadith'**
  String get hadithOne;

  /// No description provided for @hadithTwo.
  ///
  /// In en, this message translates to:
  /// **'2 hadiths'**
  String get hadithTwo;

  /// No description provided for @hadithsFew.
  ///
  /// In en, this message translates to:
  /// **'{n} hadiths'**
  String hadithsFew(Object n);

  /// No description provided for @hadithsMany.
  ///
  /// In en, this message translates to:
  /// **'{n} hadiths'**
  String hadithsMany(Object n);

  /// No description provided for @ceYear.
  ///
  /// In en, this message translates to:
  /// **'{ceApprox}{ce} CE'**
  String ceYear(Object ceApprox, Object ce);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'about '**
  String get about;

  /// No description provided for @yearAH2.
  ///
  /// In en, this message translates to:
  /// **'{hy} AH'**
  String yearAH2(Object hy);

  /// No description provided for @justBeforeHijra.
  ///
  /// In en, this message translates to:
  /// **'Shortly before the Hijra'**
  String get justBeforeHijra;

  /// No description provided for @yearBH.
  ///
  /// In en, this message translates to:
  /// **'{hy} BH'**
  String yearBH(Object hy);

  /// No description provided for @inYearAH.
  ///
  /// In en, this message translates to:
  /// **'In {hy} AH'**
  String inYearAH(Object hy);

  /// No description provided for @yearBeforeHijra.
  ///
  /// In en, this message translates to:
  /// **'A year before the Hijra'**
  String get yearBeforeHijra;

  /// No description provided for @twoYearsBeforeHijra.
  ///
  /// In en, this message translates to:
  /// **'Two years before the Hijra'**
  String get twoYearsBeforeHijra;

  /// No description provided for @nYearsBeforeHijra.
  ///
  /// In en, this message translates to:
  /// **'{n} years before the Hijra'**
  String nYearsBeforeHijra(Object n);

  /// No description provided for @nYearsBeforeHijra2.
  ///
  /// In en, this message translates to:
  /// **'{n} years before the Hijra'**
  String nYearsBeforeHijra2(Object n);

  /// No description provided for @hisBirthday.
  ///
  /// In en, this message translates to:
  /// **'The day of his ﷺ birth'**
  String get hisBirthday;

  /// No description provided for @hisAge.
  ///
  /// In en, this message translates to:
  /// **'His ﷺ age: {age} {age2}'**
  String hisAge(Object age, Object age2);

  /// No description provided for @yearsWord2.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get yearsWord2;

  /// No description provided for @ayahFrom.
  ///
  /// In en, this message translates to:
  /// **'Verse {from}'**
  String ayahFrom(Object from);

  /// No description provided for @ayatFromTo.
  ///
  /// In en, this message translates to:
  /// **'Verses {from}–{to}'**
  String ayatFromTo(Object from, Object to);

  /// No description provided for @occHijriNewYear.
  ///
  /// In en, this message translates to:
  /// **'Islamic New Year'**
  String get occHijriNewYear;

  /// No description provided for @occHijriNewYearSub.
  ///
  /// In en, this message translates to:
  /// **'The start of a new Hijri year'**
  String get occHijriNewYearSub;

  /// No description provided for @occTasua.
  ///
  /// In en, this message translates to:
  /// **'Fasting Tasu\'a'**
  String get occTasua;

  /// No description provided for @occMuslim1134.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim 1134'**
  String get occMuslim1134;

  /// No description provided for @occAshura.
  ///
  /// In en, this message translates to:
  /// **'Fasting Ashura'**
  String get occAshura;

  /// No description provided for @occMuslim1162.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim 1162'**
  String get occMuslim1162;

  /// No description provided for @occRamadanStart.
  ///
  /// In en, this message translates to:
  /// **'Start of Ramadan'**
  String get occRamadanStart;

  /// No description provided for @occRamadanSub.
  ///
  /// In en, this message translates to:
  /// **'The month of fasting, night prayer and the Quran'**
  String get occRamadanSub;

  /// No description provided for @occLastTen.
  ///
  /// In en, this message translates to:
  /// **'The last ten nights and Laylat al-Qadr'**
  String get occLastTen;

  /// No description provided for @occBukhari2017.
  ///
  /// In en, this message translates to:
  /// **'Sahih al-Bukhari 2017'**
  String get occBukhari2017;

  /// No description provided for @occEidFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get occEidFitr;

  /// No description provided for @occMuslim1138.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim 1138'**
  String get occMuslim1138;

  /// No description provided for @occMuslim1164.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim 1164'**
  String get occMuslim1164;

  /// No description provided for @occDhulHijjah10.
  ///
  /// In en, this message translates to:
  /// **'The first ten days of Dhu al-Hijjah'**
  String get occDhulHijjah10;

  /// No description provided for @occBukhari969.
  ///
  /// In en, this message translates to:
  /// **'Sahih al-Bukhari 969'**
  String get occBukhari969;

  /// No description provided for @occArafah.
  ///
  /// In en, this message translates to:
  /// **'Fasting the Day of Arafah'**
  String get occArafah;

  /// No description provided for @occEidAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get occEidAdha;

  /// No description provided for @occTashreeq.
  ///
  /// In en, this message translates to:
  /// **'The Days of Tashreeq'**
  String get occTashreeq;

  /// No description provided for @occMuslim1141.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim 1141'**
  String get occMuslim1141;

  /// No description provided for @certNass.
  ///
  /// In en, this message translates to:
  /// **'Established by the text'**
  String get certNass;

  /// No description provided for @certMufassirin.
  ///
  /// In en, this message translates to:
  /// **'View of most exegetes'**
  String get certMufassirin;

  /// No description provided for @certHistorians.
  ///
  /// In en, this message translates to:
  /// **'View of some historians'**
  String get certHistorians;

  /// No description provided for @secLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get secLocation;

  /// No description provided for @secMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation Method'**
  String get secMethod;

  /// No description provided for @secAdjust.
  ///
  /// In en, this message translates to:
  /// **'Manual Time Adjustments (minutes)'**
  String get secAdjust;

  /// No description provided for @secNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get secNotifications;

  /// No description provided for @secAdhan.
  ///
  /// In en, this message translates to:
  /// **'Adhan'**
  String get secAdhan;

  /// No description provided for @secRecitation.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get secRecitation;

  /// No description provided for @secAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get secAppearance;

  /// No description provided for @secBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get secBackup;

  /// No description provided for @secUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get secUpdates;

  /// No description provided for @secAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get secAbout;

  /// No description provided for @sabeelEx1.
  ///
  /// In en, this message translates to:
  /// **'how do I change the adhan voice'**
  String get sabeelEx1;

  /// No description provided for @sabeelEx2.
  ///
  /// In en, this message translates to:
  /// **'adhan not working'**
  String get sabeelEx2;

  /// No description provided for @sabeelEx3.
  ///
  /// In en, this message translates to:
  /// **'how do I customize the home page'**
  String get sabeelEx3;

  /// No description provided for @sabeelEx4.
  ///
  /// In en, this message translates to:
  /// **'monthly timetable'**
  String get sabeelEx4;

  /// No description provided for @sabeelEx5.
  ///
  /// In en, this message translates to:
  /// **'backup'**
  String get sabeelEx5;

  /// No description provided for @sabeelEx6.
  ///
  /// In en, this message translates to:
  /// **'change the city'**
  String get sabeelEx6;

  /// No description provided for @sabeelEx7.
  ///
  /// In en, this message translates to:
  /// **'download for offline'**
  String get sabeelEx7;

  /// No description provided for @sabeelEx8.
  ///
  /// In en, this message translates to:
  /// **'تفسير آية الكرسي'**
  String get sabeelEx8;

  /// No description provided for @sabeelEx9.
  ///
  /// In en, this message translates to:
  /// **'غزوة بدر'**
  String get sabeelEx9;

  /// No description provided for @sabeelEx10.
  ///
  /// In en, this message translates to:
  /// **'الكهف 10'**
  String get sabeelEx10;

  /// No description provided for @howToSection.
  ///
  /// In en, this message translates to:
  /// **'How to use'**
  String get howToSection;

  /// No description provided for @tafsirMukhtasarEn.
  ///
  /// In en, this message translates to:
  /// **'Al-Mukhtasar (English)'**
  String get tafsirMukhtasarEn;

  /// No description provided for @translationSource.
  ///
  /// In en, this message translates to:
  /// **'Translation of the meanings: {name} (Tanzil.net)'**
  String translationSource(Object name);

  /// No description provided for @tafsirEnMissing.
  ///
  /// In en, this message translates to:
  /// **'The English edition has no text for this verse (the book explains it together with the next one). Choose Al-Mukhtasar to read the Arabic.'**
  String get tafsirEnMissing;

  /// No description provided for @sabeelResultsFor.
  ///
  /// In en, this message translates to:
  /// **'Results for “{query}”'**
  String sabeelResultsFor(Object query);

  /// No description provided for @sabeelEx11.
  ///
  /// In en, this message translates to:
  /// **'patience'**
  String get sabeelEx11;

  /// No description provided for @translationBy.
  ///
  /// In en, this message translates to:
  /// **'Translation: {name}'**
  String translationBy(Object name);

  /// No description provided for @contentTranslated.
  ///
  /// In en, this message translates to:
  /// **'Arabic text, with a published English translation'**
  String get contentTranslated;

  /// No description provided for @enAudioTitle.
  ///
  /// In en, this message translates to:
  /// **'English translation audio'**
  String get enAudioTitle;

  /// No description provided for @enAudioSub.
  ///
  /// In en, this message translates to:
  /// **'Hear the English meaning of each ayah in the recitation player'**
  String get enAudioSub;

  /// No description provided for @enAudioOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get enAudioOff;

  /// No description provided for @enAudioAfter.
  ///
  /// In en, this message translates to:
  /// **'After each ayah'**
  String get enAudioAfter;

  /// No description provided for @enAudioOnly.
  ///
  /// In en, this message translates to:
  /// **'English only'**
  String get enAudioOnly;

  /// No description provided for @enAudioVoice.
  ///
  /// In en, this message translates to:
  /// **'Saheeh International — read by Ibrahim Walk'**
  String get enAudioVoice;

  /// No description provided for @enAudioTag.
  ///
  /// In en, this message translates to:
  /// **'English meaning'**
  String get enAudioTag;

  /// No description provided for @enAudioSource.
  ///
  /// In en, this message translates to:
  /// **'Saheeh International translation read by Ibrahim Walk (everyayah.com). Needs the internet unless downloaded.'**
  String get enAudioSource;

  /// No description provided for @scholarsTitle.
  ///
  /// In en, this message translates to:
  /// **'Scholars & Preachers'**
  String get scholarsTitle;

  /// No description provided for @moreScholarsSub.
  ///
  /// In en, this message translates to:
  /// **'A short bio and their official channels'**
  String get moreScholarsSub;

  /// No description provided for @scholarsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} scholars & preachers'**
  String scholarsCount(Object count);

  /// No description provided for @scholarBioSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String scholarBioSource(Object source);

  /// No description provided for @scholarOfficialChannel.
  ///
  /// In en, this message translates to:
  /// **'Official YouTube channel'**
  String get scholarOfficialChannel;

  /// No description provided for @scholarLatestVideos.
  ///
  /// In en, this message translates to:
  /// **'Latest videos'**
  String get scholarLatestVideos;

  /// No description provided for @scholarLatestFrom.
  ///
  /// In en, this message translates to:
  /// **'From the official channel\'s feed; they open in YouTube'**
  String get scholarLatestFrom;

  /// No description provided for @scholarVideosError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the latest videos. Check your internet connection and try again.'**
  String get scholarVideosError;

  /// No description provided for @scholarVideosCached.
  ///
  /// In en, this message translates to:
  /// **'Offline: the last list loaded {time}'**
  String scholarVideosCached(Object time);

  /// No description provided for @scholarNoVideos.
  ///
  /// In en, this message translates to:
  /// **'The channel\'s feed has no videos right now.'**
  String get scholarNoVideos;

  /// No description provided for @scholarNoChannel.
  ///
  /// In en, this message translates to:
  /// **'No verified official YouTube channel was found, so no videos are shown.'**
  String get scholarNoChannel;

  /// No description provided for @scholarOfficialLinks.
  ///
  /// In en, this message translates to:
  /// **'Official links'**
  String get scholarOfficialLinks;

  /// No description provided for @scholarPlaylists.
  ///
  /// In en, this message translates to:
  /// **'Selected series'**
  String get scholarPlaylists;

  /// No description provided for @scholarHasChannel.
  ///
  /// In en, this message translates to:
  /// **'Official channel'**
  String get scholarHasChannel;

  /// No description provided for @scholarsCopyright.
  ///
  /// In en, this message translates to:
  /// **'The app does not download or re-host their recordings: every link opens their official channels or websites.'**
  String get scholarsCopyright;

  /// No description provided for @secSadaqah.
  ///
  /// In en, this message translates to:
  /// **'Sadaqah Jariyah'**
  String get secSadaqah;

  /// No description provided for @sadaqahText.
  ///
  /// In en, this message translates to:
  /// **'This app is a sadaqah jariyah (ongoing charity), made with the help of some friends, on behalf of them, their families, and our brothers and sisters in Gaza.'**
  String get sadaqahText;

  /// No description provided for @sadaqahAsk.
  ///
  /// In en, this message translates to:
  /// **'All we ask is that you remember everyone in your du\'a.'**
  String get sadaqahAsk;

  /// No description provided for @shaarawiOnAyah.
  ///
  /// In en, this message translates to:
  /// **'Al-Shaarawi\'s reflections on this verse'**
  String get shaarawiOnAyah;

  /// No description provided for @scholarReferences.
  ///
  /// In en, this message translates to:
  /// **'Read & listen'**
  String get scholarReferences;

  /// No description provided for @scholarReferencesSub.
  ///
  /// In en, this message translates to:
  /// **'External links; the content belongs to its publishers'**
  String get scholarReferencesSub;

  /// No description provided for @mosquesAroundMapCenter.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t get your location, so we searched around the middle of the map. Move the map to your area and tap \"Refresh mosques\", or turn on location (GPS).'**
  String get mosquesAroundMapCenter;

  /// No description provided for @tourTitle.
  ///
  /// In en, this message translates to:
  /// **'App tour'**
  String get tourTitle;

  /// No description provided for @moreTourSub.
  ///
  /// In en, this message translates to:
  /// **'Get to know all of Sabeel\'s features, and what\'s new'**
  String get moreTourSub;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tourBack;

  /// No description provided for @tourStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get tourStart;

  /// No description provided for @tourChooseCity.
  ///
  /// In en, this message translates to:
  /// **'Choose your city for accurate times'**
  String get tourChooseCity;

  /// No description provided for @tourPageOf.
  ///
  /// In en, this message translates to:
  /// **'{page} of {total}'**
  String tourPageOf(Object page, Object total);

  /// No description provided for @tourHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a feature to open it'**
  String get tourHint;

  /// No description provided for @tourWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Sabeel'**
  String get tourWelcomeTitle;

  /// No description provided for @tourWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your daily companion in one place, with five tabs at the bottom of the screen. Here is a quick tour of all it offers.'**
  String get tourWelcomeBody;

  /// No description provided for @tourPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get tourPrayerTitle;

  /// No description provided for @tourPrayerBody.
  ///
  /// In en, this message translates to:
  /// **'Calculated for your city on your device, offline; fine-tune the method and the minutes.'**
  String get tourPrayerBody;

  /// No description provided for @tourAdhanTitle.
  ///
  /// In en, this message translates to:
  /// **'The adhan & reminders'**
  String get tourAdhanTitle;

  /// No description provided for @tourAdhanBody.
  ///
  /// In en, this message translates to:
  /// **'The full adhan or a short voice alert by Mazen; test it in a minute to be sure it works with the app closed.'**
  String get tourAdhanBody;

  /// No description provided for @tourQuranTitle.
  ///
  /// In en, this message translates to:
  /// **'The Quran'**
  String get tourQuranTitle;

  /// No description provided for @tourQuranBody.
  ///
  /// In en, this message translates to:
  /// **'The Uthmani Mushaf in colors easy on your eyes, recitations by renowned reciters, and the Quran radio.'**
  String get tourQuranBody;

  /// No description provided for @tourAyahTitle.
  ///
  /// In en, this message translates to:
  /// **'Long-press any verse'**
  String get tourAyahTitle;

  /// No description provided for @tourAyahBody.
  ///
  /// In en, this message translates to:
  /// **'Its tafsir, word meanings and tajweed, plus listening to it and memorizing it.'**
  String get tourAyahBody;

  /// No description provided for @tourHifzTitle.
  ///
  /// In en, this message translates to:
  /// **'Memorize & reflect'**
  String get tourHifzTitle;

  /// No description provided for @tourHifzBody.
  ///
  /// In en, this message translates to:
  /// **'A helper to memorize and review, a daily wird and khatma, reasons for revelation and the Names of Allah.'**
  String get tourHifzBody;

  /// No description provided for @tourAdhkarTitle.
  ///
  /// In en, this message translates to:
  /// **'Adhkar & supplication'**
  String get tourAdhkarTitle;

  /// No description provided for @tourAdhkarBody.
  ///
  /// In en, this message translates to:
  /// **'Morning and evening adhkar, the complete Hisn al-Muslim, the tasbeeh and ruqyah.'**
  String get tourAdhkarBody;

  /// No description provided for @tourQiblaTitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla & mosques'**
  String get tourQiblaTitle;

  /// No description provided for @tourQiblaBody.
  ///
  /// In en, this message translates to:
  /// **'A compass and a map pointing to the Kaaba, and the mosques near you.'**
  String get tourQiblaBody;

  /// No description provided for @tourSeerahTitle.
  ///
  /// In en, this message translates to:
  /// **'Seerah & stories'**
  String get tourSeerahTitle;

  /// No description provided for @tourSeerahBody.
  ///
  /// In en, this message translates to:
  /// **'The Seerah on a timeline, the battles in audio, stories of the Prophets and the Companions, and the atlas.'**
  String get tourSeerahBody;

  /// No description provided for @tourHadithTitle.
  ///
  /// In en, this message translates to:
  /// **'Hadith & fiqh'**
  String get tourHadithTitle;

  /// No description provided for @tourHadithBody.
  ///
  /// In en, this message translates to:
  /// **'The two Sahihs, the Forty Hadith, and the fiqh of worship from published fatwas with their sources.'**
  String get tourHadithBody;

  /// No description provided for @tourSeasonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Seasons & worship'**
  String get tourSeasonsTitle;

  /// No description provided for @tourSeasonsBody.
  ///
  /// In en, this message translates to:
  /// **'Ramadan, the white days and occasions, the calendar, a zakat calculator and the Hajj & Umrah guide.'**
  String get tourSeasonsBody;

  /// No description provided for @tourSabeelTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask Sabeel'**
  String get tourSabeelTitle;

  /// No description provided for @tourSabeelBody.
  ///
  /// In en, this message translates to:
  /// **'Type a question and Sabeel answers from the app\'s content with its sources, and explains how to use any feature.'**
  String get tourSabeelBody;

  /// No description provided for @tourLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn & plan your day'**
  String get tourLearnTitle;

  /// No description provided for @tourLearnBody.
  ///
  /// In en, this message translates to:
  /// **'Quizzes, talks by scholars and preachers, a day planner around the prayers, and your stats.'**
  String get tourLearnBody;

  /// No description provided for @tourHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Home, your way'**
  String get tourHomeTitle;

  /// No description provided for @tourHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Pick and order the Home sections and shortcuts, change the colors and text size, and add the widget.'**
  String get tourHomeBody;

  /// No description provided for @tourOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline & safe'**
  String get tourOfflineTitle;

  /// No description provided for @tourOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Download recitations to listen offline, and keep a backup of your data.'**
  String get tourOfflineBody;

  /// No description provided for @tourPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Language & privacy'**
  String get tourPrivacyTitle;

  /// No description provided for @tourPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Arabic or English interface, with the translation of meanings to read and hear; your data stays on your device: no accounts, no tracking.'**
  String get tourPrivacyBody;

  /// No description provided for @tourDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set'**
  String get tourDoneTitle;

  /// No description provided for @tourDoneBody.
  ///
  /// In en, this message translates to:
  /// **'You can always find this tour in More › App tour, and in Settings › About.'**
  String get tourDoneBody;

  /// No description provided for @tourChipTestAdhan.
  ///
  /// In en, this message translates to:
  /// **'Test the adhan'**
  String get tourChipTestAdhan;

  /// No description provided for @tourChipMushafColors.
  ///
  /// In en, this message translates to:
  /// **'Mushaf colors'**
  String get tourChipMushafColors;

  /// No description provided for @tourChipBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get tourChipBookmarks;

  /// No description provided for @tourChipWordMeanings.
  ///
  /// In en, this message translates to:
  /// **'Word meanings'**
  String get tourChipWordMeanings;

  /// No description provided for @tourChipTranslation.
  ///
  /// In en, this message translates to:
  /// **'English meanings'**
  String get tourChipTranslation;

  /// No description provided for @tourChipShaarawi.
  ///
  /// In en, this message translates to:
  /// **'Al-Shaarawi'**
  String get tourChipShaarawi;

  /// No description provided for @tourChipListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get tourChipListen;

  /// No description provided for @tourChipMemorize.
  ///
  /// In en, this message translates to:
  /// **'Memorize'**
  String get tourChipMemorize;

  /// No description provided for @tourChipCompass.
  ///
  /// In en, this message translates to:
  /// **'Compass'**
  String get tourChipCompass;

  /// No description provided for @tourChipMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get tourChipMap;

  /// No description provided for @tourChipMosques.
  ///
  /// In en, this message translates to:
  /// **'Nearby mosques'**
  String get tourChipMosques;

  /// No description provided for @tourChipHowTo.
  ///
  /// In en, this message translates to:
  /// **'How-to'**
  String get tourChipHowTo;

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new in Sabeel'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String whatsNewVersion(Object version);

  /// No description provided for @whatsNewShowTour.
  ///
  /// In en, this message translates to:
  /// **'Show the tour'**
  String get whatsNewShowTour;

  /// No description provided for @whatsNewOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get whatsNewOk;

  /// No description provided for @whatsNewSettings.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNewSettings;

  /// No description provided for @whatsNewSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'The app\'s latest features'**
  String get whatsNewSettingsSub;

  /// No description provided for @wnEnglishTitle.
  ///
  /// In en, this message translates to:
  /// **'English interface'**
  String get wnEnglishTitle;

  /// No description provided for @wnEnglishBody.
  ///
  /// In en, this message translates to:
  /// **'Switch the language in Settings › Language; religious content stays in Arabic.'**
  String get wnEnglishBody;

  /// No description provided for @wnTranslationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Published English translations'**
  String get wnTranslationsTitle;

  /// No description provided for @wnTranslationsBody.
  ///
  /// In en, this message translates to:
  /// **'In the English interface: the Quran\'s meanings (Saheeh International) and Al-Mukhtasar, hadith, Hisn al-Muslim and the Forty Hadith, and translation audio.'**
  String get wnTranslationsBody;

  /// No description provided for @wnScholarsTitle.
  ///
  /// In en, this message translates to:
  /// **'Scholars & Preachers'**
  String get wnScholarsTitle;

  /// No description provided for @wnScholarsBody.
  ///
  /// In en, this message translates to:
  /// **'Sourced bios, official links and the latest videos, in More › Scholars & Preachers.'**
  String get wnScholarsBody;

  /// No description provided for @wnShaarawiTitle.
  ///
  /// In en, this message translates to:
  /// **'Al-Shaarawi\'s reflections'**
  String get wnShaarawiTitle;

  /// No description provided for @wnShaarawiBody.
  ///
  /// In en, this message translates to:
  /// **'A link in every verse\'s sheet, plus his books and sermons on his page.'**
  String get wnShaarawiBody;

  /// No description provided for @wnVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice alert'**
  String get wnVoiceTitle;

  /// No description provided for @wnVoiceBody.
  ///
  /// In en, this message translates to:
  /// **'At prayer time: the full adhan or a short alert in Mazen\'s voice, in Settings › Adhan.'**
  String get wnVoiceBody;

  /// No description provided for @wnHisnTitle.
  ///
  /// In en, this message translates to:
  /// **'Hisn al-Muslim'**
  String get wnHisnTitle;

  /// No description provided for @wnHisnBody.
  ///
  /// In en, this message translates to:
  /// **'All its chapters with their references, from Home › Hisn al-Muslim.'**
  String get wnHisnBody;

  /// No description provided for @wnTafsirTitle.
  ///
  /// In en, this message translates to:
  /// **'Tafsir & word meanings'**
  String get wnTafsirTitle;

  /// No description provided for @wnTafsirBody.
  ///
  /// In en, this message translates to:
  /// **'Long-press a verse in the Mushaf: Al-Muyassar, As-Sa\'di or Al-Mukhtasar, and its word meanings.'**
  String get wnTafsirBody;

  /// No description provided for @wnPlannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Day Planner'**
  String get wnPlannerTitle;

  /// No description provided for @wnPlannerBody.
  ///
  /// In en, this message translates to:
  /// **'Arranges your tasks around the prayer times and reminds you, in More › Day Planner.'**
  String get wnPlannerBody;

  /// No description provided for @wnHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize Home'**
  String get wnHomeTitle;

  /// No description provided for @wnHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Pick and order Home\'s sections and shortcuts, in Settings › Appearance.'**
  String get wnHomeBody;

  /// No description provided for @wnSadaqahTitle.
  ///
  /// In en, this message translates to:
  /// **'Sadaqah jariyah'**
  String get wnSadaqahTitle;

  /// No description provided for @wnSadaqahBody.
  ///
  /// In en, this message translates to:
  /// **'A dedication in Settings › Sadaqah Jariyah; all we ask is your du\'a.'**
  String get wnSadaqahBody;

  /// No description provided for @wnTourTitle.
  ///
  /// In en, this message translates to:
  /// **'App tour'**
  String get wnTourTitle;

  /// No description provided for @wnTourBody.
  ///
  /// In en, this message translates to:
  /// **'Get to know the app in a minute, from More › App tour.'**
  String get wnTourBody;

  /// No description provided for @ruqyahTitle.
  ///
  /// In en, this message translates to:
  /// **'Ruqyah'**
  String get ruqyahTitle;

  /// No description provided for @moreRuqyahSub.
  ///
  /// In en, this message translates to:
  /// **'Verses and Prophetic duas with their sources, and its etiquette'**
  String get moreRuqyahSub;

  /// No description provided for @ruqyahTabAyat.
  ///
  /// In en, this message translates to:
  /// **'Verses'**
  String get ruqyahTabAyat;

  /// No description provided for @ruqyahTabDuas.
  ///
  /// In en, this message translates to:
  /// **'Prophetic duas'**
  String get ruqyahTabDuas;

  /// No description provided for @ruqyahTabAdab.
  ///
  /// In en, this message translates to:
  /// **'Etiquette'**
  String get ruqyahTabAdab;

  /// No description provided for @ruqyahListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get ruqyahListen;

  /// No description provided for @ruqyahListenSub.
  ///
  /// In en, this message translates to:
  /// **'The verses in order, recited by {reciter}'**
  String ruqyahListenSub(Object reciter);

  /// No description provided for @ruqyahListedBy.
  ///
  /// In en, this message translates to:
  /// **'Listed by: {sources}'**
  String ruqyahListedBy(Object sources);

  /// No description provided for @ruqyahTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a card to count the repetitions; copy and share are below it.'**
  String get ruqyahTapHint;

  /// No description provided for @ruqyahSourcesNote.
  ///
  /// In en, this message translates to:
  /// **'The list of verses and the notes are quoted from these pages (in Arabic):'**
  String get ruqyahSourcesNote;

  /// No description provided for @ruqyahCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied'**
  String get ruqyahCopied;

  /// No description provided for @ruqyahLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the content.'**
  String get ruqyahLoadError;

  /// No description provided for @tajweedTitle.
  ///
  /// In en, this message translates to:
  /// **'Tajweed rules'**
  String get tajweedTitle;

  /// No description provided for @tajweedTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a coloured letter, or a rule below, to see its explanation.'**
  String get tajweedTapHint;

  /// No description provided for @tajweedInAyah.
  ///
  /// In en, this message translates to:
  /// **'In this verse'**
  String get tajweedInAyah;

  /// No description provided for @tajweedKey.
  ///
  /// In en, this message translates to:
  /// **'Colour key'**
  String get tajweedKey;

  /// No description provided for @tajweedNone.
  ///
  /// In en, this message translates to:
  /// **'This verse has no coloured rule.'**
  String get tajweedNone;

  /// No description provided for @tajweedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colouring is not available for this verse (its spelling differs from the annotated text).'**
  String get tajweedUnavailable;

  /// No description provided for @tajweedLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the tajweed colouring.'**
  String get tajweedLoadFailed;

  /// No description provided for @tajweedSource.
  ///
  /// In en, this message translates to:
  /// **'Colouring: {data}, after the Dar al-Ma\'rifah tajweed mushaf (Hafs).'**
  String tajweedSource(Object data);

  /// No description provided for @tajweedRuleSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {book}'**
  String tajweedRuleSource(Object book);

  /// No description provided for @tajweedEnNote.
  ///
  /// In en, this message translates to:
  /// **'English: a translation of the Arabic quote above.'**
  String get tajweedEnNote;

  /// No description provided for @wnTajweedTitle.
  ///
  /// In en, this message translates to:
  /// **'Tajweed rules'**
  String get wnTajweedTitle;

  /// No description provided for @wnTajweedBody.
  ///
  /// In en, this message translates to:
  /// **'Long-press any verse: it is colour-coded by tajweed rule, with each rule\'s definition from «Hidayat al-Qari».'**
  String get wnTajweedBody;

  /// No description provided for @wnRuqyahTitle.
  ///
  /// In en, this message translates to:
  /// **'Ruqyah'**
  String get wnRuqyahTitle;

  /// No description provided for @wnRuqyahBody.
  ///
  /// In en, this message translates to:
  /// **'Ruqyah verses, Prophetic supplications and etiquette with their sources, in More › Quran & Creed.'**
  String get wnRuqyahBody;

  /// No description provided for @wnMosquesTitle.
  ///
  /// In en, this message translates to:
  /// **'More accurate nearby mosques'**
  String get wnMosquesTitle;

  /// No description provided for @wnMosquesBody.
  ///
  /// In en, this message translates to:
  /// **'Searches around your actual location; if it can\'t be found, around the middle of the map — and tells you.'**
  String get wnMosquesBody;

  /// No description provided for @qiraatTitle.
  ///
  /// In en, this message translates to:
  /// **'Mushaf by Riwayah & Font'**
  String get qiraatTitle;

  /// No description provided for @moreQiraatSub.
  ///
  /// In en, this message translates to:
  /// **'Warsh, Qalun, Shu\'bah and more, in the KFGQPC script'**
  String get moreQiraatSub;

  /// No description provided for @qiraatCardSub.
  ///
  /// In en, this message translates to:
  /// **'Text reading in the riwayah of {riwayah} — choose the riwayah and font'**
  String qiraatCardSub(Object riwayah);

  /// No description provided for @qiraatRiwayah.
  ///
  /// In en, this message translates to:
  /// **'Riwayah'**
  String get qiraatRiwayah;

  /// No description provided for @qiraatFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get qiraatFont;

  /// No description provided for @qiraatRiwayahFont.
  ///
  /// In en, this message translates to:
  /// **'Riwayah & font'**
  String get qiraatRiwayahFont;

  /// No description provided for @qiraatLookSub.
  ///
  /// In en, this message translates to:
  /// **'Open the text Mushaf in the riwayah and font you choose'**
  String get qiraatLookSub;

  /// No description provided for @qiraatTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get qiraatTextSize;

  /// No description provided for @qiraatFontFixed.
  ///
  /// In en, this message translates to:
  /// **'Each riwayah is shown in the KFGQPC font made for it; the font can be chosen for Hafs.'**
  String get qiraatFontFixed;

  /// No description provided for @qiraatFontOfRiwayah.
  ///
  /// In en, this message translates to:
  /// **'The riwayah\'s own KFGQPC font'**
  String get qiraatFontOfRiwayah;

  /// No description provided for @qiraatCount.
  ///
  /// In en, this message translates to:
  /// **'Ayat: {count} — {counting}'**
  String qiraatCount(Object count, Object counting);

  /// No description provided for @qiraatSourceNote.
  ///
  /// In en, this message translates to:
  /// **'The riwayat texts and fonts are from the King Fahd Glorious Quran Printing Complex (fonts.qurancomplex.gov.sa), unmodified; each riwayah keeps its own ayah numbering. Scheherazade New is by SIL (OFL licence).'**
  String get qiraatSourceNote;

  /// No description provided for @qiraatOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the Mushaf by riwayah'**
  String get qiraatOpen;

  /// No description provided for @qiraatOpenSub.
  ///
  /// In en, this message translates to:
  /// **'Text reading surah by surah; the page-image Mushaf stays as it is'**
  String get qiraatOpenSub;

  /// No description provided for @qiraatLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the text'**
  String get qiraatLoadFailed;

  /// No description provided for @qiraatHafsNote.
  ///
  /// In en, this message translates to:
  /// **'The tafsir and translation here follow Hafs numbering: ayah {ayah} in the riwayah of {riwayah} is ayah {hafs} in Hafs, and the text above is Hafs.'**
  String qiraatHafsNote(Object riwayah, Object ayah, Object hafs);

  /// No description provided for @qiraatNoHafsMatch.
  ///
  /// In en, this message translates to:
  /// **'This ayah starts or ends differently in the riwayah of {riwayah} than in Hafs, so its tafsir and translation (numbered by Hafs) are not shown. Open the surah in the Hafs Mushaf to see them.'**
  String qiraatNoHafsMatch(Object riwayah);

  /// No description provided for @qiraatOpenHafsMushaf.
  ///
  /// In en, this message translates to:
  /// **'Open the surah in the Mushaf (Hafs)'**
  String get qiraatOpenHafsMushaf;

  /// No description provided for @riwayahHafs.
  ///
  /// In en, this message translates to:
  /// **'Hafs from \'Asim'**
  String get riwayahHafs;

  /// No description provided for @riwayahShouba.
  ///
  /// In en, this message translates to:
  /// **'Shu\'bah from \'Asim'**
  String get riwayahShouba;

  /// No description provided for @riwayahWarsh.
  ///
  /// In en, this message translates to:
  /// **'Warsh from Nafi\''**
  String get riwayahWarsh;

  /// No description provided for @riwayahQaloon.
  ///
  /// In en, this message translates to:
  /// **'Qalun from Nafi\''**
  String get riwayahQaloon;

  /// No description provided for @riwayahDoori.
  ///
  /// In en, this message translates to:
  /// **'al-Duri from Abu \'Amr'**
  String get riwayahDoori;

  /// No description provided for @riwayahSoosi.
  ///
  /// In en, this message translates to:
  /// **'al-Susi from Abu \'Amr'**
  String get riwayahSoosi;

  /// No description provided for @riwayahBazzi.
  ///
  /// In en, this message translates to:
  /// **'al-Bazzi from Ibn Kathir'**
  String get riwayahBazzi;

  /// No description provided for @riwayahQumbul.
  ///
  /// In en, this message translates to:
  /// **'Qunbul from Ibn Kathir'**
  String get riwayahQumbul;

  /// No description provided for @countKufi.
  ///
  /// In en, this message translates to:
  /// **'Kufan count'**
  String get countKufi;

  /// No description provided for @countMadaniLast.
  ///
  /// In en, this message translates to:
  /// **'later Madinan count'**
  String get countMadaniLast;

  /// No description provided for @countMakki.
  ///
  /// In en, this message translates to:
  /// **'Makkan count'**
  String get countMakki;

  /// No description provided for @countKfgqpc.
  ///
  /// In en, this message translates to:
  /// **'numbering of the KFGQPC Mushaf of this riwayah'**
  String get countKfgqpc;

  /// No description provided for @fontKfgqpc.
  ///
  /// In en, this message translates to:
  /// **'KFGQPC Uthmanic Hafs'**
  String get fontKfgqpc;

  /// No description provided for @fontAmiri.
  ///
  /// In en, this message translates to:
  /// **'Amiri Quran'**
  String get fontAmiri;

  /// No description provided for @fontScheherazade.
  ///
  /// In en, this message translates to:
  /// **'Scheherazade New'**
  String get fontScheherazade;

  /// No description provided for @wnQiraatTitle.
  ///
  /// In en, this message translates to:
  /// **'Riwayat & fonts'**
  String get wnQiraatTitle;

  /// No description provided for @wnQiraatBody.
  ///
  /// In en, this message translates to:
  /// **'Read the Mushaf in Hafs, Warsh, Qalun and more, in the King Fahd Complex script or another font — from More.'**
  String get wnQiraatBody;

  /// No description provided for @wnTourFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Full tour'**
  String get wnTourFullTitle;

  /// No description provided for @wnTourFullBody.
  ///
  /// In en, this message translates to:
  /// **'The welcome tour now introduces every feature; tap any one to open it — from Settings.'**
  String get wnTourFullBody;

  /// No description provided for @mosquesOnGoogle.
  ///
  /// In en, this message translates to:
  /// **'Nearby mosques in Google Maps'**
  String get mosquesOnGoogle;

  /// No description provided for @mosquesGoogleQuery.
  ///
  /// In en, this message translates to:
  /// **'mosque'**
  String get mosquesGoogleQuery;

  /// No description provided for @locServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location (GPS) is off on this phone, so your position is unknown.'**
  String get locServiceOff;

  /// No description provided for @locDenied.
  ///
  /// In en, this message translates to:
  /// **'The app isn\'t allowed to know your location.'**
  String get locDenied;

  /// No description provided for @locFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find your location right now. Try near a window or outdoors.'**
  String get locFailed;

  /// No description provided for @locSearching.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get locSearching;

  /// No description provided for @locTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get locTurnOn;

  /// No description provided for @locOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get locOpenSettings;

  /// No description provided for @locRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get locRetry;

  /// No description provided for @mosquesLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading nearby mosques…'**
  String get mosquesLoading;

  /// No description provided for @mosquesNearCount.
  ///
  /// In en, this message translates to:
  /// **'Mosques around you (3 km): {n} — tap one for directions'**
  String mosquesNearCount(Object n);

  /// No description provided for @mosquesShown.
  ///
  /// In en, this message translates to:
  /// **'Mosques on the map: {n}'**
  String mosquesShown(Object n);

  /// No description provided for @mosqueDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions in Google Maps'**
  String get mosqueDirections;

  /// No description provided for @tajweedMushaf.
  ///
  /// In en, this message translates to:
  /// **'Colour-coded tajweed Mushaf'**
  String get tajweedMushaf;

  /// No description provided for @tajweedMushafSub.
  ///
  /// In en, this message translates to:
  /// **'The Madinah Mushaf pages with the tajweed rules in colour'**
  String get tajweedMushafSub;

  /// No description provided for @tajweedMushafOn.
  ///
  /// In en, this message translates to:
  /// **'On — tap for the colour key'**
  String get tajweedMushafOn;

  /// No description provided for @tajweedMushafOff.
  ///
  /// In en, this message translates to:
  /// **'Tajweed rules in colour on the Mushaf pages — tap for the colour key'**
  String get tajweedMushafOff;

  /// No description provided for @tajweedLegendTitle.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colour key'**
  String get tajweedLegendTitle;

  /// No description provided for @tajweedMushafSource.
  ///
  /// In en, this message translates to:
  /// **'Colours of the «Tajweed Mushaf» by Dar Al-Maarifa (Damascus, Dr. Eng. Subhi Taha), in the King Fahd Quran Printing Complex fonts (QPC V4) as published by Quran.com, with the permission of the Complex and Dar Al-Maarifa.'**
  String get tajweedMushafSource;

  /// No description provided for @sourceLink.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get sourceLink;

  /// No description provided for @tajweedPagesForReading.
  ///
  /// In en, this message translates to:
  /// **'Colour-coded tajweed Mushaf pages'**
  String get tajweedPagesForReading;

  /// No description provided for @downloadWholeTajweedMushaf.
  ///
  /// In en, this message translates to:
  /// **'Download the whole tajweed Mushaf (about 85 MB)'**
  String get downloadWholeTajweedMushaf;

  /// No description provided for @wnTajweedMushafTitle.
  ///
  /// In en, this message translates to:
  /// **'Colour-coded tajweed Mushaf'**
  String get wnTajweedMushafTitle;

  /// No description provided for @wnTajweedMushafBody.
  ///
  /// In en, this message translates to:
  /// **'The Mushaf pages with the tajweed rules in colour, with a colour key — from the «Quran» tab.'**
  String get wnTajweedMushafBody;

  /// No description provided for @sahabaTitle.
  ///
  /// In en, this message translates to:
  /// **'Lives of the Companions'**
  String get sahabaTitle;

  /// No description provided for @moreSahabaSub.
  ///
  /// In en, this message translates to:
  /// **'Biographies of the Companions from «Siyar A\'lam al-Nubala»'**
  String get moreSahabaSub;

  /// No description provided for @sahabaHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'The Companions (may Allah be pleased with them)'**
  String get sahabaHeroTitle;

  /// No description provided for @sahabaHeroSub.
  ///
  /// In en, this message translates to:
  /// **'{n} biographies from al-Dhahabi\'s «Siyar A\'lam al-Nubala»: the opening of each, as written, and a link to the full entry.'**
  String sahabaHeroSub(Object n);

  /// No description provided for @sahabaSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get sahabaSearch;

  /// No description provided for @sahabaSenior.
  ///
  /// In en, this message translates to:
  /// **'Companions'**
  String get sahabaSenior;

  /// No description provided for @sahabaYoung.
  ///
  /// In en, this message translates to:
  /// **'Younger Companions'**
  String get sahabaYoung;

  /// No description provided for @sahabaCount.
  ///
  /// In en, this message translates to:
  /// **'{n} companions'**
  String sahabaCount(Object n);

  /// No description provided for @sahabaReadFull.
  ///
  /// In en, this message translates to:
  /// **'Read the full biography'**
  String get sahabaReadFull;

  /// No description provided for @anbiyaNasabTitle.
  ///
  /// In en, this message translates to:
  /// **'Lineages of the Prophets'**
  String get anbiyaNasabTitle;

  /// No description provided for @moreAnbiyaNasabSub.
  ///
  /// In en, this message translates to:
  /// **'The prophets\' family tree from Adam'**
  String get moreAnbiyaNasabSub;

  /// No description provided for @anbiyaNasabHero.
  ///
  /// In en, this message translates to:
  /// **'Lineages of the Prophets (peace be upon them)'**
  String get anbiyaNasabHero;

  /// No description provided for @anbiyaNasabHeroSub.
  ///
  /// In en, this message translates to:
  /// **'A tree from Adam (peace be upon him), with each prophet\'s lineage quoted from Ibn Kathir\'s «al-Bidaya wa al-Nihaya» and the verses that state the kinship. Tap a prophet.'**
  String get anbiyaNasabHeroSub;

  /// No description provided for @anbiyaUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Lineage not given as part of the tree'**
  String get anbiyaUnlinked;

  /// No description provided for @anbiyaNasabNote.
  ///
  /// In en, this message translates to:
  /// **'Above Ibrahim (peace be upon him), and for many prophets of the Children of Israel, Ibn Kathir reports the lineages from the People of the Book and the genealogists, hence «it is said»; what is established is what the Quran and authentic Sunnah state.'**
  String get anbiyaNasabNote;

  /// No description provided for @anbiyaStory.
  ///
  /// In en, this message translates to:
  /// **'His story'**
  String get anbiyaStory;

  /// No description provided for @tourProphetsCompanionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Prophets & Companions'**
  String get tourProphetsCompanionsTitle;

  /// No description provided for @tourProphetsCompanionsBody.
  ///
  /// In en, this message translates to:
  /// **'The prophets\' stories and lineages, and the lives of the Companions from «Siyar A\'lam al-Nubala».'**
  String get tourProphetsCompanionsBody;

  /// No description provided for @wnSahabaTitle.
  ///
  /// In en, this message translates to:
  /// **'Lives of the Companions'**
  String get wnSahabaTitle;

  /// No description provided for @wnSahabaBody.
  ///
  /// In en, this message translates to:
  /// **'311 Companions from al-Dhahabi\'s «Siyar A\'lam al-Nubala» — from More.'**
  String get wnSahabaBody;

  /// No description provided for @wnAnbiyaNasabTitle.
  ///
  /// In en, this message translates to:
  /// **'Lineages of the Prophets'**
  String get wnAnbiyaNasabTitle;

  /// No description provided for @wnAnbiyaNasabBody.
  ///
  /// In en, this message translates to:
  /// **'The prophets\' family tree from Adam, quoted from «al-Bidaya wa al-Nihaya» — from More.'**
  String get wnAnbiyaNasabBody;

  /// No description provided for @afterPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'After-prayer adhkar'**
  String get afterPrayerTitle;

  /// No description provided for @afterPrayerSub.
  ///
  /// In en, this message translates to:
  /// **'The adhkar after the salam of each prayer, from Hisn al-Muslim'**
  String get afterPrayerSub;

  /// No description provided for @afterPrayerProgress.
  ///
  /// In en, this message translates to:
  /// **'After {prayer} — {done} of {total} done'**
  String afterPrayerProgress(Object done, Object prayer, Object total);

  /// No description provided for @afterPrayerDone.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept — you completed the adhkar after {prayer}'**
  String afterPrayerDone(Object prayer);

  /// No description provided for @wnAfterPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'After-prayer adhkar'**
  String get wnAfterPrayerTitle;

  /// No description provided for @wnAfterPrayerBody.
  ///
  /// In en, this message translates to:
  /// **'The adhkar after the salam of each prayer, from «Hisn al-Muslim», with counters — from the «Adhkar» tab.'**
  String get wnAfterPrayerBody;

  /// No description provided for @adhanFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen at adhan time'**
  String get adhanFullScreen;

  /// No description provided for @adhanFullScreenSub.
  ///
  /// In en, this message translates to:
  /// **'Shows over the lock screen when the phone is locked, with Stop and «I prayed»; while you use the phone it stays a small banner'**
  String get adhanFullScreenSub;

  /// No description provided for @adhanFullScreenNeeded.
  ///
  /// In en, this message translates to:
  /// **'Needs «Full-screen notifications» allowed in the phone settings'**
  String get adhanFullScreenNeeded;

  /// No description provided for @adhanAnimated.
  ///
  /// In en, this message translates to:
  /// **'Animated adhan screen'**
  String get adhanAnimated;

  /// No description provided for @adhanAnimatedSub.
  ///
  /// In en, this message translates to:
  /// **'Scenes of the Haram in Makkah, the Prophet\'s Mosque and mosques outside and inside, with the words of the adhan in gold as the muezzin calls'**
  String get adhanAnimatedSub;

  /// No description provided for @adhanPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview the adhan screen'**
  String get adhanPreview;

  /// No description provided for @adhanPreviewSub.
  ///
  /// In en, this message translates to:
  /// **'Watch the animated screen now with the muezzin you chose'**
  String get adhanPreviewSub;

  /// No description provided for @adhanSceneClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get adhanSceneClose;

  /// No description provided for @adhanPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos of the Two Holy Mosques: photographers and licences'**
  String get adhanPhotos;

  /// No description provided for @adhanPhotosSub.
  ///
  /// In en, this message translates to:
  /// **'Real photos from Wikimedia Commons under free licences; tap one to open its page'**
  String get adhanPhotosSub;

  /// No description provided for @duaAfterAdhan.
  ///
  /// In en, this message translates to:
  /// **'The dua after the adhan'**
  String get duaAfterAdhan;

  /// No description provided for @duaAfterAdhanSrc.
  ///
  /// In en, this message translates to:
  /// **'Hisn al-Muslim ({n})'**
  String duaAfterAdhanSrc(Object n);

  /// No description provided for @iPrayed.
  ///
  /// In en, this message translates to:
  /// **'I prayed'**
  String get iPrayed;

  /// No description provided for @fastingTimes.
  ///
  /// In en, this message translates to:
  /// **'Fasting times'**
  String get fastingTimes;

  /// No description provided for @fastManualReason.
  ///
  /// In en, this message translates to:
  /// **'Voluntary fast'**
  String get fastManualReason;

  /// No description provided for @fastMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday fast'**
  String get fastMonday;

  /// No description provided for @fastThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday fast'**
  String get fastThursday;

  /// No description provided for @fastNotToday.
  ///
  /// In en, this message translates to:
  /// **'Today is not one of the usual fasting days'**
  String get fastNotToday;

  /// No description provided for @fastIamFasting.
  ///
  /// In en, this message translates to:
  /// **'I\'m fasting today'**
  String get fastIamFasting;

  /// No description provided for @fastNotFasting.
  ///
  /// In en, this message translates to:
  /// **'Not fasting today'**
  String get fastNotFasting;

  /// No description provided for @fastSuhoorUntil.
  ///
  /// In en, this message translates to:
  /// **'Suhoor until (Fajr adhan)'**
  String get fastSuhoorUntil;

  /// No description provided for @fastIftarAt.
  ///
  /// In en, this message translates to:
  /// **'Iftar (Maghrib adhan)'**
  String get fastIftarAt;

  /// No description provided for @fastLength.
  ///
  /// In en, this message translates to:
  /// **'Length of the fast'**
  String get fastLength;

  /// No description provided for @hoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{h} h {m} min'**
  String hoursMinutes(Object h, Object m);

  /// No description provided for @fastUntilFajr.
  ///
  /// In en, this message translates to:
  /// **'Until the Fajr adhan (end of suhoor)'**
  String get fastUntilFajr;

  /// No description provided for @fastUntilIftar.
  ///
  /// In en, this message translates to:
  /// **'Until iftar'**
  String get fastUntilIftar;

  /// No description provided for @fastAccepted.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept your fast'**
  String get fastAccepted;

  /// No description provided for @duaIftarTitle.
  ///
  /// In en, this message translates to:
  /// **'The iftar dua'**
  String get duaIftarTitle;

  /// No description provided for @hisnRef.
  ///
  /// In en, this message translates to:
  /// **'Hisn al-Muslim ({n})'**
  String hisnRef(Object n);

  /// No description provided for @suhoorReminder.
  ///
  /// In en, this message translates to:
  /// **'Suhoor reminder {m} before Fajr'**
  String suhoorReminder(Object m);

  /// No description provided for @iftarReminder.
  ///
  /// In en, this message translates to:
  /// **'Iftar reminder with the iftar dua'**
  String get iftarReminder;

  /// No description provided for @suhoorNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'🌙 {m} to the Fajr adhan — time for suhoor'**
  String suhoorNotifTitle(Object m);

  /// No description provided for @suhoorNotifBody.
  ///
  /// In en, this message translates to:
  /// **'{reason} • Fajr {time}'**
  String suhoorNotifBody(Object reason, Object time);

  /// No description provided for @iftarNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'🌅 It\'s time for iftar — may Allah accept your fast'**
  String get iftarNotifTitle;

  /// No description provided for @dhikrRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Dhikr reminders'**
  String get dhikrRemindersTitle;

  /// No description provided for @moreDhikrRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'Salawat on the Prophet ﷺ and adhkar through the day'**
  String get moreDhikrRemindersSub;

  /// No description provided for @dhikrRemindersSettings.
  ///
  /// In en, this message translates to:
  /// **'Reminders of the salawat on the Prophet ﷺ and adhkar during the day'**
  String get dhikrRemindersSettings;

  /// No description provided for @salawatTitle.
  ///
  /// In en, this message translates to:
  /// **'Salawat on the Prophet ﷺ'**
  String get salawatTitle;

  /// No description provided for @remindEvery.
  ///
  /// In en, this message translates to:
  /// **'Remind me every'**
  String get remindEvery;

  /// No description provided for @everyHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h'**
  String everyHours(Object n);

  /// No description provided for @salawatFriday.
  ///
  /// In en, this message translates to:
  /// **'On Friday: at least every 30 minutes'**
  String get salawatFriday;

  /// No description provided for @salawatFridaySub.
  ///
  /// In en, this message translates to:
  /// **'To send more salawat on the Prophet ﷺ on Friday'**
  String get salawatFridaySub;

  /// No description provided for @dhikrOthers.
  ///
  /// In en, this message translates to:
  /// **'Other adhkar from Hisn al-Muslim'**
  String get dhikrOthers;

  /// No description provided for @dhikrOthersSub.
  ///
  /// In en, this message translates to:
  /// **'They come in turn, with the text as in Hisn al-Muslim'**
  String get dhikrOthersSub;

  /// No description provided for @dhikrWindow.
  ///
  /// In en, this message translates to:
  /// **'Reminder hours'**
  String get dhikrWindow;

  /// No description provided for @dhikrFromTo.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}'**
  String dhikrFromTo(Object from, Object to);

  /// No description provided for @dhikrSkipPrayer.
  ///
  /// In en, this message translates to:
  /// **'No reminder within 15 minutes of a prayer'**
  String get dhikrSkipPrayer;

  /// No description provided for @dhikrSound.
  ///
  /// In en, this message translates to:
  /// **'Reminder sound'**
  String get dhikrSound;

  /// No description provided for @dhikrSoundVibrate.
  ///
  /// In en, this message translates to:
  /// **'Vibrate'**
  String get dhikrSoundVibrate;

  /// No description provided for @dhikrSoundSoft.
  ///
  /// In en, this message translates to:
  /// **'Soft sound'**
  String get dhikrSoundSoft;

  /// No description provided for @dhikrSoundSilent.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get dhikrSoundSilent;

  /// No description provided for @dhikrNext.
  ///
  /// In en, this message translates to:
  /// **'Next reminders'**
  String get dhikrNext;

  /// No description provided for @dhikrNone.
  ///
  /// In en, this message translates to:
  /// **'No reminder is on — choose how often for the salawat or pick a dhikr'**
  String get dhikrNone;

  /// No description provided for @salawatNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'💚 Send salawat on the Prophet ﷺ'**
  String get salawatNotifTitle;

  /// No description provided for @dhikrNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'📿 {name}'**
  String dhikrNotifTitle(Object name);

  /// No description provided for @dhikr254.
  ///
  /// In en, this message translates to:
  /// **'Subhan Allah wa bihamdih'**
  String get dhikr254;

  /// No description provided for @dhikr256.
  ///
  /// In en, this message translates to:
  /// **'Two words light on the tongue'**
  String get dhikr256;

  /// No description provided for @dhikr260.
  ///
  /// In en, this message translates to:
  /// **'La hawla wa la quwwata illa billah'**
  String get dhikr260;

  /// No description provided for @dhikr253.
  ///
  /// In en, this message translates to:
  /// **'Seeking forgiveness'**
  String get dhikr253;

  /// No description provided for @dhikr255.
  ///
  /// In en, this message translates to:
  /// **'Tahlil ten times'**
  String get dhikr255;

  /// No description provided for @dhikr257.
  ///
  /// In en, this message translates to:
  /// **'Subhan Allah wal-hamdu lillah'**
  String get dhikr257;

  /// No description provided for @fastingRemindersSettings.
  ///
  /// In en, this message translates to:
  /// **'Suhoor and iftar reminders'**
  String get fastingRemindersSettings;

  /// No description provided for @wnAdhanScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Full screen at adhan time'**
  String get wnAdhanScreenTitle;

  /// No description provided for @wnAdhanScreenBody.
  ///
  /// In en, this message translates to:
  /// **'Shows even when the phone is locked: the prayer, the dua after the adhan, and Stop / «I prayed». In Settings › Adhan.'**
  String get wnAdhanScreenBody;

  /// No description provided for @wnMyAdhkarTitle.
  ///
  /// In en, this message translates to:
  /// **'My own adhkar'**
  String get wnMyAdhkarTitle;

  /// No description provided for @wnMyAdhkarBody.
  ///
  /// In en, this message translates to:
  /// **'Choose which morning and evening adhkar you read, and add your own with their count and time. In the «Adhkar» tab › «My adhkar».'**
  String get wnMyAdhkarBody;

  /// No description provided for @wnBaqarahEveningTitle.
  ///
  /// In en, this message translates to:
  /// **'The last verses of al-Baqarah'**
  String get wnBaqarahEveningTitle;

  /// No description provided for @wnBaqarahEveningBody.
  ///
  /// In en, this message translates to:
  /// **'Verses 285–286 in the evening adhkar after Ayat al-Kursi, with their virtue from Sahih al-Bukhari and Muslim.'**
  String get wnBaqarahEveningBody;

  /// No description provided for @wnAnimatedAdhanTitle.
  ///
  /// In en, this message translates to:
  /// **'Animated adhan screen'**
  String get wnAnimatedAdhanTitle;

  /// No description provided for @wnAnimatedAdhanBody.
  ///
  /// In en, this message translates to:
  /// **'Real photos of the Kaaba, the Grand Mosque and the Prophet\'s Mosque, mosque scenes, and the words of the adhan in gold as the muezzin calls. Try it in Settings › Adhan › \"Preview the adhan screen\".'**
  String get wnAnimatedAdhanBody;

  /// No description provided for @wnFastingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting times'**
  String get wnFastingTitle;

  /// No description provided for @wnFastingBody.
  ///
  /// In en, this message translates to:
  /// **'On fasting days: end of suhoor, iftar, the length of the fast and a countdown, with suhoor and iftar reminders.'**
  String get wnFastingBody;

  /// No description provided for @wnDhikrRemindTitle.
  ///
  /// In en, this message translates to:
  /// **'Dhikr reminders'**
  String get wnDhikrRemindTitle;

  /// No description provided for @wnDhikrRemindBody.
  ///
  /// In en, this message translates to:
  /// **'A reminder to send salawat on the Prophet ﷺ as often as you choose, and adhkar from Hisn al-Muslim in turn. In More.'**
  String get wnDhikrRemindBody;

  /// No description provided for @autoLocation.
  ///
  /// In en, this message translates to:
  /// **'Update location automatically'**
  String get autoLocation;

  /// No description provided for @autoLocationSub.
  ///
  /// In en, this message translates to:
  /// **'When you open the app, if you\'ve moved 15 km or more your location and prayer times are updated (no background tracking)'**
  String get autoLocationSub;

  /// No description provided for @autoLocationMoved.
  ///
  /// In en, this message translates to:
  /// **'📍 Your location is now {place}; prayer times updated'**
  String autoLocationMoved(Object place);

  /// No description provided for @wnAutoLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic location'**
  String get wnAutoLocationTitle;

  /// No description provided for @wnAutoLocationBody.
  ///
  /// In en, this message translates to:
  /// **'When you travel, your location, prayer times and adhan follow you when you open the app — no background tracking. Turn it on in Settings › Location.'**
  String get wnAutoLocationBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
