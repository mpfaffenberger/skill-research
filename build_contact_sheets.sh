#!/bin/bash
# Build contact sheets for desktop and mobile viewports
# Layout: 4 cols x 4 rows, each tile has a label below it
set -e

SKILLS=(
  ant-design
  brand-guidelines
  bootstrap
  chakra-ui
  daisyui
  flowbite
  frontend-design
  geist-design
  heroui
  mantine
  material-ui
  radix-themes
  shadcn-ui
  theme-factory
  untitled-ui
  web-artifacts-builder
)

TMP=$(mktemp -d)
trap "rm -rf $TMP" EXIT

# --- Build labeled thumb tiles (one per skill, one per device) ---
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

# --- Compose into 4x4 grids using the `montage` binary ---
montage "$TMP"/d_*.png \
  -tile '4x4' \
  -geometry '+12+12' \
  -background '#f6f6f6' \
  contact_sheet_desktop.png

montage "$TMP"/m_*.png \
  -tile '4x4' \
  -geometry '+10+10' \
  -background '#f6f6f6' \
  contact_sheet_mobile.png

echo "Done. Output sizes:"
identify contact_sheet_desktop.png contact_sheet_mobile.png
echo ""
ls -lh contact_sheet_*.png
