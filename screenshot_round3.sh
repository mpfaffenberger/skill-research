#!/bin/bash
# Screenshot new round 3 skill test pages at desktop and mobile sizes
cd /Users/mpfaffenberger/code/skill-research/design

BASE="http://localhost:8765/design"
SKILLS=("carbon" "polaris" "blueprint" "magic-ui" "tabler" "aceternity-ui")

for skill in "${SKILLS[@]}"; do
  echo "=== $skill ==="

  # Desktop full-page (1440x900)
  agent-browser set viewport 1440 900 > /dev/null 2>&1
  agent-browser open "$BASE/$skill/test.html" > /dev/null 2>&1
  agent-browser wait 1500 > /dev/null 2>&1
  agent-browser screenshot --full "/Users/mpfaffenberger/code/skill-research/design/$skill/desktop-full.png" > /dev/null 2>&1
  agent-browser screenshot "/Users/mpfaffenberger/code/skill-research/design/$skill/desktop-viewport.png" > /dev/null 2>&1

  # Mobile full-page (390x844 - iPhone 14 size)
  agent-browser set viewport 390 844 > /dev/null 2>&1
  agent-browser open "$BASE/$skill/test.html" > /dev/null 2>&1
  agent-browser wait 1500 > /dev/null 2>&1
  agent-browser screenshot --full "/Users/mpfaffenberger/code/skill-research/design/$skill/mobile-full.png" > /dev/null 2>&1
  agent-browser screenshot "/Users/mpfaffenberger/code/skill-research/design/$skill/mobile-viewport.png" > /dev/null 2>&1

  echo "  Done"
done
echo "All screenshots saved!"
