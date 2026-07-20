---
name: triposg
description: Fast single-image to watertight 3D mesh using TripoSG, an open-weight surface-only model from the Tripo team. Use when you need clean watertight topology suitable for 3D printing, simulation, or game pipelines where mesh integrity matters more than texture quality. Outputs a manifold surface mesh in ~10–20s on RTX 4090.
tags: [3d, mesh, image-to-3d, triposg, tripo, watertight, surface, game-asset, open-weight]
---

# TripoSG Skill

TripoSG is the Tripo team's surface-geometry-focused successor to TripoSR. Instead of optimizing for fast textured output, TripoSG optimizes for **clean watertight topology** — every triangle has consistent outward-facing normals, the mesh is manifold, and there are no self-intersections. Ideal for game pipelines that import to Unity/Unreal/Godot where flipped faces break shaders.

## When to Use

Use TripoSG when you need:
- **Watertight mesh** with no holes, no flipped faces, no self-intersections
- **Manifold topology** that survives Boolean operations, decimation, and UV unwrapping downstream
- **Surface geometry focus** — texture quality is secondary to mesh integrity
- **Production-ready for 3D printing** or simulation (CFD, FEA)
- **Game assets** where flipped-face bugs break shaders or physics colliders

Skip TripoSG when you need:
- **Best texture quality** (use SF3D or Unique3D instead — they have full PBR pipelines)
- **Text-to-3D** (TripoSG is image-only; use Hunyuan3D-2 or TRELLIS)
- **Sub-second inference** (TripoSR remains fastest)
- **Built-in UV unwrap** (TripoSG outputs raw surface — you must unwrap separately)

## Architecture

TripoSG uses a **rectified flow transformer** trained specifically on surface reconstruction:

1. **Image encoder** (DINOv2-based) extracts view-conditioned features
2. **Rectified flow transformer** (1.6B params) denoises surface latents conditioned on the input view
3. **Marching cubes + manifold decoder** produces a watertight triangle mesh
4. **No texture stage** — geometry-only output (color can be re-baked from input image)

The model is **MIT licensed** for full commercial use. Weights are ~6GB on HuggingFace.

## Installation

```bash
# Clone the official repo
git clone https://github.com/VAST-AI-Research/TripoSG.git
cd TripoSG
pip install -r requirements.txt

# Download weights (via HF)
python -c "
from huggingface_hub import snapshot_download
snapshot_download('VAST-AI/TripoSG', local_dir='./weights')
"
```

## Code Example: Image → Watertight Mesh

```python
# generate.py
import torch
from PIL import Image
from triposg import TripoSG
from triposg.utils import remove_background

# Load model
model = TripoSG.from_pretrained("VAST-AI/TripoSG")
model.cuda()

# Preprocess (TripoSG expects clean RGBA input)
image = Image.open("reference.png").convert("RGBA")
image = remove_background(image)

# Run inference
with torch.no_grad():
    mesh = model(image, num_inference_steps=50)[0]

# Export (always manifold)
mesh.export("output.glb", postprocess=True)
```

## Three.js Viewer (viewer.html)

The included `public/viewer.html` renders a watertight low-poly statue (icosahedron head + cylinder torso) to demonstrate the kind of clean topology TripoSG produces. The mesh shows consistent normals via `side: DoubleSide` and the demo geometry is built from primitives that *would* be manifold — every face has a valid outward normal.

## Best Practices

- **`num_inference_steps=50`** is the sweet spot (more doesn't help meaningfully for surface)
- **Always run `remove_background()`** first — TripoSG assumes clean alpha cutouts
- **Use `mesh.export(..., postprocess=True)`** to enforce manifold topology downstream
- **Texture is a separate bake** — TripoSG gives you geometry; bake PBR textures in Substance/Blender
- **Single-view only** — for multi-view fusion, use LGM or InstantMesh

## Strengths

- **Watertight output**: zero self-intersections, manifold everywhere
- **MIT licensed**: full commercial use, no restrictions
- **Clean normals**: no flipped-face bugs (TripoSR is famous for these)
- **Surface-only focus**: 1.6B params tuned purely for geometry, not texture
- **Game-friendly topology**: imports cleanly into Unity/Unreal/Godot
- **Suitable for 3D printing**: watertight mesh, no holes, manifold boundary

## Limitations

- **No texture** out of the box (must bake separately)
- **No UV unwrap** (must run xAtlas/unwrap in Blender)
- **Image-only** (no text-to-3D)
- **Slower than TripoSR** (~10–20s vs sub-second)
- **Higher VRAM** than TripoSR (~10GB vs ~6GB)
- **Single-view input** — no multi-view fusion

## Common Gotchas

- **Without `remove_background`**, backside geometry becomes noisy. Always pre-process.
- **Without `postprocess=True` on export**, Three.js may show inverted faces on materials with backface culling.
- **The mesh has no texture** — material slots in Blender will be empty. Bake textures in a separate step.
- **VRAM OOM** at `num_inference_steps>50` on 8GB cards. Use `model.enable_model_cpu_offload()` for lower VRAM.
- **Y-up vs Z-up**: TripoSG exports Y-up. Unity prefers Y-up, Unreal/Godot prefer Z-up — rotate the mesh in your DCC tool before import.
