#!/usr/bin/env python3
"""Render tajweed-coloured pages of the Madinah Mushaf (Hafs) to PNG.

Sources (nothing is written or generated here; this only lays out official glyphs):
  * Glyph fonts: King Fahd Glorious Quran Printing Complex (KFGQPC) QPC V4 tajweed fonts (COLRv1), one font per
    page, as served by Quran.com (Quran Foundation). Every word is one glyph drawn and coloured by the Complex.
  * Word glyph codes and line numbers per page: the Quran.com API (api.quran.com, api/v4).
  * Surah names: the Quran.com API chapters list. Basmala: quran.json of this app (Tanzil, already bundled).

Run in CI (the hosts are not reachable from every network):  python3 tools/tajweed_pages.py OUT_DIR PAGE [PAGE …]
Writes OUT_DIR/NNN.png (1024 px wide) and OUT_DIR/NNN.json (each ayah's word boxes, for highlighting).
"""
import asyncio, json, os, sys, urllib.request

API = ['https://api.quran.com/api/v4', 'https://api.qurancdn.com/api/qdc']
FONT = ['https://static.qurancdn.com/fonts/quran/hafs/v4/colrv1/ttf/p{p}.ttf',
        'https://verses.quran.foundation/fonts/quran/hafs/v4/colrv1/ttf/p{p}.ttf',
        'https://static.qurancdn.com/fonts/quran/hafs/v4/colrv1/woff2/p{p}.woff2']
# The plain (black) QPC V2 font of the same page: same glyph codes; used only for the ayah-number markers.
FONT_PLAIN = ['https://verses.quran.foundation/fonts/quran/hafs/v2/ttf/p{p}.ttf',
              'https://static.qurancdn.com/fonts/quran/hafs/v2/ttf/p{p}.ttf',
              'https://verses.quran.foundation/fonts/quran/hafs/v2/woff2/p{p}.woff2']
HERE = os.path.dirname(os.path.abspath(__file__))
UA = {'User-Agent': 'Sabeel-build (github.com/M-goma/mawaqeety)'}


def get(url, binary=False):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=60) as r:
        b = r.read()
    return b if binary else json.loads(b.decode('utf-8'))


def first(urls, binary=False):
    err = None
    for u in urls:
        try:
            return u, get(u, binary)
        except Exception as e:  # try the next mirror
            err = e
            print('  failed', u, e, file=sys.stderr)
    raise RuntimeError(f'all failed: {err}')


def words_of(page):
    fields = 'code_v2,line_number,page_number,v2_page,line_v2,verse_key,char_type_name'
    u, j = first([f'{a}/verses/by_page/{page}?words=true&per_page=50&word_fields={fields}' for a in API])
    out = []
    for v in j['verses']:
        for w in v['words']:
            out.append({'key': v['verse_key'], 'code': w.get('code_v2'), 'line': w.get('line_v2') or w.get('line_number'),
                        'type': w.get('char_type_name')})
    return u, out


