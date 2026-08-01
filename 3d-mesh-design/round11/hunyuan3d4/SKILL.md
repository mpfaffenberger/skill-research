---
name: hunyuan3d4
description: Generate 3D meshes from text or images using Hunyuan3D-4.0 — Tencent's 4th-generation diffusion-based mesh generator with multi-view diffusion fusion, native CLIP-T5 text encoder, 16K PBR textures, and ~10s inference on RTX 4090. Use when you need full PBR pipelines for game assets with multi-view input fusion or native text-to-3D. 2026 release — newest Hunyuan3D generation, building on Hunyuan3D v1-v3.
tags: [3d, mesh, text-to-3d, image-to-3d, diffusion, tencent, multi-view-fusion, native-text-encoder, 16k-pbr, game-asset, pbr, tencent-license]
---

# Hunyuan3D-4.0 Skill (2026 release)

Hunyuan3D-4.0 is Tencent's 4th-generation **diffusion-based mesh generator**, the successor to Hunyuan3D-3.0 (which is the successor to v2, v2.1, v2.5). The defining upgrades over v3 are: **multi-view diffusion fusion** (2-8 calibrated views fused at the diffusion stage, not just at the encoder), **native CLIP-T5-XXL text encoder** (no separate encoder chaining — text and image share the encoder backbone), **16K PBR textures** (2× v3's 8K), and **faster inference (~10s vs ~20s for v3)** via cascaded distillation.

The defining idea: **multi-view diffusion fusion** — instead of treating multi-view as a preprocessing step (SV3D), Hunyuan3D-4.0 fuses multi-view features directly into the diffusion UNet. Game pipelines get cleaner backside geometry and more consistent textures from sparse multi-view input.

## When to Use

Use Hunyuan3D-4.0 when you need:

- **Full PBR pipeline** with 16K textures (albedo + normal + metallic + roughness)
- **Multi-view fusion** for consistent backside geometry (2-8 calibrated views)
- **Native text-to-3D** with CLIP-T5-XXL encoder (no separate text encoder)
- **Fast inference** — ~10s on RTX 4090 (vs ~20s for v3, ~30s for v2)
- **Game assets** that need both shape and texture quality at production scale
- **Tencent Hunyuan3D license** — explicit game-asset carve-out

Skip this skill when you need:

- **Real-time generation <1s** → TripoSR (sub-second, 6GB VRAM)
- **Lowest VRAM (<8GB)** → TripoSR (6GB) or Direct3D (8GB)
- **Single-stage inference** → Direct3D (~1-3s single-pass)
- **Sparse voxel representation** → Cube3D-XL (octree-based)
- **Splat-native output** → TRELLIS v6 (splat-primary export)

## Architecture

Hunyuan3D-4.0 is a **two-stage cascaded diffusion pipeline with multi-view fusion**:

1. **Native Text Encoder** (`Hunyuan3DTextEncoder`) — CLIP-T5-XXL unified text+image encoder (~6B params), fused at the diffusion UNet level
2. **Multi-View Fusion Encoder** (`Hunyuan3DMultiViewEncoder`) — encodes 2-8 calibrated views into a unified feature volume
3. **Diffusion UNet** (`Hunyuan3DUNet`) — cascaded diffusion that fuses text + multi-view features into a triplane latent
4. **Geometry Decoder** (`Hunyuan3DGeometryDecoder`) — extracts mesh from triplane via Flexicubes
5. **Texture Decoder** (`Hunyuan3DTextureDecoder`) — applies 16K PBR textures (albedo + normal + metallic + roughness)
6. **UV Unwrap Head** (`Hunyuan3DUVHead`) — built-in UV unwrap eliminates downstream xAtlas/Blender work

Key technical details:

- **Multi-view diffusion fusion** — multi-view features injected into UNet cross-attention, not just encoder concatenation
- **CLIP-T5-XXL text encoder** — unified text+image encoder (~6B params), no separate text encoder needed
- **16K PBR textures** — 16384×16384 atlas'd UVs with full PBR maps (2× v3's 8K, 4× v2's 4K)
- **Cascaded distillation** — ~10s inference on RTX 4090 (vs ~20s for v3, ~30s for v2)
- **Triplane representation** — 256³×32 triplane features (vs v3's 128³×16)
- **Full PBR pipeline** — metallic + roughness + albedo + normal maps
- **Tencent Hunyuan3D license** — explicit game-asset carve-out
- **~8B params total** (vs v3's ~10B, v2's ~12B)

## Installation

```bash
# Clone and install
git clone https://github.com/Tencent-Hunyuan/Hunyuan3D-4.0.git
cd Hunyuan3D-4.0
pip install -e .

# Download pretrained weights (~15GB total)
huggingface-cli download tencent/Hunyuan3D-4.0 --local-dir ./weights
```

## Code Example: Text + Multi-View → Mesh with 16K PBR

```python
# generate.py
import torch
from hunyuan3d_4 import Hunyuan3D4Pipeline

# Load pipeline
pipe = Hunyuan3D4Pipeline.from_pretrained("tencent/Hunyuan3D-4.0")
pipe.to("cuda")

# Generate mesh with full PBR from text + multi-view
result = pipe(
    prompt="a low-poly treasure chest with brass fittings, game-ready",
    multi_views=multi_view_list,     # 2-8 calibrated views (multi-view fusion)
    num_steps=24,                    # diffusion steps
    guidance_scale=4.0,
    output_uvs=True,                 # built-in UV unwrap
    output_pbr=True,                 # full PBR pipeline
    texture_resolution=16384,        # 16K textures
)

mesh = result.mesh                   # trimesh.Trimesh with .material PBR maps AND atlas'd UVs
uv_map = mesh.visual.uv             # UV coordinates for material binding

mesh.export("chest.glb")
```

## Best Practices

### Conditioning

- **Text-only** works well for novel asset generation (CLIP-T5-XXL encodes the prompt)
- **Multi-view (2-8 views)** dramatically improves backside consistency (vs single-image)
- **Text + multi-view combined** is best — uses both encoders at the diffusion level
- **Multi-view fusion** — views must be calibrated (COLMAP or known intrinsics)

### Generation Parameters

- `num_steps=24` is the sweet spot for the cascaded diffusion
- `guidance_scale=4.0` is good for most prompts
- Lower to 3.0 for stylized/abstract outputs
- Raise to 5.0 for photorealistic outputs

### PBR Materials

- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together at 16K
- UV coordinates are baked into the mesh — no Blender post-processing needed
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces (engines, hull plating)
- Roughness <0.3 indicates glossy surfaces (cockpit canopy, polished metal)

### UV Unwrap

- Built-in UV unwrap eliminates downstream xAtlas/Blender work
- UV atlas is automatically generated to fit the 16K texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

### Multi-View Fusion

- Provide 2-8 calibrated views (orthographic or perspective with known intrinsics)
- Multi-view features are injected into UNet cross-attention, not just encoder concatenation
- This produces cleaner backside geometry and more consistent textures than encoder-only fusion

## Strengths

- **Multi-view diffusion fusion** — multi-view features injected into UNet cross-attention (vs encoder-only fusion in v3)
- **Native CLIP-T5-XXL text encoder** — unified text+image encoder, no separate encoder needed
- **16K PBR textures** — 2× resolution of v3's 8K (vs v2's 4K)
- **Fast inference** — ~10s on RTX 4090 (vs ~20s for v3)
- **Tencent Hunyuan3D license** — explicit game-asset carve-out
- **Full PBR pipeline** — albedo + normal + metallic + roughness at 16K
- **Built-in UV unwrap** — no xAtlas/Blender post-processing needed
- **Multi-view backside consistency** — cleaner geometry than v3's single-image approach

## Limitations

- **Still higher VRAM than TripoSR** — ~12GB vs ~6GB
- **Lower fidelity than TRELLIS v6** for raw geometry (TRELLIS specializes in structure)
- **Single-object focus** — no multi-object scenes
- **Tencent custom license** — verify commercial use
- **Multi-view requires calibration** — must provide intrinsics or COLMAP poses
- **Newer than v3** — less battle-tested in production pipelines

## Common Gotchas

- **First inference is slow** — CUDA kernels cache on first call (~30s)
- **Multi-view calibration required** — views must have known intrinsics or COLMAP poses
- **UV unwrap may have seams** — slight UV seams possible; check before material binding
- **Two-stage means slower** — geometry + texture stages, not single-stage
- **Tencent license is custom** — verify commercial use before shipping
- **No Gaussian splat export** — mesh-only output

## When NOT to Use Hunyuan3D-4.0

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need single-stage inference** → Direct3D (~1-3s single-pass)
- **Need sparse voxel output** → Cube3D-XL (octree-based)
- **Need splat-native export** → TRELLIS v6 (splat-primary)
- **Need real-time generation** → TripoSR (sub-second)
