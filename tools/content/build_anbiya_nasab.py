# Prophets' lineages: verbatim quotes cut from al-Bidaya wa al-Nihaya (islamweb book 59) and the Quran (quran.json).
import json, re, sys
bid = json.load(open(sys.argv[1], encoding='utf-8'))
quran = json.load(open(sys.argv[2], encoding='utf-8'))
URL = 'https://www.islamweb.net/ar/library/content/59/{}/'
def clean(s):
    s = re.sub(r'nindex\.php\?page=\S*?(?:link|ayano)=[\d_]+', '', s)
    s = re.sub(r'\s+', ' ', s.replace('\n', ' ')).strip()
    return s
def cut(n, start, end):
    t = clean(bid[str(n)])
    i = t.find(start); assert i >= 0, (n, start)
    j = t.find(end, i); assert j >= 0, (n, end)
    return t[i:j + len(end)]
def aya(s, a):
    return {'text': quran[s - 1]['v'][a - 1], 'ref': f"{quran[s - 1]['name']} {a}"}
B = 'البداية والنهاية لابن كثير'
P = []
def add(id, name, parent, lineage, src_page=None, title=None, notes=(), quran_refs=(), hadith=None):
    P.append({'id': id, 'name': name, 'parent': parent, 'lineage': lineage, 'notes': list(notes),
              'quran': [aya(*r) for r in quran_refs], 'hadith': hadith,
              'source': {'label': f'{B}، {title}', 'url': URL.format(src_page)} if src_page else None})
nuh = cut(20, 'هو نوح بن لامك', 'أبي البشر عليه السلام')
add('adam', 'آدم', None, cut(14, 'فيأتون آدم فيقولون أنت أبو البشر', 'خلقك الله بيده'), 14, 'باب ما ورد في خلق آدم', quran_refs=[(2, 30)])
add('idris', 'إدريس', 'adam', cut(19, 'فإدريس عليه السلام قد أثنى الله عليه', 'وهو في عمود نسب رسول الله صلى الله عليه وسلم'), 19, 'ذكر إدريس عليه السلام',
    notes=[nuh], quran_refs=[(19, 56), (19, 57)])
add('nuh', 'نوح', 'idris', nuh, 20, 'قصة نوح عليه السلام')
add('hud', 'هود', 'nuh', cut(25, 'وهو هود بن شالخ', 'ذكره ابن جرير'), 25, 'قصة هود عليه السلام')
add('salih', 'صالح', 'nuh', cut(26, 'وهو عبد الله ورسوله صالح بن', 'بن سام بن نوح'), 26, 'قصة صالح عليه السلام')
add('ibrahim', 'إبراهيم', 'nuh', cut(28, 'هو إبراهيم بن تارخ', 'بن نوح عليه السلام . هذا نص أهل الكتاب في كتابهم'), 28, 'قصة إبراهيم الخليل عليه السلام')
add('lut', 'لوط', 'ibrahim', cut(28, 'وانطلق تارخ بابنه إبراهيم', 'وابن أخيه لوط بن هاران'), 28, 'قصة إبراهيم الخليل عليه السلام', quran_refs=[(29, 26)])
add('ismail', 'إسماعيل', 'ibrahim', cut(43, 'إسماعيل بكر إبراهيم الخليل', 'من هاجر القبطية المصرية'), 43, 'ذكر إسماعيل عليه السلام', quran_refs=[(14, 39)])
add('ishaq', 'إسحاق', 'ibrahim', cut(44, 'قد قدمنا أنه ولد ولأبيه مائة سنة', 'بأربع عشرة سنة'), 44, 'ذكر إسحاق بن إبراهيم عليهما السلام', quran_refs=[(37, 112)])
add('yaqub', 'يعقوب', 'ishaq', cut(44, 'والثاني خرج وهو آخذ بعقب أخيه', 'الذي ينتسب إليه بنو إسرائيل'), 44, 'ذكر إسحاق بن إبراهيم عليهما السلام', quran_refs=[(11, 71)])
add('yusuf', 'يوسف', 'yaqub', cut(45, 'عن ابن عمر أن رسول الله صلى الله عليه وسلم قال : الكريم ابن الكريم', 'انفرد به البخاري'), 45, 'قصة يوسف عليه السلام')
add('ayyub', 'أيوب', 'ishaq', cut(46, 'وهو أيوب بن موص', 'والمشهور الأول لأنه من ذرية إبراهيم'), 46, 'قصة أيوب عليه السلام', quran_refs=[(6, 84)])
add('shuayb', 'شعيب', 'ibrahim', cut(42, 'وشعيب نبيهم هو ابن ميكيل', 'وقيل : غير ذلك في نسبه'), 42, 'قصة مدين قوم شعيب عليه السلام')
add('musa', 'موسى', 'yaqub', cut(52, 'وهو موسى بن عمران', 'بن إبراهيم ، عليهم السلام'), 52, 'قصة موسى الكليم عليه السلام')
add('harun', 'هارون', 'musa', cut(52, 'ومن عليه بأن جعل أخاه هارون نبيا', 'هارون نبيا'), 52, 'قصة موسى الكليم عليه السلام', quran_refs=[(19, 53)])
add('dhulkifl', 'ذو الكفل', None, cut(46, 'وقام بالأمر بعده ولده بشر بن أيوب', 'فالله أعلم'), 46, 'قصة أيوب عليه السلام', quran_refs=[(21, 85)])
add('dawud', 'داود', 'yaqub', cut(75, 'هو داود بن إيشا', 'بن إبراهيم الخليل'), 75, 'قصة داود عليه السلام')
add('sulaiman', 'سليمان', 'dawud', cut(77, 'قال الحافظ ابن عساكر : هو سليمان بن داود', 'نبي الله ، ابن نبي الله'), 77, 'قصة سليمان بن داود عليهما السلام', quran_refs=[(27, 16)])
add('ilyas', 'إلياس', 'harun', cut(70, 'قال علماء النسب : هو إلياس بن تسبي', 'بن العيزار بن هارون بن عمران'), 70, 'قصة إلياس عليه السلام')
add('alyasa', 'اليسع', 'yusuf', cut(72, 'اليسع; وهو : الأسباط بن عدي', 'ابن عم إلياس النبي ، عليهما السلام'), 72, 'قصة اليسع عليه السلام')
add('yunus', 'يونس', None, cut(51, 'وقال البخاري أيضا : حدثنا حفص بن عمر', 'ورواه أحمد ، ومسلم ، وأبو داود ، من حديث شعبة به'), 51, 'فضل يونس عليه السلام')
add('zakariya', 'زكريا', 'sulaiman', cut(86, 'زكريا بن حنا ويقال', 'من بني إسرائيل'), 86, 'قصة زكريا ويحيى عليهما السلام')
add('yahya', 'يحيى', 'zakariya', None, None, None, quran_refs=[(19, 7)])
add('isa', 'عيسى', 'sulaiman', cut(88, 'والمراد بعمران هذا والد مريم', 'بن رحبعام بن سليمان بن داود'), 88, 'قصة مريم والبشارة بعيسى', quran_refs=[(3, 45)])
add('muhammad', 'محمد ﷺ', 'ismail', None, None, None)
for p in P:
    if p['lineage']:
        # al-Bidaya writes the ages of Ibrahim's forefathers (from the People of the Book) after their names: dropped.
        p['lineage'] = re.sub(r' " \d+ "', '', p['lineage']).strip()
json.dump({'source': B, 'sourceUrl': 'https://www.islamweb.net/ar/library/content/59/', 'prophets': P},
          open(sys.argv[3], 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(len(P))
