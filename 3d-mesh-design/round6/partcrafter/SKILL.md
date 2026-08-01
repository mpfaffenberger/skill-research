---
name: partcrafter
description: Generate structured, part-segmented 3D meshes from a single image using PartCrafter's compositional latent diffusion transformer. Use when you need 3D assets with explicit per-part labels (head, body, arms, etc.) ideal for rigging, animation, and game pipelines. Outputs a watertight mesh with per-vertex part annotations. MIT licensed.
tags: [3d, mesh, image-to-3d, partcrafter, structured, part-aware, rigging-ready, mit-license]
---

# PartCrafter Skill

PartCrafter (NeurIPS 2025) is the first end-to-end model that generates structured 3D meshes from a single image, producing both geometry **and per-part semantic annotations** in one pass. Unlike TRELLIS (which outputs a single dense mesh) or Unique3D (which outputs a textured mesh), PartCrafter outputs a **decomposable mesh** — each part is explicitly labeled so artists can manipulate it in Blender/Maya.

## When to Use

Use PartCrafter when you need:
- **Riggable character meshes** for animation pipelines (head/body/limbs labeled)
- **Hard-surface props** with logical component groups (chest=lid+body+hinges)
- **Watertight topology** with consistent outward normals
- **Semantic segmentation out-of-the-box** without manual labeling in Blender
- **Fast single-image generation** (~10-20s on RTX 4090)

Skip this skill when you need:
- Text-to-3D directly (use Hunyuan3D-2.1 or TRELLIS, or pipe through BLIP/CLIP first)
- Photorealistic PBR textures (PartCrafter is geometry-only — bake textures downstream)
- Animation rigs auto-generated (PartCrafter outputs labeled parts, but you still rig in Blender)
- Real-time generation <1s (use TripoSR)

## Architecture

PartCrafter is a **compositional latent diffusion transformer** with three stages:

1. **Part-Aware Encoder** — extracts per-part features from a single image using DINOv2 + a learned part tokenizer
2. **Compositional Latent Diffusion Transformer** — generates structured latents conditioned on the encoded parts (vs TRELLIS's SLAT which is monolithic)
3. **Part-Decoded Mesh Decoder** — converts latents into a watertight mesh with per-part face/vertex labels

Output is a `.glb` or `.obj` mesh with optional `part_labels.json` mapping each face index to a part name.

Key technical details:
- **O-voxel representation** at 256³ resolution
- **Cross-attention conditioning** on part-token latents
- **Marching cubes** extraction post-diffusion for watertight surface
- **MIT license** for full commercial use (no Tencent/Stability restrictions)

## Installation

```bash
# Clone and install (PyTorch + CUDA required)
git clone https://github.com/wgsxm/PartCrafter.git
cd PartCrafter
pip install -r requirements.txt
pip install torch torchvision --index-url https://download.pytorch.org/whl/cu121

# Download pretrained weights (~4GB)
huggingface-cli download wgsxm/PartCrafter --local-dir ./weights
```

## Code Example: Image → Part-Labeled Mesh

```python
# generate.py
import torch
from partcrafter import PartCrafterPipeline
from PIL import Image

# Load pipeline
pipe = PartCrafterPipeline.from_pretrained("wgsxm/PartCrafter")
pipe.to("cuda")

# Load reference image
img = Image.open("knight.png").convert("RGB")

# Generate part-labeled mesh
result = pipe(
    image=img,
    num_inference_steps=50,
    guidance_scale=7.5,
    octree_resolution=256,
)

mesh = result.mesh          # trimesh.Trimesh
part_labels = result.parts  # {face_idx: "head", ...}

# Export
mesh.export("knight.glb")
import json
with open("knight_parts.json", "w") as f:
    json.dump(part_labels, f)

print(f"Generated mesh: {len(mesh.vertices)} verts, {len(mesh.faces)} faces")
print(f"Detected parts: {set(part_labels.values())}")
```

## Best Practices

- **Always use `octree_resolution=256`** for production — lower resolutions produce chunky surfaces
- **Crop tight bounding boxes** around the object before inference (background reduces accuracy)
- **Use `guidance_scale=7.5`** — lower values hallucinate extra parts, higher oversaturate
- **Export labels alongside mesh** — write `parts.json` so downstream riggers can find semantically meaningful groups
- **For game engines**: convert to FBX in Blender (preserves part groups) or use `mesh.export("glb")` directly (single-group)

## Strengths

- **First-ever structured-output single-image 3D generator** — fills a real gap (vs TRELLIS's monolithic SLAT)
- **MIT license** — fully commercial-friendly (vs Hunyuan3D-2's Tencent Community License)
- **Watertight topology** — every triangle has consistent outward normal (vs TripoSR's flipped faces)
- **Single-pass generation** — no separate part-segmentation step (vs PartPacker which is segmentation-only)
- **Clean part labels** — 8–12 semantic parts typical (head, torso, arm_l, arm_r, leg_l, leg_r, …)

## Limitations

- **Image-only input** — no text-to-3D (must convert text→image via BLIP/SD first)
- **Geometry-only output** — no PBR textures out of the box (bake separately in Substance)
- **Single-view conditioning** — no multi-view fusion like InstantMesh
- **~10GB VRAM** — higher than TripoSR (~6GB) but lower than TRELLIS (~24GB)
- **Single-object focus** — no multi-object scene generation
- **Mesh only** — no NeRF/splat variant (TRELLIS provides both)

## Common Gotchas

- **Background removal required** — feed `rembg`-cleaned images for best results
- **Y-up convention** — PartCrafter outputs Y-up; rotate -90° on X for Unity (Z-up)
- **Scale in meters** — multiply by 100 for cm-based engines (Unity/Unreal)
- **Marching cubes resolution** — lower resolutions produce visible voxel artifacts at sharp edges
