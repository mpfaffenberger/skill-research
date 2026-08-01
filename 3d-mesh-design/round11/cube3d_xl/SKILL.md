---
name: cube3d_xl
description: Generate 3D meshes from text or images using Cube3D-XL — a sparse voxel transformer diffusion model with 1024³ dense voxel output, multi-modal encoder fusion, and native text encoder. Use when you need dense voxel representations with octree-based sparsity for memory efficiency, or when you need a different architectural approach than Flexicubes/NeRF-based models. 2026 release — newer generation of Cube3D.
tags: [3d, mesh, text-to-3d, image-to-3d, voxel, transformer, diffusion, sparse-voxel, octree, mit-license, game-asset, dense-voxel, multi-modal]
---

# Cube3D-XL Skill (2026 release)

Cube3D-XL is a **sparse voxel transformer diffusion model** for 3D mesh generation, building on the original Cube3D architecture (round 9). The defining upgrades over Cube3D v1 are: **1024³ dense voxel output** (2× v1's 512³), **multi-modal encoder fusion at the input layer** (text + image + sparse point cloud concatenated, not chained), **octree-based sparse encoding** for memory efficiency (only ~5-10% of voxels are active), and **native CLIP-T5-XXL text encoder** (no separate encoder chaining).

The defining idea: **dense voxel transformer diffusion** — instead of triplanes or Flexicubes, Cube3D-XL directly predicts a dense 1024³ voxel grid with octree compression. Game pipelines can either accept the voxel output directly for volume rendering, or run a lightweight marching cubes lift for traditional mesh extraction.

## When to Use

Use Cube3D-XL when you need:

- **Dense voxel output** — 1024³ with octree compression (~5-10% active voxels)
- **Sparse voxel transformer diffusion** — fundamentally different architecture from Flexicubes/NeRF-based models
- **Multi-modal encoder fusion** — text + image + sparse point cloud fused at input layer
- **Native text-to-3D** with CLIP-T5-XXL encoder (no separate encoder)
- **MIT license** for full commercial use
- **Game assets** that need voxel-native output for volume rendering or scientific visualization
- **Volume rendering pipelines** — voxel-native output is ideal for CT/MRI-style rendering

Skip this skill when you need:

- **Real-time generation <1s** → TripoSR (sub-second, 6GB VRAM)
- **Lowest VRAM (<8GB)** → TripoSR (6GB) or Direct3D (8GB)
- **Single-stage inference** → Direct3D (~1-3s single-pass)
- **Splat-native export** → TRELLIS v6 (splat-primary)
- **Pure NeRF output** → original TRELLIS v1 or LRM-style models

## Architecture

Cube3D-XL is a **two-stage pipeline with sparse voxel transformer diffusion and octree encoding**:

1. **Multi-Modal Encoder** (`Cube3DXLEncoder`) — fuses text (CLIP-T5-XXL), image (DINOv3 + SigLIP-2), multi-view (2-8 calibrated views), and sparse point cloud inputs into a unified token sequence via **early fusion** (concatenation at the input layer)
2. **Sparse Voxel Transformer** (`Cube3DXLVoxTransformer`) — denoises 1024³ sparse voxel latent via octree encoding + cross-attention to encoder tokens (16K context window)
3. **Voxel Decoder** (`Cube3DXLVoxelDecoder`) — primary output: dense voxel grid (1024³) with PBR color per voxel
4. **Marching Cubes Lift** (`Cube3DXLMarchingCubes`) — secondary output: optional mesh extraction via marching cubes from same voxel grid (no re-inference needed)
5. **PBR Voxel Head** (`Cube3DXLPBRHead`) — generates per-voxel PBR (albedo + normal + roughness + metalness)

Key technical details:

- **1024³ dense voxel output** — 2× v1's 512³, 4× v1's 256³
- **Octree-based sparse encoding** — only ~5-10% of voxels are active, ~10-20× memory savings
- **Multi-modal encoder fusion** — text + image + multi-view + point cloud concatenated at input layer
- **Voxel-native output** — primary output is dense voxel grid (ideal for volume rendering)
- **16K PBR textures** — 16384×16384 atlas'd UVs with full PBR maps
- **Cascaded two-stage** — geometry + texture stages with cross-attention sharing
- **MIT license** — fully commercial-friendly
- **~9B params total** for transformer + voxel decoder (vs Cube3D v1's ~7B)
- **Up to 8-view multi-view fusion** — supports 2-8 calibrated views (vs v1's 4-view limit)

## Installation

```bash
# Clone and install
git clone https://github.com/cube3d-xl/cube3d-xl.git
cd cube3d-xl
pip install -e .

# Download pretrained weights (~18GB total)
huggingface-cli download cube3d-xl/cube3d-xl-base --local-dir ./weights

# Optional: high-resolution variant (for 2048³ outputs)
huggingface-cli download cube3d-xl/cube3d-xl-hr --local-dir ./weights/hr
```

## Code Example: Text + Multi-View → Voxel + Optional Mesh

```python
# generate.py
import torch
from cube3d_xl import Cube3DXLPipeline

# Load pipeline
pipe = Cube3DXLPipeline.from_pretrained("cube3d-xl/cube3d-xl-base")
pipe.to("cuda")

# Generate voxel output + optional mesh from text + multi-view
result = pipe(
    prompt="a low-poly starfighter with twin engines, game-ready",
    reference_image=ref_img,         # optional image conditioning
    multi_views=multi_view_list,     # optional multi-view fusion (2-8 views)
    sparse_points=sparse_pc,         # optional sparse point cloud (early fusion)
    num_steps=20,                    # diffusion steps (sparse voxel converges faster)
    guidance_scale=4.0,
    output_uvs=True,                 # built-in UV unwrap (when mesh lift requested)
    output_pbr=True,                 # full PBR pipeline at 16K
    voxel_export="primary",          # voxel is primary output (mesh is optional lift)
    mesh_export="optional",          # mesh lift via marching cubes (no extra inference)
)

voxels = result.voxels               # dense voxel grid (1024³, ~5-10% active)
mesh = result.mesh                   # optional trimesh.Trimesh via marching cubes
voxel_grid = result.voxel_grid       # inspectable voxel grid with PBR per voxel
uv_map = mesh.visual.uv             # UV coordinates for material binding

voxels.export("fighter.vol")         # voxel grid for volume rendering
mesh.export("fighter.glb")           # mesh for traditional editing
```

## Best Practices

### Conditioning

- **Text-only** works for novel asset generation (CLIP-T5-XXL encodes the prompt)
- **Single image** improves fidelity significantly (DINOv3 + SigLIP-2 fusion)
- **Text + image combined** is best — uses both encoders
- **Multi-view (2-8 views)** is the sweet spot for this generation
- **Sparse point cloud** is unique to XL — feed existing scans/sparse reconstructions for early fusion conditioning
- **Multi-modal fusion** — concatenation at input layer means any combination works

### Generation Parameters

- `num_steps=20` is the sweet spot for sparse voxel diffusion (fewer steps needed due to octree compression)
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

### Voxel-Native Export

- Set `voxel_export="primary"` to make voxel the primary output (default in XL)
- Voxel grid is 1024³ with octree compression (~5-10% active)
- Mesh is a derived lift via marching cubes — no re-inference needed
- Voxel is voxel-native by design, so ideal for volume rendering

### Sparse Point Cloud Conditioning

- Provide a `sparse_points` tensor of shape `(N, 3)` for early fusion
- Useful for fusing existing scans or partial reconstructions
- Octree encoder handles sparse inputs efficiently

## Strengths

- **Dense voxel output** — 1024³ with octree compression, ideal for volume rendering
- **Sparse voxel transformer** — fundamentally different architecture from Flexicubes/NeRF
- **Multi-modal encoder fusion** — text + image + multi-view + sparse point cloud combined at input layer
- **MIT license** — fully commercial-friendly
- **Cross-attention sharing** — geometry + texture stages share encoder weights (smaller footprint)
- **Native multi-view** — supports 2-8 view fusion out of the box
- **Sparse point cloud early fusion** — unique to XL, enables hybrid scan + text inputs
- **Marching cubes mesh lift** — optional mesh extraction without re-running inference
- **Voxel-native output** — ideal for scientific visualization, CT/MRI-style rendering, volume rendering

## Limitations

- **Slower than TripoSR** — ~20-30s on RTX 4090 (vs sub-second)
- **Higher VRAM than TripoSR** — ~16GB vs ~6GB
- **Larger model** — ~9B params (vs Cube3D v1's ~7B)
- **First-run sparse conv compilation cost** — MinkowskiEngine/torchsparse compile (~45s)
- **Voxel quality scales with diffusion quality** — voxel inherits any diffusion artifacts
- **Newer than Cube3D v1** — less battle-tested in production pipelines
- **Dense voxel may over-fit on sparse scenes** — best for object-centric generation
- **Marching cubes mesh has lower fidelity than Flexicubes** — voxel-to-mesh is approximate

## Common Gotchas

- **First inference is slow** — sparse conv kernel compilation + CUDA kernels cache on first call (~45s)
- **Sparse voxel compilation overhead** — octree encoder needs to be warmed up on first call
- **Multi-view needs alignment** — multi-view fusion requires calibrated cameras (COLMAP or known intrinsics)
- **UV unwrap may have seams** — slight UV seams possible; check before material binding
- **Two-stage means slower** — geometry + texture stages, not single-stage
- **Voxel-native export requires volume renderer** — not all engines support voxel rendering yet (Unity, Unreal, Godot)
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only
- **Marching cubes mesh has lower fidelity** — voxel-to-mesh is approximate, may have stair-step artifacts

## When NOT to Use Cube3D-XL

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need single-stage inference** → Direct3D (~1-3s single-pass)
- **Need splat-native export** → TRELLIS v6 (splat-primary)
- **Need pure NeRF output** → original TRELLIS v1 or LRM-style models
- **Need real-time generation** → TripoSR (sub-second)
- **Need highest mesh fidelity** → TRELLIS v6 (Flexicubes has better quality than marching cubes)
