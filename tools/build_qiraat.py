"""Builds mobile/assets/data/qiraat/<id>.json.gz and copies mobile/assets/fonts/qiraat/*.ttf: the Quran text of eight
riwayat for «المصحف بالروايات», each with its own KFGQPC Uthmanic font.

Source: King Fahd Glorious Quran Printing Complex (KFGQPC, https://qurancomplex.gov.sa/en/techquran/dev/ and
https://fonts.qurancomplex.gov.sa/), as redistributed unmodified by thetruetruth/quran-data-kfgqpc
(https://github.com/thetruetruth/quran-data-kfgqpc), commit 281dbbe8eed1370daa5a023b6cd81655cbfd6473 (2022-02-15).
Every input file is checked against its SHA-256 below; the build fails on any difference.

The ayah texts are copied verbatim (not normalised, nothing added or removed), in each riwayah's own numbering
(KFGQPC's: Hafs and Shu'bah 6236 ayat, Warsh and Qalun 6214, al-Duri and al-Susi 6217, al-Bazzi and Qunbul 6220).
Each text keeps KFGQPC's no-break space and ayah number at the end, which the matching font draws as the ayah-end
mark. The fonts are copied byte for byte (their licence forbids modifying them).

"hafs" maps every ayah to the Hafs ayah with exactly the same start and end, or 0 when the boundaries differ (the
ayah sheet, tafsir and translations are Hafs-numbered). It is found by aligning the letter skeletons of the words of
each surah with the KFGQPC Hafs text (difflib); an ayah maps only when its first and last words land on the first and
last words of one Hafs ayah.

  git clone https://github.com/thetruetruth/quran-data-kfgqpc /some/dir
  git -C /some/dir checkout 281dbbe8eed1370daa5a023b6cd81655cbfd6473
  python3 tools/build_qiraat.py /some/dir
"""
import difflib
import gzip
import hashlib
import json
import os
import re
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DATA = os.path.join(ROOT, 'mobile/assets/data/qiraat')
OUT_FONTS = os.path.join(ROOT, 'mobile/assets/fonts/qiraat')

# id: (data file, its SHA-256, font file, its SHA-256, bundled font name, ayah count)
RIWAYAT = {
    'hafs': ('hafs/data/hafsData_v18.json', '5d8bb91726e482839d0057633cb1973031e4d706fa9604eea5e08892f20ba140',
             'hafs/font/hafs.18.ttf', 'a0636e68e375af9552470d67773936f54d536e6586ce2608311b2fe7f9cbec3a',
             'KFGQPC-Hafs-18.ttf', 6236),
    'shouba': ('shouba/data/ShoubaData08.json', 'f105da3949e0b8092e3abcd23a539c9bef4c9b7474f15d29848471f150ade667',
               'shouba/font/shouba.8.ttf', '9d13404a4a309f2d08501a15fed39d05baf83d3fa5e77bf43f0aac8c8614e118',
               'KFGQPC-Shouba-8.ttf', 6236),
    'warsh': ('warsh/data/warshData_v10.json', 'f05d0dc652fd46b38563cacb13242f76f80db4cc64d25873da0bce157253872f',
              'warsh/font/warsh.10.ttf', 'e6347a1b4cf0ca32e9cb187a7db8c9ecee0d5e384269ca6a943373a34ff747fb',
              'KFGQPC-Warsh-10.ttf', 6214),
    'qaloon': ('qaloon/data/QaloonData_v10.json', '18465c40ebeec40a92eb98745c9b89796ac6e31f6e93988883dfb6602faaea95',
               'qaloon/font/qaloon.10.ttf', '95e7f9268fd4ab9f8b79d2ed3827e0c8a78f80195c02c6cbadb97c90d837b1e3',
               'KFGQPC-Qaloon-10.ttf', 6214),
    'doori': ('doori/data/DooriData_v09.json', '169b949d6cedd93ddb21728c16057d5ac7faf673ac10e0f213bb5dec1dc90d7d',
              'doori/font/doori.9.ttf', '8a3c14c522ba4ef99d2ece6711ea45c5d7994568d98cf862c448e025592bf746',
              'KFGQPC-Doori-9.ttf', 6217),
    'soosi': ('soosi/data/SoosiData09.json', '81af638398efa88308803c06a961d7019daf2e87e822b8acae24df05a82aa81b',
              'soosi/font/soosi.9.ttf', '8aaaa595cb13faf1d5f3232d60e74fe7a52a07b4ef84e3570f21b57472dbffcf',
              'KFGQPC-Soosi-9.ttf', 6217),
    'bazzi': ('bazzi/data/BazziData_v07.json', '2ff11a126e0f15f161b88f83528c0b11d24f69f474baabf02d8864cd93ed15ce',
              'bazzi/font/bazzi.7.ttf', '7a34ffeef98b57f19e36ed2bea00a2d9dd3bbf7b330c3a6602808ecbef828791',
              'KFGQPC-Bazzi-7.ttf', 6220),
    'qumbul': ('qumbul/data/QumbulData_v07.json', '3a0377bd943def12711b15cc71a65214fb902a5df70240b87df13c7b516a7888',
               'qumbul/font/qumbul.7.ttf', 'a9ca4c7b40a7c295236271dd8559caa4ae45cc226c14ab039b5c1021cbc10c9d',
               'KFGQPC-Qumbul-7.ttf', 6220),
}
DIGITS = '٠١٢٣٤٥٦٧٨٩'
SKELETON = {'ٱ': 'ا', 'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ى': 'ي', 'ة': 'ه', 'ؤ': 'و', 'ئ': 'ي'}


