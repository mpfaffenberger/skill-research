---
name: bolt3d
description: Generate 3D meshes from text or images using Bolt3D — a novel single-pass feedforward transformer that achieves TripoSR-level speed with diffusion-level quality by distilling a TRELLIS-style cascade into a single forward pass. Use when you need real-time or near-real-time mesh generation with full PBR textures. 2026 release — fastest open-weight PBR generator.
tags: [3d, mesh, text-to-3d, image-to-3d, transformer, feedforward, single-pass, bolt3d, fast, mit-license, game-asset, distilled]
---

# Bolt3D Skill (2026 release)

Bolt3D is a novel **single-pass feedforward transformer** that achieves TripoSR-level speed (~1-3s) with TRELLIS-level quality by distilling a TRELLIS-style two-stage cascade into a single forward pass. The defining idea: **knowledge distillation from a slow diffusion teacher into a fast feedforward student** — the student learns to produce TRELLIS-quality output in one forward pass, no diffusion loop needed.

The defining idea: **diffusion-quality at feedforward speed** — Bolt3D is trained via adversarial + perceptual distillation against a TRELLIS-style teacher, so the student matches teacher quality in a single pass. Game pipelines that need real-time or near-real-time PBR generation get TRELLIS quality without waiting.

## When to Use

Use Bolt3D when you need:

- **Real-time or near-real-time generation** — ~1-3s on RTX 4090 (TripoSR speed, TRELLIS quality)
- **Full PBR out of the box** — albedo + normal + roughness + metalness at 2K
- **MIT license** for full commercial use
- **Single-pass inference** — no diffusion loop, no per-scene optimization
- **Game assets** that need both speed and quality (level-of-detail generation, runtime asset gen)
- **Deterministic output** — same input → same output, no sampling variance

Skip this skill when you need:

- **Maximum quality (no speed constraint)** → TRELLIS v5 (better raw fidelity)
- **Lowest VRAM (<8GB)** → TripoSR (sub-second, 6GB)
- **Sparse voxel output** → Cube3D (octree-based sparsity)
- **Pure NeRF output** → original TRELLIS v1 or LRM-style models
- **Multi-view input** → TRELLIS v5 (multi-view fusion is native there)

## Architecture

Bolt3D is a **single-stage feedforward transformer** with adversarial distillation:

1. **Multi-Modal Encoder** (`Bolt3DEncoder`) — fuses text (CLIP-T), image (DINOv2), and optional sparse point cloud inputs into encoder tokens (lightweight, ~1B params)
2. **Feedforward Transformer** (`Bolt3DTransformer`) — single forward pass produces SLAT-like latent (no diffusion loop, no denoising) — ~2B params
3. **Geometry Decoder** (`Bolt3DGeoDecoder`) — extracts mesh (Flexicubes) from latent in one pass
4. **PBR Shader Head** (`Bolt3DPBRHead`) — generates 2K albedo + normal + roughness + metalness maps in one pass
5. **Adversarial Discriminator** (`Bolt3DDiscriminator`) — used during training only, not inference

Key technical details:

- **Single forward pass** — no diffusion loop, no denoising iterations
- **Adversarial distillation** — trained against TRELLIS-style teacher + perceptual loss
- **SLAT-like latent** — similar structured latent to TRELLIS v5, but produced in one pass
- **2K PBR textures** out of the box (vs TRELLIS v5's 8K)
- **MIT license** — fully commercial-friendly
- **~3B params total** for transformer + decoder stack (vs TRELLIS v5's ~10B)
- **Deterministic output** — no sampling variance, same input → same output

## Installation

```bash
# Clone and install
git clone https://github.com/bolt3d-research/Bolt3D.git
cd Bolt3D
bash setup.sh

# Download pretrained weights (~8GB total)
huggingface-cli download bolt3d/bolt3d-base --local-dir ./weights

# Optional: high-resolution variant (for 4K outputs)
huggingface-cli download bolt3d/bolt3d-hr --local-dir ./weights/hr
```

## Code Example: Text → SLAT → Mesh + PBR

```python
# generate.py
import torch
from bolt3d import Bolt3DPipeline

# Load pipeline
pipe = Bolt3DPipeline.from_pretrained("bolt3d/bolt3d-base")
pipe.to("cuda")

# Generate mesh from text + image (multi-modal conditioning)
result = pipe(
    prompt="a low-poly treasure chest with brass fittings, game-ready",
    reference_image=ref_img,         # optional image conditioning
    output_uvs=True,                 # built-in UV unwrap
    output_pbr=True,                 # full PBR pipeline
)

mesh = result.mesh                   # trimesh.Trimesh with .material PBR maps AND atlas'd UVs
latent = result.slat                 # SLAT-like latent (inspectable)
uv_map = mesh.visual.uv             # UV coordinates for material binding

mesh.export("chest.glb")
```

## Best Practices

### Conditioning

- **Text-only** works for novel asset generation (CLIP-T encodes the prompt)
- **Single image** improves fidelity significantly (DINOv2 fusion)
- **Text + image combined** is best — uses both encoders

### Generation Parameters

- **No diffusion steps to tune** — single forward pass, no `num_steps` or `guidance_scale`
- **Deterministic output** — same input → same output, no sampling variance
- **Faster than diffusion-based** — ~1-3s on RTX 4090 vs ~20-30s for TRELLIS v5

### PBR Materials

- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together at 2K
- UV coordinates are baked into the mesh — no Blender post-processing needed
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces (engines, hull plating)
- Roughness <0.3 indicates glossy surfaces (cockpit canopy, polished metal)

### UV Unwrap

- Built-in UV unwrap eliminates downstream xAtlas/Blender work
- UV atlas is automatically generated to fit the 2K texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

### Performance

- **Sub-3s on RTX 4090** — single forward pass, no diffusion loop
- **Lower VRAM than TRELLIS v5** — ~10GB vs ~18GB
- **No GPU optimization needed** — true feedforward, no per-scene optimization
- **Deterministic output** — no sampling variance, same input → same output

## Strengths

- **Real-time or near-real-time generation** — ~1-3s on RTX 4090 (TripoSR speed)
- **Single-pass inference** — no diffusion loop, no denoising iterations
- **Full PBR out of the box** — albedo + normal + roughness + metalness at 2K
- **MIT license** — fully commercial-friendly
- **Lower VRAM than TRELLIS v5** — ~10GB vs ~18GB
- **Deterministic output** — same input → same output, no sampling variance
- **Game-ready** — fast enough for runtime asset generation, level-of-detail pipelines

## Limitations

- **Lower quality than TRELLIS v5** — distillation is approximate, some artifacts possible
- **2K textures vs 8K for TRELLIS v5** — lower texture resolution
- **No Gaussian splat fallback** — mesh-only output (TRELLIS v5 supports splats)
- **No multi-view fusion** — single-image only (TRELLIS v5 supports 4-16 views)
- **Newer than diffusion-based** — less battle-tested in production pipelines
- **Higher VRAM than TripoSR** — ~10GB vs ~6GB
- **Slower than TripoSR** — ~1-3s vs sub-second

## Common Gotchas

- **First inference is fast** — no diffusion loop, but tokenizer cache on first call (~15s)
- **Distillation artifacts possible** — some textures or geometry may have minor artifacts
- **UV unwrap may have seams** — slight UV seams possible; check before material binding
- **Lower texture resolution than TRELLIS v5** — 2K vs 8K, may not suit hero assets
- **Single-pass means no CFG tuning** — can't tune guidance_scale for style control
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only

## When NOT to Use Bolt3D

- **Need maximum quality** → TRELLIS v5 (highest fidelity)
- **Need sparse voxel output** → Cube3D (octree-based sparsity)
- **Need pure NeRF output** → original TRELLIS v1 or LRM-style models
- **Need sub-second speed** → TripoSR (sub-second, lowest VRAM)
- **Need multi-view fusion** → TRELLIS v5 (multi-view fusion is native there)
- **Need Gaussian splat fallback** → TRELLIS v5 (mesh + splat hybrid)
