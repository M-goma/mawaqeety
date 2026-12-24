#!/usr/bin/env python3
"""Adds "cues" to mobile/assets/data/adhan_voices.json: when each sung phrase of the adhan starts (seconds).

The animated adhan screen shows each phrase of the adhan while the muezzin sings it. A recording has 12 phrases
(takbir, takbir, shahada ×2, risala ×2, salah ×2, falah ×2, takbir, tahlil) or 14 for a Fajr recording (+ «الصلاة خير
من النوم» ×2). They are found from the sound alone: the loudness of the recording, its pauses (the muezzin breathes
between phrases), and the N-1 clearest pauses. A recording gets cues only when the split is clear (the screen shows
a phrase only when it is sure, otherwise the takbir alone):
  - exactly N phrases, none shorter than 2 s;
  - the N-1 pauses stand out (no other pause nearly as clear), or there are exactly N-1 pauses;
  - each phrase said twice has two takes of similar length (at most 3.3× apart), or, when there are exactly N-1
    pauses, a second take up to 6× longer (Egyptian muezzins lengthen the second take).

Usage: python3 tools/adhan_cues.py [cache_dir]   (downloads the recordings into cache_dir, default /tmp/adhan-cues)
Needs ffmpeg and numpy. Run it again after tools/build_adhan_catalog.py rebuilds the voice list.
"""
import json, os, subprocess, sys, urllib.parse, urllib.request

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VOICES = os.path.join(ROOT, 'mobile', 'assets', 'data', 'adhan_voices.json')
BASE = 'https://raw.githubusercontent.com/Kiwifu/adhan-mp3/main/'
HOP = 0.05  # seconds per loudness frame


def loudness(path, sr=8000):
    raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-ac', '1', '-ar', str(sr), '-f', 's16le', '-'],
                         capture_output=True, check=True).stdout
    x = np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768
    h = int(sr * HOP)
    n = len(x) // h
    db = 20 * np.log10(np.sqrt((x[:n * h].reshape(n, h) ** 2).mean(axis=1) + 1e-9))
    return np.convolve(db, np.ones(5) / 5, mode='same')  # smoothed over 0.25 s


def runs(mask):
    out, i = [], 0
    while i < len(mask):
        j = i
        while j < len(mask) and mask[j] == mask[i]:
            j += 1
        out.append((bool(mask[i]), i, j))
        i = j
    return out


def phrases(path, n):
    """[(start, end)] of the n phrases, or None when the split is not clear."""
    db = loudness(path)
    lo = np.percentile(db, 95) - 18  # quiet = 18 dB under the voice
    quiet = db < lo
    for q, a, b in runs(quiet):  # a short sound between pauses (breath, click, echo) is part of the pause
        if not q and (b - a) * HOP < 1.2:
            quiet[a:b] = True
    voiced = np.where(~quiet)[0]
    if len(voiced) == 0:
        return None
    first, last = voiced[0], voiced[-1]
    gaps = [(a, b) for q, a, b in runs(quiet) if q and a > first and b < last and (b - a) * HOP >= 0.25]
    if len(gaps) < n - 1:
        return None
    score = lambda g: (g[1] - g[0]) * HOP * (lo - db[g[0]:g[1]].mean() + 3)
    gaps.sort(key=score, reverse=True)
    if len(gaps) > n - 1 and score(gaps[n - 2]) < 2.0 * score(gaps[n - 1]):
        return None
    exact = len(gaps) == n - 1
    chosen = sorted(gaps[:n - 1])
    starts = [first] + [b for a, b in chosen]
    ends = [a for a, b in chosen] + [last]
    segs = [(s * HOP, e * HOP) for s, e in zip(starts, ends)]
    d = [e - s for s, e in segs]
    if min(d) < 2.0:
        return None
    pairs = [(0, 1), (2, 3), (4, 5), (6, 7), (8, 9)] + ([(10, 11)] if n == 14 else [])
    for a, b in pairs:
        r = max(d[a], d[b]) / min(d[a], d[b])
        # A longer second take (the Egyptian style) is fine when the pauses are unmistakable.
        if r > 3.3 and not (exact and d[b] > d[a] and r <= 6):
            return None
    return segs


def main():
    cache = sys.argv[1] if len(sys.argv) > 1 else '/tmp/adhan-cues'
    os.makedirs(cache, exist_ok=True)
    voices = json.load(open(VOICES, encoding='utf-8'))
    found = 0
    for v in voices:
        path = os.path.join(cache, v['id'] + '.mp3')
        if not os.path.exists(path) or os.path.getsize(path) < 50_000:
            urllib.request.urlretrieve(BASE + urllib.parse.quote(v['file']), path)
        segs = phrases(path, 14 if v['fajr'] else 12)
        if segs:
            v['cues'] = [round(s, 1) for s, e in segs]
            found += 1
        else:
            v.pop('cues', None)
    with open(VOICES, 'w', encoding='utf-8') as f:
        json.dump(voices, f, ensure_ascii=False)
    print(f'cues for {found} of {len(voices)} recordings')


if __name__ == '__main__':
    main()
