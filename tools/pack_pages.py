#!/usr/bin/env python3
"""Shrink the rendered tajweed Mushaf pages (tools/tajweed_pages.js) to 48-colour PNGs with transparency
(about 140 KB a page): python3 tools/pack_pages.py PNG_DIR OUT_DIR"""
import os, sys
from PIL import Image
src, dst = sys.argv[1], sys.argv[2]
os.makedirs(dst, exist_ok=True)
for f in sorted(os.listdir(src)):
    if f.endswith('.png'):
        Image.open(os.path.join(src, f)).quantize(colors=48, method=Image.Quantize.FASTOCTREE).save(os.path.join(dst, f), optimize=True)
