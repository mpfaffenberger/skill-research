---
name: pbrfusion
description: Generate 3D meshes from images using PBRFusion — a PBR-texture-focused image→3D pipeline with cascaded albedo/normal/metallic/roughness prediction, MIT license, and 8K texture output. Use when you need the highest quality PBR materials from a single input image. 2026 release — focused on PBR material fidelity.
tags: [3d, mesh, image-to-3d, pbr, texture, mit-license, game-asset, 8k-pbr, pbrfusion, material-focused]
---

# PBRFusion Skill (2026 release)

PBRFusion is a **PBR-texture-focused** image→3D pipeline that produces the highest quality PBR textures of any open-weight model. Unlike multi-purpose pipelines that generate mesh + texture together, PBRFusion has a dedicated **PBR fusion module** that takes a coarse mesh from any encoder, then generates full PBR materials at 8K resolution across all 4 PBR maps.

The defining idea: **dedicated PBR fusion module** — coarse mesh comes from a shared encoder, then PBRFusion's job is to add the highest-fidelity textures. Specializes in materials over geometry.

## When to Use

Use PBRFusion when you need:

- **Highest quality PBR textures (8K)** out of any open-weight model
- **Dedicated PBR fusion** that specializes in materials over geometry
- **MIT license** for full commercial use
- **Image-conditioned generation** with PBR material focus
- **Game assets** that need realistic materials (metalness, roughness, normal maps)

Skip this skill when you need:

- **Fastest generation** → TripoSR (sub-second) or PBRFusion's quick mode
- **Text-only generation** → Sweet3D (T5-XXL native)
- **Multi-modal (text + image)** → TRELLIS or Hunyuan3D
- **Gaussian splat export** → Splatter Image or FlashGaussian
- **Low VRAM** → TripoSR (6GB) or PBRFusion-fast (4GB)

## Architecture

PBRFusion is a **two-stage pipeline focused on PBR materials**:

1. **Coarse Mesh Encoder** (`PBRFusionCoarseEncoder`) — image → coarse mesh via shared encoder (any backbone works, e.g. TripoSR)
2. **PBR Fusion Module** (`PBRFusionPBRModule`) — separate module dedicated to generating 4 PBR maps at 8K
3. **Material Head** (`PBRFusionMaterialHead`) — albedo + normal + roughness + metalness at 8K resolution
4. **Atlas UV Unwrap** (`PBRFusionAtlasUV`) — built-in UV atlas generation with minimal seams

Key technical details:
- **Two-stage inference** — coarse mesh + PBR fusion (~10-15s on RTX 4090)
- **8K PBR textures** — 8192×8192 per map (vs 4K for Hunyuan3D-2, 32K for TRELLIS v7)
- **Dedicated PBR fusion** — separate module focuses on materials, not geometry
- **MIT license** — fully commercial-friendly
- **Shared encoder** — coarse mesh from any backbone (TripoSR-compatible)
- **Atlas UV unwrap** — minimizes seams vs spherical unwrap
- **~3B params** — smaller than TRELLIS v7's 13B (just the PBR module)
- **~12GB VRAM** — moderate, more than TripoSR (6GB) but less than TRELLIS v7 (26GB)

## Installation

```bash
# Clone and install
git clone https://github.com/pbrfusion/pbrfusion.git
cd pbrfusion
bash setup.sh

# Download pretrained weights (~8GB total)
huggingface-cli download pbrfusion/pbrfusion-base --local-dir ./weights
```

## Code Example: Image + PBR Pipeline with Atlas Unwrap

```python
# generate.py
import torch
from pbrfusion import PBRFusionPipeline

# Load pipeline
pipe = PBRFusionPipeline.from_pretrained("pbrfusion/pbrfusion-base")
pipe.to("cuda")

# Generate from image (PBRFusion needs a reference image)
result = pipe(
    reference_image=img,         # required: PBRFusion needs an input image
    num_steps=20,
    guidance_scale=4.0,
    output_uvs=True,             # built-in UV unwrap (atlas-style)
    output_pbr=True,             # 8K PBR pipeline (4 maps)
)

mesh = result.mesh              # Flexicubes mesh (watertight)
uv_map = mesh.visual.uv        # UV coordinates for material binding
mesh.export("fighter.glb")
```

## Best Practices

### Image Conditioning

- **Single image works** — PBRFusion specializes in PBR from a single view
- **Reference image helps** — best with a clean front view of the object
- **Multi-view requires COLMAP** — must provide intrinsics or pose estimates

### Generation Parameters

- `num_steps=20` is the sweet spot for the PBR module
- `guidance_scale=4.0` is good for most prompts
- Lower to 3.0 for stylized outputs
- Raise to 5.0 for photorealistic outputs

### PBR Materials

- All 4 PBR maps at 8K — albedo, normal, roughness, metalness
- UV coordinates baked into mesh — no Blender post-processing needed
- Atlas-style UV unwrap minimizes seams (vs spherical)
- Use `output_pbr=True` to enable PBR pipeline (default)

### UV Unwrap

- Built-in atlas UV unwrap minimizes seams
- UV atlas is automatically generated to fit the 8K texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

## Strengths

- **8K PBR textures** — highest resolution of any PBR-focused open-weight model
- **Dedicated PBR fusion module** — focuses on materials over geometry
- **MIT license** for full commercial use
- **Image-conditioned** with PBR material focus
- **Atlas UV unwrap** — minimizes seams vs spherical unwrap
- **Built-in UV unwrap** — no xAtlas/Blender post-processing

## Limitations

- **No text conditioning** — image-only, no native text-to-3D
- **Slower than TripoSR** — ~10-15s vs sub-second
- **Higher VRAM than TripoSR** — ~12GB vs ~6GB
- **8K textures** vs 32K for TRELLIS v7 (still high but not the highest)
- **Single-object focus** — no multi-object scenes
- **No Gaussian splat export** — mesh-only output
- **No native multi-view fusion** — single-image conditioning only
- **Newer model** — less battle-tested in production pipelines

## Common Gotchas

- **First inference is slow** — PBR module compilation + CUDA kernels cache (~25s)
- **Image-only input** — must provide a reference image
- **8K atlas may have seams** — slight UV seams possible; check before material binding
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only
- **Higher VRAM than TripoSR** — ~12GB required for 8K textures

## When NOT to Use PBRFusion

- **Need text-only generation** → Sweet3D (T5-XXL native text-to-3D)
- **Need fastest generation** → TripoSR (sub-second)
- **Need highest texture resolution** → TRELLIS v7 (32K PBR)
- **Need low VRAM** → TripoSR (6GB)
- **Need pure NeRF output** → original TRELLIS v1 or LRM-style models
