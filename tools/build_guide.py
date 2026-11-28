#!/usr/bin/env python3
"""Builds the illustrated web guide (mobile/web/guide/index.html) from mobile/assets/data/help.json.

help.json is the single source of the app's how-to help: «سبيل» answers from it in the app, and this script turns
the same entries into the guide, so the two never drift. Sections follow the groups of help.json (the bands of the
«المزيد» page). An entry with "img" shows mobile/web/guide/img/<img>.jpg.

  python3 tools/build_guide.py                 # rebuild index.html from help.json
  python3 tools/build_guide.py --shots DIR     # also convert DIR/<name>.png screenshots (393x805 @2x) to img/<name>.jpg
  python3 tools/build_guide.py --pdf           # also print the page to sabeel-guide.pdf (Playwright + Chromium)

Screenshots: build the web app (flutter build web --no-web-resources-cdn), serve build/web, and capture each page
at 393x805 @2x with Playwright (open pages through a temporary debug route; never commit it).
"""
import argparse
import html
import json
import os
import subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HELP = os.path.join(ROOT, 'mobile', 'assets', 'data', 'help.json')
GUIDE = os.path.join(ROOT, 'mobile', 'web', 'guide')
IMG = os.path.join(GUIDE, 'img')

AR_DIGITS = str.maketrans('0123456789', '٠١٢٣٤٥٦٧٨٩')

CSS = """
  @font-face { font-family: Cairo; src: url(../assets/assets/fonts/Cairo-Regular.ttf); font-display: swap; }
  @font-face { font-family: Cairo; font-weight: 700; src: url(../assets/assets/fonts/Cairo-Bold.ttf); font-display: swap; }
  :root { --bg: #f7f3ea; --ink: #1d2a3a; --muted: #5d6b7c; --em: #0e7a55; --gold: #9a7614; --card: #fff; --line: #e6dfcf; --chip: #efe7d4; }
  @media (prefers-color-scheme: dark) {
    :root { --bg: #07152a; --ink: #eef4fa; --muted: #93a7c2; --em: #20c08a; --gold: #e9c75a; --card: #0f2544; --line: #1d3a62; --chip: #16325a; }
  }
  * { box-sizing: border-box; }
  html { scroll-behavior: smooth; }
  body { margin: 0; background: var(--bg); color: var(--ink); font-family: Cairo, "Segoe UI", Tahoma, sans-serif; line-height: 1.85; }
  img { max-width: 100%; }
  header { text-align: center; padding: 30px 16px 22px; background: linear-gradient(160deg, #1d5a8a, #0b2a4a 55%, #07152a); color: #fff; }
  header img.logo { width: 84px; height: 84px; border-radius: 20px; box-shadow: 0 8px 20px #0008; }
  header h1 { margin: 6px 0 0; font-size: 32px; }
  header p { margin: 2px 0 0; color: #e9c75a; }
  .wrap { max-width: 1040px; margin: 0 auto; padding: 18px 16px 60px; }
  .intro { display: grid; grid-template-columns: minmax(0, 1fr) auto; gap: 22px; align-items: center; background: var(--card);
           border: 1px solid var(--line); border-radius: 18px; padding: 18px 20px; margin: 14px 0; }
  .intro video { width: 230px; border-radius: 18px; box-shadow: 0 10px 24px #0005; display: block; }
  .intro .ask { background: var(--chip); border-radius: 12px; padding: 8px 12px; margin: 10px 0 0; }
  .toc { display: flex; flex-wrap: wrap; gap: 8px; justify-content: center; margin: 16px 0 4px; }
  .toc a { text-decoration: none; color: var(--ink); background: var(--card); border: 1px solid var(--line); border-radius: 18px; padding: 2px 14px; font-size: 14px; }
  .band { display: flex; align-items: center; gap: 10px; margin: 34px 0 6px; padding: 10px 16px; border-radius: 14px;
          background: linear-gradient(135deg, #0e7a55, #0b4a5f); color: #fff; break-after: avoid; }
  .band h2 { margin: 0; font-size: 21px; }
  .band .n { background: #e9c75a; color: #07152a; border-radius: 50%; width: 30px; height: 30px; display: inline-flex; align-items: center; justify-content: center; font-weight: 700; }
  .gintro { color: var(--muted); margin: 4px 4px 10px; }
  .shots { display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 14px; margin-bottom: 14px; }
  .shots.wide { grid-template-columns: repeat(auto-fill, minmax(440px, 1fr)); }
  .card { background: var(--card); border: 1px solid var(--line); border-radius: 16px; padding: 14px 16px; box-shadow: 0 8px 20px #0000000f; break-inside: avoid; }
  .card.img { display: grid; grid-template-columns: minmax(0, 1fr) 170px; gap: 14px; align-items: start; }
  .card.img img { width: 170px; height: auto; border-radius: 14px; box-shadow: 0 6px 14px #00000040; display: block; }
  .card h3 { margin: 0; font-size: 17.5px; color: var(--em); line-height: 1.5; }
  .where { display: inline-block; margin: 4px 0 6px; font-size: 13px; color: var(--muted); background: var(--chip); border-radius: 10px; padding: 0 10px; }
  ol { margin: 4px 0 0; padding-inline-start: 22px; }
  li { margin: 2px 0; font-size: 15px; }
  .say { margin-top: 6px; font-size: 12.5px; color: var(--gold); }
  footer { text-align: center; color: var(--muted); font-size: 14px; margin-top: 30px; }
  footer a, .intro a { color: var(--em); font-weight: 700; }
  @media (max-width: 720px) {
    header h1 { font-size: 26px; }
    .intro { grid-template-columns: minmax(0, 1fr); }
    .intro video { width: 100%; max-width: 300px; margin: 0 auto; }
    .shots, .shots.wide { grid-template-columns: minmax(0, 1fr); }
    .card.img { grid-template-columns: minmax(0, 1fr) 118px; }
    .card.img img { width: 118px; }
  }
  @media print {
    @page { size: A4; margin: 12mm; }
    :root { --bg: #fff; --ink: #1d2a3a; --muted: #5d6b7c; --em: #0e7a55; --gold: #9a7614; --card: #fff; --line: #ddd; --chip: #f1ece0; }
    body { font-size: 12px; }
    header { -webkit-print-color-adjust: exact; print-color-adjust: exact; padding: 16px; }
    .band { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
    .toc, .intro video, .noprint { display: none; }
    .card { box-shadow: none; }
    .shots, .shots.wide { grid-template-columns: 1fr 1fr; }
  }
"""


