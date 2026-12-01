#!/usr/bin/env node
/*
 Render the tajweed-coloured Madinah Mushaf (Hafs, 604 pages) to PNG, with each ayah's position.

 Nothing of the Quran text is written or generated here: every word is one glyph of the official fonts, placed on
 the line the API gives it.
  * Glyph fonts: King Fahd Glorious Quran Printing Complex (KFGQPC) QPC V4 fonts with the tajweed colours (COLRv1),
    one font per page, as served by Quran.com (Quran Foundation): verses.quran.foundation/fonts/quran/hafs/v4/colrv1.
    The colours follow «مصحف التجويد» of Dar Al-Maarifa (Damascus, Dr. Eng. Subhi Taha); the colour feature was made
    by Ayman Siddiqui with the permission of the Complex and Dar Al-Maarifa (https://quranwbw.com/about).
  * Ayah-number markers: the plain QPC V2 font of the same page (same glyph codes), so they stay black.
  * Word glyph codes and line numbers: Quran.com API v4 (api.quran.com).
  * Surah names: Quran.com API chapters. Basmala: quran.json of this app (Tanzil), in the KFGQPC Hafs font.

 node tools/tajweed_pages.js OUT_DIR [FIRST LAST]
   -> OUT_DIR/png/NNN.png (1440 x 2330, transparent) and OUT_DIR/mushaf_tajweed_ayahs.json
 Then tools/webp_pages.py converts the PNGs to WebP.
*/
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path'), os = require('os');

const API = 'https://api.quran.com/api/v4';
const FONT = p => `https://verses.quran.foundation/fonts/quran/hafs/v4/colrv1/ttf/p${p}.ttf`;
const FONT_PLAIN = p => `https://verses.quran.foundation/fonts/quran/hafs/v2/ttf/p${p}.ttf`;
const ROOT = path.join(__dirname, '..');
const CSS_W = 1024, CSS_H = 1657, SCALE = 1440 / 1024; // -> 1440 x 2330, the size of the plain Mushaf pages

async function get(url, binary) {
  for (let t = 0; ; t++) {
    try {
      const r = await fetch(url, { headers: { 'User-Agent': 'Sabeel-build (github.com/M-goma/mawaqeety)' } });
      if (!r.ok) throw new Error(`HTTP ${r.status}`);
      return binary ? Buffer.from(await r.arrayBuffer()) : await r.json();
    } catch (e) {
      if (t >= 3) throw new Error(`${url}: ${e.message}`);
      console.error('  retry', url, e.message);
      await new Promise(r => setTimeout(r, 2000 * (t + 1)));
    }
  }
}

// The API groups ayat by the pages of the older (1405) Madinah print; the V2/V4 glyphs and their lines belong to the
// 1441 print, whose page breaks differ on a few pages. So words are taken by their own v2_page, from the API page
// and its neighbours. WORDS_DIR (optional) holds saved API answers p<N>.json.
const cache = {};
async function apiPage(p) {
  if (p < 1 || p > 604) return { verses: [] };
  if (cache[p]) return cache[p];
  const f = process.env.WORDS_DIR && path.join(process.env.WORDS_DIR, `p${p}.json`);
  cache[p] = f && fs.existsSync(f) ? JSON.parse(fs.readFileSync(f, 'utf8'))
    : await get(`${API}/verses/by_page/${p}?words=true&per_page=50&word_fields=code_v2,line_v2,v2_page,char_type_name`);
  return cache[p];
}
async function wordsOf(p) {
  const out = [];
  for (const q of [p - 1, p, p + 1])
    for (const v of (await apiPage(q)).verses)
      for (const w of v.words)
        if (w.v2_page === p) out.push({ key: v.verse_key, code: w.code_v2, line: w.line_v2, type: w.char_type_name });
  return out;
}

const esc = s => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');

