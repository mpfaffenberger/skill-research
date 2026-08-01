---
name: trellis5
description: Generate 3D meshes from text or images using TRELLIS v5 — Microsoft's 5th-generation structured latent diffusion model with native multi-modal encoder fusion, dual mesh+splat export, and built-in 8K PBR textures. Use when you need top-tier mesh fidelity with full PBR and the option to fall back to Gaussian splat rendering for hybrid pipelines. 2026 release — newest TRELLIS generation.
tags: [3d, mesh, text-to-3d, image-to-3d, slat, transformer, diffusion, microsoft, multi-modal, mit-license, game-asset, splat-fallback, 8k-pbr]
---

# TRELLIS v5 Skill (2026 release)

TRELLIS v5 is Microsoft's 5th-generation **Structured LATent (SLAT)** diffusion model, building on TRELLIS v1-v4. The defining upgrades over TRELLIS.4 are: **native multi-modal encoder fusion at the input layer** (no separate encoder chaining), **dual mesh+splat export from the same SLAT latent** (no separate decoder needed), **8K PBR textures out of the box**, and a **cascaded two-stage pipeline** that runs geometry + texture stages together with cross-attention sharing.

The defining idea: **one SLAT latent, two outputs** — the same diffusion output can be lifted to mesh via Flexicubes OR to Gaussian splat via splat decoder, without re-running inference. Game pipelines can A/B test mesh vs splat rendering against the same input.

## When to Use

Use TRELLIS v5 when you need:

- **Top-tier mesh quality** with the option to fall back to splat rendering for hybrid pipelines
- **Dual mesh + splat output** from a single inference — try mesh first, splat as fallback
- **Native multi-modal encoder fusion** — text + image + multi-view combined at input (vs chained encoders in older TRELLIS)
- **8K PBR textures** out of the box (vs 4K in TRELLIS.4)
- **MIT license** for full commercial use
- **Cross-attention sharing between stages** — geometry + texture stages share encoder weights
- **Game assets** that need full PBR + the option to render as splats in real-time

Skip this skill when you need:

- **Real-time generation <1s** → TripoSR (sub-second, 6GB VRAM)
- **Lowest VRAM (<8GB)** → TripoSR (6GB) or Hunyuan3D-2.1 (8GB)
- **Single-stage inference** → Direct3D (~1-3s single-pass)
- **Sparse voxel representation** → Cube3D (octree-based sparsity)
- **Pure NeRF output** → original TRELLIS v1 or LRM-style models

## Architecture

TRELLIS v5 is a **two-stage pipeline** with cross-attention sharing and dual output:

1. **Multi-Modal Encoder** (`TrellisV5Encoder`) — fuses text (CLIP-T), image (DINOv2 + SigLIP), multi-view (2-16 calibrated views), and optional sparse point cloud inputs into a unified token sequence via **early fusion** (concatenation at the input layer, not late fusion)
2. **SLAT Diffusion Transformer** (`TrellisV5SLAT`) — denoises 64³ sparse latent volume via cross-attention to encoder tokens (8K context window)
3. **Geometry Stage Decoder** (`TrellisV5GeoStage`) — extracts coarse geometry (256³ Flexicubes mesh) from coarse SLAT tokens
4. **Texture Stage Decoder** (`TrellisV5TexStage`) — refines geometry + adds full PBR textures (albedo + normal + roughness + metalness at 8K)
5. **Dual Output Head** (`TrellisV5DualHead`) — single SLAT latent exports to BOTH mesh (Flexicubes) AND splat (3DGS) without re-running inference
6. **PBR Shader Head** (`TrellisV5PBRHead`) — generates 8K albedo + normal + roughness + metalness maps per surface

Key technical details:

