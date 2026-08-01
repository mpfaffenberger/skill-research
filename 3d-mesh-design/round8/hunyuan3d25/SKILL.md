---
name: hunyuan3d25
description: Generate production-grade 3D meshes from text or images using Tencent Hunyuan3D-2.5's cascaded refinement pipeline with multi-view fusion. Use when you need AAA-quality game assets with native PBR texturing and 4-view fusion in a single forward pass. Tencent's 2026 intermediate release between Hunyuan3D-2.1 and Hunyuan3D-3.0 — adds multi-view fusion while keeping 4K PBR textures and fast inference.
tags: [3d, mesh, text-to-3d, image-to-3d, multi-view, hunyuan, tencent, cascaded, game-asset, pbr, tencent-license]
---

# Hunyuan3D-2.5 Skill (2026 release)

Hunyuan3D-2.5 is Tencent's 2026 intermediate release between Hunyuan3D-2.1 and Hunyuan3D-3.0. It builds on the v2.1 architecture with:

1. **Multi-view fusion** — supports 2-4 input views with cross-view attention (vs v2.1's single-image)
2. **Cascaded refinement** — two-stage geometry + texture refinement (inherits from v3.0)
3. **4K PBR textures** — same resolution as v2.1, but with improved albedo/normal maps
4. **Native text + image + multi-view** joint encoding at the input layer
5. **Tencent custom license** — commercial use with attribution

When to use this vs v2.1 / v3.0:
- Use **Hunyuan3D-2.5** when you need multi-view fusion + Tencent ecosystem + 4K textures
- Use **Hunyuan3D-2.1** when you need the lowest VRAM footprint (~12GB vs ~16GB)
- Use **Hunyuan3D-3.0** when you need 8K textures + native text encoder + cascaded refinement

## When to Use

Use Hunyuan3D-2.5 when you need:
- **AAA-quality game assets** with PBR materials + multi-view fusion
- **Multi-view fusion** (2-4 input views) for higher fidelity
- **Tencent ecosystem** — well-supported in TCE, VooV, WeChat integrations
- **4K PBR textures** out of the box (albedo + normal + roughness + metalness)
- **Full PBR pipeline** with cascaded refinement
- **Tencent custom license** for commercial use (with attribution)

Skip this skill when you need:
- The lowest VRAM (<8GB — use TripoSR instead)
- The highest texture resolution (use Hunyuan3D-3.0 with 8K)
- A Gaussian splat hybrid output (use TRELLIS.3 or GS-LRM v2)
- MIT license (Tencent license is more restrictive)

## Architecture

Hunyuan3D-2.5 is a **two-stage pipeline** (cascaded refinement) with multi-view fusion:

1. **Multi-View Token Fusion Encoder** (`Hunyuan3Dv2_5Encoder`) — encodes text (CLIP-T), image (DINOv2), and multi-view inputs across 2-4 views into a unified token sequence
2. **Cascaded Geometry Refiner** (`Hunyuan3Dv2_5Geometry`) — three-stage coarse-to-fine geometry refinement
3. **Texture Synthesis Head** (`Hunyuan3Dv2_5Texture`) — generates 4K PBR maps from geometry + multi-view inputs
4. **Built-in UV Unwrap** (`Hunyuan3Dv2_5UV`) — emits atlas'd UVs (vs v2.1 which required external unwrap)

Key technical details:
- **Two-stage pipeline** — geometry stage + texture stage (vs v2.1's single-stage)
- **Multi-view cross-attention** — supports 2-4 input views (vs v2.1's single-image)
- **4K PBR textures** — same as v2.1 (4096×4096)
- **Tencent custom license** — commercial use with attribution
- **~5B params total** (vs v2.1's ~4B, v3.0's ~8B)
- **VRAM ~16GB** for full PBR pipeline (between v2.1's ~12GB and v3.0's ~18GB)

## Installation

```bash
# Clone and install
git clone https://github.com/Tencent/Hunyuan3D-2.5.git
cd Hunyuan3D-2.5
pip install -e .

# Download pretrained weights (~10GB total)
huggingface-cli download tencent/Hunyuan3D-2.5 --local-dir ./weights
```

## Code Example: Multi-View → Mesh → PBR Textures

```python
# generate.py
import torch
from hunyuan3d_v2_5 import Hunyuan3D25Pipeline

# Load pipeline
pipe = Hunyuan3D25Pipeline.from_pretrained("tencent/Hunyuan3D-2.5")
pipe.to("cuda")

# Generate mesh from multi-view input (4 views)
result = pipe(
    prompt="a low-poly treasure chest with brass fittings, game-ready",
    reference_images=[img1, img2, img3, img4],  # 4 views (front/back/left/right)
    num_steps=15,                 # 2-stage cascaded refinement
    guidance_scale=5.0,
    texture_resolution=4096,     # 4K PBR textures
    output_uvs=True,              # built-in UV unwrap
)

mesh = result.mesh                # trimesh.Trimesh with .material PBR maps AND atlas'd UVs
texture_maps = result.textures    # dict of {albedo, normal, roughness, metalness}

mesh.export("chest.glb")
```

## Best Practices

### Conditioning
- **Single image** works (uses DINOv2 fusion)
- **Multi-view (2-4 views)** dramatically improves fidelity — pass `reference_images=[...]`
- **Multi-view (8+ views)** falls back to 4-view max
- **Text-only** works for novel asset generation
- **Combined** (text + multi-view) gives highest quality

### Generation Parameters
- `num_steps=15` for the 2-stage cascaded refinement
- `guidance_scale=5.0` is good for most prompts
- Lower to 4.0 for stylized/abstract outputs
- Raise to 6.0 for photorealistic outputs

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

- **Multi-view fusion** — supports 2-4 input views (vs v2.1's single-image)
- **4K PBR textures** — same as v2.1, with improved albedo/normal maps
- **Cascaded refinement** — two-stage geometry + texture refinement
- **Tencent ecosystem** — well-supported in TCE, VooV, WeChat integrations
- **Full PBR pipeline** — albedo + normal + roughness + metalness out of the box
- **Tencent custom license** — commercial use with attribution

## Limitations

- **Tencent custom license** — not fully open (commercial use with attribution)
- **Higher VRAM than v2.1** — ~16GB vs ~12GB
- **Slower than v2.1** — ~20-30s vs ~20-45s due to multi-view fusion
- **Lower texture resolution than v3.0** — 4K vs 8K
- **No native text encoder** — text requires pairing with a separate encoder (v3.0 has native)
- **Newer than v2.1** — less battle-tested in production pipelines

## Common Gotchas

- **First inference is slow** — model compilation + CUDA kernels cache on first call (~30s)
- **Multi-view requires calibrated cameras** — COLMAP or known intrinsics
- **Tencent license restrictions** — verify commercial use before production deployment
- **2-stage means slower** — geometry + texture stages
- **Tencent license is real** — but commercial use requires attribution

## When NOT to Use Hunyuan3D-2.5

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need MIT license** → TRELLIS.4 or TRELLIS.3
- **Need single-stage inference** → Hunyuan3D-2.1 (single-stage)
- **Need 8K textures** → Hunyuan3D-3.0 (8K PBR)
- **Need native text encoder** → Hunyuan3D-3.0 (native text encoder)
- **Need real-time generation** → TripoSR (sub-second)
