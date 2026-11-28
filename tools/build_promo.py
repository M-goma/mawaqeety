#!/usr/bin/env python3
"""Builds the silent promo video mobile/web/guide/sabeel-promo.mp4 (1080x1920, ~50 s) from app screenshots.

Each scene is a slide (Arabic caption + the screenshot in a phone frame) rendered with Playwright/Chromium, so the
Arabic text is shaped correctly; ffmpeg then adds a slow zoom/pan per scene and cross-fades between them.

  python3 tools/build_promo.py --shots DIR      # DIR/<name>.png: 393x805 @2x screenshots (see tools/build_guide.py)

The video has no audio track. To add the narration (tools/promo_narration.txt) later, record it as promo_voice.mp3
and run tools/make_promo.sh.
"""
import argparse
import base64
import json
import os
import subprocess
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'mobile', 'web', 'guide', 'sabeel-promo.mp4')
FONTS = os.path.join(ROOT, 'mobile', 'assets', 'fonts')
LOGO = os.path.join(ROOT, 'mobile', 'assets', 'images', 'logo.png')
FPS, FADE = 30, 0.6

# (screenshots, caption, sub-caption, seconds). No screenshot = a title card.
SCENES = [
    ([], 'سبيل – رفيق المسلم', 'مواقيت · قرآن · سيرة · أذكار', 4.0),
    (['home'], 'رئيسية على ذوقك', 'الصلاة القادمة وحصاد يومك واختصاراتك', 4.4),
    (['customize'], 'خصّصها كما تحب', 'اختر الأقسام ورتّبها، وحتى ٩ اختصارات', 4.2),
    (['adhan'], 'الأذان كاملًا أو تنبيه صوتي', 'بصوت المنشاوي… أو تنبيه قصير بصوت مازن', 4.6),
    (['sabeel_adhan'], 'اسأل «سبيل»', 'يجيب من محتوى التطبيق… وعن طريقة استخدامه', 5.0),
    (['seerah'], 'السيرة النبوية', 'من المولد إلى الوفاة على خط زمني', 4.2),
    (['ghazawat'], 'الغزوات بصوت مازن', 'نزّلها واستمع إليها دون إنترنت', 4.4),
    (['atlas'], 'أطلس الأنبياء', 'أماكن القصص والسيرة على الخريطة', 4.0),
    (['hifz'], 'مساعد الحفظ', 'كرّر الآيات واختبر نفسك وراجع في موعدك', 4.2),
    (['arbaeen', 'fiqh'], 'الأربعون وفقه العبادات', 'كل نص بمصدره', 4.4),
    (['hajj'], 'دليل الحج والعمرة', 'خطوة بخطوة مع الأدعية والخريطة', 4.2),
    (['planner'], 'مخطط اليوم الذكي', 'مهامك مرتّبة تلقائيًا حول الصلوات', 4.4),
    ([], 'سبيل – رفيق المسلم', 'على Google Play · بلا إعلانات · بياناتك على جهازك', 7.6),
]


def data_url(path, mime):
    with open(path, 'rb') as f:
        return f'data:{mime};base64,' + base64.b64encode(f.read()).decode()