function pageHtml(p, ws, names, basmala, font, plain, hafs) {
  const lines = {};
  for (const w of ws) (lines[w.line] ||= []).push(w);
  const queue = [...new Set(ws.filter(w => w.type === 'word' && w.key.endsWith(':1')).map(w => +w.key.split(':')[0]))];
  const headed = new Set(), rows = [];
  const last = p > 2 ? 15 : Math.max(...Object.keys(lines).map(Number));
  for (let n = 1; n <= last; n++) {
    if (lines[n]) {
      rows.push(`<div class="line full">${lines[n].map(w => `<span class="w${w.type === 'end' ? ' end' : ''}" data-k="${w.key}">${esc(w.code)}</span>`).join('')}</div>`);
      continue;
    }
    const s = queue[0];
    if (s === undefined) rows.push('<div class="line"></div>');
    else if (!headed.has(s)) {
      headed.add(s);
      rows.push(`<div class="head"><span>سورة ${names[s]}</span></div>`);
      if (s === 1 || s === 9) queue.shift();
    } else {
      rows.push(`<div class="bsm">${basmala}</div>`);
      queue.shift();
    }
  }
  return `<!doctype html><html dir=rtl><head><meta charset=utf-8><style>
@font-face{font-family:pg;src:url("file://${font}")}
@font-face{font-family:plain;src:url("file://${plain}")}
@font-face{font-family:hafs;src:url("file://${hafs}")}
html,body{margin:0;background:transparent}
.page{position:absolute;inset:40px 46px;display:flex;flex-direction:column;justify-content:space-between}
.page.opening{justify-content:center;gap:14px;inset:40px 150px}
.line{height:96px;display:flex;align-items:center;font-family:pg;font-size:52px;white-space:nowrap;color:#000}
.line.full{justify-content:space-between} .line.short{justify-content:center;gap:12px}
.w.end{font-family:plain;color:#000}
.head{height:80px;margin:8px 0;border:2px solid #b08d3c;border-radius:10px;box-shadow:inset 0 0 0 5px #fffdf5,inset 0 0 0 7px #1e6b4f;
display:flex;align-items:center;justify-content:center;background:#f3efe0}
.head span{font-family:hafs;font-size:40px;color:#1e4d3a;padding:0 40px;border-inline:3px double #b08d3c}
.bsm{height:96px;display:flex;align-items:center;justify-content:center;font-family:hafs;font-size:48px;color:#000}
</style></head><body><div class="page${p <= 2 ? ' opening' : ''}">${rows.join('')}</div></body></html>`;
}

(async () => {
  const [out, a, b] = process.argv.slice(2);
  const first = +(a || 1), last = +(b || 604);
  const quran = JSON.parse(fs.readFileSync(path.join(ROOT, 'mobile/assets/data/quran.json'), 'utf8'));
  const basmala = quran[0].v[0];
  const names = Object.fromEntries((await get(`${API}/chapters?language=ar`)).chapters.map(c => [c.id, c.name_arabic]));
  const hafs = path.join(ROOT, 'mobile/assets/fonts/qiraat/KFGQPC-Hafs-18.ttf');
  fs.mkdirSync(path.join(out, 'png'), { recursive: true });
  const boxesPath = path.join(out, 'mushaf_tajweed_ayahs.json');
  const all = fs.existsSync(boxesPath) ? JSON.parse(fs.readFileSync(boxesPath)) : { w: 1440, h: 2330, pages: Array.from({ length: 604 }, () => []) };
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'tj-'));
  const br = await chromium.launch();
  const pg = await br.newPage({ viewport: { width: CSS_W, height: CSS_H }, deviceScaleFactor: SCALE });
  for (let p = first; p <= last; p++) {
    const ws = await wordsOf(p);
    const font = path.join(tmp, `p${p}.ttf`), plain = path.join(tmp, `p${p}.plain.ttf`), hp = path.join(tmp, `${p}.html`);
    fs.writeFileSync(font, await get(FONT(p), true));
    fs.writeFileSync(plain, await get(FONT_PLAIN(p), true));
    fs.writeFileSync(hp, pageHtml(p, ws, names, basmala, font, plain, hafs));
    await pg.goto('file://' + hp);
    await pg.evaluate(() => document.fonts.ready);
    await pg.waitForTimeout(120);
    // Justify only lines that are nearly full; centre the rest (ends of surahs, opening pages).
    await pg.evaluate(() => document.querySelectorAll('.line.full').forEach(l => {
      const w = [...l.children].reduce((s, c) => s + c.getBoundingClientRect().width, 0);
      if (w < l.clientWidth * 0.8) { l.classList.remove('full'); l.classList.add('short'); }
    }));
    await pg.screenshot({ path: path.join(out, 'png', `${String(p).padStart(3, '0')}.png`), omitBackground: true });
    const words = await pg.evaluate(() => [...document.querySelectorAll('.w')].map(e => {
      const r = e.getBoundingClientRect(); return [e.dataset.k, r.left, r.top, r.right, r.bottom];
    }));
    // One rectangle per ayah and line, in image pixels.
    const ayahs = new Map();
    for (const [k, l, t, r, bt] of words) {
      if (!ayahs.has(k)) ayahs.set(k, new Map());
      const rows = ayahs.get(k), key = Math.round(t);
      const row = rows.get(key) || [l, t, r, bt];
      row[0] = Math.min(row[0], l); row[2] = Math.max(row[2], r);
      rows.set(key, row);
    }
    (all.starts ||= Array(604).fill(null))[p - 1] = ws.find(w => w.type === 'word').key.split(':').map(Number);
    all.pages[p - 1] = [...ayahs].map(([k, rows]) => {
      const [s, a] = k.split(':').map(Number);
      return [s, a, [...rows.values()].flatMap(([l, t, r, bt]) =>
        [Math.round((l - 4) * SCALE), Math.round((t + 6) * SCALE), Math.round((r + 4) * SCALE), Math.round((bt - 2) * SCALE)])];
    });
    for (const f of [font, plain, hp]) fs.unlinkSync(f);
    if (p % 20 === 0 || p === last) {
      fs.writeFileSync(boxesPath, JSON.stringify(all));
      console.log('page', p);
    }
  }
  await br.close();
})().catch(e => { console.error(e); process.exit(1); });
