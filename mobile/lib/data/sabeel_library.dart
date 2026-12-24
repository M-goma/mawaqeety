import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../data/adhkar.dart';
import '../data/arbaeen.dart';
import '../data/asbab.dart';
import '../data/asma.dart';
import '../data/asma_en.dart';
import '../data/atlas.dart';
import '../data/companions_islam.dart';
import '../data/sahaba.dart';
import '../data/tajweed.dart';
import '../ui/tajweed_card.dart';
import '../data/anbiya_nasab.dart';
import '../ui/sahaba_page.dart';
import '../ui/anbiya_nasab_page.dart';
import '../data/fiqh.dart';
import '../data/ghazawat.dart';
import '../data/help.dart';
import '../data/hisn.dart';
import '../data/hajj.dart';
import '../data/nasab.dart';
import '../data/occasions.dart';
import '../data/quiz.dart' show QuizRef;
import '../data/repository.dart';
import '../data/ruqyah.dart';
import '../data/sabeel.dart';
import '../data/scholars.dart';
import '../data/seerah.dart';
import '../l10n/l10n.dart';
import '../ui/adhkar_page.dart';
import '../ui/asbab_page.dart';
import '../ui/asma_page.dart';
import '../ui/tour_page.dart';
import '../ui/atlas_page.dart';
import '../ui/battery_guide_page.dart';
import '../ui/calendar_page.dart';
import '../ui/companions_islam_page.dart';
import '../ui/companions_page.dart';
import '../ui/downloads_page.dart';
import '../ui/ghazawat_page.dart';
import '../ui/hajj_page.dart';
import '../ui/hadith_page.dart';
import '../ui/hifz_page.dart';
import '../ui/hisn_page.dart';
import '../ui/khatma_page.dart';
import '../ui/qiraat_page.dart';
import '../ui/monthly_page.dart';
import '../ui/nasab_page.dart';
import '../ui/occasions_page.dart';
import '../ui/planner_page.dart';
import '../ui/prophets_page.dart';
import '../ui/qibla_page.dart';
import '../ui/quiz_page.dart';
import '../ui/quran_pages.dart';
import '../ui/radio_page.dart';
import '../ui/ramadan_page.dart';
import '../ui/ruqyah_page.dart';
import '../ui/scholars_page.dart';
import '../ui/seerah_page.dart';
import '../ui/stats_page.dart';
import '../ui/tasbeeh_page.dart';
import '../ui/zakat_page.dart';

/// «من محتوى التطبيق»: an index of everything the app holds (fiqh, seerah, battles, stories, duas…) so «سبيل»
/// answers from the app's own content and opens the exact item in its page.
///
/// TO ADD A NEW SECTION: add one [LibrarySource] to [SabeelLibrary.sources] (its section name, the assets it
/// reads and a function that turns its data into [LibraryEntry]s). test/sabeel_library_test.dart fails if an
/// asset under assets/data/ is in pubspec.yaml but no source lists it.
class LibraryEntry {
  /// Stable id for tests and de-duplication: «ghazawat:badr», «fiqh:12», «feature:zakat».
  final String id;

  /// The section's name as shown on the card's chip («فقه العبادات»).
  final String section;
  final String title, snippet;

  /// Where the text is quoted from (fiqh: «إسلام ويب — الفتوى رقم …»), shown under the snippet.
  final String? source;

  /// A page of the app (calculator, helper…) rather than a text.
  final bool feature;

  /// Opens the item in its page.
  final void Function(BuildContext context) open;

  /// A help entry («طريقة الاستخدام», from assets/data/help.json): where to find the page and how to use it.
  final String? where;
  final List<String> steps;
  bool get isHelp => id.startsWith('help:');

  /// English words of a help entry (title_en + keywords_en, and where_en + steps_en with a lower weight), so
  /// «سبيل» answers how-to questions typed in English ("how do I change the adhan voice").
  late final List<String> _enTitleWords = SabeelLibrary._enWords(_enTitle);
  late final List<String> _enTextWords = SabeelLibrary._enWords(_enText);
  final String _enTitle, _enText;

  late final List<String> _titleWords = _words(title + (_extra.isEmpty ? '' : ' $_extra'));
  late final List<String> _textWords = _words(_text);
  late final String _titleKey = Arabic.searchKey(title);
  final String _text, _extra;

  /// [text] is searched with a lower weight than [title]; [keywords] (other names of the item) count as title.
  LibraryEntry({
    required this.id,
    required this.section,
    required this.title,
    required this.open,
    String snippet = '',
    String text = '',
    String keywords = '',
    this.source,
    this.feature = false,
    this.where,
    this.steps = const [],
    String english = '',
    String englishText = '',
  })  : snippet = _short(snippet),
        _text = '$snippet $text',
        _extra = keywords,
        _enTitle = english,
        _enText = englishText;

  static String _short(String s) {
    final t = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.length <= 150) return t;
    final cut = t.lastIndexOf(' ', 150);
    return '${t.substring(0, cut < 80 ? 150 : cut)}…';
  }

  /// Distinct search keys of the words, without the prefixes و/ف/ب/ال.
  static List<String> _words(String s) => {
        for (final w in Arabic.normalize(s).split(RegExp(r'[^ء-يa-z0-9]+')))
          if (w.isNotEmpty) Arabic.searchKey(Sabeel.stem(w)),
      }.where((w) => w.isNotEmpty).toList();
}

/// One registered section: what it is called, the bundled assets it covers and how to build its entries.
class LibrarySource {
  final String id, section;

  /// Files under assets/data/ that this source indexes (checked by test/sabeel_library_test.dart).
  final List<String> assets;
  final Future<List<LibraryEntry>> Function(Repository repo) build;
  const LibrarySource(this.id, this.section, this.build, {this.assets = const []});
}

class LibraryResult {
  final List<LibraryEntry> entries;

  /// The best entry has every word of the query in its title (a direct answer, shown before the ayat).
  final bool strong;
  const LibraryResult(this.entries, {this.strong = false});
  static const empty = LibraryResult([]);
}

class SabeelLibrary {
  final List<LibraryEntry> entries;
  SabeelLibrary(this.entries);

  /// Results kept per query (the page shows the first [shown], then «المزيد»).
  static const maxResults = 30, shown = 6;

