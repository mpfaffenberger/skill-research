---
name: trellis7
description: Generate 3D meshes from text or images using TRELLIS v7 — Microsoft's 7th-generation structured latent diffusion with native dual-head output (mesh + Gaussian splat simultaneously from same inference), 32K PBR textures, and multi-view diffusion fusion. Use when you need the absolute highest texture resolution with zero dual-head overhead, or when you need both mesh and splat output from the same inference. 2026 release — newest TRELLIS generation, building on TRELLIS v1-v6.
tags: [3d, mesh, text-to-3d, image-to-3d, slat, transformer, diffusion, microsoft, multi-modal, mit-license, game-asset, sparse-voxel, 32k-pbr, dual-head, splat-native]
---

# TRELLIS v7 Skill (2026 release)

TRELLIS v7 is Microsoft's 7th-generation **Structured LATent (SLAT)** diffusion model, the successor to TRELLIS v6 (round 11). The defining upgrades over v6 are: **native dual-head output** (mesh + Gaussian splat generated simultaneously from the same inference — no separate passes), **32K PBR textures** (2× v6's 16K), **multi-view diffusion fusion** (2-16 views fused into the SLAT latent via cross-attention, not just at the encoder), and **sparse point cloud early fusion at the diffusion stage** (not just encoder concatenation).

The defining idea: **native dual-head output** — instead of choosing mesh-primary vs splat-primary export, TRELLIS v7 generates both heads from the same denoised SLAT latent. Mesh is a Flexicubes lift (high fidelity) and splat is a separate head (3DGS parameters). Both are derived from the same latent — no extra inference cost.

## When to Use

Use TRELLIS v7 when you need:

- **Both mesh + splat from same inference** — no dual-head overhead, choose your output format downstream
- **Highest texture resolution (32K)** out of any open-weight 3D model
- **Multi-view diffusion fusion** — 2-16 views fused into the SLAT latent via cross-attention
- **Sparse point cloud early fusion** — feed existing scans/sparse reconstructions
- **MIT license** for full commercial use
- **Game assets** that need both traditional mesh + real-time splat rendering from the same asset

Skip this skill when you need:

- **Real-time generation <1s** → TripoSR (sub-second, 6GB VRAM)
- **Lowest VRAM (<8GB)** → TripoSR (6GB) or Direct3D (8GB)
- **Single-stage inference** → Direct3D v1/v2 (~1-3s single-pass)
- **Voxel-native export** → Cube3D-XL (1024³ dense voxel)
- **Pure NeRF output** → original TRELLIS v1 or LRM-style models

## Architecture

TRELLIS v7 is a **two-stage pipeline with native dual-head output**:

1. **Multi-View Fusion Encoder** (`TrellisV7MVFEncoder`) — encodes 2-16 calibrated views + text + sparse point cloud into a unified feature volume (early fusion at diffusion stage, not encoder)
2. **Sparse Voxel SLAT Diffusion Transformer** (`TrellisV7SparseSLAT`) — denoises 256³ sparse latent volume via octree encoding + cross-attention to encoder tokens (20K context window)
3. **Dual-Head Decoder** (`TrellisV7DualHead`) — generates BOTH:
   - **Flexicubes Mesh Head** (high-fidelity watertight mesh)
   - **3DGS Splat Head** (~300K splats with full PBR per-splat)
   Both from the same denoised latent — no extra inference
4. **PBR Shader Head** (`TrellisV7PBRHead`) — generates 32K albedo + normal + roughness + metalness maps per surface
5. **UV Unwrap Head** (`TrellisV7UVHead`) — built-in UV unwrap eliminates downstream xAtlas/Blender work

Key technical details:

