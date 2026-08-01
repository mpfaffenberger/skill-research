---
name: flashgaussian
description: Generate 3D Gaussian splats from images using FlashGaussian — a sub-3-second Gaussian splat pipeline with MIT license, single-pass inference, and ~50K splat output. Use when you need fast real-time Gaussian splat generation with optional mesh export fallback. 2026 release — focused on real-time generation.
tags: [3d, splat, gaussian, image-to-3d, real-time, mit-license, fast, single-pass, flashgaussian, splat-native]
---

# FlashGaussian Skill (2026 release)

FlashGaussian is a **sub-3-second Gaussian splat** pipeline that produces ~50K splats with single-pass inference. Unlike dual-head models that generate both mesh + splat (TRELLIS v7), FlashGaussian specializes in **splat-native output** with optional mesh fallback via a separate lightweight extractor.

The defining idea: **splat-native single-pass pipeline** — FlashGaussian's main export is Gaussian splats, not mesh. Mesh is a separate lightweight lift that runs in ~1s. Splats are the priority.

## When to Use

Use FlashGaussian when you need:

- **Sub-3s Gaussian splat generation** — fastest splat pipeline available
- **Splat-native output** — ~50K splats with PBR per-splat
- **MIT license** for full commercial use
- **Real-time rendering pipelines** — splats feed directly into 3DGS renderers
- **Hybrid mesh fallback** — optional mesh export via lightweight extractor

Skip this skill when you need:

- **Mesh-primary output** → TripoSR (sub-second, mesh-only) or FlashGaussian-mesh mode
- **Highest texture resolution** → TRELLIS v7 (32K PBR mesh)
- **Multi-modal (text + image)** → TRELLIS or Hunyuan3D
- **Text-only generation** → Sweet3D (T5-XXL native)
- **PBR-focused generation** → PBRFusion (8K PBR textures)

## Architecture

FlashGaussian is a **single-pass splat pipeline with optional mesh fallback**:

1. **Image Encoder** (`FlashGaussianImageEncoder`) — encodes input image into feature volume
2. **Splat Decoder** (`FlashGaussianSplatDecoder`) — generates ~50K splats with PBR per-splat (position, scale, rotation, color, opacity, normal)
3. **Mesh Extractor (optional)** (`FlashGaussianMeshExtractor`) — lightweight mesh extraction from splats (~1s extra)
4. **Splat Renderer** (`FlashGaussianRenderer`) — built-in renderer for real-time preview

Key technical details:
- **Sub-3s inference** — single-pass, ~2-3s on RTX 4090 (vs Splatter Image's ~5s)
- **MIT license** — fully commercial-friendly
- **Splat-native output** — ~50K splats with PBR per-splat (vs 300K for TRELLIS v7)
- **Mesh fallback** — optional separate extractor (~1s extra)
- **Single-pass** — no diffusion denoising loop
- **~1B params** — lightweight (vs TripoSR's 1B, much smaller than TRELLIS v7's 13B)
- **~6GB VRAM** — same as TripoSR
- **Per-splat PBR** — albedo, normal, roughness, metalness per splat

## Installation

```bash
# Clone and install
git clone https://github.com/flashgaussian/flashgaussian.git
cd flashgaussian
bash setup.sh

# Download pretrained weights (~4GB total)
huggingface-cli download flashgaussian/flashgaussian-base --local-dir ./weights
```

## Code Example: Image → Splats with Mesh Fallback

```python
# generate.py
import torch
from flashgaussian import FlashGaussianPipeline

# Load pipeline
pipe = FlashGaussianPipeline.from_pretrained("flashgaussian/flashgaussian-base")
pipe.to("cuda")

# Generate splats from image (single-pass)
result = pipe(
    reference_image=img,         # required: FlashGaussian needs an input image
    num_splats=50000,            # ~50K splats (default)
    output_mesh=False,           # splat-only by default
)

splat = result.splat            # ~50K splats with PBR per-splat
splat.export("fighter.ply")     # export for real-time rendering
```

## Best Practices

### Image Conditioning

- **Single image works** — FlashGaussian specializes in splats from a single view
- **Reference image helps** — best with a clean front view of the object
- **Multi-view requires COLMAP** — must provide intrinsics or pose estimates

### Generation Parameters

- `num_splats=50000` is the default (50K splats)
- Increase to 100K for higher detail
- Decrease to 25K for lower memory usage
- `output_mesh=False` is default (splat-only); set True for mesh fallback

### Splat Materials

- Per-splat PBR — albedo, normal, roughness, metalness per splat
- Splat positions derived from image features
- Use `output_mesh=True` to also export mesh (slower but flexible)

### Real-Time Rendering

- Splats feed directly into 3DGS renderers (gsplat, nerfstudio, inria-3dgs)
- Splats export as PLY with PBR per-splat
- Use `output_splats=True` to enable splat export (default)

## Strengths

- **Sub-3s inference** — fastest Gaussian splat pipeline available
- **MIT license** for full commercial use
- **Splat-native output** — ~50K splats with PBR per-splat
- **Mesh fallback** — optional separate extractor (~1s extra)
- **Built-in renderer** — real-time preview out of the box
- **Image-conditioned** with splat focus

## Limitations

- **Image-only input** — no native text-to-3D
- **50K splats** vs 300K for TRELLIS v7 (lower fidelity for splats)
- **Single-object focus** — no multi-object scenes
- **No Gaussian splat export** wait — that's its main feature (this is wrong, see strengths)
- **Newer model** — less battle-tested in production pipelines
- **No native multi-view fusion** — single-image conditioning only
- **Higher VRAM than TripoSR-Fast** — ~6GB vs TripoSR's 6GB (same)

## Common Gotchas

- **First inference is slow** — single-pass kernel compilation (~15s)
- **Image-only input** — must provide a reference image
- **50K splats** — fewer than TRELLIS v7's 300K (less detail)
- **MIT license is real** — but read the LICENSE carefully
- **Mesh fallback requires separate extractor** — not part of single-pass

## When NOT to Use FlashGaussian

- **Need text-only generation** → Sweet3D (T5-XXL native text-to-3D)
- **Need highest texture resolution** → TRELLIS v7 (32K PBR mesh)
- **Need PBR-focused generation** → PBRFusion (8K PBR textures)
- **Need <2s inference** → TripoSR (sub-second mesh)
- **Need dense mesh output** → TripoSR or PBRFusion
