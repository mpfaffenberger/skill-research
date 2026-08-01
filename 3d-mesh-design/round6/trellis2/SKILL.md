---
name: trellis2
description: Generate high-fidelity 3D meshes from text or images using Microsoft TRELLIS.2's native o-voxel representation. Use when you need production-quality game assets with optional PBR texturing in a single forward pass. The v2 architecture is more compact and faster than TRELLIS v1, with native texturing support. MIT licensed.
tags: [3d, mesh, text-to-3d, image-to-3d, trellis, microsoft, structured-latents, o-voxel, game-asset, pbr, mit-license]
---

# TRELLIS.2 Skill

TRELLIS.2 is Microsoft's successor to TRELLIS (CVPR 2025 Spotlight). It uses a **native o-voxel representation** instead of SLAT, making it more compact and faster while retaining the same architectural elegance. The v2 release also adds a dedicated **texturing stage** (`app_texturing.py`) that produces PBR textures directly, closing the gap with Hunyuan3D-2's two-stage pipeline.

## When to Use

Use TRELLIS.2 when you need:
- **High-fidelity 3D assets** for games with PBR materials
- **Text-to-3D** or **image-to-3D** from a prompt or reference image
- **Structured/part-aware output** (TRELLIS's heritage) for rigging
- **Fast inference** (~5-10s on RTX 4090 with `num_steps=12`)
- **Compact model footprint** — significantly smaller than TRELLIS v1

Skip this skill when you need:
- Real-time generation <1s (use TripoSR)
- The lowest VRAM (<8GB — use TripoSR instead)
- A pure-text pipeline with no shape prior (use Hunyuan3D-2.1 if you want explicit text-to-3D)

## Architecture

TRELLIS.2 is a **two-stage pipeline** with an o-voxel intermediate:

1. **Structured Latent Generation** (`Trellis2Pipeline`) — generates compact o-voxel latents via a rectified flow transformer. Supports text (via CLIP), image (via DINOv2 + SigLIP), or both.
2. **O-Voxel Decoder** — converts latents into a triplane representation, then extracts a watertight mesh via marching cubes.
3. **PBR Texturing (optional)** (`Trellis2TexGenPipeline`) — generates albedo + normal + roughness textures from the mesh + the conditioning image/prompt.

Key technical details:
- **O-voxel representation** — sparse 3D grid with explicit occupancy, vs v1's SLAT (structured latent)
- **Rectified flow matching** — more stable than diffusion for 3D generation
- **Compact model** — ~3B params total (vs TRELLIS v1's ~12B)
- **MIT license** — fully commercial-friendly (no Apple/Stability restrictions)

## Installation

```bash
# Clone and install
git clone https://github.com/microsoft/TRELLIS.2.git
cd TRELLIS.2
bash setup.sh

# Download pretrained weights (~6GB total)
huggingface-cli download microsoft/TRELLIS.2 --local-dir ./weights

# Optional: texture-only weights
huggingface-cli download microsoft/TRELLIS.2-Textures --local-dir ./weights/tex
```

## Code Example: Text → Mesh → PBR Textures

```python
# generate.py
import torch
from trellis2 import Trellis2Pipeline, Trellis2TexGenPipeline

# Load shape pipeline
shape_pipe = Trellis2Pipeline.from_pretrained("microsoft/TRELLIS.2")
shape_pipe.to("cuda")

# Generate mesh from text
result = shape_pipe(
    prompt="a low-poly treasure chest with brass fittings, game-ready",
    num_steps=12,            # faster than default 25
    guidance_scale=4.5,
)

mesh = result.mesh          # trimesh.Trimesh

# Optional: apply PBR textures
tex_pipe = Trellis2TexGenPipeline.from_pretrained("microsoft/TRELLIS.2-Textures")
tex_pipe.to("cuda")
textured = tex_pipe(mesh=mesh, prompt="treasure chest with brass fittings")
mesh = textured.mesh        # now has .material with PBR maps

mesh.export("chest.glb")
print("Saved chest.glb")
```

## Best Practices

- **Use `num_steps=12`** for fast prototyping — bumps to 25 for final assets
- **Pre-encode text** with CLIP for batch generation (avoid re-encoding prompts)
- **Always use `guidance_scale=4.5`** — lower values hallucinate, higher oversaturate
- **Texture pass is optional** — skip it for mobile or 2D-only asset pipelines
- **O-voxel resolution 256³** is the sweet spot — higher is slow, lower chunky

## Strengths

- **Compact and fast** — significantly faster than TRELLIS v1 (~5-10s vs ~15-25s)
- **Native o-voxel** — easier to extract/manipulate than SLAT (v1's structured latent)
- **Optional PBR textures** — `app_texturing.py` produces production-quality albedo + normal + roughness
- **MIT license** — fully commercial-friendly (beats Hunyuan3D-2's Tencent Community License)
- **Dual text + image input** — like Michelangelo but with MIT terms

## Limitations

- **Newer model** — less battle-tested than TRELLIS v1 or Hunyuan3D-2.1
- **Higher VRAM than TripoSR** — ~10-12GB vs ~6GB
- **Texture stage is separate** — needs an extra forward pass vs Hunyuan3D-2.1's unified pipeline
- **Single-image or text input only** — no multi-view fusion like InstantMesh
- **Limited community** — v2 is recent, fewer fine-tunes and integrations

## Common Gotchas

- **Background removal recommended** — feed `rembg`-cleaned images for best fidelity
- **Y-up convention** — rotate -90° on X for Unity (Z-up)
- **Texture pass needs GPU** — CPU-only fallback is ~10× slower
- **O-voxel export requires custom code** — standard `.glb` export is supported via `o-voxel` library
