"""Builds the published English translations shown (under the Arabic) when the interface language is English.

Nothing here is translated or written by hand: every English text is copied from a published translation, row by
row, and the build stops when a row does not line up with the app's Arabic data.

  * Sahih al-Bukhari (Muhammad Muhsin Khan) and Sahih Muslim (Abdul Hamid Siddiqui) — fawazahmed0/hadith-api
    editions eng-bukhari / eng-muslim (the same project and rows as the app's Arabic, ara-bukhari / ara-muslim,
    tools/build_hadith.py). The English row of an Arabic row is the one with the same source "hadithnumber"; the
    build re-selects the Arabic rows exactly as build_hadith.py does and checks each against the bundled Arabic
    (same text, same app hadith number — Muslim's Abdul-Baqi numbers come from the same "arabicnumber" or
    tools/muslim_numbers.json — and the same "arabicnumber"/"reference" in both editions).
    Output: mobile/assets/data/hadith_<id>_en.json.gz {"id","translator","source","n":[app number per row],
    "t":[English text per row]} — one entry per row of hadith_<id>.json.gz, in the same order (a Muslim number can
    repeat, so the row index is the key; "n" lets the app and tests check the alignment).
  * Hisn al-Muslim («Fortress of the Muslim») — the official hisnmuslim.com English API (book's chapter IDs 1–132
    and dhikr IDs 1–267), as dumped in github.com/wafaaelmaandy/Hisn-Muslim-Json husn_en.json. Each chapter's dhikr
    IDs must equal the app's dhikr numbers (tools/build_hisn.py), with the same repetition count and a matching
    Arabic text. Output: mobile/assets/data/hisn_en.json {"source","by","url","chapters":{"<n>":{"title","items":{"<dhikr>":
    text}}}}. «فضل الذكر» (chapter 0, not in the API) has no English.
  * An-Nawawi's Forty Hadith — fawazahmed0/hadith-api eng-nawawi (sunnah.com's English of the Forty), numbered 1–42
    as the app's arbaeen.json. Output: mobile/assets/data/arbaeen_en.json {"source","by","url","hadiths":{"<n>": text}}.
  * The Names of Allah — the English of Jami' at-Tirmidhi 3507 (the hadith that lists the 99 names the app shows,
    in the same order), fawazahmed0/hadith-api eng-tirmidhi (sunnah.com / Darussalam English). Output:
    mobile/lib/data/asma_en.dart, one (transliteration, meaning) per name of lib/data/asma.dart.

Edits (each listed): whitespace is collapsed; one typing slip in al-Bukhari (HADITH_FIX); hisnmuslim.com's «AA» (its ASCII spelling of ʿayn,
«rakAAah», «AAumar») is written «‘»; chapter titles start with a capital letter; and the fixes in HISN_FIX below.
Sources and checks are summarised in mobile/assets/data/TRANSLATIONS_EN.txt.

Usage: python3 tools/build_translations_en.py <dir with ara-/eng-bukhari, ara-/eng-muslim, eng-nawawi, eng-tirmidhi
       .json from hadith-api branch 1> <husn_en.json>
"""
import difflib, gzip, json, os, re, sys, unicodedata

HADITH_API = "https://cdn.jsdelivr.net/gh/fawazahmed0/hadith-api@1/editions/{}.json"
HISN_URL = "https://raw.githubusercontent.com/wafaaelmaandy/Hisn-Muslim-Json/master/husn_en.json"
SRC, HISN = sys.argv[1], sys.argv[2]
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
DATA = os.path.join(ROOT, "mobile/assets/data")


def ed(name):
    return json.load(open(os.path.join(SRC, name + ".json"), encoding="utf-8"))["hadiths"]


def tidy(s):
    return re.sub(r"\s+", " ", s).strip()


