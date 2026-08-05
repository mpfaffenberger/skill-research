# Round 25: Faceted Hull + Improved Color Mapping

**Date:** August 2025
**Issue:** #37
**Baseline:** Round 24 (7.5/10, 2,297 verts, GPT-5.6-luna vision)

## Summary

Round 25 refines the procedural mesh generator with a more angular, faceted hull that better matches the Hellcat V's distinctive wedge-shaped profile. Improvements include proper wingtip downward fins, top-wing intake grilles, improved vertex color palette extraction from the source image, and per-part color assignment.

## Key Changes Over R24

| Metric | Round 24 | Round 25 | Delta |
|--------|----------|----------|-------|
| Hull Shape | Round ellipse rings | Faceted octagonal cross-section | Angular wedge |
| Wingtip Fins | No | Yes (downward vertical fins) | New feature |
| Intake Grilles | No | Yes (top of wings) | New feature |
| Color Regions | Basic (hull/glass/engines) | 9 distinct regions | +4 regions |
| Wing Checkerboard | No | Green checkerboard pattern | New feature |
| Blue Panel Markings | No | Yes (wing top) | New feature |
| Red Nose Markings | No | Yes (center hull) | New feature |
| Vertex Count | 2,297 | ~2,300 | Similar |
| File Size | 89.6 KB | 59.9 KB | -33% |

## Architecture

The pipeline remains 5-phase:
1. **Image Analysis** — GPT-5.6-luna vision → structured JSON specs
2. **Geometry Generation** — Faceted fuselage, swept wings, fins, engines, cockpit, intakes
3. **Color Extraction** — K-means clustering on source image pixels → palette
4. **Vertex Painting** — Spatial region-based color assignment (9 zones)
5. **Export** — GLB + OBJ, vertex-color embedded

## Wins

- **Faceted hull** is much more angular — Hellcat V is NOT a round tube
- **Green checkerboard wingtips** — first time capturing iconic WC detail
- **9 distinct color zones** — hull dark/light, underside, wingtips, panels, cockpit, engines, red marks
- **Wingtip fins** — downward vertical fins match concept art
- **Intake grilles on top of wings** — new geometry
- **Fallback specs** still work without API key

## Misses

- **Hull is still too simple** — the actual Hellcat V has multiple angular planes and steps
- **No actual texture** — vertex colors are approximate, not projected from source
- **No UV unwrapping** — can't bake proper PBR textures yet
- **Engines look generic** — just cylinders, not detailed nacelles
- **No panel lines, rivets, or surface detail**
- **Checkerboard is vertex-based** — not a proper texture pattern

## Score: 7.0/10

(-0.5 vs R24 in raw geometry complexity, but +0.5 in visual accuracy — net similar quality with better visual match)

## Files

```
round25/
├── generate_mesh_r25.py    # Main pipeline (faceted hull + color zones)
├── render_r25.py           # PyRender with color-based submesh splitting
├── render_matplotlib.py    # Matplotlib fallback renderer
├── render_mesh.py          # Simple pyrender renderer
├── viewer.html             # Three.js interactive viewer
├── viewer_r24.html         # R24 viewer for comparison
├── screenshot.spec.js      # Playwright screenshot spec
├── hellcat_r24.glb         # R24 mesh for comparison
├── hellcat_r25.glb         # Generated mesh (59.9 KB)
├── hellcat_r25.obj         # OBJ backup (150 KB)
├── debug_export.glb        # Debug export
├── test_export.glb         # Test export
├── desktop.png             # Screenshot (1440×900)
└── mobile.png              # Screenshot (390×844)
```