def esc(s):
    return html.escape(s, quote=True)


def card(e, have_img):
    img = e.get('img')
    has = img and img in have_img
    steps = ''.join(f'<li>{esc(s)}</li>' for s in e['steps'])
    ask = e['keywords'][0] if e['keywords'] else e['title']
    body = (f'<div><h3>{esc(e["title"])}</h3><span class="where">📍 {esc(e["where"])}</span>'
            f'<ol>{steps}</ol><div class="say">اسأل سبيل: «{esc(ask)}»</div></div>')
    if has:
        return (f'<article class="card img" id="{esc(e["id"])}">{body}'
                f'<img src="img/{esc(img)}.jpg" alt="{esc(e["title"])}" loading="lazy" width="393" height="805"></article>')
    return f'<article class="card" id="{esc(e["id"])}">{body}</article>'


def build(data):
    have_img = {f[:-4] for f in os.listdir(IMG) if f.endswith('.jpg')} if os.path.isdir(IMG) else set()
    groups = data['groups']
    entries = data['entries']
    toc = ''.join(f'<a href="#g-{esc(g["id"])}">{esc(g["title"])}</a>' for g in groups)
    parts = []
    for i, g in enumerate(groups, 1):
        es = [e for e in entries if e['group'] == g['id']]
        if not es:
            continue
        # Entries with a screenshot first (two per row), the short ones after (three per row).
        shot = [e for e in es if e.get('img') in have_img]
        text = [e for e in es if e.get('img') not in have_img]
        grids = ''.join(f'<div class="shots{cls}">{"".join(card(e, have_img) for e in lst)}</div>'
                        for cls, lst in ((' wide', shot), ('', text)) if lst)
        parts.append(f'<div class="band" id="g-{esc(g["id"])}"><span class="n">{str(i).translate(AR_DIGITS)}</span>'
                     f'<h2>{esc(g["title"])}</h2></div><p class="gintro">{esc(g.get("intro", ""))}</p>{grids}')
    count = str(len(entries)).translate(AR_DIGITS)
    return f"""<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>دليل سبيل – رفيق المسلم</title>
<meta name="description" content="دليل مصوّر لتطبيق سبيل – رفيق المسلم: المواقيت والأذان، والمصحف والتفاسير ومساعد الحفظ، والسيرة والغزوات بصوت مازن، والأطلس، والأربعون النووية، وفقه العبادات، وحصن المسلم، ودليل الحج والعمرة، والمسابقات، ومخطط اليوم، وتخصيص الصفحة الرئيسية.">
<!-- Generated by tools/build_guide.py from mobile/assets/data/help.json — do not edit by hand. -->
<style>{CSS}</style>
</head>
<body>
<header>
  <img class="logo" src="../icons/Icon-192.png" alt="">
  <h1>دليل سبيل – رفيق المسلم</h1>
  <p>كل صفحة في التطبيق: أين تجدها، وكيف تستخدمها في خطوات قصيرة</p>
</header>
<div class="wrap">
  <div class="intro">
    <div>
      <p>«سبيل» رفيقك اليومي: مواقيت الصلاة والأذان، والقرآن بتفاسيره، والسيرة والغزوات، والأذكار وحصن المسلم، ومخطط ليومك حول الصلوات — وأغلبه يعمل دون إنترنت، وبياناتك تبقى على جهازك.</p>
      <p class="ask">💡 لا تحتاج إلى حفظ هذا الدليل: اسأل «سبيل» في التطبيق «ازاي أغير صوت الأذان» أو «فين مواقيت الشهر» فيعرض لك الخطوات وزر «افتح».</p>
      <p class="noprint"><a href="sabeel-guide.pdf">⬇ تنزيل الدليل PDF</a> · <a href="../privacy.html">سياسة الخصوصية</a></p>
    </div>
    <video src="sabeel-promo.mp4" poster="img/home.jpg" controls playsinline preload="none"></video>
  </div>
  <nav class="toc">{toc}</nav>
  {''.join(parts)}
  <footer>
    {count} شرحًا من «طريقة الاستخدام» نفسها التي يجيب منها «سبيل» داخل التطبيق.<br>
    سبيل – رفيق المسلم — صدقة جارية. نسأل الله أن ينفع به.<br>
    <a href="../">افتح التطبيق على الويب</a> · <a href="../privacy.html">سياسة الخصوصية</a>
  </footer>
</div>
</body>
</html>
"""


