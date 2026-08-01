---
name: 3dtopia
description: Generate 3D meshes from text using 3DTopia, an open-weight text-to-3D diffusion model optimized for game-ready topology. Use when you need native text-to-3D generation (no image required), when you want clean topology suitable for animation/rigging downstream, or when you want a diffusion-based alternative to autoregressive LLaMA-Mesh.
tags: [3d, mesh, text-to-3d, 3dtopia, diffusion, topology, open-weight, game-asset]
---

# 3DTopia Skill

3DTopia (3DTopia/3DTopia, Hong et al., NeurIPS 2024) is a **text-to-3D diffusion model** that uses a "primitives-based" triplane representation. Built for game pipelines, it emphasizes clean topology suitable for animation/rigging downstream. Output is a raw mesh with optional texture.

## When to Use

Use 3DTopia when you need:
- **Pure text-to-3D** — no reference image required
- **Clean topology** for downstream rigging/skinning (vs TRELLIS for raw structure)
- **Diffusion-based generation** — more stable than autoregressive (LLaMA-Mesh)
- **Game-asset-ready meshes** suitable for Unity/Unreal/Godot import

Skip 3DTopia when you need:
- **Image-conditioned generation** (use SF3D/TripoSG for that)
- **Highest fidelity** (TRELLIS and Hunyuan3D-2.1 produce better geometry)
- **Full PBR textures out of the box** (no metallic/roughness maps by default)
- **Sub-second inference** (TripoSR or Direct3D for that)

## Architecture

3DTopia uses a **two-stage diffusion + triplane** pipeline:

1. **Text encoder** (CLIP-based) embeds the prompt
2. **Latent diffusion** over triplane features conditioned on text
3. **DMTet decoder** (Deep Marching Tetrahedra) extracts mesh from triplane
4. **Texture head** (optional) generates RGB textures

Key innovation is **DMTet integration** — instead of post-hoc marching cubes, the model predicts tetrahedra occupancy + vertex offsets, giving cleaner topology. License is **custom (research-use)** — verify before commercial use.

## Installation

```bash
# Clone the official repo
git clone https://github.com/3DTopia/3DTopia.git
cd 3DTopia
pip install -r requirements.txt

# Download weights
python -c "
from huggingface_hub import snapshot_download
snapshot_download('3DTopia/3DTopia', local_dir='./weights')
"
```

## Code Example: Text → Mesh

```python
# generate.py
import torch
from threestudio.models.networks import DMTetMeshGenerator  # from 3DTopia

# Load pipeline
generator = DMTetMeshGenerator.from_pretrained("3DTopia/3DTopia")
generator.cuda()

# Generate from text
mesh = generator.generate(
    prompt="a wooden crate with iron corners",
    num_inference_steps=50,
    guidance_scale=7.5,
    texture_resolution=1024,  # optional texture
)

# Export
mesh.export("crate.glb", postprocess=True)
```

## Three.js Viewer (viewer.html)

The viewer renders a procedural wooden crate (box body + iron corner straps + nail heads) to demonstrate 3DTopia's typical output — clean topology with optional textures, ready for game pipelines.

## Best Practices

- **`num_inference_steps=50`** for production, 25 for prototyping
- **`guidance_scale=7.5`** — diffusion requires higher CFG than TRELLIS
- **Always clean topology post-processing** with `mesh.mergeVertices()` and `trimesh.repair.fill_holes()`
- **Lower VRAM via `--enable_model_cpu_offload`** if needed for 8GB cards
- **Use DMTet output directly** — avoid converting to arbitrary triangle soup downstream

## Strengths

- **Text-only native** — no need for reference images
- **Diffusion-based** — more stable than autoregressive mesh tokenization (LLaMA-Mesh)
- **Clean topology** — DMTet decoder produces fewer non-manifold edges than vanilla marching cubes
- **Game-pipeline friendly** — meshes import cleanly into Unity/Unreal/Godot
- **Open-weights** — code and weights both available

## Limitations

- **Custom license (research-use)** — verify before commercial deployment
- **Lower fidelity than TRELLIS or Hunyuan3D-2.1** — triplane-based diffusion has resolution limits
- **No PBR textures by default** — basic albedo only
- **Single-stage generation** — no two-stage refinement like CRM
- **VRAM-hungry**: ~12GB for full pipeline

## Common Gotchas

- **DMTet vs Marching Cubes**: Don't run vanilla marching cubes on 3DTopia output — the mesh is already in DMTet form. Converting to triangle soup will lose the topology benefits.
- **Texture resolution**: 1024 is the safe baseline; 2048+ may OOM on 12GB cards.
- **Guidance scale**: <5 produces blurry, washed-out meshes; >10 produces over-saturated colors. Stick to 7-8.
- **License**: Research-use only. For commercial projects, check the license terms or contact authors.
- **Topology cleanup**: Even DMTet output benefits from `mergeVertices` + `fill_holes` for game-engine compatibility.
