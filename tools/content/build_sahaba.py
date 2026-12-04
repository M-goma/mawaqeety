# Build companions' biographies (opening of each entry in Siyar, verbatim) -> JSON. python3 -I siyar_build.py SIYAR_JSONL FIRST_DIR OUT
import html, json, re, sys, os
rows = sorted((json.loads(l) for l in open(sys.argv[1], encoding='utf-8')), key=lambda r: r['n'])
cats = {'الصحابة رضوان الله عليهم': 'kibar', 'ومن صغار الصحابة': 'sighar', 'ومن بقايا صغار الصحابة': 'sighar'}
groups = {'السابقون الأولون', 'شهداء يوم أحد', 'شهداء بدر', 'شهداء يوم الرجيع', 'شهداء بئر معونة', 'أعيان البدريين', 'شهداء أجنادين واليرموك', 'كسرى'}
ISNAD = re.compile(r'(حدثنا|أخبرنا|أنبأنا|أخبرنيه|حدثني|أخبرني|قرأت على|سمعت|: عن |، عن [^،]+، عن )')
NARR = re.compile(r'^(روى عنه|حدث عنه|وروى عنه|روى عنها|حدث عنها|حدثت عنه|وحدث عنه|له في|وله في|روي له|وحديثه)')
def body(path):
    t = open(path, encoding='utf-8', errors='ignore').read()
    m = re.search(r"<div class=\"bookcontent-dic\" id='pagebody'[^>]*>(.*?)<div class=\"bookcontent-dic\" id='pagebody_thaskeel'", t, re.S)
    if not m: return ''
    b = m.group(1)
    b = re.sub(r'<span class="hadithatt".*?</span>', '', b, flags=re.S)
    b = re.sub(r'<br\s*/?>', '\n', b)
    b = html.unescape(re.sub(r'<[^>]+>', '', b))
    b = re.sub(r'nindex\.php\?page=[\w&=;.%-]*?(?:ids|ayano|link|LINKID)=[\d_]+', '', b)
    b = re.sub(r"',\s*WIDTH.*?UnTip\(\)\">", '', b, flags=re.S)
    b = re.sub(r'\[ ص: \d+ \]', '', b)
    b = re.sub(r'[ \t]+', ' ', b)
    return '\n'.join(l.strip() for l in b.split('\n') if l.strip())
SIGLA = re.compile(r'\s*\(\s*(?:ع|خ|م|د|ت|س|ق|4|خ م|د ت|م ، ق|خ ، م|م ، ت|د ، س|[خمدتسق4](?:\s*،\s*[خمدتسق4])*)\s*\)')
out, last = [], None
for r in rows:
    t = r['title'].rsplit('- الجزء', 1)[0]
    cat, _, name = t.partition(' - ')
    if cat not in cats or name == last: continue
    last = name
    if name in groups: continue
    p = os.path.join(sys.argv[2], f"p{r['n']}.html")
    lines = body(p).split('\n') if os.path.exists(p) else []
    if not lines: continue
    head = SIGLA.sub('', lines[0]).strip()
    keep, size, cut = [], 0, False
    for l in lines[1:]:
        if ISNAD.search(l) or l.startswith('قلت') and size > 200:
            cut = True; break
        if NARR.match(l):
            cut = True; continue
        l = SIGLA.sub('', l)
        keep.append(l); size += len(l)
        if size > 650: cut = True; break
    if size < 60: continue
    # Listed only to tell apart two people of the same name («ذكرته للتمييز»): not a companion's entry.
    if any('للتمييز' in l for l in keep): continue
    out.append({'id': f"s{r['n']}", 'name': name, 'head': head, 'bio': keep, 'more': cut, 'group': cats[cat],
                'url': f"https://www.islamweb.net/ar/library/content/60/{r['n']}/"})
json.dump(out, open(sys.argv[3], 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
print(len(out))