def convert_shots(src):
    from PIL import Image
    os.makedirs(IMG, exist_ok=True)
    for f in sorted(os.listdir(src)):
        if not f.endswith('.png'):
            continue
        im = Image.open(os.path.join(src, f)).convert('RGB')
        im = im.resize((540, round(im.height * 540 / im.width)), Image.LANCZOS)
        im.save(os.path.join(IMG, f[:-4] + '.jpg'), 'JPEG', quality=74, optimize=True, progressive=True)


def serve(port):
    """Serves mobile/web as deployed, with the app's fonts at assets/assets/fonts/ (where the web build puts them)."""
    import functools
    import http.server
    import threading
    web, fonts = os.path.join(ROOT, 'mobile', 'web'), os.path.join(ROOT, 'mobile', 'assets', 'fonts')

    class Handler(http.server.SimpleHTTPRequestHandler):
        def translate_path(self, path):
            if path.startswith('/assets/assets/fonts/'):
                return os.path.join(fonts, os.path.basename(path.split('?')[0]))
            return super().translate_path(path)

        def log_message(self, *a):
            pass

    srv = http.server.ThreadingHTTPServer(('127.0.0.1', port), functools.partial(Handler, directory=web))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv


def make_pdf():
    port = 8144
    srv = serve(port)
    try:
        js = f"""
const {{ chromium }} = require('playwright');
(async () => {{
  const b = await chromium.launch();
  const p = await b.newPage();
  await p.goto('http://127.0.0.1:{port}/guide/', {{ waitUntil: 'load', timeout: 60000 }});
  await p.evaluate(async () => {{
    const imgs = [...document.images];
    imgs.forEach(i => {{ i.loading = 'eager'; }});
    await Promise.all(imgs.map(i => i.complete ? 0 : new Promise(r => {{ i.onload = i.onerror = r; }})));
    await document.fonts.ready;
  }});
  await p.emulateMedia({{ media: 'print' }});
  await p.pdf({{ path: {json.dumps(os.path.join(GUIDE, 'sabeel-guide.pdf'))}, format: 'A4', printBackground: true }});
  await b.close();
}})();"""
        subprocess.run(['node', '-e', js], check=True, timeout=180)
    finally:
        srv.shutdown()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--shots', help='folder of <img>.png screenshots to convert to img/<img>.jpg')
    ap.add_argument('--pdf', action='store_true', help='also write sabeel-guide.pdf')
    a = ap.parse_args()
    with open(HELP, encoding='utf-8') as f:
        data = json.load(f)
    if a.shots:
        convert_shots(a.shots)
    with open(os.path.join(GUIDE, 'index.html'), 'w', encoding='utf-8') as f:
        f.write(build(data))
    used = {e['img'] for e in data['entries'] if e.get('img')}
    missing = sorted(used - {f[:-4] for f in os.listdir(IMG) if f.endswith('.jpg')})
    if missing:
        print('missing screenshots:', ', '.join(missing))
    if a.pdf:
        make_pdf()
    print('guide built:', len(data['entries']), 'entries')


if __name__ == '__main__':
    main()