- **SLAT representation** — 64³ sparse latent volume with 8-channel features (vs TRELLIS.4's 4-channel)
- **Multi-modal encoder fusion** — text + image + multi-view + point cloud fused at input layer (concatenation, not late fusion)
- **Dual output (mesh + splat)** — same SLAT latent lifts to Flexicubes mesh OR 3DGS splat
- **8K PBR textures** — 8192×8196 atlas'd UVs with full PBR maps
- **Cascaded two-stage** — geometry stage + texture stage share encoder weights via cross-attention
- **MIT license** — fully commercial-friendly
- **~10B params total** for transformer + dual head stack
- **Cross-attention sharing** — geometry + texture stages share encoder weights (smaller footprint)

## Installation

```bash
# Clone and install
git clone https://github.com/microsoft/TRELLIS.git
cd TRELLIS
bash setup_v5.sh

# Download pretrained weights (~18GB total)
huggingface-cli download microsoft/trellis-v5-base --local-dir ./weights

# Optional: high-resolution variant (for 16K outputs)
huggingface-cli download microsoft/trellis-v5-hr --local-dir ./weights/hr
```

## Code Example: Text → SLAT → Mesh + Splat + 8K PBR

```python
# generate.py
import torch
from trellis_v5 import TrellisV5Pipeline

# Load pipeline
pipe = TrellisV5Pipeline.from_pretrained("microsoft/trellis-v5-base")
pipe.to("cuda")

# Generate mesh + splat from text + image (multi-modal conditioning)
result = pipe(
    prompt="a low-poly treasure chest with brass fittings, game-ready",
    reference_image=ref_img,         # optional image conditioning
    multi_views=multi_view_list,     # optional multi-view fusion (2-16 views)
    num_steps=24,                    # diffusion steps (cascaded)
    guidance_scale=4.0,
    output_uvs=True,                 # built-in UV unwrap
    output_pbr=True,                 # full PBR pipeline
    dual_export=True,                # export BOTH mesh + splat
)

mesh = result.mesh                   # trimesh.Trimesh with .material PBR maps AND atlas'd UVs
splat = result.splat                 # 3DGS splat cluster (alternative render)
voxels = result.slat                 # 64³ sparse latent (inspectable!)
uv_map = mesh.visual.uv             # UV coordinates for material binding

mesh.export("chest.glb")
splat.export("chest.ply")           # splat for real-time rendering
```

## Best Practices

### Conditioning

- **Text-only** works for novel asset generation (CLIP-T encodes the prompt)
- **Single image** improves fidelity significantly (DINOv2 + SigLIP fusion)
- **Text + image combined** is best — uses both encoders
- **Multi-view (4-16 views)** is the new sweet spot for this generation (vs TRELLIS.4's 2-4 limit)
- **Multi-modal fusion** — concatenation at input layer means any combination works

### Generation Parameters

- `num_steps=24` is the sweet spot for the 2-stage cascaded diffusion
- `guidance_scale=4.0` is good for most prompts
- Lower to 3.0 for stylized/abstract outputs
- Raise to 5.0 for photorealistic outputs

### PBR Materials

- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together at 8K
- UV coordinates are baked into the mesh — no Blender post-processing needed
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces (engines, hull plating)
- Roughness <0.3 indicates glossy surfaces (cockpit canopy, polished metal)

### UV Unwrap

- Built-in UV unwrap eliminates downstream xAtlas/Blender work
- UV atlas is automatically generated to fit the 8K texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

### Dual Output (Mesh + Splat)

- Set `dual_export=True` to export BOTH mesh + splat from the same SLAT latent
- Mesh export: standard glTF/glb with PBR materials
- Splat export: 3DGS .ply format for Gaussian splat rendering pipelines
- Splat quality scales with SLAT diffusion quality — same inference, no re-run

## Strengths

- **Dual output from single inference** — mesh + splat from same SLAT (vs TRELLIS.4 mesh-only)
- **8K PBR textures** — 4× resolution of TRELLIS.4's 4K (vs TRELLIS.3's 2K)
- **Multi-modal encoder fusion** — text + image + multi-view combined at input layer (vs TRELLIS.4's chained encoders)
- **MIT license** — fully commercial-friendly
- **Cross-attention sharing** — geometry + texture stages share encoder weights (smaller footprint)
- **Native multi-view** — supports 4-16 view fusion out of the box (vs TRELLIS.4's 2-4 limit)
- **Splat fallback for real-time** — if mesh extraction has artifacts, splat rendering is the fallback

## Limitations

- **Slower than TripoSR** — ~20-30s on RTX 4090 (vs sub-second)
- **Higher VRAM than TRELLIS.4** — ~18GB vs ~14GB
- **Larger model** — ~10B params (vs TRELLIS.4's ~7B)
- **First-run sparse conv compilation cost** — MinkowskiEngine/torchsparse compile (~45s)
- **Dual output adds 2GB to inference** — mesh + splat both held in memory
- **Splat quality scales with SLAT quality** — splat inherits any diffusion artifacts
- **Newer than TRELLIS.4** — less battle-tested in production pipelines

## Common Gotchas

- **First inference is slow** — sparse conv kernel compilation + CUDA kernels cache on first call (~45s)
- **Dual export needs both decoders loaded** — increases VRAM by ~2GB during inference
- **Multi-view needs alignment** — multi-view fusion requires calibrated cameras (COLMAP or known intrinsics)
- **UV unwrap may have seams** — slight UV seams possible; check before material binding
- **Two-stage means slower** — geometry + texture stages, not single-stage
- **Splat fallback for hybrid only** — not all engines support 3DGS yet (Unity, Unreal, Godot)
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only

## When NOT to Use TRELLIS v5

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need single-stage inference** → Direct3D (~1-3s single-pass)
- **Need sparse voxel output** → Cube3D (octree-based sparsity)
- **Need pure NeRF output** → original TRELLIS v1 or LRM-style models
- **Need real-time generation** → TripoSR (sub-second)
