# سبيل – رفيق المسلم

Flutter app in `mobile/`, WPF desktop in `src/` (Arabic, RTL).

## Rules

- **Every new content section must be registered with «سبيل»** so the assistant can answer from it:
  - mobile: one `LibrarySource` in `SabeelLibrary.sources` (`mobile/lib/data/sabeel_library.dart`);
  - desktop: one `LibrarySource` in `SabeelLibrary.Sources` (`src/Mawaqeety.Core/Content/SabeelLibrary.cs`) and one case in `SabeelViewModel.OpenEntry`.
  `mobile/test/sabeel_library_test.dart` and `tests/Mawaqeety.Tests/SabeelLibraryTests.cs` fail when a data asset/resource is not registered (or listed as non-content).
- **Religious content must be sourced**: quote it from a named source (Quran, the two Sahihs, a published fatwa or book with its reference/URL). Never write or generate religious text; «سبيل» only quotes app content.
- **New features go in «المزيد»** (`mobile/lib/ui/more_page.dart`), never straight onto the Home tab. The Home tab shows only what each user picks in Settings › «تخصيص الصفحة الرئيسية» (`mobile/lib/ui/home_layout.dart`): add a new page there as an optional shortcut (and a new Home card, if any, as a section that is off by default).
- **Every new feature/page also gets a help entry** in `mobile/assets/data/help.json` (title, where to find it, 2–5 how-to steps, Egyptian + فصحى keywords, the in-app `route`, and `covers`: `more:<tile title>`, `shortcut:<id>`, `section:<id>`, `settings:<header>`, `tab:<label>`). «سبيل» answers how-to questions from it («طريقة الاستخدام»), and the web guide is built from it (`python3 tools/build_guide.py`). `mobile/test/help_test.dart` fails when a More tile, Home shortcut/section, Settings group or tab has no entry, or a route is unknown (`isHelpRoute` in `mobile/lib/data/help.dart`). Usage text only — no religious rulings.
- **Every help entry is also introduced in the welcome tour**: add a `TourChip('<emoji>', '<help id>')` to the page of its group in `TourPage.slides` (`mobile/lib/ui/tour_page.dart`), and give the entry a chip name (`short`, `short_en`) in help.json. `mobile/test/tour_test.dart` fails when a help entry (so a More tile, shortcut, section, Settings group or tab) is on no tour page. Don't raise `Intro.tourVersion` for this (it re-shows the tour to everyone).
- **The mobile interface is bilingual (Arabic default, English in Settings › «اللغة / Language»)**: never hard-code an interface string in Dart. Add it to both `mobile/lib/l10n/app_ar.arb` and `app_en.arb` (same key; `mobile/test/l10n_test.dart` checks the key sets) and read it as `tr.<key>` (works outside widgets too). Numbers go through `Arabic.digits` (Latin digits in English). Religious content (Quran, tafsir, hadith, adhkar, fatwas, seerah…) stays Arabic: show it inside `ArabicContent` (right-to-left in English pages). Help entries also need `title_en`, `where_en`, `steps_en`, `keywords_en`.
- Store "what's new" texts (`mobile/distribution/whatsnew/`) must stay under 500 characters.
