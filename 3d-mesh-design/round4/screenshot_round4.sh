#!/bin/bash
# Screenshot round 4 skill viewers at desktop and mobile sizes
cd /Users/mpfaffenberger/code/skill-research/3d-mesh-design/round4

BASE="http://localhost:8765"
SKILLS=("3dtopia" "llama-mesh" "michelangelo")

for skill in "${SKILLS[@]}"; do
  echo "=== $skill ==="
  URL="$BASE/$skill/public/viewer.html"

  # Desktop full-page (1440x900)
  agent-browser set viewport 1440 900 > /dev/null 2>&1
  agent-browser open "$URL" > /dev/null 2>&1
  agent-browser wait 2000 > /dev/null 2>&1
  agent-browser screenshot --full "/Users/mpfaffenberger/code/skill-research/3d-mesh-design/round4/$skill/desktop-full.png" > /dev/null 2>&1
  agent-browser screenshot "/Users/mpfaffenberger/code/skill-research/3d-mesh-design/round4/$skill/desktop-viewport.png" > /dev/null 2>&1

  # Mobile full-page (390x844 - iPhone 14 size)
  agent-browser set viewport 390 844 > /dev/null 2>&1
  agent-browser open "$URL" > /dev/null 2>&1
  agent-browser wait 2000 > /dev/null 2>&1
  agent-browser screenshot --full "/Users/mpfaffenberger/code/skill-research/3d-mesh-design/round4/$skill/mobile-full.png" > /dev/null 2>&1
  agent-browser screenshot "/Users/mpfaffenberger/code/skill-research/3d-mesh-design/round4/$skill/mobile-viewport.png" > /dev/null 2>&1

  echo "  Done"
done
echo "All screenshots saved!"