def sha256(path):
    with open(path, 'rb') as f:
        return hashlib.sha256(f.read()).hexdigest()


def read(src, rid):
    data, data_sha, font, font_sha, _, count = RIWAYAT[rid]
    for p, h in ((data, data_sha), (font, font_sha)):
        got = sha256(os.path.join(src, p))
        if got != h:
            sys.exit(f'{p}: SHA-256 {got} != {h}')
    rows = json.load(open(os.path.join(src, data), encoding='utf-8-sig'))
    surahs = [[] for _ in range(114)]
    for r in sorted(rows, key=lambda r: r['id']):
        s = int(r.get('sura_no', r.get('sora')))
        a = int(r['aya_no'])
        assert a == len(surahs[s - 1]) + 1, (rid, s, a)
        t = r['aya_text']
        assert t.rstrip().endswith(''.join(DIGITS[int(c)] for c in str(a))), (rid, s, a)
        surahs[s - 1].append(t)
    assert all(surahs) and sum(map(len, surahs)) == count == len(rows), rid
    return surahs


def words(text):
    out = []
    for w in re.sub('[٠-٩]', ' ', text).split():
        sk = ''.join(SKELETON.get(c, c) for c in w if 'ء' <= c <= 'ي' or c == 'ٱ').replace('ء', '')
        if sk:
            out.append(sk)
    return out


def flat(surah):
    seq, owner = [], []
    for a, t in enumerate(surah):
        w = words(t)
        assert w, t
        seq += w
        owner += [a] * len(w)
    return seq, owner


def hafs_map(surah, hafs):
    rs, ro = flat(surah)
    hs, ho = flat(hafs)
    match = [None] * len(rs)
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, rs, hs, autojunk=False).get_opcodes():
        if tag == 'equal' or (tag == 'replace' and i2 - i1 == j2 - j1):
            for k in range(i2 - i1):
                match[i1 + k] = j1 + k
    first, last, hfirst, hlast = {}, {}, {}, {}
    for i, a in enumerate(ro):
        first.setdefault(a, i)
        last[a] = i
    for j, h in enumerate(ho):
        hfirst.setdefault(h, j)
        hlast[h] = j
    out = []
    for a in range(len(surah)):
        j1, j2 = match[first[a]], match[last[a]]
        h = ho[j1] if j1 is not None and j2 is not None and ho[j1] == ho[j2] else None
        out.append(h + 1 if h is not None and hfirst[h] == j1 and hlast[h] == j2 else 0)
    return out


def main():
    src = sys.argv[1]
    os.makedirs(OUT_DATA, exist_ok=True)
    os.makedirs(OUT_FONTS, exist_ok=True)
    hafs = read(src, 'hafs')
    for rid in RIWAYAT:
        surahs = read(src, rid)
        maps = [hafs_map(s, h) for s, h in zip(surahs, hafs)]
        if rid == 'hafs':
            assert all(m == list(range(1, len(m) + 1)) for m in maps)
        out = {'id': rid, 'count': sum(map(len, surahs)), 'surahs': surahs, 'hafs': maps}
        raw = json.dumps(out, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
        with open(os.path.join(OUT_DATA, rid + '.json.gz'), 'wb') as f:
            f.write(gzip.compress(raw, 9, mtime=0))
        shutil.copyfile(os.path.join(src, RIWAYAT[rid][2]), os.path.join(OUT_FONTS, RIWAYAT[rid][4]))
        mapped = sum(1 for m in maps for x in m if x)
        print(f'{rid:7s} {out["count"]} ayat, {mapped} with the same boundaries as a Hafs ayah')


if __name__ == '__main__':
    main()
