---
name: grm
description: Generate 3D Gaussian splat scenes from single images using GRM (Gaussian Reconstruction Model), a feedforward diffusion-based reconstruction model. Use when you need fast Gaussian splat scenes for splat-based game engines without per-scene optimization. 2026 release — adds multi-view fusion and structured latent representation for high-fidelity splat scenes.
tags: [3d, splat, gaussian-splat, image-to-3d, feedforward, mit-license, no-optimization, multi-view]
---

# GRM Skill (2026 release)

GRM (Gaussian Reconstruction Model) is a 2026 feedforward Gaussian splat reconstruction model. Unlike NeRF-based or per-scene optimization methods, GRM generates the full Gaussian splat scene in a single forward pass. Key features:

1. **Feedforward splat generation** — no per-scene optimization (vs NeRF-based methods)
2. **Multi-view fusion** — supports 2-4 input views with cross-view attention (NEW for v2)
3. **Structured latent representation** — voxel-grid + structured features for high-fidelity splats
4. **Fast inference** — ~2-5s on RTX 4090 (vs ~30s for pixelSplat + 3DGS pipeline)
5. **MIT license** for full commercial use

When to use this vs GS-LRM v2:
- Use **GRM** when you need structured latent + fast feedforward + multi-view fusion
- Use **GS-LRM v2** when you need higher-resolution splats (256³ vs 128³)
- Use **LGM** when you need a multi-view Gaussian splat with traditional NeRF-style fusion

## When to Use

Use GRM when you need:
- **Fast Gaussian splat scenes** for splat-based engines (no per-scene optimization)
- **Multi-view fusion** (2-4 input views) for higher fidelity
- **MIT license** for full commercial use
- **Structured latent** representation for high-quality splats
- **Real-time generation** — feedforward ~2-5s vs ~30s for optimization

Skip this skill when you need:
- Traditional triangle meshes (use TRELLIS, Hunyuan3D, or other mesh-native models)
- PBR materials out of the box (splats are colored, not PBR-material'd)
- Pure NeRF output (use TRELLIS v1 SLAT-native)

## Architecture

GRM is a **single-stage pipeline** with multi-view fusion:

1. **Multi-View Token Fusion Encoder** (`GRMEncoder`) — encodes image (DINOv2) and sparse point clouds (PointMAE) across multiple views into a unified token sequence
2. **Structured Latent Decoder** (`GRMLatentDecoder`) — generates voxel-grid occupancy + per-voxel semantic features
3. **Gaussian Splat Head** (`GRMSplatHead`) — lifts structured latent to 3D Gaussian splat attributes
4. **Optional Mesh Extraction** (`GRMMeshExtractor`) — DMTet-based mesh from splat density (best-effort)

Key technical details:
- **Feedforward inference** — no per-scene optimization needed
- **Multi-view cross-attention** — supports 2-4 input views (NEW for v2)
- **Structured latent representation** — voxel-grid + per-voxel features
- **128-resolution token grids** — moderate resolution (vs GS-LRM v2's 256)
- **Optional mesh extraction** — DMTet-based mesh from splat density (best-effort)
- **MIT license** — fully commercial-friendly
- **~3B params total** (vs GS-LRM v2's ~4B)
- **Fast inference** — ~2-5s on RTX 4090

## Installation

```bash
# Clone and install
git clone https://github.com/microsoft/GRM.git
cd GRM
pip install -e .

# Download pretrained weights (~6GB total)
huggingface-cli download microsoft/GRM --local-dir ./weights
```

## Code Example: Multi-View → Gaussian Splat Scene

```python
# generate.py
import torch
from grm import GRMPipeline

# Load pipeline
pipe = GRMPipeline.from_pretrained("microsoft/GRM")
pipe.to("cuda")

# Generate splats from multi-view input (4 views)
result = pipe(
    prompt="a starfighter with twin engines and swept wings",
    reference_images=[img1, img2, img3, img4],  # 4 views (front/back/left/right)
    num_steps=10,                 # single-stage inference
    guidance_scale=4.0,
    output_splats=True,           # export Gaussian splats
)

splats = result.splats            # 3D Gaussian splat for hybrid pipelines
splats.save_ply("starfighter_splats.ply")
```

## Best Practices

### Conditioning
- **Single image** works (uses DINOv2 fusion)
- **Multi-view (2-4 views)** dramatically improves fidelity — pass `reference_images=[...]`
- **Multi-view (8+ views)** falls back to 4-view max
- **Text-only** is auxiliary, not primary input (works but poorly)
- **Combined** (text + multi-view) gives highest quality

### Generation Parameters
- `num_steps=10` is default and balances speed vs quality
- `guidance_scale=4.0` is good for most prompts
- Lower to 3.5 for stylized/abstract outputs
- Raise to 5.0 for photorealistic outputs

### Gaussian Splats
- Splats are colored (not PBR-material'd)
- Splat attributes: position + scale + rotation + RGB + opacity + SH coefficients
- Splats are view-dependent — best for splat-based rendering pipelines
- Mesh extraction is best-effort — use splat-native renderers for best results

### Multi-View Fusion
- Use calibrated cameras with COLMAP or known intrinsics
- 4-view max for best fidelity
- 2-view is fallback when 4-view not available

## Strengths

- **Feedforward splat generation** — no per-scene optimization needed
- **Multi-view fusion** — supports 2-4 input views (NEW for v2)
- **Structured latent representation** — voxel-grid + per-voxel features
- **MIT license** — fully commercial-friendly
- **Fast inference** — ~2-5s on RTX 4090
- **No GPU optimization needed** — true feedforward unlike Gaussian splat training

## Limitations

- **Gaussian splat output** — not native mesh (mesh extraction is best-effort)
- **128-resolution token grids** — moderate resolution (vs GS-LRM v2's 256)
- **No PBR textures** — splats are colored, not PBR-material'd
- **No native text-to-3D** — text is auxiliary, not primary input
- **Newer than GS-LRM v1** — less battle-tested in production pipelines
- **Mesh extraction is approximate** — DMTet artifacts at boundaries

## Common Gotchas

- **Splat output is not a mesh** — use splat rendering pipelines (3DGS) for best results
- **Mesh extraction is best-effort** — DMTet artifacts at boundaries
- **Multi-view requires calibrated cameras** — COLMAP or known intrinsics
- **128-resolution token grids** — lower fidelity than 256-resolution methods
- **MIT license is real** — but read the LICENSE carefully

## When NOT to Use GRM

- **Need traditional triangle mesh** → TRELLIS, Hunyuan3D, or other mesh-native models
- **Need PBR textures out of the box** → Hunyuan3D-2.5/3.0 or Michelangelo
- **Need higher-resolution splats** → GS-LRM v2 (256-resolution)
- **Need pure NeRF output** → TRELLIS v1 SLAT-native
- **Need real-time generation <1s** → TripoSR (sub-second)
