---
name: hunyuan3d3
description: Generate high-quality 3D meshes from text or images using Tencent's Hunyuan3D-3.0 two-stage pipeline. Use when you need AAA-quality game assets with native text-to-3D support and full PBR texturing. Successor to Hunyuan3D-2.0 (Round 1) and Hunyuan3D-2.1 (Round 3). 2026 release — adds native text encoder, improved cascaded refinement, and 8K texture support.
tags: [3d, mesh, text-to-3d, image-to-3d, hunyuan3d, tencent, cascaded-refinement, two-stage, pbr, 8k-textures, custom-license]
---

# Hunyuan3D-3.0 Skill (2026 release)

Hunyuan3D-3.0 is Tencent's third-generation 3D generation pipeline, building on the v2.x architecture with significant improvements:

1. **Native text encoder** — first Hunyuan3D version with native text input (vs CLIP-only in v2.x)
2. **Improved cascaded refinement** — better geometry refinement at higher resolution (vs v2.x's lower quality)
3. **8K texture support** — generates up to 8192×8192 PBR textures (vs 4K in v2.1)
4. **Watertight topology** — explicit topology priors ensure no boundary holes
5. **Faster inference** — ~15-25s on RTX 4090 (vs ~30-45s in v2.1)

When to use this vs v2.1:
- Use **Hunyuan3D-3.0** when you want the highest quality text-to-3D + PBR with 8K textures
- Use **Hunyuan3D-2.1** when you want the smallest model footprint or faster inference
- Use **Hunyuan3D-2.0** when you need the most battle-tested pipeline

## When to Use

Use Hunyuan3D-3.0 when you need:
- **Native text-to-3D** (no separate image encoder needed)
- **AAA-quality PBR texturing** with up to 8K textures
- **Cascaded refinement** for high-quality geometry (low → mid → high resolution)
- **Tencent ecosystem** support (TCE, VooV, WeChat integrations)
- **Full PBR pipeline** with separate albedo, normal, roughness, metalness

Skip this skill when you need:
- Real-time generation <5s (use TripoSR or TripoSG)
- The lowest VRAM (<8GB — use TripoSR instead)
- A pure-text pipeline with the smallest model (use Step1X-3D for fully-open Apache 2.0)
- A multi-view fusion pipeline (use InstantMesh or SV3D as preprocessing)

## Architecture

Hunyuan3D-3.0 is a **two-stage pipeline** with cascaded refinement:

1. **Stage 1: Sparse Structure Generation** (`Hunyuan3D3Stage1`) — generates coarse shape via diffusion transformer conditioned on text (CLIP-T) or image (DINOv2 + SigLIP)
2. **Stage 2: Dense Mesh Generation** (`Hunyuan3D3Stage2`) — refines to watertight mesh with cascaded refinement (low → mid → high res)
3. **PBR Texture Synthesis** (`Hunyuan3D3TexGen`) — generates albedo + normal + roughness + metalness maps up to 8K resolution

Key technical details:
- **Native text encoder** — CLIP-T + custom Hunyuan text encoder (vs CLIP-only in v2.x)
- **Cascaded refinement** — three-stage geometry refinement (vs two-stage in v2.x)
- **8K texture support** — 8192×8192 max (vs 4096 in v2.1)
- **Watertight topology** — explicit topology priors in Stage 2
- **Custom license** — Tencent custom license (commercial use with attribution, similar to v2.1)
- **~8B params total** (vs ~4B in v2.1, ~2B in v2.0)
- **Faster than v2.1** — ~15-25s on RTX 4090 (vs ~30-45s in v2.1)

## Installation

```bash
# Clone and install
git clone https://github.com/Tencent-Hunyuan/Hunyuan3D-3.git
cd Hunyuan3D-3
bash setup.sh

# Download pretrained weights (~15GB total)
huggingface-cli download Tencent-Hunyuan/Hunyuan3D-3 --local-dir ./weights

# Optional: PBR-only weights (for texture synthesis without shape)
huggingface-cli download Tencent-Hunyuan/Hunyuan3D-3-PBR --local-dir ./weights/pbr
```

## Code Example: Text → Mesh → PBR Textures

```python
# generate.py
import torch
from hunyuan3d3 import Hunyuan3D3Pipeline

# Load pipeline
pipe = Hunyuan3D3Pipeline.from_pretrained("Tencent-Hunyuan/Hunyuan3D-3")
pipe.to("cuda")

# Generate mesh from text
result = pipe(
    prompt="a low-poly treasure chest with brass fittings, game-ready",
    num_inference_steps=20,         # default for Stage 1
    guidance_scale=4.5,
    texture_resolution=8192,       # 8K max (vs 4K in v2.1)
    output_pbr=True,               # full PBR maps
)

mesh = result.mesh                  # trimesh.Trimesh with .material PBR maps
mesh.export("chest.glb")
```

## Best Practices

### Conditioning
- **Text-only** works well for novel asset generation
- **Image conditioning** improves fidelity — pass `reference_image=img` after text
- **Text + image combined** gives highest quality

### Generation Parameters
- `num_inference_steps=20` is default for Stage 1 — balances speed vs quality
- `guidance_scale=4.5` is good for most prompts
- Lower to 3.5 for stylized/abstract outputs
- Raise to 5.5 for photorealistic outputs

### PBR Materials
- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together
- Texture resolution scales from 1K to 8K based on quality settings
- Metalness values >0.5 indicate metallic surfaces
- Roughness <0.3 indicates glossy surfaces

### Cascaded Refinement
- Stage 1 → Stage 2 is automatic
- Skip Stage 2 only if you want very low-poly output
- Higher `guidance_scale` improves Stage 2 quality but slows inference

## Strengths

- **Native text-to-3D** — first Hunyuan3D with built-in text encoder
- **8K PBR textures** — highest resolution in any open-weight model
- **Cascaded refinement** — three-stage geometry refinement gives high-quality meshes
- **Tencent ecosystem** — well-supported in TCE, VooV, WeChat
- **Full PBR pipeline** — albedo + normal + roughness + metalness out of the box
- **Faster than v2.1** — ~15-25s vs ~30-45s

## Limitations

- **Larger model than v2.1** — ~8B vs ~4B params
- **Higher VRAM than v2.1** — ~18GB vs ~12GB for full PBR pipeline
- **Tencent custom license** — not fully open (commercial use with attribution)
- **No multi-view fusion** — single-image or text only (no InstantMesh-style multi-view)
- **No UV unwrap out of the box** — needs xAtlas or Blender downstream
- **Newer than v2.1** — less battle-tested in production pipelines

## Common Gotchas

- **First inference is slow** — model compilation + CUDA kernels cache on first call (~45s)
- **8K textures need 24GB+ VRAM** — falls back to 4K on lower VRAM
- **Text encoder is brand new** — works best with English prompts
- **PBR maps are not perfectly aligned** — slight UV seams possible
- **Tencent license** — read carefully; not OSI-approved

## When NOT to Use Hunyuan3D-3.0

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need MIT license** → Step1X-3D (Apache 2.0) or TRELLIS.3
- **Need multi-view fusion** → InstantMesh or SV3D as preprocessing
- **Need real-time generation** → TripoSR (sub-second)
- **Need smallest model** → TripoSR (~1B params)
