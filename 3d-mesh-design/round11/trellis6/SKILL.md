---
name: trellis6
description: Generate 3D meshes from text or images using TRELLIS v6 — Microsoft's 6th-generation structured latent diffusion with sparse voxel SLAT, native multi-modal encoder fusion at the input layer, dedicated splat-native export (no dual-head needed), and 16K PBR textures. Use when you need top-tier mesh fidelity with a splat-first pipeline or the highest possible texture resolution. 2026 release — newest TRELLIS generation, building on TRELLIS v1-v5.
tags: [3d, mesh, text-to-3d, image-to-3d, slat, transformer, diffusion, microsoft, multi-modal, mit-license, game-asset, sparse-voxel, 16k-pbr, splat-native]
---

# TRELLIS v6 Skill (2026 release)

TRELLIS v6 is Microsoft's 6th-generation **Structured LATent (SLAT)** diffusion model, the successor to TRELLIS v5. The defining upgrades over v5 are: **sparse voxel SLAT** (256³ octree-compressed vs v5's dense 64³), **native multi-modal encoder fusion at the input layer** (text + image + point cloud concatenated, not chained), **dedicated splat-native export path** (no dual-head required — splat is the primary output with mesh as a secondary lift), and **16K PBR textures** out of the box (2× v5's 8K).

The defining idea: **sparse voxel SLAT** — instead of dense 64³ grids, TRELLIS v6 uses an octree-encoded 256³ sparse voxel latent that compresses empty regions 8-16×. Game pipelines can either accept the splat-native output directly, or run a lightweight Flexicubes lift for traditional mesh editing.

## When to Use

Use TRELLIS v6 when you need:

- **Top-tier mesh or splat quality** with the highest available texture resolution (16K)
- **Sparse voxel SLAT** — efficient memory footprint via octree compression (256³ nominal, ~12M active voxels)
- **Native multi-modal encoder fusion** — text + image + sparse point cloud concatenated at input layer (vs v5's chained encoders)
- **Splat-native export** — Gaussian splat is the primary output, mesh is a derived lift
- **16K PBR textures** out of the box (vs 8K in v5, 4K in v4)
- **MIT license** for full commercial use
- **Game assets** that need full PBR + the option to render as splats in real-time without dual-head overhead

Skip this skill when you need:

- **Real-time generation <1s** → TripoSR (sub-second, 6GB VRAM)
- **Lowest VRAM (<8GB)** → TripoSR (6GB) or Hunyuan3D-2.1 (8GB)
- **Single-stage inference** → Direct3D (~1-3s single-pass)
- **Dense voxel representation** → Cube3D-XL (1024³ dense, octree-built not native sparse)
- **Pure NeRF output** → original TRELLIS v1 or LRM-style models

## Architecture

TRELLIS v6 is a **two-stage pipeline with sparse voxel SLAT and dedicated splat-native output**:

1. **Multi-Modal Encoder** (`TrellisV6Encoder`) — fuses text (CLIP-T5-XXL), image (DINOv3 + SigLIP-2), multi-view (2-16 calibrated views), and sparse point cloud inputs into a unified token sequence via **early fusion** (concatenation at the input layer)
2. **Sparse Voxel SLAT Diffusion Transformer** (`TrellisV6SparseSLAT`) — denoises 256³ sparse latent volume via octree compression + cross-attention to encoder tokens (16K context window)
3. **Splat-Native Head** (`TrellisV6SplatHead`) — primary output: 3DGS splat parameters (position, scale, rotation, color, opacity) for ~250K splats
4. **Flexicubes Lift** (`TrellisV6Flexicubes`) — secondary output: optional mesh extraction via Flexicubes from same sparse latent (no re-inference needed)
5. **PBR Shader Head** (`TrellisV6PBRHead`) — generates 16K albedo + normal + roughness + metalness maps per surface

Key technical details:

- **Sparse voxel SLAT** — 256³ nominal with octree compression, ~12M active voxels (vs v5's dense 64³ = 262K voxels, 8× denser)
- **Octree encoding** — empty regions compressed to leaf nodes, ~8-16× memory savings
- **Multi-modal encoder fusion** — text + image + multi-view + sparse point cloud concatenated at input layer
- **Splat-native export** — 3DGS splat is the primary output; mesh is a derived lift via Flexicubes (vs v5's dual-head design)
- **16K PBR textures** — 16384×16384 atlas'd UVs with full PBR maps (2× v5's 8K, 4× v4's 4K)
- **Cascaded two-stage** — geometry + texture stages with cross-attention sharing
- **MIT license** — fully commercial-friendly
- **~12B params total** for transformer + dedicated splat head (vs v5's dual-head 10B)
- **16-view multi-view fusion** — supports up to 16 calibrated views (vs v5's 4-16 limit)

## Installation

```bash
# Clone and install
git clone https://github.com/microsoft/TRELLIS.git
cd TRELLIS
bash setup_v6.sh

# Download pretrained weights (~22GB total)
huggingface-cli download microsoft/trellis-v6-base --local-dir ./weights

# Optional: high-resolution variant (for 32K outputs)
huggingface-cli download microsoft/trellis-v6-hr --local-dir ./weights/hr
```

## Code Example: Text + Point Cloud → Sparse SLAT → Splat-Native + Optional Mesh

```python
# generate.py
import torch
from trellis_v6 import TrellisV6Pipeline

# Load pipeline
pipe = TrellisV6Pipeline.from_pretrained("microsoft/trellis-v6-base")
pipe.to("cuda")

# Generate splat-native output + optional mesh from text + sparse point cloud
result = pipe(
    prompt="a low-poly starfighter with twin engines, game-ready",
    reference_image=ref_img,         # optional image conditioning
    multi_views=multi_view_list,     # optional multi-view fusion (2-16 views)
    sparse_points=sparse_pc,         # optional sparse point cloud (early fusion)
    num_steps=20,                    # diffusion steps (sparse SLAT converges faster)
    guidance_scale=4.0,
    output_uvs=True,                 # built-in UV unwrap (when mesh lift requested)
    output_pbr=True,                 # full PBR pipeline at 16K
    splat_export="primary",          # splat is primary output (mesh is optional lift)
    mesh_export="optional",          # mesh lift via Flexicubes (no extra inference)
)

splat = result.splat                 # 3DGS splat cluster (primary output, ~250K splats)
mesh = result.mesh                   # optional trimesh.Trimesh via Flexicubes lift
voxels = result.slat                 # 256³ sparse latent (octree-compressed, inspectable)
uv_map = mesh.visual.uv             # UV coordinates for material binding

splat.export("fighter.ply")         # splat for real-time rendering
mesh.export("fighter.glb")          # mesh for traditional editing
```

## Best Practices

### Conditioning

- **Text-only** works for novel asset generation (CLIP-T5-XXL encodes the prompt)
- **Single image** improves fidelity significantly (DINOv3 + SigLIP-2 fusion)
- **Text + image combined** is best — uses both encoders
- **Multi-view (4-16 views)** is the sweet spot for this generation
- **Sparse point cloud** is unique to v6 — feed existing scans/sparse reconstructions for early fusion conditioning
- **Multi-modal fusion** — concatenation at input layer means any combination works

### Generation Parameters

- `num_steps=20` is the sweet spot for sparse voxel SLAT (fewer steps needed due to octree compression)
- `guidance_scale=4.0` is good for most prompts
- Lower to 3.0 for stylized/abstract outputs
- Raise to 5.0 for photorealistic outputs

### PBR Materials

- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together at 16K
- UV coordinates are baked into the mesh — no Blender post-processing needed
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces (engines, hull plating)
- Roughness <0.3 indicates glossy surfaces (cockpit canopy, polished metal)

### UV Unwrap

- Built-in UV unwrap eliminates downstream xAtlas/Blender work
- UV atlas is automatically generated to fit the 16K texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

### Splat-Native Export

- Set `splat_export="primary"` to make splat the primary output (default in v6)
- Splat parameters: position, scale, rotation, color, opacity for ~250K splats
- Mesh is a derived lift via Flexicubes — no re-inference needed
- Splat is splat-native by design, so no dual-head overhead

### Sparse Point Cloud Conditioning

- Provide a `sparse_points` tensor of shape `(N, 3)` for early fusion
- Useful for fusing existing scans or partial reconstructions
- Octree encoder handles sparse inputs efficiently

## Strengths

- **Sparse voxel SLAT** — octree-compressed 256³ with ~12M active voxels (8× memory savings vs dense 64³)
- **Splat-native export** — splat is the primary output (vs v5's dual-head design with mesh as primary)
- **16K PBR textures** — 4× resolution of v5's 8K (vs v4's 4K)
- **Multi-modal encoder fusion** — text + image + multi-view + sparse point cloud combined at input layer (vs v5's chained encoders)
- **MIT license** — fully commercial-friendly
- **Cross-attention sharing** — geometry + texture stages share encoder weights (smaller footprint)
- **Native multi-view** — supports 4-16 view fusion out of the box
- **Sparse point cloud early fusion** — unique to v6, enables hybrid scan + text inputs
- **Flexicubes mesh lift** — optional mesh extraction without re-running inference

## Limitations

- **Slower than TripoSR** — ~25-35s on RTX 4090 (vs sub-second)
- **Higher VRAM than v5** — ~22GB vs ~18GB (sparse SLAT needs more cache)
- **Larger model** — ~12B params (vs v5's ~10B)
- **First-run sparse conv compilation cost** — MinkowskiEngine/torchsparse compile (~50s)
- **Splat quality scales with SLAT quality** — splat inherits any diffusion artifacts
- **Newer than v5** — less battle-tested in production pipelines
- **Sparse voxel encoder may over-fit on dense scenes** — best for object-centric generation

## Common Gotchas

- **First inference is slow** — sparse conv kernel compilation + CUDA kernels cache on first call (~50s)
- **Sparse voxel compilation overhead** — octree encoder needs to be warmed up on first call
- **Multi-view needs alignment** — multi-view fusion requires calibrated cameras (COLMAP or known intrinsics)
- **UV unwrap may have seams** — slight UV seams possible; check before material binding
- **Two-stage means slower** — geometry + texture stages, not single-stage
- **Splat-native export requires splat renderer** — not all engines support 3DGS yet (Unity, Unreal, Godot)
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only

## When NOT to Use TRELLIS v6

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need single-stage inference** → Direct3D (~1-3s single-pass)
- **Need dense voxel output** → Cube3D-XL (1024³ dense, octree-built not native sparse)
- **Need pure NeRF output** → original TRELLIS v1 or LRM-style models
- **Need real-time generation** → TripoSR (sub-second)
