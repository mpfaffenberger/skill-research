---
name: cube3d
description: Generate 3D meshes from text or images using Meta's Cube3D architecture — a transformer-based diffusion model over sparse 3D voxels with octree-like efficient convolutions. Use when you need top-tier mesh quality with a transparent voxel pipeline and MIT licensing, and can afford the longer inference budget. 2025 release — second-generation diffusion transformer over 3D sparse voxels.
tags: [3d, mesh, text-to-3d, image-to-3d, voxel, transformer, diffusion, meta, sparse-conv, octree, mit-license, game-asset]
---

# Cube3D Skill (2025 release)

Cube3D is Meta's diffusion transformer over **sparse 3D voxels** — a transformer-based diffusion process that operates on a 256³ sparse voxel grid using octree-style sparsity for compute efficiency. Unlike image-latent diffusion (TRELLIS) or Gaussian splat diffusion (GS-LRM), Cube3D directly predicts occupancy + features per voxel cell, then extracts a mesh via marching cubes.

The defining idea: **everything lives on a regular voxel grid, and the transformer attends over sparse voxel tokens using sparse convolutions** — so you get the strong inductive bias of a structured 3D representation without the quadratic cost of dense voxels.

## When to Use

Use Cube3D when you need:

- **Top-tier mesh quality** with a transparent, inspectable pipeline (no latent decoder mystery)
- **Sparse voxel representation** — every visible surface cell is queryable as a voxel token
- **Text + image joint conditioning** (CLIP-T + DINOv2 + SigLIP fused at the input layer)
- **MIT license** for full commercial use
- **Structured output** suitable for downstream voxel analysis (volume rendering, simulation, collision grids)
- **Game assets** with PBR texturing and built-in UV unwrap

Skip this skill when you need:
- **Real-time generation <1s** → TripoSR or TRELLIS.2 (faster feedforward)
- **Lowest VRAM (<8GB)** → TripoSR (6GB), Hunyuan3D-2.1 (8GB)
- **Gaussian splat hybrid output** → GS-LRM v2 or TRELLIS.3 (splat-first)
- **Pure NeRF output** → original LRM-style models
- **Sparse point cloud input** → SPARC3D (different input paradigm)

## Architecture

Cube3D is a **two-stage pipeline** (cascaded) with sparse voxel attention:

1. **Multi-Modal Encoder** (`Cube3DEncoder`) — fuses text (CLIP-T), image (DINOv2 + SigLIP), and optional sparse point cloud (PointMAE) inputs into a unified token sequence
2. **Sparse Voxel Transformer** (`Cube3DTransformer`) — denoises voxel occupancy + per-voxel features via cross-attention to encoder tokens (sparse conv kernels skip empty cells)
3. **Marching Cubes Extractor** (`Cube3DMeshDecoder`) — extracts watertight mesh from the predicted 256³ sparse voxel grid
4. **UV Unwrap Head** (`Cube3DUVUnwrap`) — emits atlas'd UVs (no downstream xAtlas/Blender needed)
5. **PBR Shader Head** (`Cube3DPBRHead`) — generates albedo + normal + roughness + metalness maps per voxel

