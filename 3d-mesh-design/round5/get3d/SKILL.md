---
name: get3d
description: Generate 3D meshes using GET3D (Nvidia), an open-weight generative 3D-aware GAN that produces high-fidelity textured meshes with disentangled materials. Use when you need single-image fast generation with editable materials, batch generation of similar assets, or a Nvidia-research alternative to MIT/Apache text-to-3D.
tags: [3d, mesh, image-to-3d, get3d, nvidia, gan, editable-materials, open-weight, game-asset]
---

# GET3D Skill

GET3D (Nvidia, arXiv:2306.03171, ICLR 2023) is a **generative 3D-aware GAN** that produces high-fidelity textured 3D meshes from random latent vectors (or image-conditioning). Unlike diffusion models, GET3D uses a StyleGAN-like architecture with a triplane-based generator, differentiable rendering, and **disentangled materials** (separate albedo, roughness channels).

## When to Use

Use GET3D when you need:
- **Batch generation** of similar assets from a single pretrained checkpoint (e.g., 100 chair variations)
- **Editable materials** — albedo, roughness, normal can be modified post-generation
- **Differentiable rendering** — gradients flow back to the latent space, enabling inversion-based editing
- **High visual fidelity** at the GAN sweet spot (~2048x2048 textures, sharp normals)
- **Stable, deterministic outputs** (no diffusion variance)

Skip GET3D when you need:
- **Sub-second inference** (TripoSR is fastest; GET3D takes ~5s)
- **Native text-to-3D** (GET3D is image/random-vector conditioned — pair with CLIP for text)
- **Multi-view fusion** (InstantMesh or SV3D handle multi-view)
- **Built-in UV unwrap** (SF3D and TripoSG deliver UVs out of the box)
- **Watertight surface mesh** (TripoSG is purpose-built for this)

## Architecture

GET3D follows a **3D-aware GAN pipeline**:

1. **StyleGAN3 backbone** maps random latent `z` → triplane features
2. **Triplane renderer** lifts 2D features → 3D volumetric representation
3. **Texture field decoder** → PBR-like maps (albedo, normal, roughness)
4. **DMTet / Marching Tetrahedra** extracts watertight mesh at inference
5. **Differentiable rasterizer** (nvdiffrast) enables end-to-end training

Unlike diffusion models (TRELLIS, Hunyuan3D-2.1), GET3D uses **adversarial training** with multi-view consistency losses. The triplane features are evaluated at any 3D point to query texture, which is then composed into a mesh.

## Installation

```bash
# Clone official Nvidia repo
git clone https://github.com/nv-tlabs/GET3D.git
cd GET3D
pip install -r requirements.txt  # torch, trimesh, nvdiffrast, kaolin

# Download pretrained checkpoint (~2GB)
wget https://nvidia-get3d.s3.amazonaws.com/checkpoints/horse.tar
tar -xf horse.tar -C ./checkpoints
```

## Code Example: Random Latent → Mesh

```python
# generate.py
import torch
from get3d import GET3DPipeline
from PIL import Image

pipeline = GET3DPipeline.from_pretrained("nvlabs/GET3D-horse")
pipeline.cuda()

# Generate from random latent (or invert from image)
latent = torch.randn(1, 512).cuda()
mesh, materials = pipeline.generate(
    latent=latent,
    num_inference_steps=1,   # single forward pass — no denoising loop
    texture_resolution=2048,
)

# Output mesh with editable materials
mesh.export("horse.glb", postprocess=True)
materials.save_albedo("horse_albedo.png")      # editable
materials.save_normal("horse_normal.png")
materials.save_roughness("horse_roughness.png")
```

## Three.js Viewer (viewer.html)

The viewer renders a procedural horse (galloping pose with mane and tail) with **explicit PBR material settings** — `metalness` and `roughness` independently configurable. This showcases GET3D's hallmark: the triplane features produce **editable materials** that can be tweaked downstream in a DCC tool.

## Best Practices

- **`texture_resolution=2048`** is default; raise to 4096 for hero assets
- **Random latent `z ~ N(0, 1)`** — sample from normal distribution for new samples
- **Inversion from image**: use `pipeline.invert(image)` to find matching latent, then `pipeline.generate(latent)` for shape variation
- **Multi-view supervision**: train custom checkpoints with `--num_views 8` for sharper back/sides
- **Differentiable rasterizer**: nvdiffrast must be compiled — `pip install git+https://github.com/NVlabs/nvdiffrast.git`

## Strengths

- **Batch generation**: single pretrained checkpoint generates many variations
- **Editable materials**: separate albedo/normal/roughness outputs allow DCC editing
- **Differentiable rendering**: gradients flow back to latent, enabling inversion-based editing
- **Stable outputs**: no diffusion sampling variance, deterministic given latent
- **High visual fidelity**: GANs produce sharper details than diffusion at similar VRAM
- **Nvidia-engineered**: solid code, solid docs, NVIDIA Research license
- **Triplane features**: enables volume queries, NeRF-style editing for free

## Limitations

- **NVIDIA Research License**: restricts commercial use without written permission
- **Image-only** (no native text): must pair with CLIP or use random latent
- **Single-category trained**: each checkpoint is for one class (horse, car, chair, etc.)
- **GAN training instability**: can suffer mode collapse or mode drop on long training
- **No multi-view fusion**: single-image/random-latent only
- **Watertight via DMTet**: depends on extraction resolution
- **Higher VRAM** than TripoSR: ~10GB vs ~6GB
- **Slower than TripoSR**: ~5s vs sub-second

## Common Gotchas

- **License**: NVIDIA Research License is non-commercial by default — check commercial use carefully
- **nvdiffrast compilation**: requires CUDA toolkit; `pip install nvdiffrast` may fail without proper CUDA setup
- **Checkpoint categories**: each checkpoint is single-category — pretrained horses won't generalize to chairs
- **Inversion quality**: inverting a real image to find latent is approximate; expect some drift from input
- **Marching tetrahedra resolution**: low resolution = chunky surfaces, high = slow
- **Background removal**: always run rembg on input image before inversion
