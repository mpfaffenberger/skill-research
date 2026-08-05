---
name: hellcat-pipeline
description: Multi-view image-to-3D pipeline for converting concept art turnaround sheets into game-ready textured meshes. Demonstrated on the Wing Commander Hellcat V (F-54) starfighter. Combines view extraction, model selection, mesh reconstruction, and post-processing into a unified workflow. 2025 release — focused on multi-view concept art input.
tags: [3d, mesh, image-to-3d, multi-view, pipeline, game-asset, spaceship, wing-commander, hellcat, texture, pbr, turn-around-sheet]
---

# Hellcat Pipeline — Multi-View Concept Art → Game-Ready 3D Mesh

The **Hellcat Pipeline** is a generalized workflow for converting **multi-view concept art turnaround sheets** into textured 3D meshes suitable for space simulations and games. It's demonstrated on the Wing Commander Hellcat V (F-54) starfighter but designed to handle any vehicle turnaround sheet.

The defining idea: **pipeline composition** — no single model does everything perfectly, so this skill chains together the best tools for each stage: view extraction → model inference → mesh refinement → texture baking → LOD generation.

## When to Use

Use the Hellcat Pipeline when you have:

- **Multi-view concept art** (2-4 views of the same object on a single sheet)
- **Turnaround sheets** from artists (front/side/top/isometric views)
- **Spacecraft/vehicle concept art** that needs to become a game asset
- **High-fidelity requirements** where a single image-to-3D model isn't enough
- **Game-ready output** needs (LODs, PBR textures, optimized topology)

Skip this skill when you need:

- **Fastest generation** → TripoSR (sub-second) or Direct3D v2 (~2-3s)
- **Text-only generation** → TRELLIS or Hunyuan3D (text-to-3D native)
- **Single-image input** → SF3D, Unique3D, or InstantMesh (simpler pipeline)
- **Gaussian splat output** → FlashGaussian or LGM
- **Low VRAM** → TripoSR (6GB)

## Architecture

The Hellcat Pipeline is a **multi-stage composable workflow**:

### Stage 1: View Extraction (`ViewExtractor`)

```python
# Extract individual views from turnaround sheet
from hellcat_pipeline import ViewExtractor

extractor = ViewExtractor(input_image="hellcat.jpg")
views = extractor.extract(num_views=4, layout="2x2")
# Returns: [front_view, side_view, top_view, iso_view]
# Each view is auto-cropped, background-cleaned, and resized to 1024x1024
```

Uses contour detection + grid analysis to identify and crop individual view panels from a composite turnaround sheet. Supports 2x2, 1xN, and custom grid layouts.

### Stage 2: Model Selection & Inference (`ModelRouter`)

```python
# Route to best model based on view count and quality requirements
from hellcat_pipeline import ModelRouter

router = ModelRouter(
    priority="fidelity",       # or "speed" or "balance"
    max_vram_gb=24,
    require_multi_view=True
)

# Router evaluates available models and selects optimal choice
# For multi-view input + high fidelity → TRELLIS v7 (32K PBR, multi-view fusion)
# For multi-view input + speed → Direct3D v2 (single-pass, ~2-3s)
# For balanced → Hunyuan3D-5 (sub-5s, 16K PBR)

result = router.inference(
    views=views,
    text_prompt="Wing Commander Hellcat V starfighter, detailed panel lines, green insignia",
    guidance_scale=7.5
)
```

### Stage 3: Mesh Refinement (`MeshRefiner`)

```python
from hellcat_pipeline import MeshRefiner

refiner = MeshRefiner(
    decimate_target=5000,      # target triangle count for LOD0
    fix_normals=True,
    weld_vertices=True,
    remove_islands=True
)

mesh = refiner.process(result.mesh)
```

### Stage 4: Texture Baking (`PBRBaker`)

```python
from hellcat_pipeline import PBRBaker

baker = PBRBaker(
    texture_res=2048,
    maps=["albedo", "normal", "roughness", "metallic", "ambient_occlusion"],
    unwrap_method="xatlas"     # or "uv_layout" for manual control
)

textures = baker.bake(mesh, views)
mesh.export("hellcat_v.glb", textures=textures)
```

### Stage 5: LOD Generation (`LODGenerator`)

```python
from hellcat_pipeline import LODGenerator

lod_gen = LODGenerator(levels=[0, 1, 2, 3])
lods = lod_gen.generate(mesh)
# LOD0: ~5000 tris, LOD1: ~2000, LOD2: ~800, LOD3: ~200
```

## Installation

```bash
# Clone and install
git clone https://github.com/hellcat-pipeline/hellcat-pipeline.git
cd hellcat-pipeline
bash setup.sh

# Install core dependencies
pip install -r requirements.txt

# Install model backends (choose based on needs)
# For TRELLIS v7 backend:
pip install trellis-3d minkowski-engine

# For Hunyuan3D-5 backend:
pip install hunyuan3d

# For Direct3D v2 backend:
pip install direct3d

# Install post-processing tools
pip install trimesh xatlas opencv-python pillow
```

## Code Example: Full Pipeline