  // ───────────────────────── The registry: one line per section ─────────────────────────
  static final sources = <LibrarySource>[
    const LibrarySource('help', 'طريقة الاستخدام', _help, assets: [HelpData.asset]),
    const LibrarySource('fiqh', 'فقه العبادات', _fiqh, assets: ['assets/data/fiqh.json']),
    const LibrarySource('ghazawat', 'غزوات النبي ﷺ', _ghazawat, assets: ['assets/data/ghazawat.json']),
    const LibrarySource('seerah', 'السيرة النبوية', _seerah, assets: ['assets/data/seerah.json']),
    const LibrarySource('companions_islam', 'كيف أسلم الصحابة', _companionsIslam),
    const LibrarySource('companions', 'العشرة المبشرون بالجنة', _companions, assets: ['assets/data/companions.json']),
    const LibrarySource('nasab', 'النسب الشريف', _nasab),
    const LibrarySource('prophets', 'قصص الأنبياء', _prophets, assets: ['assets/data/prophets.json']),
    const LibrarySource('arbaeen', 'الأربعون النووية', _arbaeen, assets: ['assets/data/arbaeen.json', Arbaeen.englishAsset]),
    const LibrarySource('asbab', 'أسباب النزول', _asbab, assets: ['assets/data/asbab.json']),
    const LibrarySource('asma', 'أسماء الله الحسنى', _asma),
    const LibrarySource('occasions', 'المناسبات والصيام', _occasions),
    const LibrarySource('hisn', 'حصن المسلم', _hisn, assets: ['assets/data/hisn.json', HisnEnglish.asset]),
    const LibrarySource('adhkar', 'أذكار الصباح والمساء', _adhkar),
    const LibrarySource('atlas', 'أطلس قصص الأنبياء', _atlas),
    const LibrarySource('hajj', 'دليل الحج والعمرة', _hajj, assets: ['assets/data/hajj.json']),
    const LibrarySource('scholars', 'علماء ودعاة', _scholars, assets: [ScholarsData.asset]),
    const LibrarySource('ruqyah', 'الرقية الشرعية', _ruqyah, assets: [RuqyahData.asset]),
    // Added last, so the sections above keep their place when a search ties (e.g. «رقية»: the Ruqyah page first).
    const LibrarySource('tajweed', 'أحكام التجويد', _tajweed, assets: [Tajweed.asset]),
    const LibrarySource('sahaba', 'سير الصحابة', _sahaba, assets: [SahabaData.asset]),
    const LibrarySource('anbiya_nasab', 'أنساب الأنبياء', _anbiyaNasab, assets: [AnbiyaNasab.asset]),
    const LibrarySource('features', 'ميزات التطبيق', _features),
  ];

  /// The tafsirs and word meanings of the ayah sheet ([Tafsir.books], [WordMeanings.asset]). They are not indexed as
  /// entries: [Sabeel] searches التفسير الميسر itself and quotes the user's chosen tafsir with each ayah it answers,
  /// and the «tafsir» feature below points to them. `tafsir_test` checks this set against [Tafsir.books] (in both
  /// interface languages: المختصر in English is offered only in English).
  static const tafsirAssets = {
    'assets/data/tafsir_muyassar.json.gz', 'assets/data/tafsir_saadi.json.gz', 'assets/data/tafsir_mukhtasar.json.gz',
    'assets/data/gharib_muyassar.json.gz', 'assets/data/tafsir_mukhtasar_en.json.gz',
  };

  /// The English meanings of the Quran (Saheeh International, [QuranTranslation.asset]): shown under each ayah in
  /// the English interface and searched by [Sabeel] for English queries, like the Quran text itself.
  static const translationAssets = {'assets/data/quran_en_sahih.json.gz'};

  /// The tajweed colouring of the ayat ([Tajweed.asset]): its rules' explanations are indexed by the «tajweed»
  /// source above (so «ما هو الإخفاء» finds it); the colouring itself is shown in the ayah sheet.
  static const tajweedAssets = <String>{};

  /// Data assets that are not «content» to quote: the Quran text and tafsirs ([tafsirAssets], quoted by [Sabeel]
  /// with each ayah), the two Sahihs (searched by [Sabeel]), the quiz (made from the sections above) and app data.
  /// The Quran text of the riwayat («المصحف بالروايات», KFGQPC): Quran text like quran.json, read in its own page;
  /// «سبيل» quotes the Hafs text, which the tafsirs and translations are numbered by.
  static const qiraatAssets = {
    'assets/data/qiraat/hafs.json.gz', 'assets/data/qiraat/shouba.json.gz', 'assets/data/qiraat/warsh.json.gz',
    'assets/data/qiraat/qaloon.json.gz', 'assets/data/qiraat/doori.json.gz', 'assets/data/qiraat/soosi.json.gz',
    'assets/data/qiraat/bazzi.json.gz', 'assets/data/qiraat/qumbul.json.gz',
  };

  static const notContent = {
    ...tafsirAssets,
    ...qiraatAssets,
    ...translationAssets,
    ...tajweedAssets,
    'assets/data/quran.json', 'assets/data/mushaf.json', 'assets/data/mushaf_ayahs.json', 'assets/data/mushaf_tajweed_ayahs.json',
    'assets/data/hadith_bukhari.json.gz', 'assets/data/hadith_muslim.json.gz',
    // Their published English (English interface): searched by [Sabeel] with the Arabic, not indexed as entries.
    'assets/data/hadith_bukhari_en.json.gz', 'assets/data/hadith_muslim_en.json.gz',
    'assets/data/quiz.json', 'assets/data/cities.json', 'assets/data/reciters.json', 'assets/data/adhan_voices.json',
    // The adhan's words for the animated adhan screen (quoted from Sahih Muslim, already a source).
    'assets/data/adhan_words.json',
    // The photos of the animated adhan screen: authors and licences, not content.
    'assets/data/adhan_photos.json',
    'assets/data/story_audio.json', 'assets/data/QURAN_TEXT_LICENSE.txt', 'assets/data/TAFSIR_SOURCES.txt',
    'assets/data/TRANSLATIONS_EN.txt',
  };

  static Set<String> get coveredAssets => {for (final s in sources) ...s.assets};

  static Future<SabeelLibrary>? _loading;

  /// Drops the index (after a language switch: the help entries are built in the interface language).
  static void reset() => _loading = null;

