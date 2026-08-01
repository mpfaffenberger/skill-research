#!/bin/bash
# Screenshot all 4 new skills at desktop and mobile sizes using agent-browser
# (no set -e so we see all errors)
cd /Users/mpfaffenberger/code/skill-research/3d-mesh-design

BASE="http://127.0.0.1:8765"
SKILLS=("triposg" "sv3d" "direct3d" "hunyuan3d-2.1")
BASE_DIR="/Users/mpfaffenberger/code/skill-research/3d-mesh-design"

for skill in "${SKILLS[@]}"; do
  echo "=== $skill ==="

  # Desktop viewport (1440x900)
  agent-browser set viewport 1440 900
  agent-browser open "$BASE/$skill/public/viewer.html"
  agent-browser wait 1500
  agent-browser screenshot "$BASE_DIR/$skill/desktop.png"

  # Mobile viewport (390x844)
  agent-browser set viewport 390 844
  agent-browser open "$BASE/$skill/public/viewer.html"
  agent-browser wait 1500
  agent-browser screenshot "$BASE_DIR/$skill/mobile.png"

  echo "  Done"
done
echo "All screenshots saved!"
