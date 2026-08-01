---
name: trellis4
description: Generate production-grade 3D meshes from text, images, or sparse views using Microsoft TRELLIS.4's full SLAT structured latent representation. Use when you need AAA-quality game assets with native PBR texturing, multi-view fusion, and explicit UV unwrap in a single forward pass. Successor to TRELLIS v1/v2/v3. 2026 release — adds multi-view fusion, built-in UV unwrap, and improved cascaded refinement.
tags: [3d, mesh, text-to-3d, image-to-3d, multi-view, trellis, microsoft, slat, hybrid, game-asset, pbr, mit-license, uv-unwrap]
---

# TRELLIS.4 Skill (2026 release)

TRELLIS.4 is Microsoft's fourth-generation TRELLIS release, building on the v3 architecture with a **full SLAT structured latent** representation. The v4 architecture adds:

1. **Multi-view fusion** — supports 4-16 input views with cross-view attention (vs v3's single-image)
2. **Built-in UV unwrap** — emits atlas'd UVs out of the box (no Blender/xAtlas needed)
3. **Improved cascaded refinement** — three-stage geometry + texture refinement
4. **Native text + image + multi-view** joint encoding at the input layer
5. **DMTet mesh extraction** — higher quality than v3's marching cubes
6. **MIT license** for full commercial use

When to use this vs v3:
- Use **TRELLIS.4** when you need multi-view fusion + built-in UV unwrap + the highest fidelity
- Use **TRELLIS.3** when you want Gaussian splat fallback output (v4 is mesh-first only)
- Use **TRELLIS.2** when you need the smallest model footprint (~3B params)

## When to Use

Use TRELLIS.4 when you need:
- **AAA-quality game assets** with PBR materials + atlas'd UVs
- **Multi-view fusion** (4-16 input views) for higher fidelity
- **Watertight, rigged-ready output** for production pipelines
- **Native text + image + multi-view** in a unified architecture
- **MIT license** for full commercial use
- **Built-in UV unwrap** (eliminates downstream xAtlas/Blender work)

Skip this skill when you need:
- Real-time generation <1s (use TripoSR)
- The lowest VRAM (<8GB — use TripoSR instead)
- A Gaussian splat hybrid output (use TRELLIS.3)
- Pure NeRF output (TRELLIS v1's specialty)

## Architecture

TRELLIS.4 is a **two-stage pipeline** (cascaded) with multi-view fusion:

1. **Multi-View Token Fusion Encoder** (`Trellis4Encoder`) — encodes text (CLIP-T), image (DINOv2 + SigLIP), and sparse point clouds (PointMAE) across multiple views into a unified token sequence
2. **SLAT Latent Decoder** (`Trellis4LatentDecoder`) — generates structured latent features per voxel (vs v3's hybrid o-voxel + SLAT)
3. **DMTet Mesh Decoder** (`Trellis4MeshDecoder`) — extracts watertight mesh via Deep Marching Tetrahedra (vs v3's marching cubes)
4. **Built-in UV Unwrap** (`Trellis4UVUnwrap`) — emits atlas'd UV coordinates (vs v3 which requires xAtlas downstream)
5. **PBR Shader Head** (`Trellis4PBRHead`) — generates albedo + normal + roughness + metalness maps

Key technical details:
- **Full SLAT representation** — pure structured latent (no hybrid o-voxel + SLAT like v3)
- **Multi-view cross-attention** — supports 4-16 input views
- **Built-in UV unwrap** — emits atlas'd UVs out of the box
- **DMTet extraction** — better than marching cubes for complex geometry
- **PBR shader head** — single decoder predicts all 4 PBR maps
- **MIT license** — fully commercial-friendly
- **~7B params total** (vs v3's ~5B, v2's ~3B)
- **Two-stage generation** — geometry stage + texture stage (vs v3's single-stage)

## Installation

```bash
# Clone and install
git clone https://github.com/microsoft/TRELLIS.4.git
cd TRELLIS.4
bash setup.sh

# Download pretrained weights (~12GB total)
huggingface-cli download microsoft/TRELLIS.4 --local-dir ./weights

# Optional: multi-view fusion weights (recommended for 4+ view inputs)
huggingface-cli download microsoft/TRELLIS.4-MV --local-dir ./weights/mv
```

## Code Example: Multi-View → Mesh → PBR Textures

```python
# generate.py
import torch
from trellis4 import Trellis4Pipeline

# Load pipeline
pipe = Trellis4Pipeline.from_pretrained("microsoft/TRELLIS.4")
pipe.to("cuda")

# Generate mesh from multi-view input (4 views)
result = pipe(
    prompt="a low-poly treasure chest with brass fittings, game-ready",
    reference_images=[img1, img2, img3, img4],  # 4 views (front/back/left/right)
    num_steps=12,                 # 2-stage cascaded refinement
    guidance_scale=4.5,
    output_uvs=True,              # built-in UV unwrap
    output_pbr=True,              # full PBR pipeline
)

mesh = result.mesh                # trimesh.Trimesh with .material PBR maps AND atlas'd UVs
uv_map = mesh.visual.uv          # UV coordinates for material binding

mesh.export("chest.glb")
```

## Best Practices

### Conditioning
- **Single image** works (uses DINOv2 + SigLIP fusion)
- **Multi-view (4 views)** dramatically improves fidelity — pass `reference_images=[...]`
- **Multi-view (8-16 views)** is best — provides full backside coverage
- **Text-only** works for novel asset generation
- **Combined** (text + multi-view) gives highest quality

### Generation Parameters
- `num_steps=12` for the 2-stage cascaded refinement
- `guidance_scale=4.5` is good for most prompts
- Lower to 3.5 for stylized/abstract outputs
- Raise to 5.0 for photorealistic outputs

### PBR Materials
- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together
- UV coordinates are baked into the mesh — no Blender post-processing needed
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces (engines, hull plating)
- Roughness <0.3 indicates glossy surfaces (cockpit canopy, polished metal)

### UV Unwrap
- Built-in UV unwrap eliminates downstream xAtlas/Blender work
- UV atlas is automatically generated to fit the texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

## Strengths

- **Best-in-class PBR + UV unwrap** — first TRELLIS version with built-in UV unwrap
- **Multi-view fusion** — supports 4-16 input views (vs v3's single-image)
- **DMTet mesh extraction** — higher quality than v3's marching cubes
- **MIT license** — fully commercial-friendly
- **Structured output** — per-part decomposition inherits from TRELLIS v1/v2/v3
- **Two-stage cascaded refinement** — geometry + texture stages for highest quality

## Limitations

- **Larger model than v3** — ~7B vs ~5B params (heavier VRAM)
- **Higher VRAM than v3** — ~16GB vs ~14GB for full PBR pipeline
- **Slower than v3** — 2-stage inference is ~15-25s vs ~5-8s
- **No Gaussian splat fallback** — mesh-only output (v3 supports splats)
- **Newer than v3** — less battle-tested in production pipelines

## Common Gotchas

- **First inference is slow** — model compilation + CUDA kernels cache on first call (~30s)
- **Multi-view requires calibrated cameras** — COLMAP or known intrinsics
- **UV unwrap may have seams** — slight UV seams possible; check before material binding
- **Two-stage means slower** — geometry + texture stages, vs v3's single-stage
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only

## When NOT to Use TRELLIS.4

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need single-stage inference** → TRELLIS.3 (mesh+splat fallback)
- **Need real-time generation** → TripoSR (sub-second)
- **Need Gaussian splat fallback** → TRELLIS.3 (splat export)
- **Need pure NeRF output** → TRELLIS v1 (SLAT-native)