  /// Builds the index once (lazily, on the first question) and shares it.
  static Future<SabeelLibrary> load(Repository repo) => _loading ??= _build(repo).catchError((Object e) {
        _loading = null;
        throw e;
      });

  static Future<SabeelLibrary> _build(Repository repo) async =>
      SabeelLibrary([for (final s in sources) ...await s.build(repo)]);

  /// Words that only shape the question («متى كانت…», «كم…») besides [Sabeel]'s own.
  static const _filler = {
    'كم', 'متي', 'اين', 'كان', 'كانت', 'يكون', 'تكون', 'اعرف', 'ابحث', 'اسال', 'عايزه', 'نبي', 'لي',
    // How-to phrasings («ازاي أغير…», «فين…», «عايز أعرف…»).
    'ازاي', 'ازاى', 'فين', 'وين', 'ممكن', 'يعني', 'اقدر', 'استطيع', 'عايز', 'محتاج',
  };

  /// Words that make a question a how-to («ازاي/كيف/فين/طريقة/مش شغال…»): help entries rank first.
  static const _howToWords = {
    'ازاي', 'ازاى', 'كيف', 'كيفيه', 'فين', 'اين', 'وين', 'طريقه', 'خطوات', 'مشكله', 'شغال', 'يعمل', 'يشتغل',
    'بيشتغل', 'مبيشتغلش', 'يشتغلش', 'اشغل', 'اغير', 'اضبط', 'افعل', 'اوقف', 'الغي', 'انزل', 'احمل', 'اضيف',
    'استخدم', 'استعمل', 'اخصص', 'اعدل', 'اخفي', 'اظهر', 'تفعيل', 'الغاء', 'تغيير', 'تخصيص', 'ضبط',
  };

  /// True for a how-to question about using the app («ازاي أخصص الرئيسية»، «الأذان مش شغال»).
  static bool isHowTo(String query) {
    final words = Arabic.normalize(query).replaceAll(RegExp(r'[؟?،,.:;!«»"()]'), ' ').split(RegExp(r'\s+'));
    return words.any(_howToWords.contains) || words.contains('مش') || (words.contains('لا') && words.contains('يعمل'));
  }

  /// True for a query in English letters only (an English how-to question): it searches the help's English fields.
  static bool isEnglish(String query) =>
      RegExp('[a-zA-Z]').hasMatch(query) && !RegExp('[\u0600-\u06FF]').hasMatch(query);

  static const _enStop = {
    'how', 'do', 'does', 'did', 'i', 'can', 'could', 'the', 'a', 'an', 'to', 'my', 'me', 'is', 'are', 'am', 'where',
    'what', 'which', 'in', 'on', 'of', 'for', 'it', 'its', 'and', 'or', 'with', 'from', 'this', 'that', 'there', 'please',
    'app', 'sabeel', 'want', 'wanna', 'need', 'should', 'would', 'will', 'you', 'your', 'not', 'don\'t', 'doesn\'t', 'isn\'t',
    'cant', 'can\'t', 'dont', 'doesnt', 'isnt', 'why', 'when', 'way', 'find', 'get', 'make', 'be', 'at', 'by', 'any', 'some',
  };

  /// Lower-case English words, minus a plural/-ing/-ed ending («voices» → «voice», «working» → «work»).
  static String _enStem(String w) {
    if (w.endsWith("'s")) w = w.substring(0, w.length - 2);
    if (w.length > 5 && w.endsWith('ing')) return w.substring(0, w.length - 3);
    if (w.length > 4 && w.endsWith('ed')) return w.substring(0, w.length - 2);
    if (w.length > 4 && w.endsWith('es') && !w.endsWith('ses')) return w.substring(0, w.length - 1);
    if (w.length > 3 && w.endsWith('s') && !w.endsWith('ss')) return w.substring(0, w.length - 1);
    return w;
  }

  static List<String> _enWords(String s) => {
        for (final w in s.toLowerCase().split(RegExp(r"[^a-z0-9']+")))
          if (w.isNotEmpty && w != "'") _enStem(w.replaceAll(RegExp(r"^'+|'+$"), '')),
      }.where((w) => w.isNotEmpty).toList();

  /// The words of an English [query] that count (stemmed, without how/the/do…): «hadith about intentions» → [intention].
  static List<String> englishKeywords(String query) =>
      {for (final w in _enWords(query)) if (!_enStop.contains(w) && !_enContentStop.contains(w)) w}.toList();

  /// Words that name what is asked for rather than what it says («hadith about patience»).
  static const _enContentStop = {'hadith', 'hadeeth', 'about', 'say', 'said', 'prophet', 'narration', 'sahih', 'dua', 'supplication'};

  /// Help entries for an English how-to [query], best first (a word in the title or keywords counts more than in
  /// the steps; every word must be found, or all but one for three words or more).
  LibraryResult searchEnglish(String query) {
    final kw = [for (final w in _enWords(query)) if (!_enStop.contains(w)) w].toSet().toList();
    if (kw.isEmpty) return LibraryResult.empty;
    bool has(List<String> words, String k) => k.length <= 2 ? words.contains(k) : words.any((w) => w.startsWith(k));
    final hits = <(int, int, LibraryEntry)>[];
    for (var i = 0; i < entries.length; i++) {
      final e = entries[i];
      if (e._enTitle.isEmpty) continue;
      var score = 0, found = 0;
      for (final k in kw) {
        if (has(e._enTitleWords, k)) {
          score += e._enTitleWords.contains(k) ? 4 : 3;
          found++;
        } else if (has(e._enTextWords, k)) {
          score += 1;
          found++;
        }
      }
      final need = kw.length >= 3 ? kw.length - 1 : kw.length;
      if (found < need) continue;
      if (found < kw.length) score -= 2;
      if (kw.length > 1 && e._enTitle.toLowerCase().contains(kw.join(' '))) score += 4;
      hits.add((score, i, e));
    }
    hits.sort((a, b) => b.$1 != a.$1 ? b.$1.compareTo(a.$1) : a.$2.compareTo(b.$2));
    return LibraryResult([for (final h in hits.take(maxResults)) h.$3], strong: hits.isNotEmpty);
  }

