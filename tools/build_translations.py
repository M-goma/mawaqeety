"""Builds the English texts shown under the Arabic when the interface language is English (Settings › Language).
Nothing is written or reworded here: the texts are copied as published (whitespace tidied only).

  mobile/assets/data/quran_en_sahih.json.gz       The meanings of the Quran in English — Saheeh International
  mobile/assets/data/tafsir_mukhtasar_en.json.gz  Al-Mukhtasar fi Tafsir al-Quran al-Karim, English (Tafsir Center)

Saheeh International: Tanzil.net's «en.sahih» (Last Update: April 24, 2011), as kept by GlobalQuran/data (a
Tanzil-format copy with Tanzil's file header), pinned to a commit. Checked against two other copies before writing:
  - the Dart package «quran» 1.4.1 on pub.dev (lib/translations/en_saheeh.dart): must be identical for every ayah;
  - fawazahmed0/quran-api (eng-ummmuhammad, source tanzil.net), pinned to a commit: it drops the punctuation at the
    start and end of each ayah, so it must be identical once that punctuation is ignored.
File: {"name", "translator", "lang", "src", "via", "terms", "t": [per surah: [per ayah: text]]}.

English Mukhtasar: the Quranic Universal Library (QUL, Tarteel) resource 266, imported by QUL from QuranEnc.com
(«english_mokhtasar»), via spa5k/tafsir_api tag v1.2.3 (as tools/build_tafsirs.py). Checked against a direct copy of
QuranEnc's API answers for 141 ayat (hisham-abuella/Interactive-Islamic-kids-website, pinned): must be identical.
QUL's copy has no English text for 5 ayat (2:3, 4:98, 14:49, 37:165, 42:49; the Arabic book explains each with the
next ayah, and the English text of the next ayah does not cover it): they are left without a section, nothing is
substituted. Same file layout as the other tafsirs: {"name", "book", "author", "src", "via", "terms", "lang",
"s": [per surah: [[from, to, text], ...]]}.

Run from the repo root: python3 tools/build_translations.py
"""
import concurrent.futures as cf
import gzip
import hashlib
import io
import json
import re
import tarfile
import urllib.request

OUT = 'mobile/assets/data/'
RAW = 'https://raw.githubusercontent.com/'
quran = json.load(open(OUT + 'quran.json', encoding='utf-8'))
COUNTS = [len(s['v']) for s in quran]

GQ_COMMIT = 'c4e48eb143e5ee76d36b75cacded6e13c28b19d4'
GQ = RAW + 'GlobalQuran/data/' + GQ_COMMIT + '/translation/en.sahih.txt'
GQ_SHA256 = '805ee1396034be17c98e66369fe6b0a0699d805a52fb1fd9e1dc7c737a9c32ec'
PUB = 'https://pub.dev/api/archives/quran-1.4.1.tar.gz'
FAWAZ_COMMIT = '93e6f64925ae76273520d636fcaaf061129f2316'
FAWAZ = RAW + 'fawazahmed0/quran-api/' + FAWAZ_COMMIT + '/editions/eng-ummmuhammad.json'

SPA5K = RAW + 'spa5k/tafsir_api/v1.2.3/tafsir/en-tafsir-al-mukhtasar/{}.json'
QENC_COMMIT = '5bf351d464b072b635c0afc4e0982f8969ae1d1a'
QENC = RAW + 'hisham-abuella/Interactive-Islamic-kids-website/' + QENC_COMMIT + '/UI/scripts/data/tafsir/english_mokhtasar.json'

TANZIL_TERMS = ('Tanzil.net (https://tanzil.net/trans/): the translations are provided for non-commercial use; '
                'any other use needs permission from the translator or publisher. Copied verbatim, with attribution '
                'and a link to Tanzil.net.')
QURANENC_TERMS = ('QuranEnc.com (https://quranenc.com/en/home/api): re-published without modification, addition or '
                  'deletion; with credit to the publisher (Tafsir Center for Quranic Studies) and the source '
                  '(QuranEnc.com); no inappropriate advertising.')


def get(url, tries=4):
    for i in range(tries):
        try:
            with urllib.request.urlopen(url, timeout=120) as r:
                return r.read()
        except Exception:
            if i == tries - 1:
                raise


def write(name, obj):
    with gzip.open(OUT + name, 'wt', encoding='utf-8', compresslevel=9) as f:
        json.dump(obj, f, ensure_ascii=False, separators=(',', ':'))


def ws(s):
    return ' '.join(s.split())


def per_ayah(lines):
    out, i = [], 0
    for n in COUNTS:
        out.append(lines[i:i + n])
        i += n
    return out


