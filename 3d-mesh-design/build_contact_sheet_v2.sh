#!/bin/bash
# Build contact sheet for all 10 skills (6 original + 4 new)
set -e

cd /Users/mpfaffenberger/code/skill-research/3d-mesh-design

SKILLS=(
  hunyuan3d-2
  trellis
  instantmesh
  step1x-3d
  triposr
  partpacker
  sf3d
  unique3d
  lgm
  crm
)

# Labels for the tiles (using display names)
declare -A LABELS=(
  ["hunyuan3d-2"]="Hunyuan3D-2"
  ["trellis"]="TRELLIS"
  ["instantmesh"]="InstantMesh"
  ["step1x-3d"]="Step1X-3D"
  ["triposr"]="TripoSR"
  ["partpacker"]="PartPacker"
  ["sf3d"]="SF3D (NEW)"
  ["unique3d"]="Unique3D (NEW)"
  ["lgm"]="LGM (NEW)"
  ["crm"]="CRM (NEW)"
)

TMP=$(mktemp -d)
trap "rm -rf $TMP" EXIT

# --- Build labeled thumb tiles ---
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

# --- Compose into 5x2 grids (desktop) and 5x2 grids (mobile) ---
montage "$TMP"/d_*.png \
  -tile '5x2' \
  -geometry '+10+10' \
  -background '#f6f6f6' \
  contact_sheet_v2_desktop.png

montage "$TMP"/m_*.png \
  -tile '5x2' \
  -geometry '+8+8' \
  -background '#f6f6f6' \
  contact_sheet_v2_mobile.png

echo "Done. Output sizes:"
identify contact_sheet_v2_desktop.png contact_sheet_v2_mobile.png
echo ""
ls -lh contact_sheet_v2_*.png