  /// Entries for [query], best first: a word in the title counts more than in the text; every word must be
  /// found (or all but one for three words or more). [titleOnly] keeps only entries with every word in the title.
  LibraryResult search(String query, {bool titleOnly = false}) {
    final kw = [
      for (final w in Sabeel.keywordsOf(query))
        if (!_filler.contains(w)) Arabic.searchKey(Sabeel.stem(w)),
    ].where((w) => w.isNotEmpty).toSet().toList();
    if (kw.isEmpty) return LibraryResult.empty;
    final ruling = Sabeel.isRuling(query);
    final howTo = isHowTo(query);
    final phrase = kw.join(' ');
    final hits = <(int, int, int, LibraryEntry)>[]; // score, in title, order
    for (var i = 0; i < entries.length; i++) {
      final e = entries[i];
      var score = 0, found = 0, inTitle = 0;
      for (final k in kw) {
        if (_has(e._titleWords, k)) {
          score += e._titleWords.contains(k) ? 4 : 3;
          found++;
          inTitle++;
        } else if (_has(e._textWords, k)) {
          score += 1;
          found++;
        }
      }
      final need = kw.length >= 3 ? kw.length - 1 : kw.length;
      if (found < need || (titleOnly && inTitle < kw.length)) continue;
      if (found < kw.length) score -= 2;
      if (kw.length > 1 && e._titleKey.contains(phrase)) score += 4;
      if (ruling && e.id.startsWith('fiqh:')) score += 3;
      // How-to questions: the steps first; otherwise the page or text itself before its help.
      if (e.isHelp) score += howTo ? 8 : -2;
      hits.add((score, inTitle, i, e));
    }
    hits.sort((a, b) => b.$1 != a.$1 ? b.$1.compareTo(a.$1) : a.$3.compareTo(b.$3));
    return LibraryResult([for (final h in hits.take(maxResults)) h.$4],
        strong: hits.isNotEmpty && hits.first.$2 == kw.length);
  }

  /// A word that starts with [k] (words of two letters must be whole).
  static bool _has(List<String> words, String k) =>
      k.length <= 2 ? words.contains(k) : words.any((w) => w.startsWith(k));
}

// ───────────────────────── Sources ─────────────────────────

