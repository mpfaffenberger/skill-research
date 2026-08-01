---
name: gslrm2
description: Generate 3D Gaussian splat representations from sparse images using Google Research's GS-LRM v2 architecture. Use when you need fast feedforward 3D reconstruction for novel view synthesis or downstream mesh extraction. Successor to the original GS-LRM (ICML 2025). 2026 release — adds multi-modal token fusion, improved Gaussian parameter head, and 256-resolution token grids.
tags: [3d, gaussian-splat, gs-lrm, google, large-reconstruction-model, lrm, feedforward, novel-view-synthesis, mit-license]
---

# GS-LRM v2 Skill (2026 release)

GS-LRM v2 is Google Research's second-generation 3D Gaussian Splat Large Reconstruction Model, building on the v1 architecture with significant improvements:

1. **Multi-modal token fusion** — joint image + text + sparse point encoding (vs image-only in v1)
2. **Improved Gaussian parameter head** — predicts SH coefficients for view-dependent appearance (vs RGB-only in v1)
3. **256-resolution token grids** — higher resolution token sampling (vs 128 in v1)
4. **Optional mesh extraction** — DMTet-based mesh extraction from splat density (vs splat-only in v1)
5. **Faster inference** — ~2-5s on RTX 4090 (vs ~5-10s in v1)

When to use this vs v1:
- Use **GS-LRM v2** when you want the highest quality splats + mesh extraction + text conditioning
- Use **GS-LRM v1** when you need the smallest model footprint or fastest inference
- Use **pixelSplat / Splatt3R** when you need sub-second inference (not LRM-based)

## When to Use

Use GS-LRM v2 when you need:
- **Feedforward 3D Gaussian splatting** from sparse images (4-16 views)
- **Novel view synthesis** with view-dependent appearance
- **Optional mesh extraction** for hybrid pipelines
- **Fast inference** (~2-5s on RTX 4090)
- **MIT license** for full commercial use

Skip this skill when you need:
- Real-time generation <1s (use TripoSR for image→mesh, pixelSplat for splat)
- The lowest VRAM (<6GB — use TripoSR instead)
- A pure-text pipeline with no shape prior (use Hunyuan3D-3.0 or TRELLIS.3)
- A multi-view fusion pipeline (use InstantMesh for image→mesh)

## Architecture

GS-LRM v2 is a **single-stage transformer** that predicts 3D Gaussian splats from sparse images:

1. **Multi-Modal Encoder** (`GSLRMv2Encoder`) — encodes images (DINOv2 + SigLIP), text (CLIP-T), and sparse points (PointMAE) into a unified token sequence
2. **Transformer Backbone** (`GSLRMv2Transformer`) — processes tokens via 24-layer transformer with rotary position encoding
3. **Gaussian Parameter Head** (`GSLRMv2GaussianHead`) — predicts per-Gaussian parameters: position (xyz), scale (3D), rotation (quaternion), opacity (scalar), and SH coefficients (RGB + view-dependent)
4. **Optional Mesh Extraction** (`GSLRMv2MeshExtractor`) — DMTet-based extraction of mesh from splat density field

Key technical details:
- **256-resolution token grids** — 256³ token sampling (vs 128³ in v1)
- **Multi-modal token fusion** — first GS-LRM with text/image/sparse-point fusion
- **SH coefficients** — view-dependent appearance (vs RGB-only in v1)
- **MIT license** — fully commercial-friendly
- **~1.5B params total** (vs ~1B in v1)
- **Faster than v1** — ~2-5s on RTX 4090 (vs ~5-10s in v1)

## Installation

```bash
# Clone and install
git clone https://github.com/google-research/gs-lrm-v2.git
cd gs-lrm-v2
bash setup.sh

# Download pretrained weights (~6GB total)
huggingface-cli download google-research/gs-lrm-v2 --local-dir ./weights

# Optional: Mesh extraction weights
huggingface-cli download google-research/gs-lrm-v2-mesh --local-dir ./weights/mesh
```

## Code Example: Sparse Images → Gaussian Splats → Optional Mesh

```python
# generate.py
import torch
from gslrm2 import GSLRMv2Pipeline

# Load pipeline
pipe = GSLRMv2Pipeline.from_pretrained("google-research/gs-lrm-v2")
pipe.to("cuda")

# Generate splats from sparse images
result = pipe(
    images=[img1, img2, img3, img4],  # 4-16 views
    text="a low-poly treasure chest with brass fittings",
    sparse_points=None,                # optional sparse point conditioning
    num_gaussians=50000,                # default 50K Gaussians
    extract_mesh=True,                  # also extract mesh via DMTet
)

splats = result.splats                  # 3D Gaussian splats for splat rendering
mesh = result.mesh                      # optional mesh extracted via DMTet

splats.save_ply("chest_splats.ply")
mesh.export("chest.glb")
```

## Best Practices

### View Conditioning
- **4-8 views** is the sweet spot — fewer loses coverage, more is redundant
- **Wide baseline** (objects from multiple angles) improves quality
- **Single view** also works but quality is lower

### Text Conditioning (NEW in v2)
- Text is optional but improves fidelity
- Combine with image conditioning for best results
- Text-only inference also works (with reduced quality)

### Gaussian Parameters
- `num_gaussians=50000` is default — increase to 100K for higher detail
- SH coefficients give view-dependent appearance (different angles look different)
- Density field extraction is automatic if `extract_mesh=True`

### Mesh Extraction
- DMTet extraction is best-effort — quality is lower than purpose-built mesh generators
- Use `mesh_extract_resolution=256` for default quality
- Lower to 128 for faster extraction

## Strengths

- **Feedforward splat generation** — no per-scene optimization needed
- **Fast inference** — ~2-5s on RTX 4090 (vs ~30s for pixelSplat + 3DGS pipeline)
- **MIT license** — fully commercial-friendly
- **Multi-modal token fusion** — text + image + sparse points in unified architecture
- **SH coefficients** — view-dependent appearance for realistic rendering
- **Optional mesh extraction** — DMTet-based mesh from splat density
- **Novel view synthesis** — can render novel views directly from splats

## Limitations

- **Gaussian splat output** — not native mesh (mesh extraction is best-effort)
- **Sparse-view only** — needs 4+ images for best quality (vs TripoSR's single view)
- **No PBR textures** — splats are colored, not PBR-material'd
- **No native text-to-3D** — text is auxiliary, not primary input
- **No multi-view fusion** — single-image conditioning is the norm
- **Newer than v1** — less battle-tested in production pipelines

## Common Gotchas

- **First inference is slow** — model compilation + CUDA kernels cache on first call (~30s)
- **Splat rendering requires 3DGS pipeline** — needs `gaussian-splatting` or `gsplat` library
- **Mesh extraction is approximate** — DMTet artifacts at boundaries
- **Sparse-view coverage** — wide-baseline captures give best results
- **MIT license is real** — but some demo assets are CC-BY only

## When NOT to Use GS-LRM v2

- **Need <6GB VRAM** → TripoSR (sub-second, 6GB)
- **Need pure-text pipeline** → Hunyuan3D-3.0 or TRELLIS.3
- **Need single-image mesh** → TripoSR (sub-second, 6GB)
- **Need highest mesh quality** → TRELLIS.3 or Hunyuan3D-3.0
- **Need PBR materials** → TRELLIS.3 or Hunyuan3D-3.0
- **Need real-time generation** → TripoSR (sub-second)
