---
name: trellis2
description: TRELLIS.2 — Microsoft's 4B-param image-to-3D model with O-Voxel representation. Produces PBR textured meshes (GLB) from single images. MIT license. SOTA for vehicles, mechanical objects, and complex topology. Supports Replicate API for cloud inference.
tags: [3d, mesh, image-to-3d, trellis, microsoft, pbr, o-voxel, vehicle, spaceship, game-asset, replicate]
---

# TRELLIS.2 — Image-to-3D with PBR Materials (4B params, MIT)

**TRELLIS.2** is Microsoft's successor to TRELLIS v1, a 4-billion parameter model that generates textured 3D meshes from single images using a novel O-Voxel representation. It produces game-ready GLB files with full PBR materials (base color, roughness, metallic, opacity).

## When to Use

- **Highest quality** 3D mesh from a single image
- **Vehicles, spacecraft, mechanical objects** with complex geometry
- **Game-ready assets** with PBR textures out of the box
- **Arbitrary topology** — handles open surfaces, non-manifold geometry
- **MIT license** required for commercial use

Skip when you need:
- **Sub-second generation** → SPAR3D (~0.5s) or Apple SHARP (<1s)
- **Low VRAM** → TripoSR (6GB) or Depth Anything 3
- **Text-only input** → Use TRELLIS.2 with text-to-image first
- **Gaussian splat output** → Apple SHARP or QuerySplat

## Architecture

```
┌─────────────┐     ┌──────────────┐     ┌─────────────────┐     ┌─────────────┐
│  INPUT IMG  │────▶│  VAE Encoder │────▶│ Flow Transformers │────▶│ O-Voxel     │
│  512-1536px │     │  (16x down)  │     │  (3 cascaded)    │     │ Decoder     │
└─────────────┘     └──────────────┘     └─────────────────┘     └─────────────┘
                                                                │
                                                    ┌───────────▼───────────┐
                                                    │  Mesh Extraction      │
                                                    │  + PBR Texture Bake   │
                                                    └───────────┬───────────┘
                                                                │
                                                      ┌─────────▼─────────┐
                                                      │  GLB Output       │
                                                      │  (PBR Materials)  │
                                                      └───────────────────┘
```

### Key Innovation: O-Voxel Representation

TRELLIS.2 replaces traditional signed distance fields (SDFs) or triplane representations with **O-Voxels** — a field-free sparse voxel structure that:
- Handles arbitrary topology (open surfaces, internal structures)
- Stores per-voxel occupancy + appearance features
- Enables high-frequency detail at lower resolution
- Supports PBR material channels natively

### Three-Stage Flow Transformers

1. **Coarse stage** — captures global structure
2. **Mid stage** — refines geometry and materials  
3. **Fine stage** — adds high-frequency details

## Installation

### Option A: Replicate API (No GPU Needed)

```bash
pip install replicate

# Test it works
export REPLICATE_API_TOKEN="r8_..."
```

```python
import replicate

output = replicate.run(
    "fishwowater/trellis2",
    input={
        "image": open("hellcat.jpg", "rb"),
        "resolution": 1024,  # 512, 1024, or 1536
        "guidance_scale": 7.5,
        "num_inference_steps": 30,
    }
)
# output is URL to generated GLB
```

### Option B: Local Python (24GB+ GPU)

```bash
git clone https://github.com/microsoft/TRELLIS.2.git
cd TRELLIS.2
bash setup.sh

# Install dependencies
pip install -r requirements.txt
pip install torch torchvision --index-url https://download.pytorch.org/whl/cu124

# Download model weights (~8GB)
python scripts/download.py microsoft/TRELLIS.2-4B
```

### Option C: C++ / GGML (8GB+ GPU, AMD/iGPU Support)

```bash
git clone https://github.com/pwilkin/trellis.cpp.git
cd trellis.cpp
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release -j

# Download GGUF weights
python download-models.py

# Run
./build/trellis2 input.jpg output.glb
```

## Code Example: Full Pipeline

