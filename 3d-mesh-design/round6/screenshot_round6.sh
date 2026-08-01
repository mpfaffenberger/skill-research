#!/bin/bash
# Screenshot round 6 skill viewers at desktop and mobile sizes
cd 3d-mesh-design/round6

BASE="http://localhost:8765"
SKILLS=("partcrafter" "trellis2" "meshxl")

for skill in "${SKILLS[@]}"; do
  echo "=== $skill ==="
  URL="$BASE/3d-mesh-design/round6/$skill/public/viewer.html"

  # Desktop full-page (1440x900)
  agent-browser set viewport 1440 900 > /dev/null 2>&1
  agent-browser open "$URL" > /dev/null 2>&1
  agent-browser wait 2000 > /dev/null 2>&1
  agent-browser screenshot --full "$skill/desktop-full.png" > /dev/null 2>&1
  agent-browser screenshot "$skill/desktop-viewport.png" > /dev/null 2>&1

  # Mobile full-page (390x844 - iPhone 14 size)
  agent-browser set viewport 390 844 > /dev/null 2>&1
  agent-browser open "$URL" > /dev/null 2>&1
  agent-browser wait 2000 > /dev/null 2>&1
  agent-browser screenshot --full "$skill/mobile-full.png" > /dev/null 2>&1
  agent-browser screenshot "$skill/mobile-viewport.png" > /dev/null 2>&1

  echo "  Done"
done
echo "All screenshots saved!"
