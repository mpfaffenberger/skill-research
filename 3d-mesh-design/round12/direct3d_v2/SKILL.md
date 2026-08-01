---
name: direct3d_v2
description: Generate 3D meshes from text or images using Direct3D v2 — Apple's 2nd-generation single-pass mesh generator with multi-view support, improved fidelity, and 2-3s inference on RTX 4090. Use when you need fast, deterministic single-pass inference with multi-view input for game assets. 2026 release — newest Direct3D generation, building on Direct3D v1.
tags: [3d, mesh, text-to-3d, image-to-3d, single-pass, apple, multi-view-fusion, fast-inference, deterministic, mit-equivalent-license, game-asset, direct3d-v2]
---

# Direct3D v2 Skill (2026 release)

Direct3D v2 is Apple's 2nd-generation **single-pass mesh generator**, the successor to Direct3D v1 (round 3). The defining upgrades over v1 are: **multi-view support** (2-4 calibrated views fused at the encoder level), **2-3s inference on RTX 4090** (vs ~1-3s for v1), **improved fidelity via cascaded refinement** (vs v1's pure single-pass), and **built-in UV unwrap** (vs v1's no UV unwrap).

The defining idea: **single-pass inference with multi-view support** — instead of slow cascaded diffusion (Hunyuan3D-5: ~3-5s) or large SLAT models (TRELLIS v7: ~30-40s), Direct3D v2 uses a single forward pass with optional multi-view fusion. Game pipelines get fast, deterministic output without GPU-costly 4090 workloads.

## When to Use

Use Direct3D v2 when you need:

- **Fast single-pass inference** (~2-3s vs ~1-3s for v1)
- **Multi-view support** (2-4 calibrated views for backside consistency)
- **Deterministic output** — same input → same output, no sampling variance
- **Built-in UV unwrap** — no xAtlas/Blender post-processing needed
- **Game assets** that need fast, deterministic output for pipelines
- **Apple-equivalent license** — commercial-friendly for game asset use (similar to MIT)

Skip this skill when you need:

- **Sub-1s inference** → TripoSR (sub-second, 6GB VRAM)
- **Highest mesh fidelity** → TRELLIS v6/v7 (specializes in structure)
- **Splat-native export** → TRELLIS v6/v7 (splat-primary export)
- **Dense voxel output** → Cube3D-XL (1024³ dense voxel)
- **Pure NeRF output** → original TRELLIS v1 or LRM-style models

## Architecture

Direct3D v2 is a **single-pass pipeline with optional multi-view fusion and built-in UV unwrap**:

1. **Multi-View Fusion Encoder** (`Direct3DV2MVFEncoder`) — encodes 2-4 calibrated views into a unified feature volume (fused at encoder level)
2. **Single-Pass UNet** (`Direct3DV2UNet`) — single forward pass generates triplane latent (no diffusion denoising loop)
3. **Cascaded Refinement** (`Direct3DV2Refinement`) — light cascaded refinement (2 stages) for fidelity improvement
4. **Geometry Decoder** (`Direct3DV2GeometryDecoder`) — extracts mesh from triplane via Flexicubes
5. **Texture Decoder** (`Direct3DV2TextureDecoder`) — applies 4K PBR textures (albedo + normal + metallic + roughness)
6. **UV Unwrap Head** (`Direct3DV2UVHead`) — built-in UV unwrap eliminates downstream xAtlas/Blender work (NEW in v2)

Key technical details:

- **Single-pass inference** — ~2-3s on RTX 4090 (vs v1's ~1-3s)
- **Multi-view fusion** — 2-4 views fused at encoder level (NEW in v2)
- **Cascaded refinement** — 2-stage light refinement for fidelity improvement (NEW in v2)
- **Built-in UV unwrap** — eliminates downstream xAtlas/Blender work (NEW in v2)
- **Deterministic output** — same input → same output, no sampling variance
- **4K PBR textures** — 4096×4096 atlas'd UVs with full PBR maps
- **Apple-equivalent license** — MIT-equivalent terms for game asset use (NEW in v2)
- **~1.5B params** for UNet + refinement (vs v1's 1B)

## Installation

```bash
# Clone and install
git clone https://github.com/apple/Direct3D-v2.git
cd Direct3D-v2
pip install -e .

# Download pretrained weights (~4GB total, lightweight)
huggingface-cli download apple/Direct3D-v2-base --local-dir ./weights
```

## Code Example: Text + Multi-View → Mesh with 4K PBR (2-3s)

```python
# generate.py
import torch
from direct3d_v2 import Direct3DV2Pipeline

# Load pipeline
pipe = Direct3DV2Pipeline.from_pretrained("apple/Direct3D-v2-base")
pipe.to("cuda")

# Generate mesh with full PBR from text + multi-view (single-pass!)
result = pipe(
    prompt="a low-poly starfighter with twin engines, game-ready",
    multi_views=multi_view_list,     # 2-4 calibrated views (optional)
    output_uvs=True,                 # built-in UV unwrap
    output_pbr=True,                 # full PBR pipeline
    texture_resolution=4096,         # 4K textures
)

mesh = result.mesh                   # trimesh.Trimesh with PBR maps AND atlas'd UVs
uv_map = mesh.visual.uv             # UV coordinates for material binding

mesh.export("fighter.glb")
```

## Best Practices

### Conditioning

- **Text-only** works for novel asset generation (CLIP-T5 encodes the prompt)
- **Multi-view (2-4 views)** dramatically improves backside consistency (vs single-image)
- **Text + multi-view combined** is best — uses both encoders at the encoder level
- **Multi-view fusion** — views must be calibrated (COLMAP or known intrinsics)

### Generation Parameters

- **No diffusion denoising loop** — single forward pass
- `guidance_scale` not used (deterministic, no sampling)
- Use `num_refinement_stages=2` for light refinement (default)
- Lower to 1 for fastest inference (~2s)

### PBR Materials

- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together at 4K
- UV coordinates are baked into the mesh — no Blender post-processing needed (NEW in v2)
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces (engines, hull plating)
- Roughness <0.3 indicates glossy surfaces (cockpit canopy, polished metal)

### UV Unwrap

- Built-in UV unwrap eliminates downstream xAtlas/Blender work (NEW in v2)
- UV atlas is automatically generated to fit the 4K texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

### Multi-View Fusion

- Provide 2-4 calibrated views (orthographic or perspective with known intrinsics)
- Multi-view features are concatenated at encoder level (not diffusion level like Hunyuan3D-5)
- This produces cleaner backside geometry than single-image single-pass

### Deterministic Output

- Same input → same output, no sampling variance
- Useful for reproducible pipelines and testing
- No random seed management needed

## Strengths

- **Single-pass inference** — ~2-3s on RTX 4090 (no diffusion denoising loop)
- **Multi-view support** — 2-4 calibrated views for backside consistency (NEW in v2)
- **Built-in UV unwrap** — eliminates downstream xAtlas/Blender work (NEW in v2)
- **Deterministic output** — same input → same output, no sampling variance
- **Apple-equivalent license** — MIT-equivalent terms for game asset use (NEW in v2)
- **Full PBR pipeline** — albedo + normal + metallic + roughness at 4K
- **Lightweight** — ~1.5B params (vs TripoSR's ~1B, Direct3D v1's 1B)
- **Low VRAM** — ~6GB (vs TripoSR's 6GB, Direct3D v1's 8GB)
- **Cascaded refinement** — 2-stage light refinement for fidelity improvement (NEW in v2)

## Limitations

- **Lower fidelity than TRELLIS v6/v7** — single-pass has limits
- **Lower fidelity than Hunyuan3D-5** — cascaded distillation has higher fidelity
- **Single-object focus** — no multi-object scenes
- **Multi-view requires calibration** — must provide intrinsics or COLMAP poses
- **Newer than v1** — less battle-tested in production pipelines
- **No Gaussian splat export** — mesh-only output
- **4K textures (vs 16K for Hunyuan3D-5)** — lower texture resolution

## Common Gotchas

- **First inference is slow** — CUDA kernels cache on first call (~15s)
- **Multi-view calibration required** — views must have known intrinsics or COLMAP poses
- **UV unwrap may have seams** — slight UV seams possible; check before material binding
- **Single-pass means deterministic** — no random seed management needed
- **No cascaded distillation** — full inference is needed for each new prompt
- **Apple-equivalent license** — verify commercial use before shipping (NEW in v2)
- **No Gaussian splat export** — mesh-only output

## When NOT to Use Direct3D v2

- **Need sub-1s inference** → TripoSR (sub-second, 6GB VRAM)
- **Need highest mesh fidelity** → TRELLIS v6/v7 (specializes in structure)
- **Need splat-native export** → TRELLIS v6/v7 (splat-primary export)
- **Need dense voxel output** → Cube3D-XL (1024³ dense voxel)
- **Need pure NeRF output** → original TRELLIS v1 or LRM-style models
- **Need highest texture resolution** → TRELLIS v7 (32K) or Hunyuan3D-5 (16K)