void _push(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

/// How to use each page (assets/data/help.json): «ازاي أغير صوت الأذان» shows the steps and opens the page.
Future<List<LibraryEntry>> _help(Repository repo) async => [
      for (final h in (await HelpData.load()).entries)
        LibraryEntry(
          id: 'help:${h.id}',
          section: tr.howToSection,
          title: h.titleL,
          snippet: h.whereL,
          // Arabic words always match (also in English); the English fields answer English questions.
          text: '${h.where} ${h.steps.join(' ')}',
          keywords: '${h.title} ${h.keywords.join(' ')}',
          english: '${h.titleEn} ${h.keywordsEn.join(' ')}',
          englishText: '${h.whereEn} ${h.stepsEn.join(' ')}',
          feature: true,
          where: h.whereL,
          steps: h.stepsL,
          open: (c) => openHelpRoute(c, h.route),
        ),
    ];

Future<List<LibraryEntry>> _fiqh(Repository repo) async => [
      for (final i in (await FiqhData.load()).items)
        LibraryEntry(
          id: 'fiqh:${i.id}',
          section: 'فقه العبادات',
          title: i.question,
          snippet: i.answers.isEmpty ? '' : i.answers.first.text,
          text: '${i.topic} ${i.sub} ${i.answers.map((a) => a.text).join(' ')}',
          keywords: i.sub,
          source: i.answers.map((a) => '${a.source}: ${a.ref}').join(' • '),
          open: (c) => openQuizSource(c, QuizRef('fiqh', id: i.id)),
        ),
    ];

Future<List<LibraryEntry>> _seerah(Repository repo) async => [
      for (final e in (await SeerahData.load()).events)
        LibraryEntry(
          id: 'seerah:${e.id}',
          section: 'السيرة النبوية',
          title: e.title,
          snippet: '${e.when} (${e.hijriLabel}، ${e.ceLabel}): ${e.summary}',
          text: '${e.place?.name ?? ''} ${e.disputed ?? ''}',
          open: (c) => _push(c, SeerahPage(openEvent: e.id)),
        ),
    ];

Future<List<LibraryEntry>> _ghazawat(Repository repo) async => [
      for (final g in (await GhazawatData.load()).list)
        LibraryEntry(
          id: 'ghazawat:${g.id}',
          section: 'غزوات النبي ﷺ',
          title: g.name,
          snippet: '${g.date} — ${g.place}. ${g.summary}',
          text: '${g.muslims} ${g.enemy} ${g.result} ${g.sections.map((s) => '${s.heading} ${s.text}').join(' ')} ${g.lessons.join(' ')}',
          open: (c) => _push(c, GhazwaPage(g: g)),
        ),
    ];

Future<List<LibraryEntry>> _hajj(Repository repo) async {
  final d = await HajjData.load();
  return [
    for (final g in d.guides)
      for (final st in g.steps)
        LibraryEntry(
          id: 'hajj:${g.id}:${st.id}',
          section: 'دليل الحج والعمرة',
          title: '${g.name}: ${st.title}',
          snippet: '${st.dayLabel.isEmpty ? '' : '${st.dayLabel} — '}الحكم: ${st.ruling}. ${st.what.isEmpty ? '' : st.what.first}',
          text: '${st.place} ${st.rulingNote} ${st.what.join(' ')} ${st.mistakes.join(' ')} ${st.others} '
              '${st.duas.map((x) => x.text).join(' ')}',
          keywords: 'حج عمره مناسك ${st.title}',
          source: st.refs.isEmpty ? null : st.refs.first.source,
          open: (ctx) async {
            final checks = await HajjChecks.load();
            if (!ctx.mounted) return;
            _push(ctx, HajjStepPage(data: d, guide: g, start: g.steps.indexOf(st), checks: ValueNotifier(checks)));
          },
        ),
    LibraryEntry(
      id: 'hajj:mahzurat',
      section: 'دليل الحج والعمرة',
      title: 'محظورات الإحرام',
      snippet: d.mahzuratIntro,
      text: d.mahzurat.map((m) => '${m.name} ${m.items.join(' ')}').join(' '),
      keywords: 'محظورات الاحرام ممنوعات المحرم',
      open: (ctx) => _push(ctx, const HajjPage(initialTab: 2)),
    ),
    LibraryEntry(
      id: 'hajj:mawaqit',
      section: 'دليل الحج والعمرة',
      title: 'المواقيت المكانية للحج والعمرة',
      snippet: d.mawaqitIntro,
      text: d.mawaqit.map((m) => '${m.name} ${m.modern} ${m.forWhom} ${m.note}').join(' '),
      keywords: 'ميقات مواقيت الاحرام',
      open: (ctx) => _push(ctx, const HajjPage(initialTab: 2)),
    ),
  ];
}

Future<List<LibraryEntry>> _companionsIslam(Repository repo) async => [
      for (final c in CompanionsIslam.list)
        LibraryEntry(
          id: 'companions_islam:${c.id}',
          section: 'كيف أسلم الصحابة',
          title: 'إسلام ${c.name}',
          snippet: '${c.by}. ${c.story}',
          text: '${c.age ?? ''} ${c.hadith?.text ?? ''}',
          keywords: 'كيف اسلم ${c.name}',
          source: c.sources.isEmpty ? null : c.sources.first.label,
          open: (ctx) => _push(ctx, const CompanionsIslamPage()),
        ),
    ];

Future<List<LibraryEntry>> _companions(Repository repo) async {
  final d = await CompanionsData.load();
  return [
    for (final c in d.list)
      LibraryEntry(
        id: 'companions:${c.id}',
        section: 'العشرة المبشرون بالجنة',
        title: c.name,
        snippet: '${c.title}. ${c.bio}',
        text: c.situations.map((s) => '${s.$1} ${s.$2}').join(' '),
        open: (ctx) => _push(ctx, CompanionPage(c: c, note: d.note)),
      ),
  ];
}

/// The tajweed rules of the colour key, each with its definition quoted from «هداية القاري» (al-Marsafi).
Future<List<LibraryEntry>> _tajweed(Repository repo) async {
  final t = await Tajweed.load();
  return [
    for (final r in t.rules)
      LibraryEntry(
        id: 'tajweed:${r.id}',
        section: 'أحكام التجويد',
        title: r.ar,
        snippet: r.def,
        keywords: 'تجويد احكام التجويد حكم تعريف',
        source: t.book,
        open: (c) => showTajweedRule(c, t, r, null),
      ),
  ];
}

Future<List<LibraryEntry>> _sahaba(Repository repo) async {
  final d = await SahabaData.load();
  return [
    for (final e in d.list)
      LibraryEntry(
        id: 'sahaba:${e.id}',
        section: 'سير الصحابة',
        title: 'سيرة ${e.name}',
        snippet: e.bio.join(' '),
        text: e.head,
        keywords: 'صحابي صحابية سيرة ترجمة',
        source: '${d.source} — إسلام ويب',
        open: (c) => _push(c, SahabaPage(openId: e.id)),
      ),
  ];
}

Future<List<LibraryEntry>> _anbiyaNasab(Repository repo) async {
  final d = await AnbiyaNasab.load();
  return [
    for (final p in d.prophets)
      if (p.lineage != null || p.quran.isNotEmpty)
        LibraryEntry(
          id: 'anbiya_nasab:${p.id}',
          section: 'أنساب الأنبياء',
          title: 'نسب ${p.name}',
          snippet: p.lineage ?? '﴿${p.quran.first.text}﴾ [${p.quran.first.ref}]',
          text: p.quran.map((q) => q.text).join(' '),
          keywords: 'نسب النبي ابن ابو والد شجرة الانبياء',
          source: p.sourceLabel ?? 'القرآن الكريم',
          open: (c) => _push(c, AnbiyaNasabPage(openId: p.id)),
        ),
  ];
}

Future<List<LibraryEntry>> _nasab(Repository repo) async => [
      LibraryEntry(
        id: 'nasab:prophet',
        section: 'النسب الشريف',
        title: 'نسب النبي ﷺ',
        snippet: Nasab.intro,
        text: '${Nasab.agreed} ${Nasab.mother} ${Nasab.chain.map((a) => '${a.name} ${a.note ?? ''}').join(' ')}',
        keywords: 'النسب الشريف نسب الرسول ام النبي امه',
        source: Nasab.bukhariRef,
        open: (c) => _push(c, const NasabPage()),
      ),
      for (final n in Nasab.companions)
        LibraryEntry(
          id: 'nasab:${n.id}',
          section: 'النسب الشريف',
          title: 'نسب ${n.name}',
          snippet: '${n.lineage}. يلتقي مع النبي ﷺ عند ${n.meetName}. ${n.remark ?? ''}',
          source: n.source.label,
          open: (c) => _push(c, const NasabPage()),
        ),
    ];

Future<List<LibraryEntry>> _prophets(Repository repo) async => [
      for (final p in repo.prophets)
        LibraryEntry(
          id: 'prophets:${p.id}',
          section: 'قصص الأنبياء',
          title: 'قصة ${p.displayName}',
          snippet: p.summary,
          text: '${p.title} ${p.sections.map((s) => '${s.heading} ${s.body}').join(' ')} ${p.lessons.join(' ')}',
          keywords: 'نبي الله ${p.nameAr}',
          open: (c) => _push(c, ProphetPage(prophet: p)),
        ),
    ];

Future<List<LibraryEntry>> _arbaeen(Repository repo) async => [
      for (final h in (await Arbaeen.load()).hadiths)
        LibraryEntry(
          id: 'arbaeen:${h.number}',
          section: 'الأربعون النووية',
          title: 'الحديث ${Arabic.digits(h.number)}: ${h.title}',
          snippet: h.text,
          text: '${h.narrator} ${h.benefits.join(' ')}',
          source: h.takhrij,
          english: Arbaeen.englishOf(h.number) == null ? '' : 'Forty Hadith an-Nawawi ${h.number}',
          englishText: Arbaeen.englishOf(h.number) ?? '',
          open: (c) => openQuizSource(c, QuizRef('arbaeen', n: h.number)),
        ),
    ];

Future<List<LibraryEntry>> _asbab(Repository repo) async {
  final a = await Asbab.load();
  return [
    for (final s in a.all)
      LibraryEntry(
        id: 'asbab:${s.surah}:${s.from}:${s.collection}${s.number}',
        section: 'أسباب النزول',
        title: 'سبب نزول سورة ${repo.surahs[s.surah - 1].name}، ${s.ayahLabel}',
        snippet: s.excerpt,
        keywords: 'سبب نزول ${repo.surahs[s.surah - 1].name}',
        source: s.ref,
        open: (c) => _push(c, SurahAsbabPage(surah: repo.surahs[s.surah - 1], asbab: a.inSurah(s.surah))),
      ),
  ];
}

Future<List<LibraryEntry>> _asma(Repository repo) async => [
      for (final (i, (name, meaning, _)) in asmaAlHusna.indexed)
        LibraryEntry(
          id: 'asma:$name',
          section: 'أسماء الله الحسنى',
          title: 'اسم الله «$name»',
          snippet: meaning,
          keywords: 'معنى اسم الله $name',
          open: (c) => _push(c, const AsmaPage()),
          english: Lang.isEn ? '${_ascii(asmaEnglish[i].$1)} ${asmaEnglish[i].$2}' : '',
          englishText: Lang.isEn ? 'name of allah meaning' : '',
        ),
    ];

/// «Ar-Raḥmān» → «Ar-Rahman», «Al-`Azīz» → «Al-Aziz»: transliterations as people type them.
String _ascii(String s) {
  const from = 'āáâīíūúḥṣḍṭẓĀĪŪḤṢḌṬẒ', to = 'aaaiiuuhsdtzAIUHSDTZ';
  final b = StringBuffer();
  for (final c in s.split('')) {
    final i = from.indexOf(c);
    if (i >= 0) {
      b.write(to[i]);
    } else if (!'`’‘ʿʾ'.contains(c)) {
      b.write(c);
    }
  }
  return b.toString();
}

Future<List<LibraryEntry>> _occasions(Repository repo) async => [
      for (final o in occasions)
        LibraryEntry(
          id: 'occasions:${o.id}',
          section: 'المناسبات والصيام',
          title: o.name,
          snippet: o.note,
          keywords: o.isFast ? 'صيام صوم فضل' : '',
          source: o.ref.isEmpty ? null : o.ref,
          open: (c) => _push(c, const OccasionsPage()),
        ),
      LibraryEntry(
        id: 'occasions:monthu',
        section: 'المناسبات والصيام',
        title: 'صيام الاثنين والخميس',
        snippet: monThuNote,
        keywords: 'صوم يوم الاثنين الخميس',
        source: monThuRef,
        open: (c) => _push(c, const OccasionsPage()),
      ),
    ];

Future<List<LibraryEntry>> _hisn(Repository repo) async {
  await Hisn.load();
  void Function(BuildContext) open(HisnChapter c, [HisnDhikr? d]) =>
      (ctx) => _push(ctx, c.link == 'adhkar' ? const AdhkarPage() : HisnChapterPage(chapter: c, focus: d));
  return [
    for (final c in Hisn.chapters) ...[
      LibraryEntry(
        id: 'hisn:${c.number}',
        section: 'حصن المسلم',
        title: c.title,
        snippet: c.items.isEmpty ? 'أذكار الصباح والمساء في تبويب «الأذكار».' : c.items.first.text,
        keywords: 'دعاء ادعيه ذكر اذكار حصن المسلم',
        source: c.items.isEmpty ? Hisn.bookSource : c.items.first.source,
        open: open(c),
        english: c.titleEn ?? '',
        englishText: c.titleEn == null ? '' : 'dua duaa supplication invocation dhikr adhkar Hisn al-Muslim Fortress of the Muslim',
      ),
      for (final (i, d) in c.items.indexed)
        LibraryEntry(
          id: 'hisn:${c.number}:${d.number ?? i}',
          section: 'حصن المسلم',
          title: '${c.title}${c.items.length > 1 ? ' (${Arabic.digits(i + 1)})' : ''}',
          snippet: d.text,
          text: d.virtue,
          source: d.source,
          open: open(c, d),
          english: d.english == null ? '' : (c.titleEn ?? ''),
          englishText: d.english ?? '',
        ),
    ],
  ];
}

Future<List<LibraryEntry>> _adhkar(Repository repo) async => [
      for (final (i, d) in adhkar.indexed)
        if (d.quran.isEmpty && (d.morning ?? d.evening) != null)
          LibraryEntry(
            id: 'adhkar:$i',
            section: 'أذكار الصباح والمساء',
            title: (d.morning ?? d.evening)!.split(' ').take(7).join(' '),
            snippet: d.morning ?? d.evening!,
            text: '${d.evening ?? ''} ${d.virtue}',
            source: d.source,
            open: (c) => _push(c, const AdhkarPage()),
          ),
    ];

Future<List<LibraryEntry>> _atlas(Repository repo) async {
  String names(List<String> ids) =>
      [for (final id in ids) ...repo.prophets.where((p) => p.id == id).map((p) => p.nameAr)].join(' ');
  return [
    for (final p in atlasPlaces)
      LibraryEntry(
        id: 'atlas:${p.name}',
        section: 'أطلس قصص الأنبياء',
        title: p.name,
        snippet: p.note,
        text: names(p.prophets),
        keywords: 'مكان اين',
        source: '${p.source} (${p.certainty.label})',
        open: (c) => _push(c, const AtlasPage()),
      ),
  ];
}

/// علماء ودعاة (assets/data/scholars.json): «ذاكر نايك» or «الشعراوي» opens the scholar's page. Only the
/// biography (quoted from its named source) is indexed — no religious text.
Future<List<LibraryEntry>> _scholars(Repository repo) async => [
      for (final s in (await ScholarsData.load()).list)
        LibraryEntry(
          id: 'scholars:${s.id}',
          section: 'علماء ودعاة',
          title: s.name.ar,
          snippet: '${s.title.ar}. ${s.bio.ar}',
          keywords: '${s.keywords.join(' ')} علماء دعاه داعيه',
          source: s.bioSource.labelAr,
          english: '${s.name.en} ${[for (final k in s.keywords) if (SabeelLibrary.isEnglish(k)) k].join(' ')} scholar preacher',
          englishText: s.bio.en,
          open: (c) => _push(c, ScholarPage(scholar: s)),
        ),
    ];

/// الرقية الشرعية (assets/data/ruqyah.json): the page itself («رقية» / «ruqyah»), each list of ayat, each Prophetic dua
/// (quoted from the app's Sahihs or «حصن المسلم») and each etiquette note (quoted from its fatwa page).
Future<List<LibraryEntry>> _ruqyah(Repository repo) async {
  const section = 'الرقية الشرعية';
  final d = await RuqyahData.load();
  final r = await d.resolveAll();
  void Function(BuildContext) open(int tab) => (c) => _push(c, RuqyahPage(initialTab: tab));
  String excerpt(String t) => t.split(' ').take(6).join(' ');
  return [
    LibraryEntry(
      id: 'ruqyah:page',
      section: section,
      title: 'الرقية الشرعية',
      snippet: [for (final a in d.ayat) 'سورة ${repo.surahs[a.surah - 1].name}'].join('، '),
      keywords: 'رقيه الرقيه الشرعيه رقيه شرعيه العين الحسد السحر المس العلاج بالقران ايات الرقيه ادعيه الرقيه',
      source: [for (final s in d.sources.values) s.ar].join(' • '),
      english: 'Ruqyah ruqya ruqiyah healing verses evil eye envy magic',
      englishText: 'Prophetic duas for the sick, verses recited for healing',
      open: open(0),
    ),
    for (final a in d.ayat)
      LibraryEntry(
        id: 'ruqyah:ayat:${a.id}',
        section: section,
        title: 'من آيات الرقية: سورة ${repo.surahs[a.surah - 1].name} '
            '(${Arabic.digits(a.from)}${a.to > a.from ? '–${Arabic.digits(a.to)}' : ''})',
        snippet: repo.surahs[a.surah - 1].verses.sublist(a.from - 1, a.to).join(' '),
        keywords: 'رقيه',
        source: [for (final s in a.sources) s.ar].join(' • '),
        open: open(0),
      ),
    for (final (i, t) in r.duas.indexed)
      LibraryEntry(
        id: 'ruqyah:dua:$i',
        section: section,
        title: 'من أدعية الرقية: ${excerpt(t.text)}',
        snippet: t.text,
        keywords: 'رقيه دعاء المريض',
        source: t.source,
        open: open(1),
      ),
    for (final (i, t) in r.adab.indexed)
      LibraryEntry(
        id: 'ruqyah:adab:$i',
        section: section,
        title: 'من آداب الرقية: ${excerpt(t.text)}',
        snippet: t.text,
        keywords: 'رقيه حكم الرقيه شروط الرقيه',
        source: t.source,
        open: open(2),
      ),
  ];
}

/// The app's pages as entries, so «كيف أحفظ القرآن» suggests مساعد الحفظ and «حاسبة الزكاة» opens the calculator.
Future<List<LibraryEntry>> _features(Repository repo) async {
  LibraryEntry f(String id, String title, String snippet, String keywords, Widget Function() page, {String english = ''}) =>
      LibraryEntry(
        id: 'feature:$id',
        section: 'ميزات التطبيق',
        title: title,
        snippet: snippet,
        keywords: keywords,
        english: english,
        feature: true,
        open: (c) => _push(c, page()),
      );
  return [
    f('zakat', 'حاسبة الزكاة', 'احسب زكاة النقود والذهب والفضة وعروض التجارة، والنصاب (٨٥ جرامًا من الذهب أو ٥٩٥ من الفضة) بسعر الجرام الذي تدخله.',
        'زكاه المال نصاب الزكاه الذهب الفضه حساب الزكاه كم الزكاه', () => const ZakatPage()),
    f('ramadan', 'رمضان', 'متابعة الصيام والتراويح والتهجد في شهر رمضان.', 'رمضان صيام رمضان التراويح التهجد قيام الليل',
        () => const RamadanPage()),
    f('whitedays', 'الأيام البيض', 'صيام ١٣ و١٤ و١٥ من كل شهر هجري ومتابعته.', 'الايام البيض صيام ثلاثه ايام من كل شهر',
        () => const WhiteDaysPage()),
    f('occasions', 'المناسبات وصيام السنن', 'عرفة وعاشوراء والعيدان والاثنين والخميس بتواريخها.',
        'مناسبات اسلاميه صيام السنن صيام التطوع', () => const OccasionsPage()),
    f('hifz', 'مساعد الحفظ', 'كرّر المقطع بصوت القارئ، واختبر حفظك بإخفاء الكلمات، وراجِع في موعدك.',
        'حفظ القران احفظ تحفيظ مراجعه الحفظ تثبيت الحفظ', () => const HifzPage()),
    f('tafsir', 'التفسير ومعاني الكلمات',
        'اضغط مطولًا على أي آية في المصحف لترى تفسيرها: الميسر أو السعدي أو المختصر، ومعاني كلماتها من «الميسر في غريب القرآن»، أو اسأل سبيل عن آية.',
        'تفسير القران تفسير ايه معنى الايه التفسير الميسر تفسير السعدي المختصر في التفسير معاني الكلمات معنى كلمه غريب القران',
        () => const QuranIndexPage()),
    f('mushaf', 'المصحف', 'قراءة القرآن الكريم بالرسم العثماني والاستماع إلى التلاوة.', 'المصحف قراءه القران تلاوه سور القران',
        () => const QuranIndexPage()),
    f('qiraat', 'المصحف بالروايات والخطوط',
        'اقرأ القرآن نصًّا برواية حفص أو شعبة أو ورش أو قالون أو الدوري أو السوسي أو البزي أو قنبل، بخط مجمع الملك فهد الخاص بكل رواية، واختر خط رواية حفص.',
        'الروايات القراءات القراءات العشر رواية ورش قالون الدوري السوسي البزي قنبل شعبه خط المصحف تغيير الخط مصحف ورش',
        () => const QiraatReaderPage(),
        english: 'riwayat qiraat warsh qalun duri susi bazzi qunbul shubah quran font mushaf font'),
    f('khatma', 'ورد القرآن والختمة', 'خطة ختمة ووردك اليومي من القرآن.', 'ختمه ختم القران ورد يومي', () => const KhatmaPage()),
    f('quiz', 'مسابقات', 'أسئلة قصيرة من محتوى التطبيق بمصادرها.', 'مسابقه اسئله اختبر معلوماتك سؤال وجواب', () => const QuizPage()),
    f('calendar', 'التقويم', 'التقويم الميلادي مع التاريخ الهجري والأيام البيض.', 'التقويم الهجري التاريخ الهجري الميلادي', () => const CalendarPage()),
    f('monthly', 'مواقيت الشهر', 'جدول مواقيت الصلاة للشهر كاملًا.', 'مواقيت الصلاه جدول الشهر امساكيه', () => const MonthlyPage()),
    f('atlas', 'أطلس قصص الأنبياء', 'أماكن قصص الأنبياء والغزوات وأحداث السيرة على الخريطة.', 'خريطه اطلس اماكن الانبياء',
        () => const AtlasPage()),
    f('downloads', 'الاستماع دون إنترنت', 'نزّل المصحف كاملًا أو سورًا محددة بصوت القارئ لتستمع إليها دون إنترنت.', 'تنزيل تحميل بدون انترنت التلاوات',
        () => const DownloadsPage()),
    f('qibla', 'اتجاه القبلة والمساجد القريبة',
        'البوصلة والخريطة لمعرفة اتجاه القبلة، والمساجد القريبة تظهر على الخريطة وحدها بعد تحديد موقعك (اضغط مسجدًا للاتجاهات)، وزر «المساجد القريبة في خرائط جوجل».',
        'القبله اتجاه الكعبه بوصله المساجد القريبه اقرب مسجد مسجد قريب خرائط جوجل جوجل ماب', () => const QiblaPage(),
        english: 'qibla compass nearby mosques mosque near me google maps'),
    f('tajweed_mushaf', 'مصحف التجويد الملوّن ودليل الألوان',
        'فعّل «مصحف التجويد الملوّن» من تبويب «القرآن» لتظهر صفحات المصحف بألوان أحكام التجويد، واضغط البطاقة لدليل الألوان: المدود، الغنة والإخفاء، الإدغام وما لا يلفظ، التفخيم، القلقلة.',
        'مصحف التجويد المصحف الملون الوان التجويد دليل الالوان معنى الالوان مصحف ملون الاحمر الاخضر الازرق الرمادي', () => const QuranIndexPage(),
        english: 'tajweed mushaf colour coded color coded tajweed colors colour key legend'),
    f('tasbeeh', 'السبحة', 'سبحة إلكترونية ووردك اليومي من التسبيح.', 'سبحه تسبيح عداد', () => const TasbeehPage()),
    f('after_prayer', 'أذكار بعد الصلاة', 'الأذكار بعد السلام من كل صلاة من «حصن المسلم»، مع ما يخص الفجر والمغرب، وعدّاد لكل ذكر.',
        'اذكار بعد الصلاه اذكار الصلاه بعد السلام التسبيح بعد الصلاه اذكار بعد الفجر اذكار بعد المغرب',
        () => const AfterPrayerAdhkarPage(), english: 'after prayer adhkar dhikr after salah'),
    f('adhkar', 'الأذكار', 'أذكار الصباح والمساء من حصن المسلم.', 'اذكار الصباح المساء', () => const AdhkarPage()),
    f('hisn', 'حصن المسلم', 'أبواب حصن المسلم كاملة: الاستيقاظ والصلاة والنوم والسفر والطعام والكرب وغيرها، بتخريجها.',
        'ادعيه دعاء حصن المسلم ادعيه المناسبات', () => const HisnPage()),
    f('hadith', 'الأحاديث الصحيحة', 'تصفّح صحيح البخاري وصحيح مسلم وابحث فيهما.', 'صحيح البخاري صحيح مسلم احاديث بحث',
        () => const HadithPage()),
    f('radio', 'الإذاعة', 'إذاعة القرآن الكريم مباشرة.', 'اذاعه راديو القران', () => const RadioPage()),
    f('planner', 'مخطط اليوم', 'نظّم مهامك حول مواقيت الصلاة: يرتّبها المخطط تلقائيًا في أوقات فراغك حسب أولويتها، ويذكّرك بها، ويلخّص إنجازك.',
        'مخطط مهام مهامي تنظيم الوقت جدول اليوم تخطيط اليوم خطه يومي اولويات انجاز', () => const PlannerPage()),
    f('adhan_guide', 'الأذان لا يعمل؟ البطارية والأذونات',
        'فحص الإشعارات والمنبّهات وتحسين البطارية، وخطوات سامسونج وشاومي وأوبو وفيفو وهواوي وون بلس حتى يعمل الأذان والتطبيق مغلق. يُصلح أيضًا تذكيرات المخطط والتنبيه الصوتي.',
        'الاذان لا يعمل الاذان متاخر الاذان لا يشتغل الاذان توقف لا اسمع الاذان البطاريه توفير البطاريه تحسين البطاريه اذونات الاشعارات المنبه التشغيل التلقائي',
        () => const BatteryGuidePage()),
    f('adhan_test', 'تجربة الأذان بعد دقيقة',
        'زر «جرّب الأذان بعد دقيقة»: يعمل الأذان أو التنبيه الصوتي بإعداداتك بعد ستين ثانية كما في وقت الصلاة، لتتأكد أنه يعمل والتطبيق مغلق.',
        'تجربه الاذان اختبار الاذان جرب الاذان تشغيل الاذان الان', () => const BatteryGuidePage()),
    f('stats', 'إحصائياتي', 'صلواتك وأذكارك ووردك.', 'احصائيات متابعه', () => const StatsPage()),
    f('tour', 'جولة في التطبيق وما الجديد',
        'تعريف بكل ميزات التطبيق في صفحات قصيرة مجمّعة (المواقيت والأذان، والقرآن ونافذة الآية، والأذكار، والقبلة، والسيرة، والحديث، والمواسم، وسبيل، والمخطط، وتخصيص الرئيسية، والتنزيلات، واللغة والخصوصية)؛ اضغط أي ميزة لتفتحها. وما الجديد في آخر إصدار.',
        'جوله جوله في التطبيق تعريف بالتطبيق التعريف بالتطبيق ما الجديد الجديد اخر التحديثات مميزات التطبيق شرح سريع',
        () => const TourPage(),
        english: "app tour tour introduction what's new whats new new features"),
    f('prophets', 'قصص الأنبياء', 'قصص الأنبياء من القرآن والسنة الصحيحة.', 'قصص الانبياء', () => const ProphetsPage()),
  ];
}
