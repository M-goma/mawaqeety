"""Builds mobile/assets/data/tajweed.json.gz: the tajweed colouring of every ayah (the «أحكام التجويد» card of the
ayah sheet) and the explanation of each rule.

Annotations: cpfair/quran-tajweed (https://github.com/cpfair/quran-tajweed), commit 496f71c, file
output/tajweed.hafs.uthmani-pause-sajdah.json — Creative Commons Attribution 4.0 International (CC BY 4.0), by
Collin Fair; rules of Hafs 'an 'Asim, after the Dar al-Ma'rifah tajweed mushaf and ReciteQuran.com. Each annotation is
a rule and a range of Unicode code points in the Tanzil.net Uthmani text the author used (April 2017).

That text is not online any more (the README's copy is a GitHub attachment that cannot be fetched). It is rebuilt
exactly from Tanzil's «quran-uthmani» v1.0.2 (Last Update: June 4, 2010) as kept by GlobalQuran/data (commit
51ac5ae): Tanzil's later edition dropped the small meem of idgham/ikhfa tanween (U+06ED after fathatan/dammatan,
U+06E2 after kasratan), and the annotated copy has no pause marks (with their space) or rub' el-hizb sign. With those
removed, every one of the 60,057 annotations lands on its letters (hamzat al-wasl on ٱ, lam shamsiyyah on ل,
qalqalah on ق ط ب ج د…): checked below, the build fails otherwise.

The ranges are then moved onto the app's text (mobile/assets/data/quran.json: QuranEnc's Uthmani script — different
code points for sukun, open tanween, silent-letter marks, pause marks, hamza forms…): both texts are reduced to
comparable symbols, aligned with difflib, and every annotation must cover the same letters in both (same skeleton);
an ayah with any range that does not is left uncoloured (reported, and recorded as null). Tanzil prefixes the
basmala to the first ayah of each surah; the app does not, so its annotations are dropped there.

Explanations: quoted from «هداية القاري إلى تجويد كلام الباري» (الشيخ عبد الفتاح السيد عجمي المرصفي) as published by
islamweb.net (المكتبة الإسلامية، الكتاب 231): each rule records its page URL; quotes are joined with « … » where
condensed. --verify-cache DIR downloads those pages (politely) and checks that every quoted part is on its page.
The English lines translate the Arabic quotes (marked as such in the app); no ruling is added.

  python3 tools/build_tajweed.py --verify-cache /some/dir
"""
import argparse
import difflib
import gzip
import hashlib
import html
import json
import os
import re
import sys
import time
import unicodedata
import urllib.request

RAW = 'https://raw.githubusercontent.com/'
TAJWEED_COMMIT = '496f71cd191da00fa2a37ded79dbbddb033bb0ad'
TAJWEED_URL = RAW + 'cpfair/quran-tajweed/' + TAJWEED_COMMIT + '/output/tajweed.hafs.uthmani-pause-sajdah.json'
TAJWEED_SHA256 = '151d616ad37a4cc21a80f20d5e1104c5b408375107ddd4d71247dea4c05ebf67'
TANZIL_COMMIT = '51ac5aef17561b1d53560a770a4d24fd8bb99edf'
TANZIL_URL = RAW + 'GlobalQuran/data/' + TANZIL_COMMIT + '/Quran/quran-uthmani.txt'
TANZIL_SHA256 = 'd4cbd3ece2e8bc078c465c1249f4473782d81442269213e8db4f8a1106b06ddf'
OUT = 'mobile/assets/data/'
BOOK_URL = 'https://www.islamweb.net/ar/library/content/231/{}'