def slide_html(shots, title, sub, shot_dir):
    font = lambda w: data_url(os.path.join(FONTS, f'Cairo-{w}.ttf'), 'font/ttf')
    css = f"""
@font-face {{ font-family: Cairo; src: url({font('Regular')}); }}
@font-face {{ font-family: Cairo; font-weight: 700; src: url({font('Bold')}); }}
html, body {{ margin: 0; width: 1080px; height: 1920px; overflow: hidden; }}
body {{ font-family: Cairo; direction: rtl; color: #fff;
  background: radial-gradient(120% 70% at 50% 0%, #1d5a8a 0%, #0b2a4a 45%, #07152a 100%); position: relative; }}
body::after {{ content: ''; position: absolute; inset: 0; background:
  radial-gradient(60% 30% at 80% 100%, #0e7a5555, transparent 70%), radial-gradient(40% 20% at 10% 60%, #e9c75a18, transparent 70%); }}
.cap {{ position: absolute; top: 120px; left: 60px; right: 60px; text-align: center; z-index: 2; }}
.cap h1 {{ margin: 0; font-size: 84px; line-height: 1.25; font-weight: 700; text-shadow: 0 6px 24px #0008; }}
.cap p {{ margin: 18px 0 0; font-size: 44px; color: #e9c75a; line-height: 1.4; }}
.phones {{ position: absolute; top: 440px; left: 0; right: 0; display: flex; justify-content: center; gap: 40px; z-index: 2; }}
.phone {{ width: 640px; border-radius: 64px; padding: 18px; background: #0b1424; box-shadow: 0 40px 90px #000a, 0 0 0 3px #2b4466 inset; }}
.phones.two .phone {{ width: 470px; border-radius: 52px; padding: 14px; margin-top: 60px; }}
.phones.two .phone:first-child {{ transform: rotate(4deg) translateY(30px); }}
.phones.two .phone:last-child {{ transform: rotate(-4deg); }}
.phone img {{ width: 100%; display: block; border-radius: 48px; }}
.title {{ position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; z-index: 2; text-align: center; }}
.title img {{ width: 300px; height: 300px; border-radius: 70px; box-shadow: 0 30px 80px #000c; }}
.title h1 {{ font-size: 104px; margin: 60px 0 0; font-weight: 700; }}
.title p {{ font-size: 46px; color: #e9c75a; margin: 16px 60px 0; line-height: 1.5; }}
"""
    if shots:
        imgs = ''.join(f'<div class="phone"><img src="{data_url(os.path.join(shot_dir, s + ".png"), "image/png")}"></div>' for s in shots)
        body = (f'<div class="cap"><h1>{title}</h1><p>{sub}</p></div>'
                f'<div class="phones{" two" if len(shots) > 1 else ""}">{imgs}</div>')
    else:
        body = f'<div class="title"><img src="{data_url(LOGO, "image/png")}"><h1>{title}</h1><p>{sub}</p></div>'
    return f'<!doctype html><html lang="ar"><head><meta charset="utf-8"><style>{css}</style></head><body>{body}</body></html>'


def render_slides(shot_dir, tmp):
    pages = []
    for i, (shots, title, sub, _) in enumerate(SCENES):
        p = os.path.join(tmp, f's{i:02d}.html')
        with open(p, 'w', encoding='utf-8') as f:
            f.write(slide_html(shots, title, sub, shot_dir))
        pages.append(p)
    js = f"""
const {{ chromium }} = require('playwright');
(async () => {{
  const b = await chromium.launch();
  const p = await b.newPage({{ viewport: {{ width: 1080, height: 1920 }}, deviceScaleFactor: 2 }});
  for (const f of {json.dumps(pages)}) {{
    await p.goto('file://' + f);
    await p.evaluate(() => document.fonts.ready);
    await p.waitForTimeout(150);
    await p.screenshot({{ path: f.replace('.html', '.png') }});
  }}
  await b.close();
}})();"""
    subprocess.run(['node', '-e', js], check=True, timeout=300)
    return [p.replace('.html', '.png') for p in pages]


def encode(slides):
    args, chains = ['ffmpeg', '-y', '-hide_banner', '-loglevel', 'error'], []
    for i, (png, scene) in enumerate(zip(slides, SCENES)):
        d = scene[3]
        n = int(round(d * FPS))
        args += ['-i', png]  # one frame; zoompan makes the n frames of the scene
        # Slow zoom (in on even scenes, out on odd ones) with a slight drift; the 2x slides keep it smooth.
        z = f"1+0.08*on/{n}" if i % 2 == 0 else f"1.08-0.08*on/{n}"
        drift = '0.45' if i % 3 else '0.55'
        chains.append(f"[{i}:v]zoompan=z='{z}':x='(iw-iw/zoom)*{drift}':y='(ih-ih/zoom)*0.4':d={n}:s=1080x1920:fps={FPS},"
                      f"setsar=1,format=yuv420p[v{i}]")
    t, last = 0.0, 'v0'
    for i in range(1, len(SCENES)):
        t += SCENES[i - 1][3] - FADE
        out = f'x{i}'
        chains.append(f'[{last}][v{i}]xfade=transition={"fade" if i % 2 else "smoothleft"}:duration={FADE}:offset={t:.3f}[{out}]')
        last = out
    chains.append(f'[{last}]fade=t=out:st={t + SCENES[-1][3] - 0.8:.3f}:d=0.8[vout]')
    args += ['-filter_complex', ';'.join(chains), '-map', '[vout]', '-an', '-c:v', 'libx264', '-preset', 'slow',
             '-crf', '24', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', '-r', str(FPS), OUT]
    subprocess.run(args, check=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--shots', required=True, help='folder of <name>.png app screenshots')
    a = ap.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        encode(render_slides(os.path.abspath(a.shots), tmp))
    total = sum(s[3] for s in SCENES) - FADE * (len(SCENES) - 1)
    print(f'{OUT}: {total:.1f} s, {os.path.getsize(OUT) / 1e6:.1f} MB')


if __name__ == '__main__':
    main()