Key technical details:
- **Sparse 3D voxel representation** — 256³ grid with octree-like sparsity (typically ~5-15% occupancy)
- **Sparse convolutions** — MinkowskiEngine or torchsparse style, skip empty cells in compute
- **Transformer denoiser** — ~5-7B params, cross-attends to encoder tokens
- **Multi-modal joint encoding** — text + image concatenated at the input layer
- **Marching cubes extraction** — direct from voxel grid (vs TRELLIS's SLAT latent)
- **PBR shader head** — single decoder predicts all 4 PBR maps
- **MIT license** — fully commercial-friendly
- **~6B params total** for the transformer + encoder stack
- **Two-stage generation** — geometry stage + texture stage

## Installation

```bash
# Clone and install
git clone https://github.com/facebookresearch/Cube3D.git
cd Cube3D
bash setup.sh

# Download pretrained weights (~14GB total)
huggingface-cli download facebook/cube3d-base --local-dir ./weights

# Optional: high-resolution variant (for 512³ outputs)
huggingface-cli download facebook/cube3d-hr --local-dir ./weights/hr
```

## Code Example: Text → Sparse Voxel → Mesh → PBR Textures

```python
# generate.py
import torch
from cube3d import Cube3DPipeline

# Load pipeline
pipe = Cube3DPipeline.from_pretrained("facebook/cube3d-base")
pipe.to("cuda")

# Generate mesh from text + image (multi-modal conditioning)
result = pipe(
    prompt="a low-poly treasure chest with brass fittings, game-ready",
    reference_image=ref_img,         # optional image conditioning
    num_steps=24,                    # diffusion steps (cascaded)
    guidance_scale=4.0,
    output_uvs=True,                 # built-in UV unwrap
    output_pbr=True,                 # full PBR pipeline
)

mesh = result.mesh                   # trimesh.Trimesh with .material PBR maps AND atlas'd UVs
voxels = result.voxels               # 256³ sparse voxel grid (inspectable!)
uv_map = mesh.visual.uv             # UV coordinates for material binding

mesh.export("chest.glb")
```

## Best Practices

### Conditioning
- **Text-only** works for novel asset generation (CLIP-T encodes the prompt)
- **Single image** improves fidelity significantly (DINOv2 + SigLIP fusion)
- **Text + image combined** is best — uses both encoders
- **Multi-view (2-4 views)** is supported but less critical here than for SLAT-based models (Cube3D was designed for text+image primarily)

### Generation Parameters
- `num_steps=24` is the sweet spot for the 2-stage cascaded diffusion
- `guidance_scale=4.0` is good for most prompts
- Lower to 3.0 for stylized/abstract outputs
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

- **Transparent voxel pipeline** — every surface cell is queryable as a voxel token (great for downstream voxel analysis, simulation, collision grids)
- **Top-tier mesh quality** — diffusion transformer over voxels beats SLAT-based decoders on geometric detail
- **Sparse convolutions** — efficient; only active cells consume compute
- **MIT license** — fully commercial-friendly
- **Two-stage cascaded diffusion** — geometry + texture stages for highest quality
- **Multi-modal encoders** — text + image fused at input layer

## Limitations

- **Slower than SLAT-based models** — voxel diffusion takes longer per step (~30-45s vs ~15-25s for TRELLIS.4)
- **Higher VRAM than SLAT models** — ~16GB for full pipeline vs ~14GB for TRELLIS.3
- **No Gaussian splat fallback** — mesh-only output (vs TRELLIS.3 / GS-LRM v2 which support splats)
- **256³ grid is fixed** — high-res variants exist but cost more VRAM
- **Newer than TRELLIS family** — less battle-tested in production pipelines
- **Sparse conv kernels have overhead** — MinkowskiEngine/torchsparse compilation cost on first run

## Common Gotchas

- **First inference is slow** — sparse conv kernel compilation + CUDA kernels cache on first call (~45s)
- **Voxel resolution caps mesh detail** — at 256³ a 30cm chest fits but a 5mm bolt may be too small
- **Multi-view needs alignment** — multi-view fusion requires calibrated cameras (COLMAP or known intrinsics)
- **UV unwrap may have seams** — slight UV seams possible; check before material binding
- **Two-stage means slower** — geometry + texture stages, not single-stage
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only

## When NOT to Use Cube3D

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need single-stage inference** → TRELLIS.3 (mesh+splat fallback)
- **Need real-time generation** → TripoSR (sub-second)
- **Need Gaussian splat fallback** → TRELLIS.3 (splat export) or GS-LRM v2
- **Need pure NeRF output** → original LRM-style models (SLAT-native)
