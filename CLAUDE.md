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
- Store "what's new" texts (`mobile/distribution/whatsnew/`) must stay under 500 characters.