async def render(out, pages):
    from playwright.async_api import async_playwright
    quran = json.load(open(os.path.join(HERE, '..', 'mobile', 'assets', 'data', 'quran.json'), encoding='utf-8'))
    basmala = quran[0]['v'][0]
    _, ch = first([f'{a}/chapters?language=ar' for a in API])
    names = {c['id']: c['name_arabic'] for c in ch['chapters']}
    hafs = os.path.join(HERE, '..', 'mobile', 'assets', 'fonts', 'qiraat', 'KFGQPC-Hafs-18.ttf')
    out = os.path.abspath(out)
    os.makedirs(out, exist_ok=True)
    async with async_playwright() as pw:
        b = await pw.chromium.launch()
        pg = await b.new_page(viewport={'width': 1024, 'height': 1656}, device_scale_factor=1)
        for p in pages:
            src, ws = words_of(p)
            fu, font = first([f.format(p=p) for f in FONT], binary=True)
            fpath = os.path.join(out, f'p{p}.font')
            open(fpath, 'wb').write(font)
            pu, plain = first([f.format(p=p) for f in FONT_PLAIN], binary=True)
            ppath = os.path.join(out, f'p{p}.plain')
            open(ppath, 'wb').write(plain)
            print(f'  plain font {pu} ({len(plain)} bytes)')
            print(f'page {p}: {len(ws)} words from {src}; font {fu} ({len(font)} bytes); sample {ws[:2]}')
            lines = {}
            for w in ws:
                lines.setdefault(w['line'], []).append(w)
            # Lines without words hold a surah header (and its basmala) for each surah starting on this page.
            starts = sorted({int(w['key'].split(':')[0]) for w in ws if w['key'].endswith(':1')})
            html_lines = []
            pending = list(starts)
            for n in (range(1, 16) if p > 2 else range(1, max(lines) + 1)):
                if n in lines:
                    l = lines[n]
                    spans = ''.join(f'<span class="w{" end" if w["type"] == "end" else ""}" data-k="{w["key"]}">{w["code"]}</span>' for w in l)
                    full = (n + 1 in lines or n == 15) and p > 2  # pages 1–2 are centred, short lines
                    html_lines.append(f'<div class="line {"full" if full else "short"}">{spans}</div>')
                else:
                    nxt = next((k for k in range(n + 1, 16) if k in lines), None)
                    s = pending[0] if pending else None
                    gap = (nxt - n) if nxt else 1
                    if s and (gap == 2 and s not in (1, 9) and not html_lines or html_lines and html_lines[-1].startswith('<div class="head') is False and gap == 2 and s not in (1, 9)):
                        html_lines.append(f'<div class="head">سورة {names.get(s, "")}</div>')
                    elif s and gap == 1 and html_lines and html_lines[-1].startswith('<div class="head') and s not in (1, 9):
                        html_lines.append(f'<div class="bsm">{basmala}</div>')
                        pending.pop(0)
                    elif s:
                        html_lines.append(f'<div class="head">سورة {names.get(s, "")}</div>')
                        if s in (1, 9):
                            pending.pop(0)
                    else:
                        html_lines.append('<div class="line"></div>')
            html = f'''<!doctype html><html dir=rtl><head><meta charset=utf-8><style>
.page.opening{{justify-content:center;gap:14px;inset:40px 150px}}
@font-face{{font-family:pg;src:url("file://{fpath}")}}
@font-face{{font-family:plain;src:url("file://{ppath}")}}
.w.end{{font-family:plain;color:#000}}
@font-face{{font-family:hafs;src:url("file://{hafs}")}}
html,body{{margin:0;background:#fffdf5}}
.page{{position:absolute;inset:40px 46px;display:flex;flex-direction:column;justify-content:space-between}}
.line{{height:96px;display:flex;align-items:center;font-family:pg;font-size:52px;white-space:nowrap}}
.line.full{{justify-content:space-between}} .line.short{{justify-content:center;gap:12px}}
.head{{height:84px;margin:6px 0;border:3px double #1e6b4f;border-radius:14px;display:flex;align-items:center;
justify-content:center;font-family:hafs;font-size:40px;color:#1e4d3a;background:#eef6ee}}
.bsm{{height:96px;display:flex;align-items:center;justify-content:center;font-family:hafs;font-size:46px}}
</style></head><body><div class="page{' opening' if p <= 2 else ''}">{"".join(html_lines)}</div></body></html>'''
            hp = os.path.join(out, f'{p:03}.html')
            open(hp, 'w', encoding='utf-8').write(html)
            await pg.goto('file://' + hp)
            await pg.wait_for_timeout(400)
            await pg.evaluate('''() => document.querySelectorAll('.line.full').forEach(l => {
              const w = [...l.children].reduce((a, c) => a + c.getBoundingClientRect().width, 0);
              if (w < l.clientWidth * 0.8) { l.classList.remove('full'); l.classList.add('short'); } })''')
            await pg.screenshot(path=os.path.join(out, f'{p:03}.png'))
            boxes = await pg.evaluate('''() => [...document.querySelectorAll('.w')].map(e => {
              const r = e.getBoundingClientRect(); return [e.dataset.k, Math.round(r.left), Math.round(r.top), Math.round(r.width), Math.round(r.height)] })''')
            json.dump(boxes, open(os.path.join(out, f'{p:03}.json'), 'w'))
        await b.close()


if __name__ == '__main__':
    asyncio.run(render(sys.argv[1], [int(x) for x in sys.argv[2:]]))
