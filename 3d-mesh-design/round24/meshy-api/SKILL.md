---
name: meshy-api
description: Meshy AI — Commercial image-to-3D API producing watertight, manifold GLB meshes with PBR textures. Best for production game assets. Free tier available, paid plans for commercial use. Supports Unity, Unreal, Blender, and Godot plugins.
tags: [3d, mesh, image-to-3d, meshy, api, watertight, pbr, game-asset, production, commercial]
---

# Meshy AI — Production-Ready Image-to-3D API

**Meshy AI** is a commercial 3D generation service that produces watertight, manifold GLB meshes with PBR textures from images or text prompts. It's the most production-ready option with game engine plugins, auto-rigging, and animation support. 12M+ users, 100M+ models generated.

## When to Use

- **Production game assets** requiring watertight, manifold meshes
- **PBR texture pipeline** (albedo, normal, metallic, roughness maps)
- **Commercial use** with clear licensing terms
- **Game engine integration** — Unity, Unreal, Blender, Godot plugins
- **Auto-rigging and animation** for characters
- **No GPU needed** — cloud-based API

Skip when you need:
- **Free/open-source** → TRELLIS.2 (MIT) or SPAR3D
- **Highest geometric fidelity** → TRELLIS.2 (4B params)
- **Local processing** → Any of the open-weight models
- **Sub-second generation** → SPAR3D
- **Topology editing** → LATO.2

## Architecture

Meshy uses a proprietary pipeline (details not fully public):

```
┌─────────────┐     ┌──────────────┐     ┌─────────────────┐     ┌─────────────┐
│  INPUT IMG  │────▶│  3D Structure │────▶│  Mesh Generation │────▶│  PBR        │
│  or TEXT    │     │  Understanding│     │  (watertight)    │     │  Texturing  │
└─────────────┘     └──────────────┘     └─────────────────┘     └─────────────┘
                                                          │
                                                ┌─────────▼─────────┐
                                                │  Post-Processing  │
                                                │  - Remesh         │
                                                │  - LOD Generation  │
                                                │  - Auto-Rig (opt) │
                                                └─────────┬─────────┘
                                                          │
                                                ┌─────────▼─────────┐
                                                │  GLB/OBJ/FBX/USDZ  │
                                                │  (PBR Textures)    │
                                                └───────────────────┘
```

### Key Features

1. **Watertight by Default** — "born printable, not patched"
2. **PBR Textures** — albedo, normal, metallic, roughness maps
3. **Multi-format Export** — GLB, OBJ, FBX, STL, USDZ, 3MF
4. **Game Engine Plugins** — Unity, Unreal, Blender, Godot, Maya
5. **Auto-Rigging** — automatic skeleton for characters
6. **Animation** — pre-built and custom animations

## Installation

### API Access

```bash
# Sign up at https://www.meshy.ai/
# Get API key from dashboard
export MESHY_API_KEY="your-key"

# Python SDK
pip install meshy-client
```

### Game Engine Plugins

- **Unity**: Package Manager → Add from URL
- **Unreal**: Plugin browser or manual install
- **Blender**: Add-on install from .zip
- **Godot**: Import as addon

## Code Example: Full Pipeline

```python
import requests
import json
from pathlib import Path

MESHY_API_KEY = "your-api-key"
BASE_URL = "https://api.meshy.ai/v2"

def generate_mesh(image_path, output_path, model="fast"):
    """Generate 3D mesh using Meshy API."""
    
    headers = {
        "Authorization": f"Bearer {MESHY_API_KEY}",
    }
    
    # Upload image and generate
    with open(image_path, "rb") as f:
        files = {"file": f}
        response = requests.post(
            f"{BASE_URL}/image-to-3d",
            headers=headers,
            files=files,
            data={
                "model": model,  # "fast" or "quality"
                "texture_size": 2048,
                "triangle_count": "medium",  # low/medium/high
            }
        )
    
    task = response.json()
    task_id = task["id"]
    
    # Poll for completion
    import time
    while True:
        status = requests.get(
            f"{BASE_URL}/tasks/{task_id}",
            headers=headers
        ).json()
        
        if status["status"] == "completed":
            # Download result
            download_url = status["result"]["download_url"]
            response = requests.get(download_url, headers=headers)
            with open(output_path, 'wb') as f:
                f.write(response.content)
            
            size = Path(output_path).stat().st_size
            print(f"Saved: {output_path} ({size/1024:.1f} KB)")
            return output_path
        elif status["status"] == "failed":
            raise Exception(f"Generation failed: {status.get('error')}")
        
        time.sleep(2)

generate_mesh("hellcat.jpg", "hellcat_meshy.glb")
```

## Best Practices

### Image Input

- **Resolution**: 1024x1024 or higher
- **Background**: Transparent or solid color preferred
- **Lighting**: Even, studio-like lighting
- **Angle**: 3/4 view shows most detail
- **Object**: Centered, well-lit, single subject

### Generation Settings

| Setting | Options | Recommendation |
|---------|---------|----------------|
| `model` | fast, quality | "quality" for production |
| `texture_size` | 512, 1024, 2048, 4096 | 2048 for game assets |
| `triangle_count` | low, medium, high | "medium" for most uses |
| `export_format` | glb, obj, fbx, stl | "glb" for web/game |

### Post-Processing

```python
import trimesh

mesh = trimesh.load("hellcat_meshy.glb")

# Verify watertight
print(f"Is watertight: {mesh.is_watertight}")
print(f"Is manifold: {mesh.is_watertight}")
print(f"Vertices: {len(mesh.vertices)}")
print(f"Faces: {len(mesh.faces)}")

# Generate LODs
import pyfqmr
simplifier = pyfqmr.Simplify()
simplifier.setMesh(mesh.vertices, mesh.faces)
simplifier.simplify_mesh(target=2000, preserve_border=True)
```

## Pricing

| Plan | Price | Credits/Month | Cost per Mesh |
|------|-------|---------------|---------------|
| Free | $0 | Limited | N/A |
| Basic | $10/mo | 100 | ~$0.10 |
| Pro | $30/mo | 500 | ~$0.06 |
| Enterprise | Custom | Unlimited | Custom |

## Comparison

| Feature | Meshy API | TRELLIS.2 | SPAR3D |
|---------|-----------|-----------|--------|
| Quality | Good | Excellent | Good |
| Speed | 30-60s | 17-60s | <1s |
| Watertight |  |  | ? |
| PBR Textures |  |  | Basic |
| Game Plugins |  |  |  |
| Cost | $/mo | Free | Free |
| GPU Req | None | 24GB | 12GB |
| License | Commercial | MIT | Community |

## Known Issues

- **Paid service** — not free for unlimited use
- **Queue times** — can be slow during peak hours
- **Black box** — proprietary, no local option
- **Texture quality** — good but not TRELLIS.2 level
- **Customization** — limited control over generation process

## Files

```
round24/meshy-api/
├── SKILL.md              # This file
├── public/
│   └── viewer.html       # Three.js interactive viewer
├── desktop.png           # Desktop screenshot
└── mobile.png            # Mobile screenshot
```
