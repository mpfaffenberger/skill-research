---
name: meshanything
description: Generate 3D meshes using MeshAnything v2, an open-weight autoregressive model that produces Authored Mesh (AM) data with proper topology, designed to be the "final stage" in a mesh-token pipeline. Use when you need deterministic mesh output from images, want mesh-first generation (no splat/post-process), or need MIT-licensed production mesh output.
tags: [3d, mesh, image-to-3d, meshanything, autoregressive, authored-mesh, open-weight, game-asset]
---

# MeshAnything Skill

MeshAnything v2 (Tencent ARC, arXiv:2412.15638) is an **autoregressive mesh generation model** that outputs Authored Mesh (AM) data directly — vertices, faces, edges — rather than point clouds, NeRFs, or splats. It is designed as the "final meshing stage" of a mesh-token pipeline (paired with LLaMA-Mesh or MeshGPT), but can also be used standalone on image input.

## When to Use

Use MeshAnything when you need:
- **Mesh-first output** with explicit vertices/faces/edges (not Gaussian splats or NeRFs)
- **Deterministic, well-structured topology** — every face has a corresponding `v1`, `v2`, `v3` triangle
- **MIT-licensed** production-quality output (vs LLaMA-3.1 community restrictions)
- **Compat with Blender/Unity/Unreal/Godot** via standard OBJ/GLB import
- **Single-image input** with optional shape-conditioning prompt

Skip MeshAnything when you need:
- **Sub-second inference** (use TripoSR or Direct3D — ~1s)
- **Native PBR textures** (Michelangelo/Hunyuan3D-2.1 deliver PBR out of the box)
- **Text-to-3D** (MeshAnything v2 is image-only; use Michelangelo for text)
- **Multi-view fusion** (InstantMesh handles multi-view better)
- **Gaussian splat rendering** (use LGM or DreamGaussian)

## Architecture

MeshAnything v2 follows a **two-stage pipeline** that mirrors how mesh tokens are usually handled:

1. **Image encoder** (DINOv2/CLIP-based) → 2D features
2. **Shape VAE** compresses dense point cloud → latent codes (octree-structured)
3. **Autoregressive transformer** predicts sequential shape tokens (similar to LLaMA-Mesh vocabulary but extended)
4. **AM Decoder** lifts shape tokens to explicit vertices/faces/edges (Authored Mesh data)
5. **Topology post-processing** (FaceTokenDeformer) — converts to manifold mesh

The key insight: MeshAnything v2 uses an explicit AM intermediate representation. The transformer predicts **shape tokens** that map to face sequences, which are then deformed into a manifold mesh.

## Installation

```bash
# Clone official repo
git clone https://github.com/tencentarc/MeshAnything.git
cd MeshAnything
pip install -r requirements.txt  # torch, trimesh, numpy, einops

# Download weights (~3GB)
python -c "
from huggingface_hub import snapshot_download
snapshot_download('TencentARC/MeshAnythingV2', local_dir='./weights')
"
```

## Code Example: Image → Mesh

```python
# generate.py
import torch
from meshanything import MeshAnythingPipeline
from PIL import Image

pipeline = MeshAnythingPipeline.from_pretrained("TencentARC/MeshAnythingV2")
pipeline.cuda()

# Generate from image
mesh = pipeline.generate(
    image="input.png",             # PIL Image or path
    num_inference_steps=50,
    guidance_scale=4.0,
    octree_resolution=256,         # higher = more detail
)

# Export as OBJ/GLB with topology
mesh.export("output.obj", postprocess=True)   # AM → manifold OBJ
mesh.export("output.glb")                     # GLB with texture hint
```

## Three.js Viewer (viewer.html)

The viewer renders a procedural "low-poly tank" (blocky hull + turret + cannon) with **flatShading** to demonstrate MeshAnything v2's hallmark: clean, polygon-explicit output with explicit triangles. The visible polygon edges are intentional — they show the AM intermediate representation is being preserved through to the export.

## Best Practices

- **`octree_resolution=256`** default; raise to 512 for hero assets, lower to 128 for background props
- **`num_inference_steps=50`** is the sweet spot (30-100 range)
- **`postprocess=True`** enforces manifold topology on export (no holes, no flipped normals)
- **Always preprocess image** — pad to square, run rembg first for clean silhouettes
- **Use `pipeline.cuda()` + `enable_model_cpu_offload()`** if VRAM-constrained (~10GB minimum)
- **Y-up vs Z-up**: Output is Y-up. Rotate 90° on X for Unreal/Godot. Unity uses Y-up natively.

## Strengths

- **Authored Mesh (AM) output**: explicit `v/vt/vn` face data with proper topology — direct import to Unity/Unreal/Godot/Blender
- **MIT license**: permissive commercial use, unlike LLaMA-3.1 community license (LLaMA-Mesh) or research-use (3DTopia)
- **Deterministic output**: same input → same mesh (no sampling variance, unlike diffusion)
- **No flipped normals**: AM data is explicit, so `f v1 v2 v3` triangles are correctly oriented
- **Single-image focus**: optimized for one image → mesh, faster than multi-view pipelines
- **Fast inference**: ~10-20s for full AM generation on RTX 4090

## Limitations

- **Image-only input** — no native text-to-3D support (text requires pairing with a text encoder)
- **No PBR textures out of the box**: must bake separately in Substance/Blender (vs Michelangelo/Hunyuan3D-2.1 which deliver PBR)
- **No UV unwrap**: must run xAtlas or unwrap downstream
- **Single-view conditioning**: no multi-view fusion like InstantMesh or SV3D
- **Mesh-only**: no NeRF/splat variant (for that, use TRELLIS or LGM)
- **Slower than TripoSR**: ~10-20s vs sub-second
- **Higher VRAM than TripoSR**: ~10GB vs ~6GB

## Common Gotchas

- **VRAM**: Pipeline needs ~10GB minimum; OOMs on 8GB cards without offloading
- **Background removal**: Always run `rembg` on input image first; noisy backgrounds corrupt topology
- **Octree resolution**: Higher values (1024+) blow up VRAM; stick to 256 for normal props
- **License**: MIT is permissive but derivative models must include license file
- **Y-up vs Z-up**: Output uses Y-up. Apply `mesh.rotate_x(-90deg)` for Z-up engines
- **Authored Mesh format**: AM data uses `v`/`vt`/`vn`/`f` like OBJ but with extra metadata — convert via `trimesh` for OBJ/GLB