- **Native dual-head** — mesh + splat generated from same SLAT latent (no dual-head overhead, vs v6's separate heads)
- **32K PBR textures** — 32768×32768 atlas'd UVs with full PBR maps (2× v6's 16K, 4× v5's 8K)
- **Multi-view diffusion fusion** — views fused into SLAT latent via cross-attention (vs v6's encoder-only fusion)
- **Sparse point cloud early fusion** — at the diffusion stage, not just encoder (vs v6's encoder-only fusion)
- **MIT license** — fully commercial-friendly
- **~13B params total** — slightly larger than v6's 12B (dual head adds ~1B)
- **Cascaded two-stage** — geometry + texture stages with cross-attention sharing
- **Sparse voxel SLAT** — 256³ nominal with octree compression, ~12M active voxels

## Installation

```bash
# Clone and install
git clone https://github.com/microsoft/TRELLIS.git
cd TRELLIS
bash setup_v7.sh

# Download pretrained weights (~24GB total)
huggingface-cli download microsoft/trellis-v7-base --local-dir ./weights

# Optional: high-resolution variant (for 64K outputs)
huggingface-cli download microsoft/trellis-v7-hr --local-dir ./weights/hr
```

## Code Example: Text + Multi-View → Dual-Head (Mesh + Splat) with 32K PBR

```python
# generate.py
import torch
from trellis_v7 import TrellisV7Pipeline

# Load pipeline
pipe = TrellisV7Pipeline.from_pretrained("microsoft/trellis-v7-base")
pipe.to("cuda")

# Generate BOTH mesh and splat from text + multi-view (single inference!)
result = pipe(
    prompt="a low-poly starfighter with twin engines, game-ready",
    reference_image=ref_img,         # optional image conditioning
    multi_views=multi_view_list,     # optional multi-view fusion (2-16 views)
    sparse_points=sparse_pc,         # optional sparse point cloud (early fusion at diffusion stage)
    num_steps=20,                    # diffusion steps (sparse SLAT converges faster)
    guidance_scale=4.0,
    output_uvs=True,                 # built-in UV unwrap
    output_pbr=True,                 # full PBR pipeline at 32K
    dual_export="both",              # BOTH mesh and splat from same inference
)

mesh = result.mesh                   # Flexicubes mesh (high-fidelity)
splat = result.splat                 # 3DGS splat cluster (~300K splats)
uv_map = mesh.visual.uv             # UV coordinates for material binding

# Export both — same latent, no extra inference
mesh.export("fighter.glb")           # mesh for traditional editing
splat.export("fighter.ply")          # splat for real-time rendering
```

## Best Practices

### Conditioning

- **Text-only** works for novel asset generation (CLIP-T5-XXL encodes the prompt)
- **Single image** improves fidelity significantly (DINOv3 + SigLIP-2 fusion)
- **Text + image combined** is best — uses both encoders
- **Multi-view (4-16 views)** is the sweet spot for this generation
- **Sparse point cloud** is unique to v7 — feed existing scans/sparse reconstructions for early fusion conditioning
- **Multi-view diffusion fusion** — views fused into SLAT latent via cross-attention

### Generation Parameters

- `num_steps=20` is the sweet spot for sparse voxel SLAT (fewer steps needed due to octree compression)
- `guidance_scale=4.0` is good for most prompts
- Lower to 3.0 for stylized/abstract outputs
- Raise to 5.0 for photorealistic outputs

### PBR Materials

- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together at 32K
- UV coordinates are baked into the mesh — no Blender post-processing needed
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces (engines, hull plating)
- Roughness <0.3 indicates glossy surfaces (cockpit canopy, polished metal)

### UV Unwrap

- Built-in UV unwrap eliminates downstream xAtlas/Blender work
- UV atlas is automatically generated to fit the 32K texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

### Dual-Head Export

- Set `dual_export="both"` to get both mesh + splat from same inference (default)
- Set `dual_export="mesh"` for mesh-only (Flexicubes from shared latent)
- Set `dual_export="splat"` for splat-only (3DGS from shared latent)
- Splat parameters: position, scale, rotation, color, opacity for ~300K splats
- Mesh is a derived lift via Flexicubes — no re-inference needed

### Sparse Point Cloud Conditioning

- Provide a `sparse_points` tensor of shape `(N, 3)` for early fusion at diffusion stage
- Useful for fusing existing scans or partial reconstructions
- Octree encoder handles sparse inputs efficiently

## Strengths

- **Native dual-head output** — mesh + splat generated simultaneously from same SLAT latent (no dual-head overhead)
- **32K PBR textures** — highest resolution of any open-weight 3D model (2× v6's 16K)
- **Multi-view diffusion fusion** — views fused into SLAT latent via cross-attention (vs v6's encoder-only)
- **Sparse point cloud early fusion at diffusion stage** — not just encoder concatenation (vs v6)
- **MIT license** — fully commercial-friendly
- **Cross-attention sharing** — geometry + texture stages share encoder weights
- **Native multi-view** — supports 4-16 view fusion out of the box
- **Flexicubes mesh lift** — high-fidelity mesh extraction without re-running inference
- **3DGS splat cluster** — ~300K splats for real-time rendering pipelines

## Limitations

- **Slower than TripoSR** — ~30-40s on RTX 4090 (vs sub-second)
- **Higher VRAM than v6** — ~26GB vs ~22GB (32K textures + dual-head needs more cache)
- **Larger model** — ~13B params (vs v6's 12B)
- **First-run sparse conv compilation cost** — MinkowskiEngine/torchsparse compile (~55s)
- **Mesh quality scales with SLAT quality** — mesh inherits any diffusion artifacts
- **Newer than v6** — less battle-tested in production pipelines
- **32K textures may exceed GPU upload bandwidth** — need texture streaming for large scenes
- **Sparse voxel encoder may over-fit on dense scenes** — best for object-centric generation

## Common Gotchas

- **First inference is slow** — sparse conv kernel compilation + CUDA kernels cache on first call (~55s)
- **Sparse voxel compilation overhead** — octree encoder needs to be warmed up on first call
- **Multi-view needs alignment** — multi-view fusion requires calibrated cameras (COLMAP or known intrinsics)
- **UV unwrap may have seams** — slight UV seams possible; check before material binding
- **Two-stage means slower** — geometry + texture stages, not single-stage
- **32K textures need streaming** — texture upload may exceed GPU bandwidth on first frame
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only
- **Dual-head means larger checkpoint** — ~24GB weights vs v6's ~22GB

## When NOT to Use TRELLIS v7

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need single-stage inference** → Direct3D v1/v2 (~1-3s single-pass)
- **Need dense voxel output** → Cube3D-XL (1024³ dense, octree-built not native sparse)
- **Need pure NeRF output** → original TRELLIS v1 or LRM-style models
- **Need real-time generation** → TripoSR (sub-second)
- **Need <24GB VRAM** → Direct3D v1/v2 (8GB) or TripoSR (6GB)
