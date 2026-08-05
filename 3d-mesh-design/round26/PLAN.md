# Round 26: Image Profile-Extracted Mesh + Vertex Color Rendering

**Date:** August 2026
**Branch:** round26-meshy-api-test
**Baseline:** Round 25 (7.0/10, 1,523 verts, faceted hull + 8 color zones)

## Problem Statement

R25's mesh has proper vertex colors (8 distinct zones including green wingtips, blue panels, red markings) but:
1. **Viewer overrides vertex colors** with hardcoded purple `0x6666aa` material
2. **Hull shape is generic** — still doesn't match the Hellcat V's distinctive angular profile
3. **R24's mesh was tiny** — extents of 0.56×1.28×0.13, barely visible

## Plan

### 1. Image-Driven Profile Extraction
Extract the ship's silhouette from each view of hellcat.jpg, then use those profiles to drive the geometry:
- **Side view** → hull cross-section profile (angular, not round)
- **Front view** → vertical cross-section (canopy bulge, engine position)
- **Top view** → wing planform, hull length, overall shape

### 2. Better Hull Geometry
- Use extracted profiles to build angular fuselage cross-sections
- Match the actual Hellcat V's faceted, stepped hull shape
- Proper wing sweep and dihedral angles

### 3. Vertex Color Viewer Fix
- Use `vertexColors: true` in Three.js material
- Proper lighting setup that shows colors, not just a flat shade

### 4. PyRender Output
- Render with pyrender using vertex colors as material
- Multiple angles: top-down, 3/4, side

## Target Score: 8.0/10
