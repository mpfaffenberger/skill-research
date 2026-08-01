#!/bin/bash
# Build contact sheets for round 3 skills
set -e

SKILLS=(
  aceternity-ui
  blueprint
  carbon
  magic-ui
  polaris
  tabler
)

TMP=$(mktemp -d)
trap "rm -rf $TMP" EXIT

# Build labeled thumb tiles
for skill in "${SKILLS[@]}"; do
  # Desktop tile
  convert "design/${skill}/desktop-viewport.png" \
    -resize '600x375^' \
    -gravity center \
    -extent '600x375' \
    -gravity south \
    -background '#ffffff' \
    -splice '0x34' \
    -fill '#1a1a1a' \
    -font 'Helvetica-Bold' \
    -pointsize 15 \
    -annotate +0+8 "$skill" \
    -bordercolor '#e5e5e5' \
    -border 1 \
    "$TMP/d_${skill}.png"

  # Mobile tile
  convert "design/${skill}/mobile-viewport.png" \
    -resize '240x518^' \
    -gravity center \
    -extent '240x518' \
    -gravity south \
    -background '#ffffff' \
    -splice '0x34' \
    -fill '#1a1a1a' \
    -font 'Helvetica-Bold' \
    -pointsize 13 \
    -annotate +0+8 "$skill" \
    -bordercolor '#e5e5e5' \
    -border 1 \
    "$TMP/m_${skill}.png"
done

# 3x2 grids (3 cols, 2 rows)
montage "$TMP"/d_*.png \
  -tile '3x2' \
  -geometry '+12+12' \
  -background '#f6f6f6' \
  round3_contact_sheet_desktop.png

montage "$TMP"/m_*.png \
  -tile '3x2' \
  -geometry '+10+10' \
  -background '#f6f6f6' \
  round3_contact_sheet_mobile.png

echo "Done. Output sizes:"
identify round3_contact_sheet_desktop.png round3_contact_sheet_mobile.png
echo ""
ls -lh round3_contact_sheet_*.png