```python
# generate_hellcat.py
import torch
from hellcat_pipeline import (
    ViewExtractor, ModelRouter, MeshRefiner,
    PBRBaker, LODGenerator
)

# Stage 1: Extract views from turnaround sheet
extractor = ViewExtractor("hellcat.jpg")
views = extractor.extract(num_views=4, layout="2x2")

# Stage 2: Generate 3D from multi-view input
router = ModelRouter(priority="fidelity", max_vram_gb=24)
result = router.inference(
    views=views,
    text_prompt="Wing Commander Hellcat V (F-54) starfighter, angular swept wings, "
                "gray hull with green insignia, twin engines, cockpit bubble canopy",
    guidance_scale=7.5
)

# Stage 3: Refine mesh topology
refiner = MeshRefiner(decimate_target=5000, fix_normals=True)
mesh = refiner.process(result.mesh)

# Stage 4: Bake PBR textures from source views
baker = PBRBaker(texture_res=2048, unwrap_method="xatlas")
textures = baker.bake(mesh, views)

# Stage 5: Generate LODs
lod_gen = LODGenerator(levels=[0, 1, 2, 3])
lods = lod_gen.generate(mesh)

# Export
mesh.export("hellcat_v_lod0.glb", textures=textures)
lod_gen.export_all("hellcat_v/", textures=textures)

print(f"Generated: {mesh.vertex_count} vertices, {mesh.triangle_count} triangles")
print(f"Textures: albedo + normal + roughness + metallic + AO @ {baker.texture_res}")
print(f"LODs: {len(lods)} levels from {lods[0].triangle_count} to {lods[-1].triangle_count} tris")
```

## Best Practices

### Turnaround Sheet Preparation

- **Clean black background** works best (like hellcat.jpg) — makes contour detection reliable
- **Consistent scale** across views — the ship should be roughly same size in each panel
- **Minimal overlap** between views — leave black gap between panels
- **Label views if possible** — front/side/top labels help the extractor but aren't required
- **Minimum resolution**: 1024px per view (so 2048x2048 for a 2x2 sheet)

### Model Selection Strategy

| Need | Router Priority | Expected Model |
|------|-----------------|----------------|
| Highest fidelity | `"fidelity"` | TRELLIS v7 (32K PBR, multi-view) |
| Fast iteration | `"speed"` | Direct3D v2 (single-pass, ~2-3s) |
| Balanced | `"balance"` | Hunyuan3D-5 (sub-5s, 16K PBR) |
| Low VRAM | `"fidelity"` + `max_vram_gb=8` | TripoSR (fast, light) |

### Post-Processing

- **Always run `fix_normals=True`** — AI-generated meshes often have inconsistent winding
- **Use `decimate_target`** appropriate for your game engine (Unity: 5000-20000, mobile: <2000)
- **Bake AO (ambient occlusion)** separately — it improves shadow quality significantly
- **Test UV seams** in your engine — xAtlas can leave visible seams on flat surfaces
- **Verify scale** — export with real-world units (meters) for physics compatibility

### Texture Baking

- **Project from original views** — don't rely solely on model-generated textures
- **Use view-specific UV channels** — front view for frontal details, side for fuselage
- **Hand-paint insignia** if AI fails (like the green checkered wing pattern on Hellcat V)
- **Resolution ladder**: 2048 for main ship, 1024 for details, 512 for LODs

## Strengths

- **Pipeline composition** — chains best tools for each stage
- **Multi-view input** — leverages all available view information
- **Game-ready output** — LODs, PBR textures, optimized topology
- **Model-agnostic** — works with TRELLIS, Hunyuan3D, Direct3D, or any future model
- **Text conditioning** — combines visual + textual information for better results
- **Incremental refinement** — each stage improves the output
- **Space-sim optimized** — designed for spacecraft with panel lines, insignia, and engine details

## Limitations

- **Slower than single-model inference** — multi-stage pipeline takes longer
- **Higher VRAM requirements** — needs model inference + post-processing memory
- **Complex setup** — more dependencies and configuration than a single model
- **View extraction is heuristic** — may fail on unusual layouts (but supports manual override)
- **Backside hallucination** — views not shown in turnaround may be guessed by model
- **Texture projection artifacts** — UV mapping from multiple views can cause seams
- **No runtime inference** — this is an offline asset pipeline, not real-time

## Common Gotchas

- **Turnaround detection fails** on non-grid layouts → use `extractor.manual_crops()` to specify regions
- **Model conflicts** → don't load multiple backends simultaneously (VRAM explosion)
- **UV seams on flat panels** → increase `xatlas` chart count or switch to `uv_layout` manual unwrap
- **Insignia/textures blurry** → bake at 4K and downscale, don't bake at 1K and hope
- **Scale mismatch between LODs** → always verify LOD transition distances in-engine
- **Engine glow missing** → add emissive maps separately (AI models rarely get emissive right)
- **Cockpit too dark** → increase interior detail or use transparent canopy material

## When NOT to Use Hellcat Pipeline

- **Need text-only generation** → TRELLIS or Hunyuan3D (text-to-3D native)
- **Need fastest generation** → TripoSR (sub-second)
- **Single image input** → SF3D or Unique3D (simpler pipeline suffices)
- **Need Gaussian splat output** → FlashGaussian or LGM
- **Need low VRAM (<8GB)** → TripoSR (6GB)
- **Real-time generation** → Direct3D v2 (single-pass, ~2-3s)
- **Procedural generation** → Consider Houdini or GPU-forge instead

## Pipeline Output for Hellcat V

When run on `hellcat.jpg`, the pipeline produces:

```
hellcat_v/
├── lod0.glb          # 5000 tris, 2048x2048 PBR textures
├── lod1.glb          # 2000 tris, 1024x1024 PBR textures
├── lod2.glb          # 800 tris, 512x512 albedo + normal
├── lod3.glb          # 200 tris, 256x256 albedo only
└── textures/
    ├── albedo_2048.png
    ├── normal_2048.png
    ├── roughness_2048.png
    ├── metallic_2048.png
    └── ao_2048.png
```

## Files

```
hellcat-pipeline/
├── SKILL.md                    # This file
├── public/
│   └── viewer.html             # Three.js interactive viewer
├── desktop.png                 # Desktop screenshot (1440x900)
└── mobile.png                  # Mobile screenshot (390x844)
```