# ───────────────────────── the two Sahihs ─────────────────────────
MUSLIM_FIX = {int(k): v["n"] for k, v in json.load(open(os.path.join(ROOT, "tools/muslim_numbers.json"), encoding="utf-8")).items()}
TRANSLATOR = {"bukhari": "Muhammad Muhsin Khan", "muslim": "Abdul Hamid Siddiqui"}
# Typing slips in the source's English, each checked against the Arabic: (collection, number) → (old, new, why).
HADITH_FIX = {
    ("bukhari", 5723): ("Narrated Nazi':", "Narrated Nafi':", "the narrator is Nafi' (the Arabic has «قال نافع»)"),
}
for cid in ("bukhari", "muslim"):
    ara, eng = ed(f"ara-{cid}"), ed(f"eng-{cid}")
    em = {h["hadithnumber"]: h for h in eng}
    app = json.load(gzip.open(os.path.join(DATA, f"hadith_{cid}.json.gz"), "rt", encoding="utf-8"))["h"]
    rows = [h for h in sorted(ara, key=lambda x: x["hadithnumber"]) if h["text"].strip()]  # as build_hadith.py
    assert len(rows) == len(app), (cid, len(rows), len(app))
    nums, texts = [], []
    for h, a in zip(rows, app):
        assert h["text"].strip() == a[2], (cid, h["hadithnumber"])
        if cid == "muslim":
            num = int(float(h["arabicnumber"])) if h.get("arabicnumber") else MUSLIM_FIX[h["hadithnumber"]]
        else:
            num = int(float(h["hadithnumber"]))
        assert num == a[1], (cid, h["hadithnumber"], num, a[1])
        e = em[h["hadithnumber"]]
        assert e.get("arabicnumber") == h.get("arabicnumber") and e["reference"] == h["reference"], (cid, h["hadithnumber"])
        t = tidy(e["text"])
        assert t, (cid, h["hadithnumber"])
        if (cid, num) in HADITH_FIX:
            old, new, _why = HADITH_FIX[(cid, num)]
            assert t.count(old) == 1, (cid, num)
            t = t.replace(old, new)
        nums.append(num)
        texts.append(t)
    out = {"id": cid, "translator": TRANSLATOR[cid], "source": HADITH_API.format(f"eng-{cid}"), "n": nums, "t": texts}
    data = gzip.compress(json.dumps(out, ensure_ascii=False, separators=(",", ":")).encode(), 9, mtime=0)
    open(os.path.join(DATA, f"hadith_{cid}_en.json.gz"), "wb").write(data)
    print(cid, len(texts), "English rows,", len(data) // 1024, "KB")

# ───────────────────────── Hisn al-Muslim ─────────────────────────
# Fixes of the API's English, each checked against the book's Arabic: dhikr/chapter → (old, new, why).
HISN_FIX = {
    ("dhikr", 114): ("- (Get up and pray if you so desire.) ", "",
                     "the API repeats dhikr 115 («ويقوم يصلي إن أراد ذلك») at the end of 114; the app shows 115 on its own"),
    ("dhikr", 185): ("If you are not invited", "If you are invited", "the Arabic is «إذا دعي أحدكم فليجب»"),
    ("title", 86): ("vocation for", "Invocation for", "a letter is missing in the API's title"),
    ("title", 40): ("stricken by in your faith", "stricken by doubt in your faith", "the Arabic title is «من أصابه شك في الإيمان»"),
}
# Two duas have no "TRANSLATED_TEXT" in the API; their "LANGUAGE_ARABIC_TRANSLATED_TEXT" holds the translation
# (elsewhere that field is a transliteration, which the app does not show).
HISN_FROM_LATIN_FIELD = {133, 185}

DIAC = re.compile("[ً-ٰٟۖ-ۭـ]")


def plain_ar(s):
    s = DIAC.sub("", unicodedata.normalize("NFKC", s))
    s = re.sub("[أإآٱ]", "ا", s).replace("ى", "ي").replace("ة", "ه").replace("ؤ", "و").replace("ئ", "ي")
    return re.sub(r"\s+", " ", re.sub(r"[^ء-ي ]", " ", s)).strip()


def ayn(s):
    s = re.sub(r"(?<![A-Za-z])AA([a-z])", lambda m: "‘" + m.group(1).upper(), s)
    return s.replace("AA", "‘").replace("‘‘", "‘")


def fix(kind, n, s):
    f = HISN_FIX.get((kind, n))
    if f:
        assert s.count(f[0]) == 1, (kind, n)
        s = s.replace(f[0], f[1])
    return tidy(s)


hisn = json.load(open(os.path.join(DATA, "hisn.json"), encoding="utf-8"))["chapters"]
api = {c["ID"]: c for c in json.load(open(HISN, encoding="utf-8-sig"))["English"]}
assert sorted(api) == list(range(1, 133))
chapters, used = {}, set()
for c in hisn:
    n = c["n"]
    if n == 0:
        continue  # «فضل الذكر»: not in the API
    e = api[n]
    title = fix("title", n, e["TITLE"])
    title = title[0].upper() + title[1:]
    items = {}
    if "items" in c:  # chapter 27 (morning and evening) is shown in the «الأذكار» tab, not from hisn.json
        assert [it["n"] for it in c["items"]] == [t["ID"] for t in e["TEXT"]], n
        for it, t in zip(c["items"], e["TEXT"]):
            assert it["count"] == t["REPEAT"], (n, it["n"])
            ar = t.get("ARABIC_TEXT") or t.get("Text", "")
            r = difflib.SequenceMatcher(None, plain_ar(it["text"]), plain_ar(ar)).ratio()
            assert r >= 0.8 or it["n"] == 114, (n, it["n"], r)  # 114: the API's Arabic is the first clause only
            en = t.get("TRANSLATED_TEXT", "").strip()
            if it["n"] in HISN_FROM_LATIN_FIELD:
                assert not en
                en = t["LANGUAGE_ARABIC_TRANSLATED_TEXT"]
            assert en, (n, it["n"])
            items[str(it["n"])] = ayn(fix("dhikr", it["n"], en))
    chapters[str(n)] = {"title": ayn(title), "items": items}
    used |= {k for k in HISN_FIX if (k[0] == "title" and k[1] == n) or (k[0] == "dhikr" and str(k[1]) in items)}
assert used == set(HISN_FIX), set(HISN_FIX) - used
out = {"source": "Fortress of the Muslim (Hisn al-Muslim), Sa'id bin Ali bin Wahf al-Qahtani — English of hisnmuslim.com",
       "by": "hisnmuslim.com", "url": HISN_URL, "chapters": chapters}
with open(os.path.join(DATA, "hisn_en.json"), "w", encoding="utf-8") as f:
    json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
print("hisn", len(chapters), "chapters,", sum(len(c["items"]) for c in chapters.values()), "adhkar")

# ───────────────────────── an-Nawawi's Forty ─────────────────────────
arb = json.load(open(os.path.join(DATA, "arbaeen.json"), encoding="utf-8"))["hadiths"]
nw = {h["hadithnumber"]: h for h in ed("eng-nawawi")}
assert [h["n"] for h in arb] == list(range(1, 43)) and sorted(nw) == list(range(1, 43))
out = {"source": "An-Nawawi's Forty Hadith — English of sunnah.com (fawazahmed0/hadith-api eng-nawawi)",
       "by": "sunnah.com", "url": HADITH_API.format("eng-nawawi"), "hadiths": {str(n): tidy(nw[n]["text"]) for n in range(1, 43)}}
with open(os.path.join(DATA, "arbaeen_en.json"), "w", encoding="utf-8") as f:
    json.dump(out, f, ensure_ascii=False, separators=(",", ":"))
print("arbaeen", len(out["hadiths"]))

# ───────────────────────── Names of Allah (at-Tirmidhi 3507) ─────────────────────────
t3507 = next(h for h in ed("eng-tirmidhi") if h["hadithnumber"] == 3507)["text"]
body = t3507[t3507.index("He is Allah,"):].rstrip("”\". ")
names = []
for part in re.split(r"\),\s+", body):
    part = part.strip().removesuffix(")")
    i = part.rindex("(")  # the transliteration is the last bracket: «the Most Merciful (to the creation) (Ar-Raḥmān»
    meaning, latin = part[:i].strip(), part[i + 1:].strip()
    meaning = meaning.removeprefix("He is Allah,").strip()
    names.append((latin, meaning[0].upper() + meaning[1:]))
asma = re.findall(r"^\s*\('([^']+)', '", open(os.path.join(ROOT, "mobile/lib/data/asma.dart"), encoding="utf-8").read(), re.M)
assert len(names) == len(asma) == 99, (len(names), len(asma))
for (latin, meaning), ar in zip(names, asma):
    print(f"   {ar:>20}  {latin} — {meaning}")
q = lambda s: "'" + s.replace("\\", "\\\\").replace("'", "\\'") + "'"
with open(os.path.join(ROOT, "mobile/lib/data/asma_en.dart"), "w", encoding="utf-8") as f:
    f.write("// Generated by tools/build_translations_en.py — do not edit.\n\n")
    f.write("/// The English of the 99 names, one per name of [asmaAlHusna] (same order): transliteration and meaning,\n"
            "/// from the English of Jami' at-Tirmidhi 3507 (sunnah.com / Darussalam), the hadith that lists them.\n")
    f.write("const asmaEnglishSource = \"Jami' at-Tirmidhi 3507, English (sunnah.com)\";\n\n")
    f.write("const asmaEnglish = <(String, String)>[\n")
    for latin, meaning in names:
        f.write(f"  ({q(latin)}, {q(meaning)}),\n")
    f.write("];\n")
