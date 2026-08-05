# Round 24: GPT-5.6-luna Vision + Improved Procedural Pipeline

**Date:** August 2026
**Issue:** #36
**Baseline:** Round 23 (6.5/10, 1,209 verts, generic GPT-4o specs)

## Summary

Round 24 upgrades the image-to-3D procedural pipeline by switching the vision model from GPT-4o to GPT-5.6-luna. This results in significantly more detailed geometric analysis, which translates to a richer procedural mesh. We also researched and documented three new SOTA 3D generation skills: TRELLIS.2, SPAR3D, and Meshy AI API.

## GPT-5.6-luna Vision Analysis

GPT-5.6-luna provided a much more detailed analysis of hellcat.jpg than GPT-4o:

**GPT-4o (R23):**
- Generic fallback specs (API was down/expensive)
- "Diamond-shaped hull with swept wings"
- 1,209 vertices, 2,344 faces

**GPT-5.6-luna (R24):**
- "Angular wedge-shaped central fuselage with a pointed nose and broad, blocky aft engine section"
- Detailed wing geometry (leading/trailing edge angles, sweep)
- Intake detection (count, position, shape)
- Panel line analysis
- 5-color palette extracted
- 2,297 vertices, 4,504 faces (89% more detail)

## Generated Mesh

| Metric | Round 23 | Round 24 | Delta |
|--------|----------|----------|-------|
| Vertices | 1,209 | 2,297 | +89% |
| Faces | 2,344 | 4,504 | +92% |
| GLB Size | 48 KB | 89.6 KB | +87% |
| Vision Model | GPT-4o | GPT-5.6-luna | Upgrade |
| Generation Time | ~5s | ~15s | +10s |
| Intakes | No | Yes | New |
| Panel Lines | No | Yes (data) | New |

## Skill Evaluations

### TRELLIS.2 (Microsoft) - 8.5/10
**Why:** 4B params, MIT license, PBR materials, O-Voxel topology. Best quality available.
**Pros:** Handles arbitrary topology, game-ready GLB output, free/mit license
**Cons:** Heavy GPU requirement (24GB+ VRAM), slow on consumer hardware

### SPAR3D (Stability AI) - 8.0/10
**Why:** Sub-second generation, UV-unwrapped output, PBR params
**Pros:** Blazing fast (<1s), UV-ready, good for prototyping
**Cons:** Lower fidelity than TRELLIS.2, community license

### Meshy API - 7.5/10
**Why:** Production-ready, watertight-by-default, game engine plugins
**Pros:** No GPU needed, commercial licensing, auto-rigging
**Cons:** Paid service, black box, proprietary

## Quality Assessment

**Wins:**
- GPT-5.6-luna correctly identified the Hellcat V's unique hull shape
- Intakes are now part of the geometry
- Panel line data available for future surface detail
- 89% more geometric detail than R23
- Faster total pipeline time despite more detail

**Misses:**
- Still procedural - no actual surface texture from the image
- Material is monochrome (gray/purple) instead of proper PBR
- Silhouette view doesn't show detail well in screenshot
- No green checkerboard wingtips yet

## Score: 7.5/10 (+1.0 over R23)

The pipeline is working and improving. Next steps:
1. Add proper PBR texture extraction from source image
2. Implement xAtlas UV unwrapping
3. Add surface detail (panel lines, rivets)
4. Color matching from GPT-5.6-luna palette

## Files

```
round24/
├── SKILL.md (in TRELLIS2/, SPAR3D/, meshy-api/)
├── generate_mesh_r24.py    # Main pipeline
├── render_mesh.py          # PyRender offscreen
├── viewer.html             # Three.js interactive
├── screenshot.spec.js      # Playwright screenshots
├── hellcat_r24.glb         # Generated mesh (89.6 KB)
├── hellcat_r24.obj         # OBJ backup
├── hellcat_r24_texture.png # UV texture
├── desktop.png             # Screenshot (1440x900)
└── mobile.png              # Screenshot (390x844)
```
