#!/bin/bash
# Screenshot round 11 hunyuan3d4 viewer at desktop and mobile sizes
BASE="http://localhost:8765"
SKILL="hunyuan3d4"
OUT=/Users/mpfaffenberger/code/skill-research/3d-mesh-design/round11/$SKILL

URL="$BASE/3d-mesh-design/round11/$SKILL/public/viewer.html"

# Desktop full-page (1440x900)
agent-browser set viewport 1440 900 > /dev/null 2>&1
agent-browser open "$URL" > /dev/null 2>&1
agent-browser wait 2500 > /dev/null 2>&1
agent-browser screenshot --full "$OUT/desktop-full.png" > /dev/null 2>&1
agent-browser screenshot "$OUT/desktop-viewport.png" > /dev/null 2>&1

# Mobile full-page (390x844 - iPhone 14 size)
agent-browser set viewport 390 844 > /dev/null 2>&1
agent-browser open "$URL" > /dev/null 2>&1
agent-browser wait 2500 > /dev/null 2>&1
agent-browser screenshot --full "$OUT/mobile-full.png" > /dev/null 2>&1
agent-browser screenshot "$OUT/mobile-viewport.png" > /dev/null 2>&1

echo "All screenshots saved!"
