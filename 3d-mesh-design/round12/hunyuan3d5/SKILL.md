---
name: hunyuan3d5
description: Generate 3D meshes from text or images using Hunyuan3D-5 — Tencent's 5th-generation diffusion-based mesh generator with aggressive cascaded distillation enabling sub-5s inference on RTX 4090, native multi-view diffusion fusion at the UNet level, and 16K PBR textures. Use when you need fast text-to-3D inference with full PBR pipeline for game assets. 2026 release — newest Hunyuan3D generation, building on Hunyuan3D v1-v4.
tags: [3d, mesh, text-to-3d, image-to-3d, diffusion, tencent, multi-view-fusion, native-text-encoder, 16k-pbr, game-asset, pbr, tencent-license, fast-inference, cascaded-distillation]
---

# Hunyuan3D-5 Skill (2026 release)

Hunyuan3D-5 is Tencent's 5th-generation **diffusion-based mesh generator**, the successor to Hunyuan3D-4.0 (round 11). The defining upgrades over v4 are: **sub-5s inference on RTX 4090** (vs ~10s for v4) via aggressive cascaded distillation, **native multi-view diffusion fusion** (2-8 views fused at the UNet level, not just at the encoder), **unified CLIP-T5-XXL-XXL text+image encoder** (~8B params, larger than v4's ~6B), and **16K PBR textures** with reduced memory footprint.

The defining idea: **sub-5s inference via cascaded distillation** — instead of slow cascaded diffusion (v4: ~10s), Hunyuan3D-5 uses 4-stage progressive distillation where each stage is a fast distilled student. Game pipelines can iterate on text-to-3D at near-realtime pace without GPU-costly 4090 workloads.

## When to Use

Use Hunyuan3D-5 when you need:

- **Fast text-to-3D inference** (~3-5s vs ~10s for v4)
- **Multi-view diffusion fusion** for consistent backside geometry (2-8 calibrated views)
- **Native text-to-3D** with CLIP-T5-XXL-XXL encoder (~8B params unified text+image)
- **Full PBR pipeline** with 16K textures (albedo + normal + metallic + roughness)
- **Game assets** that need both shape and texture quality at near-realtime pace
- **Tencent Hunyuan3D license** — explicit game-asset carve-out

Skip this skill when you need:

- **Real-time generation <1s** → TripoSR (sub-second, 6GB VRAM)
- **Lowest VRAM (<8GB)** → TripoSR (6GB) or Direct3D v1 (8GB)
- **Single-stage inference** → Direct3D v1/v2 (~1-3s single-pass)
- **Sparse voxel representation** → TRELLIS v6/v7 or Cube3D-XL
- **Splat-native export** → TRELLIS v6/v7 (splat-primary export)

## Architecture

Hunyuan3D-5 is a **two-stage cascaded diffusion pipeline with multi-view fusion and aggressive distillation**:

1. **Native Text Encoder** (`Hunyuan3D5TextEncoder`) — CLIP-T5-XXL-XXL unified text+image encoder (~8B params), fused at the diffusion UNet level
2. **Multi-View Fusion Encoder** (`Hunyuan3D5MVFEncoder`) — encodes 2-8 calibrated views into a unified feature volume
3. **Cascaded Distillation UNet** (`Hunyuan3D5UNet`) — 4-stage progressive distillation (vs v4's 2-stage):
   - Stage 1: 4-step student distillation (~1s)
   - Stage 2: 2-step student distillation (~1s)
   - Stage 3: 1-step student distillation (~1s)
   - Stage 4: Refinement pass (~1s)
   Total: ~3-5s on RTX 4090 (vs ~10s for v4)
4. **Geometry Decoder** (`Hunyuan3D5GeometryDecoder`) — extracts mesh from triplane via Flexicubes
5. **Texture Decoder** (`Hunyuan3D5TextureDecoder`) — applies 16K PBR textures (albedo + normal + metallic + roughness)
6. **UV Unwrap Head** (`Hunyuan3D5UVHead`) — built-in UV unwrap eliminates downstream xAtlas/Blender work

Key technical details:

- **Sub-5s inference on RTX 4090** — via 4-stage cascaded distillation (vs v4's ~10s)
- **Multi-view diffusion fusion** — multi-view features injected into UNet cross-attention (not just encoder concatenation)
- **CLIP-T5-XXL-XXL text encoder** — ~8B params (vs v4's ~6B), unified text+image encoder
- **16K PBR textures** — 16384×16384 atlas'd UVs with full PBR maps
- **Triplane representation** — 256³×32 triplane features (same as v4)
- **Full PBR pipeline** — metallic + roughness + albedo + normal maps
- **Tencent Hunyuan3D license** — explicit game-asset carve-out
- **~6B params total** for distilled students (vs v4's ~8B, v3's ~10B)

## Installation

```bash
# Clone and install
git clone https://github.com/Tencent-Hunyuan/Hunyuan3D-5.git
cd Hunyuan3D-5
pip install -e .

# Download pretrained weights (~12GB total, includes all 4 distillation stages)
huggingface-cli download tencent/Hunyuan3D-5 --local-dir ./weights

# Optional: load only the final stage for fastest inference (~3s vs ~5s)
huggingface-cli download tencent/Hunyuan3D-5-stage4-only --local-dir ./weights/stage4
```

## Code Example: Text + Multi-View → Mesh with 16K PBR (sub-5s)

```python
# generate.py
import torch
from hunyuan3d_5 import Hunyuan3D5Pipeline

# Load pipeline
pipe = Hunyuan3D5Pipeline.from_pretrained("tencent/Hunyuan3D-5")
pipe.to("cuda")

# Generate mesh with full PBR from text + multi-view (sub-5s on RTX 4090!)
result = pipe(
    prompt="a low-poly starfighter with twin engines, game-ready",
    multi_views=multi_view_list,     # 2-8 calibrated views (multi-view fusion)
    num_steps=4,                     # distilled step count (vs 24 for v4)
    guidance_scale=4.0,
    output_uvs=True,                 # built-in UV unwrap
    output_pbr=True,                 # full PBR pipeline
    texture_resolution=16384,        # 16K textures
    fast_mode=True,                  # skip stage 4 for ~3s vs ~5s
)

mesh = result.mesh                   # trimesh.Trimesh with PBR maps AND atlas'd UVs
uv_map = mesh.visual.uv             # UV coordinates for material binding

mesh.export("fighter.glb")
```

## Best Practices

### Conditioning

- **Text-only** works well for novel asset generation (CLIP-T5-XXL-XXL encodes the prompt)
- **Multi-view (2-8 views)** dramatically improves backside consistency (vs single-image)
- **Text + multi-view combined** is best — uses both encoders at the diffusion level
- **Multi-view fusion** — views must be calibrated (COLMAP or known intrinsics)

### Generation Parameters

- `num_steps=4` is the sweet spot for distilled inference (vs v4's 24 steps)
- `guidance_scale=4.0` is good for most prompts
- Lower to 3.0 for stylized/abstract outputs
- Raise to 5.0 for photorealistic outputs
- Use `fast_mode=True` to skip stage 4 refinement (~3s vs ~5s)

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

### Cascaded Distillation

- 4-stage progressive distillation (vs v4's 2-stage)
- Each stage is a fast distilled student
- Use `fast_mode=True` to skip stage 4 for fastest inference
- Stage 4 adds ~2s for marginal quality improvement

## Strengths

- **Sub-5s inference on RTX 4090** — 2-3× faster than v4 (~10s) via cascaded distillation
- **Multi-view diffusion fusion** — multi-view features injected into UNet cross-attention (vs encoder-only fusion in v4)
- **Native CLIP-T5-XXL-XXL text encoder** — unified text+image encoder, no separate text encoder needed
- **16K PBR textures** — same resolution as v4 (16K), 2× v3's 8K (4× v2's 4K)
- **Tencent Hunyuan3D license** — explicit game-asset carve-out
- **Full PBR pipeline** — albedo + normal + metallic + roughness at 16K
- **Built-in UV unwrap** — no xAtlas/Blender post-processing needed
- **Multi-view backside consistency** — cleaner geometry than v3's single-image approach
- **Cascaded distillation** — 4-stage progressive distillation for fast inference
- **Fast mode** — optional `fast_mode=True` skips stage 4 for ~3s inference

## Limitations

- **Still higher VRAM than TripoSR** — ~10GB vs ~6GB
- **Lower fidelity than TRELLIS v6/v7** for raw geometry (TRELLIS specializes in structure)
- **Single-object focus** — no multi-object scenes
- **Tencent custom license** — verify commercial use
- **Multi-view requires calibration** — must provide intrinsics or COLMAP poses
- **Newer than v4** — less battle-tested in production pipelines
- **No Gaussian splat export** — mesh-only output
- **Distillation may sacrifice fine detail** — fast mode skips stage 4 refinement

## Common Gotchas

- **First inference is slow** — CUDA kernels cache on first call (~20s)
- **Multi-view calibration required** — views must have known intrinsics or COLMAP poses
- **UV unwrap may have seams** — slight UV seams possible; check before material binding
- **Distillation overhead** — first distillation stage compilation may take ~30s
- **Two-stage means slower** — geometry + texture stages, not single-stage
- **Tencent license is custom** — verify commercial use before shipping
- **No Gaussian splat export** — mesh-only output
- **fast_mode may sacrifice detail** — only use when speed is critical

## When NOT to Use Hunyuan3D-5

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need single-stage inference** → Direct3D v1/v2 (~1-3s single-pass)
- **Need sparse voxel output** → Cube3D-XL (octree-based)
- **Need splat-native export** → TRELLIS v6/v7 (splat-primary export)
- **Need real-time generation** → TripoSR (sub-second)
- **Need absolute top mesh fidelity** → TRELLIS v6/v7 (specializes in structure)
