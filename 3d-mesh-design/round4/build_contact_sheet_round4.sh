#!/bin/bash
# Build contact sheet for round 4 (3 new skills)
set -e

cd /Users/mpfaffenberger/code/skill-research/3d-mesh-design/round4

SKILLS=("3dtopia" "llama-mesh" "michelangelo")

# Labels for the tiles
declare -A LABELS=(
  ["3dtopia"]="3DTopia (NEW)"
  ["llama-mesh"]="LLaMA-Mesh (NEW)"
  ["michelangelo"]="Michelangelo (NEW)"
)

TMP=$(mktemp -d)
trap "rm -rf $TMP" EXIT

# Build labeled thumb tiles
for skill in "${SKILLS[@]}"; do
  label="${LABELS[$skill]}"

  # Desktop tile (600x375)
  convert "${skill}/desktop-full.png" \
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
  convert "${skill}/mobile-full.png" \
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

# Desktop: 3 across
montage "$TMP"/d_*.png \
  -tile '3x1' \
  -geometry '+10+10' \
  -background '#f6f6f6' \
  contact_sheet_round4_desktop.png

# Mobile: 3 across, narrower
montage "$TMP"/m_*.png \
  -tile '3x1' \
  -geometry '+8+8' \
  -background '#f6f6f6' \
  contact_sheet_round4_mobile.png

echo "Done. Output sizes:"
identify contact_sheet_round4_desktop.png contact_sheet_round4_mobile.png
echo ""
ls -lh contact_sheet_round4_*.png