# ─────────────── Saheeh International
def build_sahih():
    raw = get(GQ)
    assert hashlib.sha256(raw).hexdigest() == GQ_SHA256, 'GlobalQuran en.sahih.txt changed: review it before rebuilding'
    text = raw.decode('utf-8')
    lines = text.split('\n')
    assert '#  ID: en.sahih' in text and '#  Source: Tanzil.net' in text
    body = lines[:6236]
    assert all(l.strip() and not l.startswith('#') for l in body) and not lines[6236].strip()
    t = per_ayah([ws(l) for l in body])

    # 2nd copy: pub.dev «quran» 1.4.1
    with tarfile.open(fileobj=io.BytesIO(get(PUB))) as tf:
        m = next(x for x in tf.getmembers() if x.name.lstrip('./') == 'lib/translations/en_saheeh.dart')
        src = tf.extractfile(m).read().decode('utf-8')
    lst = re.sub(r',(\s*[}\]])', r'\1', src[src.index('['):src.rindex(']') + 1])
    pub = {(x['surah_number'], x['verse_number']): ws(x['content']) for x in json.loads(lst)}
    # 3rd copy: fawazahmed0 (no leading/trailing punctuation)
    faw = {(x['chapter'], x['verse']): ws(x['text']) for x in json.loads(get(FAWAZ))['quran']}
    edge = lambda s: re.sub(r'^[\s"\'“‘(\[-]+|[\s.,;:!?"\'”’)\-–—]+$', '', s)
    assert len(pub) == len(faw) == 6236
    d_pub = [(s, a) for s, ayat in enumerate(t, 1) for a, x in enumerate(ayat, 1) if pub[(s, a)] != x]
    d_faw = [(s, a) for s, ayat in enumerate(t, 1) for a, x in enumerate(ayat, 1) if edge(faw[(s, a)]) != edge(x)]
    print('Saheeh: differs from pub.dev quran 1.4.1:', len(d_pub), d_pub[:10])
    print('Saheeh: differs from fawazahmed0 (ignoring edge punctuation):', len(d_faw), d_faw[:10])
    assert not d_pub and not d_faw
    write('quran_en_sahih.json.gz', {
        'name': 'Saheeh International', 'translator': 'Saheeh International', 'lang': 'en',
        'src': 'Saheeh International, as published by Tanzil.net (en.sahih, Last Update: April 24, 2011)',
        'via': 'GlobalQuran/data @' + GQ_COMMIT[:7] + ' translation/en.sahih.txt (Tanzil file); checked against '
               'pub.dev quran 1.4.1 and fawazahmed0/quran-api @' + FAWAZ_COMMIT[:7],
        'url': 'https://tanzil.net/trans/en.sahih', 'terms': TANZIL_TERMS, 't': t})
    return sum(map(len, t))


# ─────────────── English Mukhtasar
def build_mukhtasar_en():
    def one(n):
        return n, json.loads(get(SPA5K.format(n)))
    with cf.ThreadPoolExecutor(8) as ex:
        data = dict(ex.map(one, range(1, 115)))
    s, missing = [], []
    rows_all = {}
    for n, count in enumerate(COUNTS, 1):
        rows = {}
        for r in data[n]:
            assert r['surah'] == n and r['ayah'] not in rows and 1 <= r['ayah'] <= count
            rows[r['ayah']] = ws(r['text'])
        rows_all[n] = rows
        secs = []
        for a in range(1, count + 1):
            if a not in rows or not rows[a]:
                missing.append(f'{n}:{a}')
            elif secs and secs[-1][1] == a - 1 and secs[-1][2] == rows[a]:
                secs[-1][1] = a  # the same text for consecutive ayat: one section
            else:
                secs.append([a, a, rows[a]])
        s.append(secs)
    print('Mukhtasar EN: ayat without text in QUL:', missing)
    assert missing == ['2:3', '4:98', '14:49', '37:165', '42:49'], missing
    q = json.loads(get(QENC))
    assert q['key'] == 'english_mokhtasar'
    same = 0
    for k, v in q['ayat'].items():
        n, a = map(int, k.split(':'))
        assert ws(re.sub(r'^\s*\d+\.\s*', '', v['translation'])) == rows_all[n][a], k
        same += 1
    print('Mukhtasar EN: identical to QuranEnc API copy for', same, 'of', len(q['ayat']), 'ayat')
    write('tafsir_mukhtasar_en.json.gz', {
        'name': 'Al-Mukhtasar (English)', 'book': 'Al-Mukhtasar fi Tafsir al-Quran al-Karim (The Abridged Explanation of the Quran)',
        'author': 'Tafsir Center for Quranic Studies', 'src': 'Tafsir Center for Quranic Studies — QuranEnc.com', 'lang': 'en',
        'via': 'QUL resource 266 (imported from QuranEnc english_mokhtasar), spa5k/tafsir_api v1.2.3',
        'url': 'https://quranenc.com/en/browse/english_mokhtasar', 'terms': QURANENC_TERMS, 's': s})
    return sum(map(len, s)), 6236 - len(missing)


if __name__ == '__main__':
    print('Saheeh ayat', build_sahih())
    print('Mukhtasar EN (sections, ayat)', build_mukhtasar_en())
