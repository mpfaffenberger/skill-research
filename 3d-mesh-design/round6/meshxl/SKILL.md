---
name: meshxl
description: Generate 3D meshes from text or images using MeshXL's neural coordinate field for generative 3D foundation models. Use when you need a flexible mesh representation that supports both text-to-3D and image-to-3D in a unified architecture. NeurIPS 2024, MIT licensed, optimized for fast inference.
tags: [3d, mesh, text-to-3d, image-to-3d, meshxl, neural-coordinate-field, mit-license, neurips-2024]
---

# MeshXL Skill

MeshXL (NeurIPS 2024) is a generative 3D foundation model built on a **neural coordinate field** representation. Unlike triplane-based approaches (GET3D, Michelangelo), MeshXL learns a continuous field over 3D space that decodes directly to mesh vertices, faces, and attributes. This makes it fundamentally different from TRELLIS (SLAT) or Unique3D (triplane), and gives it unique properties for game pipelines.

## When to Use

Use MeshXL when you need:
- **Unified text + image input** in a single architecture
- **Continuous coordinate field** representation for novel view synthesis or interpolation
- **Fast text-to-mesh** (~10-20s on RTX 4090)
- **NeurIPS 2024 architecture** with strong peer-review pedigree

Skip this skill when you need:
- The highest fidelity (use TRELLIS or Hunyuan3D-2.1 instead)
- PBR textures out of the box (MeshXL is geometry-only)
- A mature, battle-tested model (MeshXL is newer)
- Multi-view fusion (use InstantMesh or SV3D as preprocessing)

## Architecture

MeshXL uses a **neural coordinate field** (NCF) to represent 3D geometry:

1. **Encoder** — embeds text (CLIP-T) or image (DINOv2) into a shared latent space
2. **NCF Decoder** — a transformer that predicts per-vertex coordinates and attributes conditioned on the latent
3. **Mesh extraction** — converts the NCF into a watertight mesh via marching cubes on a regular grid

Key technical details:
- **Neural coordinate field** — continuous representation (vs discrete voxels/triplanes)
- **Sparse vertex prediction** — only emits vertices where the surface is present
- **Native text support** — first text-to-mesh via coordinate field
- **MIT license** — fully commercial-friendly

## Installation

```bash
# Clone and install
git clone https://github.com/OpenMeshLab/MeshXL.git
cd MeshXL
pip install -r requirements.txt

# Download pretrained weights (~3GB)
huggingface-cli download OpenMeshLab/MeshXL --local-dir ./weights
```

## Code Example: Text → Mesh

```python
# generate.py
import torch
from meshxl import MeshXLPipeline

# Load pipeline
pipe = MeshXLPipeline.from_pretrained("OpenMeshLab/MeshXL")
pipe.to("cuda")

# Generate mesh from text
result = pipe(
    prompt="a low-poly treasure chest with brass fittings",
    num_inference_steps=50,
    guidance_scale=4.0,
    octree_resolution=256,
)

mesh = result.mesh
mesh.export("chest.glb")
print(f"Saved {len(mesh.vertices)} verts, {len(mesh.faces)} faces")
```

## Best Practices

- **Use `num_inference_steps=50`** — fewer steps produce incomplete surfaces
- **Always use `octree_resolution=256`** for production
- **Pre-encode text** for batch generation
- **Post-process with trimesh** — `mesh.fix_normals()`, `mesh.fill_holes()`

## Strengths

- **Neural coordinate field** is a novel representation — fundamentally different from triplanes or SLAT
- **MIT license** for full commercial use
- **Text-to-3D native** (no need to first convert to image)
- **Compact model** (~3B params) — fits on consumer GPUs
- **NeurIPS 2024** acceptance — strong peer-review pedigree

## Limitations

- **Geometry-only output** — no PBR textures out of the box
- **Lower fidelity than TRELLIS** — coordinate field has resolution limits
- **Newer model** — less battle-tested than Hunyuan3D-2 or TripoSR
- **Single-stage generation** — no cascaded refinement like CRM or Direct3D
- **Higher VRAM than TripoSR** — ~8-10GB vs ~6GB
- **No NeRF/splat variant** — mesh-only

## Common Gotchas

- **Background removal** recommended for image input
- **Y-up convention** — rotate -90° on X for Unity
- **Scale in meters** — multiply by 100 for cm-based engines
- **Marching cubes artifacts** at low octree resolution — use 256³ minimum
