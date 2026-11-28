#!/usr/bin/env bash
# Adds the narration to the promo video once it is recorded.
#
#   tools/make_promo.sh [promo_voice.mp3]
#
# 1. Record tools/promo_narration.txt (≤ 450 characters) as an MP3 — e.g. Mazen's voice — and save it as
#    tools/promo_voice.mp3 (or pass its path).
# 2. Run this script: it takes the video stream of mobile/web/guide/sabeel-promo.mp4 (rebuild it silent with
#    `python3 tools/build_promo.py --shots DIR` if needed), starts the voice after 0.8 s, pads it with silence to the
#    video's length, and writes the file back in place. Running it again replaces the previous voice track.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
voice="${1:-$root/tools/promo_voice.mp3}"
video="$root/mobile/web/guide/sabeel-promo.mp4"
[ -f "$voice" ] || { echo "No voice file: $voice (record tools/promo_narration.txt first)" >&2; exit 1; }
tmp="$(mktemp --suffix=.mp4)"
ffmpeg -y -hide_banner -loglevel error -i "$video" -i "$voice" \
  -filter_complex "[1:a]adelay=800|800,apad,loudnorm=I=-16:TP=-1.5:LRA=11[a]" \
  -map 0:v -map "[a]" -c:v copy -c:a aac -b:a 96k -ac 1 -shortest -movflags +faststart "$tmp"
mv "$tmp" "$video"
echo "$video: $(du -h "$video" | cut -f1) with narration"