# The rules, in the order of the colour key. Colours follow the families of the Dar al-Ma'rifah tajweed mushaf:
# reds for the madd (darker = longer), greens for ghunnah (ikhfa', iqlab, idgham with ghunnah), grey for what is not
# pronounced or merged without ghunnah, blue for qalqalah.
RULES = [
    dict(id='madd_6', color='9B0A0A', page=58, ar='مد لازم (٦ حركات)', en='Madd Lazim (necessary, 6 counts)',
         quote=['وتعريفه: أن يقع سكون أصلي - أي في الوصل والوقف - بعد حرف المد واللين، أو بعد حرف اللين وحده في كلمة أو في حرف.',
                'وسمي لازما للزوم سببه في حالتي الوصل والوقف، أو للزوم مده عند كل القراء مدا متساويا بمقدار ست حركات اتفاقا'],
         en_text='A sukun that is original (kept when joining and when stopping) comes after a madd letter, or after a '
                 'leen letter alone, in a word or in a letter. It is called necessary because its cause is present '
                 'when joining and when stopping, and all reciters lengthen it equally, six counts by agreement.'),
    dict(id='madd_muttasil', color='E2231A', page=54, ar='مد واجب متصل (٤ أو ٥ حركات)',
         en='Madd Muttasil (obligatory, 4 or 5 counts)',
         quote=['وتعريفه: أن يقع الهمز بعد حرف المد واللين في كلمة واحدة',
                'ومقدار المد فيه بالنسبة لحفص عن عاصم من الشاطبية أربع حركات، وهو المعروف بالتوسط، ثم المد بقدر خمس حركات أيضا',
                'وسمي متصلا لاتصال حرف المد بالهمز في كلمة واحدة'],
         en_text='A hamzah comes after a madd letter in the same word. For Hafs from \'Asim by way of the Shatibiyyah '
                 'it is lengthened four counts (tawassut), or five. It is called connected because the madd letter '
                 'and the hamzah are joined in one word.'),
    dict(id='madd_munfasil', color='EA6A0A', page=54, ar='مد جائز منفصل (٤ أو ٥ حركات)',
         en='Madd Munfasil (permissible, 4 or 5 counts)',
         quote=['وتعريفه: أن يقع الهمز بعد حرف المد واللين بشرط انفصاله عنه، وذلك بأن يكون حرف المد واللين آخر الكلمة والهمز أول الثانية',
                'وأما مقدار مده بالنسبة لحفص عاصم من الشاطبية فهو أربع حركات وهو المعروف بالتوسط، أو خمس حركات أيضا'],
         en_text='A hamzah comes after a madd letter but separate from it: the madd letter ends a word and the hamzah '
                 'begins the next. For Hafs by way of the Shatibiyyah it is lengthened four counts (tawassut), or five.'),
    dict(id='madd_246', color='F29A1F', page=56, ar='مد عارض للسكون أو لين (٢ أو ٤ أو ٦ جوازًا)',
         en="Madd 'Arid / Leen (2, 4 or 6 counts when stopping)",
         quote=['وتعريفه: أن يقع سكون عارض للوقف بعد حرف المد واللين أو بعد حرف اللين وحده.',
                'فالقصر حركتان، والمد يشمل التوسط والإشباع، فالتوسط أربع حركات، والإشباع ست'],
         en_text='A sukun brought about by stopping comes after a madd letter, or after a leen letter alone. It may '
                 'be short (two counts) or long: medium (four counts) or full (six).'),
    dict(id='madd_2', color='B8860B', page=53, ar='مد طبيعي (حركتان)', en="Madd Tabi'i (natural, 2 counts)",
         quote=['وهو الذي لا تقوم ذات حرف المد إلا به، ولا يتوقف على سبب من أسباب المد الفرعي',
                'وضابطه ألا يقع بعد حرف المد واللين همز ولا سكون',
                'فهو مد الصوت بقدر حركتين اثنتين فقط لكل القراء بالإجماع'],
         en_text='The length without which the madd letter does not exist; it needs no cause. Its rule: no hamzah '
                 'and no sukun comes after the madd letter. It is two counts for all reciters by consensus.'),
    dict(id='ghunnah', color='1E8E3E', page=29, ar='غنة (حركتان)', en='Ghunnah (2 counts)',
         quote=['وفي الاصطلاح: صوت أغن مركب في جسم النون - ولو تنوينا - والميم مطلقا',
                'المرتبة الأولى: المشدد، ويشمل ما كان في كلمة، وما كان في كلمتين، فالذي في كلمة هو النون والميم المشددتان مطلقا',
                'أما مقدارها فهو حركتان كالمد الطبيعي'],
         en_text='A nasal sound built into the noon (even as tanween) and the meem. Its first and strongest degree '
                 'is the doubled (mushaddad) noon and meem. Its length is two counts, like the natural madd.'),
    # Page 29 restates page 28's definition («… عار من الشديد …» there, a typo) as «خال من التشديد».
    dict(id='ikhfa', color='16A34A', page=29, ar='إخفاء', en="Ikhfa' (concealment)",
         quote=['الإخفاء هو عبارة عن النطق بحرف ساكن خال من التشديد على صفة بين الإظهار والإدغام، مع بقاء الغنة في الحرف الأول، والمراد به هنا النون الساكنة والتنوين'],
         en_text='Pronouncing a non-doubled letter with sukun in a manner between clear pronunciation (izhar) and '
                 'merging (idgham), keeping the ghunnah in the first letter: here the noon sakinah and the tanween.'),
    dict(id='ikhfa_shafawi', color='0F9D7A', page=30, ar='إخفاء شفوي', en="Ikhfa' Shafawi (labial concealment)",
         quote=['الإخفاء الشفوي له حرف واحد وهو الباء، فإذا وقع بعد الميم الساكنة - ولا يكون ذلك إلا من كلمتين - جاز إخفاؤها عنده مع الغنة، ويسمى إخفاء شفويا',
                'وسمي إخفاء لإخفاء الميم الساكنة لدى الباء، وشفويا لخروج الميم والباء من الشفتين'],
         en_text="Labial ikhfa' has one letter, the ba': when it comes after a meem sakinah (only across two words), "
                 'the meem may be concealed before it with ghunnah. Labial, because the meem and the ba\' come from '
                 'the lips.'),
    dict(id='iqlab', color='0EA472', page=28, ar='إقلاب', en='Iqlab (conversion)',
         quote=['وله حرف واحد هو "الباء الموحدة"',
                'وجب قلب النون الساكنة والتنوين ونون التوكيد ميما خالصة، لفظا لا خطا، مخفاة مع إظهار الغنة'],
         en_text="Its one letter is the ba': before it, the noon sakinah and the tanween must be turned into a pure "
                 'meem, in pronunciation not in writing, concealed, with the ghunnah sounded.'),
    dict(id='idghaam_ghunnah', color='2F7D32', page=28, ar='إدغام بغنة', en='Idgham with Ghunnah',
         quote=['وفي الاصطلاح: التقاء حرف ساكن بحرف متحرك بحيث يصير الحرفان حرفا واحدا مشددا',
                'الإدغام بغنة: يختص هذا الإدغام بأربعة أحرف من حروف "يرملون" مجموعة في قول الكثير من أئمتنا في لفظ "ينمو"'],
         en_text='Idgham is a letter with sukun meeting a voweled letter so that the two become one doubled letter. '
                 'Idgham with ghunnah is for four of the letters of «يرملون», gathered in «ينمو»: ya\', noon, meem, '
                 'waw (after noon sakinah or tanween).'),
    dict(id='idghaam_shafawi', color='5B8C1A', page=30, ar='إدغام شفوي (مثلين صغير)', en='Idgham Shafawi (labial merging)',
         quote=['الإدغام الصغير له حرف واحد وهو "الميم" فإذا وقع بعد الميم الساكنة - سواء كان معها في كلمة أم كان في كلمتين - وجب إدغام الميم الساكنة في الميم المتحركة، ويسمى إدغام مثلين صغيرا مع الغنة'],
         en_text='It has one letter, the meem: when it comes after a meem sakinah, in one word or across two, the '
                 'meem sakinah must be merged into the voweled meem, with ghunnah.'),
    dict(id='idghaam_no_ghunnah', color='8A8A8A', page=28, ar='إدغام بغير غنة', en='Idgham without Ghunnah',
         quote=['ولهذا الإدغام الحرفان الباقيان من أحرف "يرملون" بعد إسقاط حروف (ينمو) المتقدمة وهما اللام والراء',
                'فتبدل النون الساكنة وكذلك التنوين لاما عند اللام وراء عند الراء، وتدغم اللام في اللام، والراء في الراء إدغاما تاما'],
         en_text='Its letters are the remaining two of «يرملون»: lam and ra\'. The noon sakinah and the tanween '
                 'become a lam before lam and a ra\' before ra\', merged completely.'),
    dict(id='idghaam_mutajanisayn', color='8A8A8A', page=36, ar='إدغام المتجانسين', en='Idgham Mutajanisayn',
         quote=['التعريف: المتجانسان هما الحرفان اللذان اتفقا في المخرج واختلفا في بعض الصفات',
                'فالصغير: أن يكون الحرف الأول منهما ساكنا والثاني متحركا'],
         en_text='Two letters of the same point of articulation that differ in some qualities; the merging case is '
                 'when the first has sukun and the second a vowel.'),
    dict(id='idghaam_mutaqaribayn', color='8A8A8A', page=36, ar='إدغام المتقاربين', en='Idgham Mutaqaribayn',
         quote=['التعريف: المتقاربان هما الحرفان اللذان تقاربا في المخرج والصفة، أو في المخرج دون الصفة، أو في الصفة دون المخرج',
                'فالصغير أن يكون الحرف الأول منها ساكنا والثاني متحركا'],
         en_text='Two letters close in point of articulation and qualities, or in one of them; the merging case is '
                 'when the first has sukun and the second a vowel.'),
    dict(id='qalqalah', color='1D7FD1', page=16, ar='قلقلة', en='Qalqalah (echo)',
         quote=['وفي الاصطلاح اضطراب اللسان بالحرف عند النطق به ساكنا حتى يسمع له نبرة قوية، وحروفها خمسة، جمعها الحافظ ابن الجزري في مقدمته وطيبته بقوله: (قطب جد)'],
         en_text='The tongue\'s vibration with the letter when it is pronounced with sukun, so that a strong echo is '
                 'heard. Its five letters are gathered by Ibn al-Jazari in «قطب جد»: qaf, ta\', ba\', jim, dal.'),
    dict(id='hamzat_wasl', color='9A9A9A', page=77, ar='همزة وصل', en='Hamzat al-Wasl',
         quote=['هي الهمزة الزائدة في أول الكلمة الثابتة في الابتداء الساقطة في الدرج - أي في الوصل'],
         en_text='The extra hamzah at the start of a word: pronounced when starting with the word, dropped when '
                 'joining it to what comes before.'),
    dict(id='lam_shamsiyyah', color='9A9A9A', page=31, ar='لام شمسية', en='Lam Shamsiyyah (silent lam)',
         quote=['فإذا وقع حرف من هذه الأحرف بعد لام التعريف وجب إدغامها',
                'وتسمى اللام حينئذ لاما شمسية لعدم ظهورها عند النطق بها في لفظ الشمس'],
         en_text='When one of these (fourteen «sun») letters comes after the lam of the definite article, the lam '
                 'must be merged; it is called a sun lam because it is not heard, as in «الشمس».'),
    dict(id='silent', color='9A9A9A', page=84, ar='حرف لا يُنطق', en='Silent letter',
         quote=['إلا أن هناك حروفا ثابتة في رسم المصحف الشريف لا يجب اتباع الرسم فيها قراءة لا في الوصل ولا في الوقف بل ترسم ولا تقرأ'],
         en_text='Some letters are written in the Mushaf\'s script but are not followed in reading, neither when '
                 'joining nor when stopping: they are written and not read.'),
]