```python
# generate_hellcat_trellis2.py
import replicate
import requests
from pathlib import Path

def generate_mesh(image_path: str, output_path: str, resolution: int = 1024):
    """Generate a 3D mesh from image using TRELLIS.2 via Replicate API."""
    
    print(f"Sending {image_path} to TRELLIS.2...")
    
    output = replicate.run(
        "fishwowater/trellis2",
        input={
            "image": open(image_path, "rb"),
            "resolution": resolution,
            "guidance_scale": 7.5,
            "num_inference_steps": 30,
        }
    )
    
    # Download the output
    if isinstance(output, str):
        response = requests.get(output)
        with open(output_path, 'wb') as f:
            f.write(response.content)
    elif isinstance(output, list):
        # May return multiple URLs
        response = requests.get(output[0])
        with open(output_path, 'wb') as f:
            f.write(response.content)
    
    print(f"Saved: {output_path}")
    print(f"Size: {Path(output_path).stat().st_size / 1024:.1f} KB")
    return output_path

# Usage
generate_mesh("hellcat.jpg", "hellcat_trellis2.glb")
```

## Best Practices

### Input Image Preparation

- **Resolution**: 1024×1024 is the sweet spot (balance of quality vs speed)
- **Background**: Clean transparent or solid background works best
- **Single view**: Front-facing or 3/4 angle shows most detail
- **Multi-view**: Use the side view for vehicles (shows profile best)
- **Format**: PNG with alpha or JPEG with clean background

### Generation Settings

| Setting | Value | Effect |
|---------|-------|--------|
| `resolution` | 1024 | Best quality/speed balance |
| `guidance_scale` | 7.5 | Higher = more faithful to input |
| `num_inference_steps` | 30 | More steps = better quality, slower |
| `seed` | Fixed | Reproducible results |

### Post-Processing

```python
import trimesh

mesh = trimesh.load("hellcat_trellis2.glb")
mesh.fix_normals()
mesh.process(validate=True)

# Decimate if needed for game use
import pyfqmr
simplifier = pyfqmr.Simplify()
simplifier.setMesh(mesh.vertices, mesh.faces)
simplifier.simplify_mesh(target=5000, preserve_border=True, verbose=1000)
v, f, nv, nf = simplifier.getMesh(), simplifier.get_verts(), simplifier.get_faces(), 5000
```

## Performance Benchmarks

| Hardware | Resolution | Time | VRAM |
|----------|-----------|------|------|
| H100 | 512³ | ~3s | 24GB |
| H100 | 1024³ | ~17s | 24GB |
| H100 | 1536³ | ~60s | 24GB |
| RTX 4090 | 1024³ | ~30s | 24GB |
| Replicate API | 1024³ | ~30-60s | N/A |
| RTX 5060 Ti (C++) | 512³ | ~3-7 min | 16GB |
| AMD Strix Halo (C++) | 512³ | ~6-12 min | Shared |

## License

**MIT** — full commercial use permitted. No attribution required but appreciated.

## Comparison to Alternatives

| Feature | TRELLIS.2 | SPAR3D | Hunyuan3D-2.1 | LATO.2 |
|---------|-----------|--------|---------------|--------|
| Quality | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Speed | ~17s | <1s | ~20s | ~10s |
| PBR Textures |  |  |  |  |
| License | MIT | Community | Custom | MIT |
| Topology | Arbitrary | Standard | Standard | Editable |
| Vehicles | Excellent | Good | Good | Excellent |
| GPU Req | 24GB+ | 12GB+ | 16GB+ | ? |

## Known Issues

- **Heaviest VRAM** of all models (24GB+)
- **Slow without H100** — consumer GPUs take 3-10× longer
- **Backside may be guessed** — single input has blind spots
- **Thin structures** (antennas, wires) may be simplified
- **Text on surfaces** often not preserved

## Files

```
round24/TRELLIS2/
├── SKILL.md              # This file
├── public/
│   └── viewer.html       # Three.js interactive viewer
├── desktop.png           # Desktop screenshot
└── mobile.png            # Mobile screenshot
```
