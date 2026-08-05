---
name: spar3d
description: SPAR3D (Stable Point-Aware 3D) — Stability AI's sub-second image-to-3D model producing UV-unwrapped textured meshes with PBR parameters. Outputs game-ready GLB files. Stability AI Community License (free under $1M revenue).
tags: [3d, mesh, image-to-3d, spar3d, stability-ai, uv-unwrapped, pbr, fast, game-asset, replicate]
---

# SPAR3D — Sub-Second UV-Unwrapped Textured Mesh Generation

**SPAR3D** (Stable Point-Aware 3D) is Stability AI's 2B-parameter model that generates UV-unwrapped, textured 3D meshes from single images in under a second. It outputs ready-to-use GLB files with PBR material parameters (roughness, metallic).

## When to Use

- **Speed is critical** — generates meshes in <1 second
- **UV-unwrapped output** needed for texture editing
- **Game-ready textured mesh** from a single image
- **PBR material params** (roughness, metallic) out of the box
- **Prototyping** — rapid iteration on 3D concepts

Skip when you need:
- **Highest fidelity geometry** → TRELLIS.2 or LATO.2
- **Photorealistic textures** → Hunyuan3D-2.1 or TRELLIS.2
- **Arbitrary topology** → TRELLIS.2 (O-Voxel handles open surfaces)
- **Full commercial freedom** → TRELLIS.2 (MIT)

## Architecture

```
┌─────────────┐     ┌──────────────┐     ┌─────────────────┐     ┌─────────────┐
│  INPUT IMG  │────▶│  Diffusion   │────▶│  Point Cloud    │────▶│  Mesh       │
│  512x512    │     │  Encoder     │     │  Generation     │     │  Extraction │
└─────────────┘     └──────────────┘     └─────────────────┘     └─────────────┘
                                      │                    │
                          ┌───────────▼───────┐    ┌───────▼───────────┐
                          │  Delighting       │    │  UV Unwrap +      │
                          │  (color correction)│    │  Texture Bake     │
                          └───────────────────┘    └───────┬───────────┘
                                                          │
                                                ┌─────────▼─────────┐
                                                │  GLB Output       │
                                                │  (UV + PBR Maps)  │
                                                └───────────────────┘
```

### Key Features

1. **Point Diffusion Model** — generates 3D structure as a point cloud, then converts to mesh
2. **UV-Unwrapped Output** — every vertex has proper UV coordinates
3. **PBR Parameters** — per-face roughness and metallic values
4. **Delighting** — color correction for consistent lighting
5. **Backside Modeling** — infers unseen surfaces from context

## Installation

### Option A: Replicate API

```bash
pip install replicate
export REPLICATE_API_TOKEN="r8_..."
```

```python
import replicate

output = replicate.run(
    "stabilityai/stable-point-aware-3d",
    input={
        "image": open("hellcat.jpg", "rb"),
    }
)
# Returns URL to GLB file
```

### Option B: Local (12GB+ GPU)

```bash
git clone https://github.com/Stability-AI/stable-point-aware-3d.git
cd stable-point-aware-3d
pip install -e .

# Download weights (~4GB)
python scripts/download_weights.py
```

### Option C: HuggingFace Space

Visit https://huggingface.co/spaces/stabilityai/SPAR3D for interactive demo.

## Code Example: Full Pipeline

```python
import replicate
import requests
from pathlib import Path

def generate_mesh(image_path, output_path):
    """Generate UV-unwrapped textured mesh using SPAR3D."""
    
    print(f"Generating mesh from {image_path}...")
    
    output = replicate.run(
        "stabilityai/stable-point-aware-3d",
        input={
            "image": open(image_path, "rb"),
        }
    )
    
    # Download GLB
    if isinstance(output, str):
        response = requests.get(output)
        with open(output_path, 'wb') as f:
            f.write(response.content)
    
    size = Path(output_path).stat().st_size
    print(f"Saved: {output_path} ({size/1024:.1f} KB)")
    return output_path

generate_mesh("hellcat.jpg", "hellcat_spar3d.glb")
```

## Best Practices

### Input Image

- **512x512** native resolution — upscale if needed
- **Single object** centered in frame
- **Clean background** — remove distractions
- **Good lighting** — even illumination, no harsh shadows
- **3/4 angle** — shows more surface than pure front/side

### Output Post-Processing

```python
import trimesh

mesh = trimesh.load("hellcat_spar3d.glb")

# Clean up
mesh.fix_normals()
mesh.process(validate=True)

# Check UV coverage
if hasattr(mesh.visual, 'uv'):
    uv = mesh.visual.uv
    print(f"UV range: U=[{uv[:,0].min():.3f}, {uv[:,0].max():.3f}], "
          f"V=[{uv[:,1].min():.3f}, {uv[:,1].max():.3f}]")
```

## Performance

| Hardware | Time | VRAM |
|----------|------|------|
| RTX 4090 | <1s | 12GB |
| RTX 3080 | ~2s | 10GB |
| Replicate API | ~5-15s | N/A |

## License

**Stability AI Community License** — free for use under $1M annual revenue. Check specific terms at stability.ai/license.

## Comparison

| Feature | SPAR3D | TRELLIS.2 | Hunyuan3D-2.1 |
|---------|--------|-----------|---------------|
| Speed | <1s | 17-60s | ~20s |
| UV Unwrap | Yes | Yes | Yes |
| PBR Maps | Basic | Full | Full |
| Quality | Good | Excellent | Good |
| GPU Req | 12GB | 24GB | 16GB |
| License | Community | MIT | Custom |

## Known Issues

- **Lower geometric detail** than TRELLIS.2 or Hunyuan3D-2.1
- **Backside inference** can be inaccurate for complex objects
- **512x512 input cap** — limited texture resolution
- **Community license** — verify commercial use under $1M revenue threshold
- **Thin features** may not generate cleanly

## Files

```
round24/SPAR3D/
├── SKILL.md              # This file
├── public/
│   └── viewer.html       # Three.js interactive viewer
├── desktop.png           # Desktop screenshot
└── mobile.png            # Mobile screenshot
```