def fetch(url, sha):
    with urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (tajweed-build)'}),
                                timeout=120) as r:
        data = r.read()
    got = hashlib.sha256(data).hexdigest()
    if got != sha:
        raise SystemExit(f'{url}: SHA-256 {got} != {sha}: review the change before rebuilding')
    return data


PAUSE = 'ۖۗۘۙۚۛۜ'
BASMALA = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ '


def annotated_text(raw):
    """Tanzil v1.0.2 → the copy cpfair annotated (see the module doc)."""
    lines = [l.lstrip('﻿') for l in raw.decode('utf-8').split('\n') if l.strip() and not l.startswith('#')]
    out = []
    for t in lines:
        t = re.sub('([ًٌ])ۭ', r'\1', t)
        t = t.replace('ٍۢ', 'ٍ')
        t = re.sub(' [' + PAUSE + ']', '', t).replace('۞ ', '')
        out.append(t)
    return out


def check_source(ann, text):
    """Every annotation must land on letters its rule needs (fails the build otherwise)."""
    need = {
        'hamzat_wasl': lambda s: s.startswith('ٱ'),
        'lam_shamsiyyah': lambda s: s.startswith('ل'),
        'qalqalah': lambda s: any(c in s for c in 'قطبجد'),
        'iqlab': lambda s: any(c in s for c in 'نًٌٍ\u06e2\u06ed'),
        'ghunnah': lambda s: any(c in s for c in 'نم'),
        'ikhfa_shafawi': lambda s: 'م' in s,
        'idghaam_shafawi': lambda s: 'م' in s,
        # a written letter not read: alif, waw, ya… and the ص of يبصط / بصطة (read with sin in Hafs)
        'silent': lambda s: any(c in s for c in 'اويىۥۦص\u06df'),
    }
    bad = 0
    for i, a in enumerate(ann):
        t = text[i]
        for x in a['annotations']:
            s = t[x['start']:x['end']]
            if x['end'] > len(t) or x['start'] >= x['end'] or not need.get(x['rule'], lambda s: True)(s):
                bad += 1
                if bad <= 30:
                    print(f"  {a['surah']}:{a['ayah']} {x['rule']} «{s}» in «{t[max(0, x['start'] - 8):x['end'] + 8]}»",
                          file=sys.stderr)
    if bad:
        raise SystemExit(f'{bad} annotations do not land on their letters: wrong source text')


