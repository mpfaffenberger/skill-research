#!/bin/bash
# Build contact sheet for round 3 (4 new skills)
set -e

cd /Users/mpfaffenberger/code/skill-research/3d-mesh-design

SKILLS=("triposg" "sv3d" "direct3d" "hunyuan3d-2.1")

# Labels for the tiles
declare -A LABELS=(
  ["triposg"]="TripoSG (NEW)"
  ["sv3d"]="SV3D (NEW)"
  ["direct3d"]="Direct3D (NEW)"
  ["hunyuan3d-2.1"]="Hunyuan3D-2.1 (NEW)"
)

TMP=$(mktemp -d)
trap "rm -rf $TMP" EXIT

# Build labeled thumb tiles
for skill in "${SKILLS[@]}"; do
  label="${LABELS[$skill]}"

  # Desktop tile (600x375)
  convert "${skill}/desktop.png" \
    -resize '600x375^' \
    -gravity center \
    -extent '600x375' \
    -gravity south \
    -background '#ffffff' \
    -splice '0x34' \
    -fill '#1a1a1a' \
    -font 'Helvetica-Bold' \
    -pointsize 14 \
    -annotate +0+8 "$label" \
    -bordercolor '#e5e5e5' \
    -border 1 \
    "$TMP/d_${skill}.png"

  # Mobile tile (240x518)
  convert "${skill}/mobile.png" \
    -resize '240x518^' \
    -gravity center \
    -extent '240x518' \
    -gravity south \
    -background '#ffffff' \
    -splice '0x34' \
    -fill '#1a1a1a' \
    -font 'Helvetica-Bold' \
    -pointsize 12 \
    -annotate +0+8 "$label" \
    -bordercolor '#e5e5e5' \
    -border 1 \
    "$TMP/m_${skill}.png"
done

# Compose into 2x2 grids (desktop) and 2x2 grids (mobile)
montage "$TMP"/d_*.png \
  -tile '2x2' \
  -geometry '+10+10' \
  -background '#f6f6f6' \
  contact_sheet_round3_desktop.png

montage "$TMP"/m_*.png \
  -tile '2x2' \
  -geometry '+8+8' \
  -background '#f6f6f6' \
  contact_sheet_round3_mobile.png

echo "Done. Output sizes:"
identify contact_sheet_round3_desktop.png contact_sheet_round3_mobile.png
echo ""
ls -lh contact_sheet_round3_*.png
