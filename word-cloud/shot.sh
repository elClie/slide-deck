#!/bin/sh
# Render the word-cloud page to PNG previews and an A4 PDF with headless Chrome.
# The PDF embeds 3x page renders: soft glows, shadows and filters print as boxes or vanish in some viewers.
# Usage: ./shot.sh [query]   e.g. ./shot.sh debug
set -e
cd "$(dirname "$0")"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
BASE="http://127.0.0.1:8765/word-cloud"
URL="$BASE/index.html?${1:-}"
mkdir -p out
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
  --window-size=794,1123 --virtual-time-budget=15000 \
  --screenshot="$PWD/out/preview.png" "$URL" >/dev/null 2>&1
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
  --window-size=794,2246 --virtual-time-budget=15000 \
  --screenshot="$PWD/out/preview-both.png" "$URL" >/dev/null 2>&1
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=3 \
  --window-size=794,2246 --virtual-time-budget=15000 \
  --screenshot="$PWD/out/print-both.png" "$URL" >/dev/null 2>&1
python3 split-pages.py out/print-both.png out/page-1.png out/page-2.png
for p in 1 2; do
  sips -s format jpeg -s formatOptions 92 "out/page-$p.png" --out "out/page-$p.jpg" >/dev/null
done
"$CHROME" --headless=new --disable-gpu --no-pdf-header-footer --virtual-time-budget=15000 \
  --print-to-pdf="$PWD/out/word-cloud.pdf" "$BASE/print.html?$(date +%s)" >/dev/null 2>&1
ls -lh out
