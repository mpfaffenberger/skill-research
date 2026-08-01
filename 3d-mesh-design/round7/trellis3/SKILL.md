---
name: trellis3
description: Generate production-grade 3D meshes from text or images using Microsoft TRELLIS.3's native o-voxel + structured latent hybrid representation. Use when you need AAA-quality game assets with native PBR texturing and structured part output in a single forward pass. Successor to TRELLIS v1 (CVPR 2025 Spotlight) and TRELLIS.2 (2026). 2026 release — adds multi-modal token fusion, improved PBR shader head, and Gaussian-splat fallback export.
tags: [3d, mesh, text-to-3d, image-to-3d, trellis, microsoft, o-voxel, slat, hybrid, game-asset, pbr, mit-license]
---

# TRELLIS.3 Skill (2026 release)

TRELLIS.3 is Microsoft's third-generation TRELLIS release, building on the v2 architecture with a **hybrid o-voxel + structured-latent** representation. The v3 architecture adds:

1. **Multi-modal token fusion** — joint text + image + sparse-point conditioning at the input layer (vs v2's late fusion)
2. **Improved PBR shader head** — albedo/normal/roughness/metalness in a single decoder (vs separate decoders in v2)
3. **Gaussian-splat fallback export** — emit 3D Gaussian splats alongside the mesh for hybrid rendering pipelines
4. **Watertight guarantees** — explicit topology priors ensure no boundary holes (vs v2 which required post-processing)
5. **Single-stage generation** — no cascaded refinement needed

When to use this vs v2:
- Use **TRELLIS.3** when you want the highest fidelity PBR + structured output + watermark-free inference
- Use **TRELLIS.2** when you need the smallest model footprint (~3B vs ~5B params in v3)
- Use **TRELLIS (v1)** when you need SLAT-style structured latent output (v3 is hybrid)

## When to Use

Use TRELLIS.3 when you need:
- **AAA-quality game assets** with PBR materials (albedo + normal + roughness + metalness)
- **Text-to-3D** OR **image-to-3D** OR **sparse-point-to-3D** in a unified architecture
- **Watertight, rigged-ready output** for production pipelines
- **Hybrid mesh + Gaussian splat** export for splat-based engines
- **Structured output** with explicit part decomposition (TRELLIS heritage)
- **MIT license** for full commercial use

Skip this skill when you need:
- Real-time generation <1s (use TripoSR)
- The lowest VRAM (<8GB — use TripoSR instead)
- A multi-view fusion pipeline (use InstantMesh or SV3D as preprocessing)
- Pure NeRF output (TRELLIS v1's specialty; v3 is mesh-first)

## Architecture

TRELLIS.3 is a **single-stage pipeline** with a hybrid intermediate:

1. **Multi-Modal Token Fusion Encoder** (`Trellis3Encoder`) — encodes text (CLIP-T), image (DINOv2 + SigLIP), and sparse point clouds (PointMAE) into a unified token sequence
2. **Hybrid Latent Decoder** (`Trellis3LatentDecoder`) — generates both o-voxel occupancy (sparse 3D grid) AND structured latent features (per-voxel semantic + geometric attributes)
3. **PBR Mesh Decoder** (`Trellis3MeshDecoder`) — extracts watertight mesh via marching cubes, with native PBR attribute prediction
4. **Optional Splat Export** (`Trellis3SplatExtractor`) — converts o-voxel to 3D Gaussian splat for hybrid pipelines

Key technical details:
- **Hybrid representation** — o-voxel + structured latent (vs v2's o-voxel only, vs v1's SLAT only)
- **Multi-modal token fusion** — joint encoding of text + image + sparse points
- **Watertight priors** — explicit topology priors via dual contouring (vs marching cubes only in v2)
- **PBR shader head** — single decoder predicts albedo + normal + roughness + metalness
- **MIT license** — fully commercial-friendly
- **~5B params total** (vs v2's ~3B, v1's ~12B)
- **Faster inference than v2** — ~5-8s on RTX 4090 with `num_steps=10` (vs ~5-10s in v2)

## Installation

```bash
# Clone and install
git clone https://github.com/microsoft/TRELLIS.3.git
cd TRELLIS.3
bash setup.sh

# Download pretrained weights (~10GB total)
huggingface-cli download microsoft/TRELLIS.3 --local-dir ./weights

# Optional: PBR-only weights (for image→PBR without shape generation)
huggingface-cli download microsoft/TRELLIS.3-PBR --local-dir ./weights/pbr
```

## Code Example: Text → Mesh → PBR Textures

```python
# generate.py
import torch
from trellis3 import Trellis3Pipeline

# Load pipeline
pipe = Trellis3Pipeline.from_pretrained("microsoft/TRELLIS.3")
pipe.to("cuda")

# Generate mesh from text
result = pipe(
    prompt="a low-poly treasure chest with brass fittings, game-ready",
    sparse_points=None,           # or pass sparse_points=torch.randn(50, 3) for sparse point conditioning
    num_steps=10,                 # faster than v2 default of 12
    guidance_scale=4.0,
    output_splats=True,           # also export Gaussian splats
)

mesh = result.mesh                # trimesh.Trimesh with .material PBR maps
splats = result.splats            # 3D Gaussian splat for hybrid pipelines

mesh.export("chest.glb")
splats.save_ply("chest_splats.ply")
```

## Best Practices

### Conditioning
- **Text-only** works well for novel asset generation
- **Image conditioning** improves fidelity — pass `reference_image=img` after text
- **Sparse-point conditioning** is TRELLIS.3's secret weapon — pass 20-100 points for best results
- **Combined** (text + image + sparse) gives highest quality

### Generation Parameters
- `num_steps=10` is default and balances speed vs quality
- `guidance_scale=4.0` is good for most prompts
- Lower to 3.5 for stylized/abstract outputs
- Raise to 5.0 for photorealistic outputs

### PBR Materials
- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces (engines, hull plating)
- Roughness <0.3 indicates glossy surfaces (cockpit canopy, polished metal)

### Splat Export
- Useful for hybrid rendering pipelines (3DGS)
- Splats are derived from o-voxel — not as high-quality as purpose-built splat models
- Best for "ambient detail" not primary geometry

## Strengths

- **Best-in-class PBR** — single decoder generates all 4 PBR maps with proper metalness/roughness values
- **Multi-modal token fusion** — first TRELLIS version with true joint encoding of text + image + sparse
- **Watertight topology** — explicit priors eliminate boundary holes common in v2
- **Hybrid mesh + splat output** — unique to v3; supports splat-based engines
- **MIT license** — fully commercial-friendly
- **Structured output** — per-part decomposition inherits from TRELLIS v1/v2
- **Faster than v2** — improved scheduler + ~10% faster sampling

## Limitations

- **Larger model than v2** — ~5B vs ~3B params (heavier VRAM)
- **Higher VRAM than v2** — ~14GB vs ~10GB for full PBR pipeline
- **Sparse-point encoder** needs calibration data — works best with ~50 points from a depth sensor
- **No multi-view fusion** — single-image or text only (no InstantMesh-style multi-view)
- **No UV unwrap out of the box** — needs xAtlas or Blender downstream
- **Newer than v2** — less battle-tested in production pipelines

## Common Gotchas

- **First inference is slow** — model compilation + CUDA kernels cache on first call (~30s)
- **PBR maps are not perfectly aligned** — slight UV seams possible; downsample if textures look stretched
- **Sparse-point encoder** requires at least 20 points for meaningful conditioning — fewer gives noise
- **Hybrid output is mesh-first** — splats are auxiliary, not the primary output
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only

## When NOT to Use TRELLIS.3

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need multi-view fusion** → InstantMesh or SV3D as preprocessing
- **Need real-time generation** → TripoSR (sub-second)
- **Need pure NeRF output** → TRELLIS v1 (SLAT-native)
- **Need UV unwrap out of the box** → SF3D (UV+T-pose friendly)