# --- alignment of the two Uthmani encodings --------------------------------------------------------------------
# Symbols that mean the same in both texts. Tanzil: U+0652 sukun, U+06DF silent; QuranEnc: U+06E1 sukun, U+0652 silent.
SRC_MAP = {'ْ': 'SUK', '۟': 'ZERO'}
APP_MAP = {'ۡ': 'SUK', 'ْ': 'ZERO', 'ٗ': 'ً', 'ٖ': 'ٍ', 'ٞ': 'ٌ'}
COMMON = {'ى': 'ي', 'ٱ': 'ا', '\u06e7': '\u06e6'}  # small high ya (QuranEnc «ـۧ») = small ya (Tanzil «ۦ»)
IGNORE = set(PAUSE) | {'۞', 'ـ', '۩', 'ۤ', ' '}


def symbols(t, mapping):
    """(symbols, index of each symbol in t) without the ignorable marks (pause marks, tatweel, spaces…)."""
    sym, idx = [], []
    for i, c in enumerate(t):
        if c in IGNORE:
            continue
        c = mapping.get(c, c)
        sym.append(COMMON.get(c, c))
        idx.append(i)
    return sym, idx


HAMZA = set('أإؤئءٕٔ')


def skeleton(s):
    """The letters of a range, spelled the same way in both texts (hamza forms, alif/ya forms, madda)."""
    out = []
    for c in s:
        if c == 'آ':
            out += ['ء', 'ا']
        elif c in HAMZA:
            out.append('ء')
        elif c in 'اٱ':
            out.append('ا')
        elif c in 'ىي':
            out.append('ي')
        elif c in 'ۦۧ':
            out.append('ۦ')
        elif unicodedata.category(c) == 'Lo' or c in 'ٰۥ':
            out.append(c)
    # «ءا» (Tanzil) = «أٓ» (QuranEnc): the madda's alif is written in one and implied in the other.
    return ''.join(out).replace('ءا', 'ء')


