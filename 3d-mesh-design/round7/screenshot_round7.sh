#!/bin/bash
# Screenshot round 7 skill viewers at desktop and mobile sizes
# Uses absolute paths so cwd is irrelevant
BASE="http://localhost:8765"
SKILLS=("trellis3" "hunyuan3d3" "gslrm2")
OUT=/Users/mpfaffenberger/code/skill-research/3d-mesh-design/round7

for skill in "${SKILLS[@]}"; do
  echo "=== $skill ==="
  URL="$BASE/3d-mesh-design/round7/$skill/public/viewer.html"

  # Desktop full-page (1440x900)
  agent-browser set viewport 1440 900 > /dev/null 2>&1
  agent-browser open "$URL" > /dev/null 2>&1
  agent-browser wait 2000 > /dev/null 2>&1
  agent-browser screenshot --full "$OUT/$skill/desktop-full.png" > /dev/null 2>&1
  agent-browser screenshot "$OUT/$skill/desktop-viewport.png" > /dev/null 2>&1

  # Mobile full-page (390x844 - iPhone 14 size)
  agent-browser set viewport 390 844 > /dev/null 2>&1
  agent-browser open "$URL" > /dev/null 2>&1
  agent-browser wait 2000 > /dev/null 2>&1
  agent-browser screenshot --full "$OUT/$skill/mobile-full.png" > /dev/null 2>&1
  agent-browser screenshot "$OUT/$skill/mobile-viewport.png" > /dev/null 2>&1

  echo "  Done"
done
echo "All screenshots saved!"
