import html, re, sys
def body(path):
    t = open(path, encoding='utf-8', errors='ignore').read()
    m = re.search(r"<div class=\"bookcontent-dic\" id='pagebody'[^>]*>(.*?)<div class=\"bookcontent-dic\" id='pagebody_thaskeel'", t, re.S)
    if not m: return ''
    b = re.sub(r'<span class="hadithatt".*?</span>', '', m.group(1), flags=re.S)
    b = re.sub(r'<br\s*/?>', '\n', b)
    b = html.unescape(re.sub(r'<[^>]+>', '', b))
    b = re.sub(r'nindex\.php\?page=[\w&=;.%-]*?(?:ids|ayano|link|LINKID)=[\d_]+', '', b)
    b = re.sub(r"',\s*WIDTH.*?UnTip\(\)\">", '', b, flags=re.S)
    b = re.sub(r'\[ ص: \d+ \]', '', b)
    b = re.sub(r'[ \t]+', ' ', b)
    return '\n'.join(l.strip() for l in b.split('\n') if l.strip())
if __name__ == '__main__':
    import json
    out = {}
    for p in sys.argv[2:]:
        n = int(re.search(r'p(\d+)\.html', p).group(1)); out[n] = body(p)
    json.dump(out, open(sys.argv[1], 'w', encoding='utf-8'), ensure_ascii=False)