def align(src, app):
    """Maps each code point of src to a range of app code points: {i: (start, end)}."""
    a, ai = symbols(src, SRC_MAP)
    b, bi = symbols(app, APP_MAP)
    m = {}
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if op == 'equal':
            for k in range(i2 - i1):
                m[ai[i1 + k]] = (bi[j1 + k], bi[j1 + k] + 1)
        elif op == 'replace':
            for k in range(i1, i2):
                m[ai[k]] = (bi[j1], bi[j2 - 1] + 1)
        # delete: nothing in app; insert: nothing in src.
    return m


def move(src, app, m, s, e):
    """The app range of src[s:e], or None when its letters are not the same."""
    got = [m[i] for i in range(s, e) if i in m]
    if not got:
        return None
    s2, e2 = min(g[0] for g in got), max(g[1] for g in got)
    if skeleton(src[s:e]) != skeleton(app[s2:e2]):
        return None
    if not skeleton(src[s:e]):
        # Only marks (a vowel, sukun…): the same symbols on both sides.
        if [COMMON.get(SRC_MAP.get(c, c), SRC_MAP.get(c, c)) for c in src[s:e] if c not in IGNORE] != \
                [COMMON.get(APP_MAP.get(c, c), APP_MAP.get(c, c)) for c in app[s2:e2] if c not in IGNORE]:
            return None
    return s2, e2


