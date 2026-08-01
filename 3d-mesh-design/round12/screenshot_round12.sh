#!/bin/bash
# Screenshot round 12 skills at desktop and mobile sizes using agent-browser
cd /Users/mpfaffenberger/code/skill-research/3d-mesh-design/round12

BASE="http://127.0.0.1:8765"
SKILLS=("trellis7" "hunyuan3d5" "direct3d_v2")
BASE_DIR="/Users/mpfaffenberger/code/skill-research/3d-mesh-design/round12"

for skill in "${SKILLS[@]}"; do
  echo "=== $skill ==="

  # Desktop viewport (1440x900)
  agent-browser set viewport 1440 900
  agent-browser open "$BASE/3d-mesh-design/round12/$skill/public/viewer.html"
  agent-browser wait 2000
  agent-browser screenshot "$BASE_DIR/$skill/desktop.png"
  agent-browser screenshot --full "$BASE_DIR/$skill/desktop-full.png"

  # Mobile viewport (390x844)
  agent-browser set viewport 390 844
  agent-browser open "$BASE/3d-mesh-design/round12/$skill/public/viewer.html"
  agent-browser wait 2000
  agent-browser screenshot "$BASE_DIR/$skill/mobile.png"
  agent-browser screenshot --full "$BASE_DIR/$skill/mobile-full.png"

  echo "  Done"
done
echo "All screenshots saved!"
