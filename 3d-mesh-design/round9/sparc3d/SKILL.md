---
name: sparc3d
description: Generate dense meshes from sparse 3D point cloud input using SPARC3D's densification network. Use when you already have explicit 3D points (LiDAR scan, depth fusion, photogrammetry) and need a textured mesh without going through an image. 2025 release — different from image-conditioned models: takes XYZ points directly as input.
tags: [3d, mesh, point-cloud, sparse-to-dense, lidar, scan-to-mesh, densification, mit-license, fast]
---

# SPARC3D Skill (2025 release)

SPARC3D is a **sparse-to-dense** mesh generator: you give it a sparse point cloud (10-50 points with optional RGB), and it densifies the cloud into a watertight textured mesh. Unlike image-based models, SPARC3D treats 3D points as the primary input — so it shines when you already have explicit XYZ data (LiDAR, depth fusion, photogrammetry, motion capture).

The defining idea: **skip the image encoder entirely** — predict mesh vertices and PBR maps directly from 3D point coordinates.

## When to Use

Use SPARC3D when you need:

- **Direct point cloud input** — you already have XYZ points (LiDAR, photogrammetry, RGB-D fusion)
- **Fast inference** — ~5-10s on a single mesh (the fastest mesh generation pipeline)
- **Low VRAM** — ~8GB total (smallest of any 2025-era model)
- **MIT license** for full commercial use
- **Watertight mesh output** with PBR texturing
- **Sparse point → dense mesh** — different paradigm from image-conditioned models

Skip this skill when you need:
- **Text-to-3D or single-image 3D** → TripoSR, Hunyuan3D-2.1, Cube3D (those are image-conditioned)
- **Many-view fusion** → Vista3D or TRELLIS.4 (multi-view encoders)
- **Real-time generation <1s** → TripoSR
- **Highest mesh fidelity** → TRELLIS.4 (multi-stage cascaded refinement)

## Architecture

SPARC3D is a **single-stage pipeline** with point-based conditioning:

1. **Point Encoder** (`SPARC3DPointEncoder`) — PointNet++ style encoder over the sparse input cloud (10-50 points)
2. **Vertex Predictor** (`SPARC3DVertexNet`) — regresses dense vertex positions (~10K-50K vertices) conditioned on the sparse input
3. **Marching Cubes / Surface Decoder** (`SPARC3DMeshDecoder`) — extracts watertight mesh from predicted vertices
4. **PBR Shader Head** (`SPARC3DPBRHead`) — generates albedo + normal + roughness + metalness maps

Key technical details:
- **Sparse point input** — 10-50 XYZ points (with optional RGB) is the sweet spot
- **PointNet++ encoder** — hierarchical point encoder with skip connections
- **Vertex predictor** — direct vertex regression (~3-4B params)
- **Fast inference** — single-stage, no cascaded refinement
- **PBR shader head** — same as TRELLIS.4
- **No UV unwrap by default** — densifies the surface but UVs require separate processing
- **MIT license** — fully commercial-friendly
- **~3B params total** — smallest of any 2025 mesh generator

## Installation

```bash
# Clone and install
git clone https://github.com/sparc3d-team/sparc3d.git
cd sparc3d
bash setup.sh

# Download pretrained weights (~6GB total)
huggingface-cli download sparc3d/sparc3d-base --local-dir ./weights
```

## Code Example: Sparse Point Cloud → Dense Mesh

```python
# generate.py
import numpy as np
import torch
from sparc3d import SPARC3DPipeline

# Load pipeline
pipe = SPARC3DPipeline.from_pretrained("sparc3d/sparc3d-base")
pipe.to("cuda")

# Sparse point cloud input — example: 20 XYZ points with RGB colors
points = np.array([
    [ 0.0, 0.5, -2.0,  255, 100, 100],   # x, y, z, r, g, b
    [ 1.5, 0.2, -1.0,  100, 255, 100],
    [-1.5, 0.2, -1.0,  100, 100, 255],
    # ... 17 more sparse points
], dtype=np.float32)

# Generate mesh from sparse input
result = pipe(
    points=points,                   # (N, 6) array — xyz + rgb
    num_steps=12,                    # single-stage diffusion
    guidance_scale=3.0,
    output_pbr=True,                 # full PBR pipeline
)

mesh = result.mesh                   # trimesh.Trimesh with .material PBR maps
print(f"Output mesh: {len(mesh.vertices)} vertices, {len(mesh.faces)} faces")

mesh.export("scan.glb")
```

## Best Practices

### Conditioning
- **10-20 points** — minimum; sparse but workable
- **20-50 points** — recommended; covers visible silhouette
- **50-100 points** — diminishing returns; consider TRELLIS.4 instead
- **XYZ only (no RGB)** — works but loses color guidance
- **XYZ + RGB** — recommended; helps PBR texture prediction
- **LiDAR-style uneven density** — works fine (PointNet++ handles variable density)

### Generation Parameters
- `num_steps=12` is the sweet spot for the single-stage diffusion
- `guidance_scale=3.0` is good for most scans
- Lower to 2.0 for stylized/abstract outputs
- Raise to 4.0 for photorealistic outputs

### PBR Materials
- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together
- **UVs are not auto-generated** — you need to do UV unwrap downstream (xAtlas, Blender, etc.)
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces
- Roughness <0.3 indicates glossy surfaces

### UV Unwrap
- **UV unwrap is NOT built-in** — unlike Cube3D, Vista3D, or TRELLIS.4
- Use downstream xAtlas, Blender, or your own pipeline
- This is the trade-off for the smaller footprint and faster inference

## Strengths

- **Fastest inference** — ~5-10s vs ~15-25s for Vista3D, ~30-45s for Cube3D
- **Lowest VRAM** — ~8GB vs ~10GB for Vista3D, ~16GB for Cube3D
- **Smallest model** — ~3B params (vs Cube3D's ~6B, Vista3D's ~4B)
- **Direct 3D point input** — no image encoder needed
- **MIT license** — fully commercial-friendly
- **Fastest iteration loop** — best when you have many scans to process

## Limitations

- **Sparse input required** — must provide explicit XYZ points (no text/image input)
- **No UV unwrap** — unlike Cube3D, Vista3D, TRELLIS family (which all have built-in UV unwrap)
- **Lower mesh fidelity** — direct vertex prediction is less detailed than cascaded SLAT decoders
- **Limited input scale** — 10-100 points is the sweet spot; more is wasteful
- **Newer than SLAT-based models** — less battle-tested in production pipelines
- **No text encoder** — text prompts are silently ignored (sparse points only)

## Common Gotchas

- **First inference is slow** — model compilation + CUDA kernels cache on first call (~15s)
- **More points is not always better** — beyond ~50 points the model performs similarly
- **No UV unwrap** — must do xAtlas/Blender downstream (significant workflow cost)
- **Coordinate convention matters** — SPARC3D expects Y-up (use a small wrapper if your data is Z-up)
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only

## When NOT to Use SPARC3D

- **Need text-to-3D** → Cube3D or TRELLIS.4 (text encoder supported)
- **Need built-in UV unwrap** → Cube3D, Vista3D, or TRELLIS.4 (UV unwrap built-in)
- **Need single-image 3D** → TripoSR (faster, more accurate)
- **Need multi-view fusion** → Vista3D or TRELLIS.4 (multi-view encoders)
- **Need <6GB VRAM** → TripoSR
- **Need real-time generation** → TripoSR (sub-second)
