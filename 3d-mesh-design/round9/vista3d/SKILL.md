---
name: vista3d
description: Generate 3D meshes from multiple input views (2-4 calibrated reference images) using Vista3D's cross-view fusion. Use when you need a consistent mesh from a small set of product / object photos and prefer an explicit multi-view approach over single-image methods. 2025 release — distinct from SV3D (which outputs images / novel views only) because Vista3D outputs a watertight textured mesh.
tags: [3d, mesh, multi-view, image-to-3d, fusion, calibrated, vista3d, mit-license, game-asset, pbr]
---

# Vista3D Skill (2025 release)

Vista3D is a multi-view-consistent mesh generator that takes **2-4 input views** of the same object and produces a single watertight textured mesh. The defining idea: rather than fusing many views (like TRELLIS.4's 4-16 view pipeline) or relying on a single image (like most diffusion models), Vista3D is purpose-built for the **2-4 view regime** — typically the minimum needed to cover the visible silhouette of an object from a few known angles.

Unlike SV3D (which is "novel view synthesis" — outputs images, not meshes), Vista3D explicitly outputs a mesh in 3D space using cross-view fusion.

## When to Use

Use Vista3D when you need:

- **Mesh output from 2-4 calibrated views** — products, e-commerce items, captured scans
- **Cross-view consistency** when you have only a few input views (cheaper than TRELLIS.4's 4-16 view pipeline)
- **Built-in UV unwrap + PBR texturing** from a small view set
- **MIT license** for full commercial use
- **Watertight mesh output** for game / sim / 3D printing pipelines
- **Faster than TRELLIS.4** when you only have 2-4 views (no need to over-fuse)

Skip this skill when you need:
- **Single-image text-to-3D** → TripoSR or Hunyuan3D-2.1 (faster, lower VRAM)
- **Many views (8-16) for highest fidelity** → TRELLIS.4 (designed for high view counts)
- **Novel view synthesis only (not a mesh)** → SV3D (image-only output)
- **Real-time generation <1s** → TripoSR
- **Gaussian splat hybrid output** → TRELLIS.3 or GS-LRM v2

## Architecture

Vista3D is a **single-stage pipeline** with cross-view fusion:

1. **Multi-View Encoder** (`Vista3DEncoder`) — encodes 2-4 views via per-view DINOv2 + SigLIP, then fuses with a learnable cross-view attention layer
2. **Voxel Decoder** (`Vista3DDecoder`) — predicts a 128³ voxel grid where each cell holds occupancy + per-cell feature vectors
3. **Marching Cubes Extractor** (`Vista3DMeshDecoder`) — extracts watertight mesh from voxel grid
4. **UV Unwrap Head** (`Vista3DUVUnwrap`) — emits atlas'd UVs
5. **PBR Shader Head** (`Vista3DPBRHead`) — generates albedo + normal + roughness + metalness

Key technical details:
- **2-4 view focus** — purpose-built for the small-view regime (vs TRELLIS.4's 4-16 view range)
- **Per-view tokenization** — each view gets its own DINOv2+SigLIP encoding, then cross-view attention fuses them
- **128³ voxel grid** — smaller than TRELLIS.4 (256³) but adequate for the focused task
- **Voxel decoder** — single-stage diffusion transformer (~3-4B params)
- **Built-in UV unwrap + PBR shader head** — same as TRELLIS.4
- **MIT license** — fully commercial-friendly
- **~4B params total** (vs TRELLIS.4's ~7B)
- **Single-stage generation** — no cascaded refinement, just one pass

## Installation

```bash
# Clone and install
git clone https://github.com/vista3d-team/vista3d.git
cd vista3d
bash setup.sh

# Download pretrained weights (~8GB total)
huggingface-cli download vista3d/vista3d-base --local-dir ./weights
```

## Code Example: 4-View → Mesh → PBR Textures

```python
# generate.py
import torch
from vista3d import Vista3DPipeline

# Load pipeline
pipe = Vista3DPipeline.from_pretrained("vista3d/vista3d-base")
pipe.to("cuda")

# Generate mesh from 4 calibrated views
result = pipe(
    reference_images=[front_img, back_img, left_img, right_img],  # 4 calibrated views
    cameras=cameras,                # list of 4x4 extrinsics + intrinsics
    num_steps=16,                   # single-stage diffusion
    guidance_scale=3.5,
    output_uvs=True,                # built-in UV unwrap
    output_pbr=True,                # full PBR pipeline
)

mesh = result.mesh                  # trimesh.Trimesh with .material PBR maps AND atlas'd UVs
uv_map = mesh.visual.uv            # UV coordinates for material binding

mesh.export("chest.glb")
```

## Best Practices

### Conditioning
- **2 views** (front + back) — minimum viable; loses side detail
- **3 views** (front + back + one side) — better; covers silhouette
- **4 views** (front + back + left + right) — recommended; full coverage
- **More than 4 views** — diminishing returns; TRELLIS.4 is better here
- **Text-only** is **not** supported by Vista3D (multi-view image-only)
- **Combined text + multi-view** is not supported (Vista3D is image-only by design)

### Generation Parameters
- `num_steps=16` is the sweet spot for the single-stage diffusion
- `guidance_scale=3.5` is good for most view sets
- Lower to 2.5 for stylized/abstract outputs
- Raise to 4.5 for photorealistic outputs

### PBR Materials
- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together
- UV coordinates are baked into the mesh — no Blender post-processing needed
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces
- Roughness <0.3 indicates glossy surfaces

### UV Unwrap
- Built-in UV unwrap eliminates downstream xAtlas/Blender work
- UV atlas is automatically generated to fit the texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

## Strengths

- **Purpose-built for 2-4 views** — outperforms TRELLIS.4 when you only have 2-4 calibrated views
- **Cheaper than TRELLIS.4** — ~10GB VRAM vs ~16GB (smaller voxel grid, single-stage)
- **Faster than TRELLIS.4** — ~10-15s vs ~30-45s (single-stage diffusion)
- **MIT license** — fully commercial-friendly
- **Cross-view fusion** — fuses the views explicitly, not just per-view averaging
- **Voxel output is queryable** — surface cells can be inspected as voxel tokens (similar to Cube3D)

## Limitations

- **Only 2-4 views supported** — more views is wasted compute; less views loses coverage
- **No text conditioning** — image-only (unlike Cube3D or TRELLIS)
- **Lower resolution than TRELLIS.4** — 128³ vs 256³ voxel grid
- **No Gaussian splat fallback** — mesh-only output
- **Newer than TRELLIS family** — less battle-tested in production pipelines
- **Calibration required** — needs calibrated camera extrinsics+intrinsics for cross-view attention
- **Single-stage** — no cascaded refinement like Cube3D

## Common Gotchas

- **First inference is slow** — model compilation + CUDA kernels cache on first call (~20s)
- **Calibration must be accurate** — off-axis views can produce ghosting at seams
- **128³ caps mesh detail** — a 5cm part is fine; a 5mm bolt may be too small
- **No text encoder** — text prompts are silently ignored (unlike Cube3D or TRELLIS)
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only

## When NOT to Use Vista3D

- **Need text-to-3D** → Cube3D or TRELLIS.4 (text encoder supported)
- **Need 8-16 view fusion** → TRELLIS.4 (designed for high view counts)
- **Need <6GB VRAM** → TripoSR
- **Need real-time generation** → TripoSR (sub-second)
- **Need Gaussian splat fallback** → TRELLIS.3 (splat export) or GS-LRM v2
- **Need pure NeRF output** → original LRM-style models