def verify_quotes(cache):
    os.makedirs(cache, exist_ok=True)
    for r in RULES:
        p = os.path.join(cache, f"{r['page']}.html")
        if not os.path.exists(p):
            req = urllib.request.Request(BOOK_URL.format(r['page']),
                                         headers={'User-Agent': 'Mozilla/5.0 (compatible; tajweed-build)'})
            with urllib.request.urlopen(req, timeout=60) as resp:
                open(p, 'wb').write(resp.read())
            time.sleep(1.5)
        t = open(p, encoding='utf-8', errors='replace').read()
        i = t.find("id='pagebody'")
        b = t[t.find('>', i) + 1:]
        b = re.sub(r'onclick="Tip\(.*?onmouseout="UnTip\(\)"', '', b, flags=re.S)
        b = re.sub(r'nindex\.php\?page=\w+&(?:link|ids)=\d+', '', b)
        b = re.sub(r'<span class="quranatt"[^>]*>.*?</span>', '', b)
        b = re.sub(r'<[^>]+>', ' ', b)
        b = re.sub(r'\[\s*ص:\s*\d+\s*\]', ' ', html.unescape(b))  # the book's page numbers «[ ص: n ]»
        b = re.sub(r'\s+', ' ', b)
        for q in r['quote']:
            if re.sub(r'\s+', ' ', q) not in b:
                raise SystemExit(f"{r['id']}: quote not on page {r['page']}: {q}")
    print('quotes: all found on their islamweb pages')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--verify-cache', help='folder for the islamweb pages; checks every quote')
    args = ap.parse_args()
    if args.verify_cache:
        verify_quotes(args.verify_cache)

    ann = json.loads(fetch(TAJWEED_URL, TAJWEED_SHA256))
    src = annotated_text(fetch(TANZIL_URL, TANZIL_SHA256))
    assert len(ann) == len(src) == 6236
    check_source(ann, src)

    quran = json.load(open(OUT + 'quran.json', encoding='utf-8'))
    ids = [r['id'] for r in RULES]
    assert len(set(ids)) == len(ids)
    out, skipped, total, moved, basmala = [], [], 0, 0, 0
    k = 0
    for s in quran:
        rows = []
        for n, app in enumerate(s['v'], 1):
            a = ann[k]
            assert (a['surah'], a['ayah']) == (s['n'], n)
            t = src[k]
            k += 1
            shift = 0
            if n == 1 and s['n'] != 1 and t.startswith(BASMALA):
                shift = len(BASMALA)
            m = align(t[shift:], app)
            flat, ok = [], True
            for x in sorted(a['annotations'], key=lambda x: (x['start'], x['end'])):
                total += 1
                if x['end'] <= shift:
                    basmala += 1
                    continue
                if x['rule'] not in ids:
                    raise SystemExit('unknown rule ' + x['rule'])
                r = move(t[shift:], app, m, max(0, x['start'] - shift), x['end'] - shift)
                if r is None:
                    ok = False
                    print(f"  {s['n']}:{n} {x['rule']} «{t[x['start']:x['end']]}» not found in the app's text",
                          file=sys.stderr)
                    continue
                flat += [ids.index(x['rule']), r[0], r[1]]
                moved += 1
            if ok:
                rows.append(flat)
            else:
                rows.append(None)
                skipped.append(f"{s['n']}:{n}")
        out.append(rows)

    rules = [{
        'id': r['id'], 'ar': r['ar'], 'en': r['en'], 'color': r['color'],
        'def': ' … '.join(r['quote']), 'def_en': r['en_text'], 'url': BOOK_URL.format(r['page']),
    } for r in RULES]
    data = {
        'name': 'أحكام التجويد',
        'data': 'cpfair/quran-tajweed (Collin Fair) — CC BY 4.0',
        'data_url': 'https://github.com/cpfair/quran-tajweed',
        'via': f'cpfair/quran-tajweed @{TAJWEED_COMMIT[:7]} on Tanzil Uthmani v1.0.2 (GlobalQuran/data @{TANZIL_COMMIT[:7]})',
        'book': 'هداية القاري إلى تجويد كلام الباري — الشيخ عبد الفتاح المرصفي (islamweb.net)',
        'book_en': "Hidayat al-Qari ila Tajwid Kalam al-Bari — Sheikh 'Abd al-Fattah al-Marsafi (islamweb.net)",
        'rules': rules,
        'a': out,
    }
    raw = json.dumps(data, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
    with open(OUT + 'tajweed.json.gz', 'wb') as f:
        f.write(gzip.compress(raw, 9, mtime=0))
    used = sorted({ids[row[i]] for rows in out for row in rows if row for i in range(0, len(row), 3)})
    print(f'annotations: {total}, moved: {moved}, basmala (not in the app text): {basmala}')
    print(f'ayat coloured: {6236 - len(skipped)}, skipped (could not be aligned): {len(skipped)} {skipped[:40]}')
    print(f'rules used: {len(used)} of {len(ids)}; size {len(raw)} → {os.path.getsize(OUT + "tajweed.json.gz")} bytes')


if __name__ == '__main__':
    main()
