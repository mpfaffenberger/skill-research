# AI-Driven Procedural Mesh Generation

**Round 23** — First actual 3D mesh generated from `hellcat.jpg`  
**Approach:** GPT-4o vision analysis → procedural geometry (trimesh) → vertex-color texturing → GLB export  
**License:** MIT (all generated assets), OpenAI API required for full pipeline

---

## When to Use

- You have **no GPU** and need a real 3D mesh from an image ASAP
- You have an **OpenAI API key** and want AI-powered shape understanding
- You need a **quick prototype** mesh (not photorealistic, but structurally correct)
- You're building a **pipeline** and want an AI + procedural hybrid approach

## When NOT to Use

- You need **photorealistic** geometry with panel lines, rivets, and surface detail
- You need **proper UV unwrapping** (this uses simple equirectangular projection)
- You need a **watertight manifold** mesh (open surfaces, engine intakes, etc. aren't closed)
- You want **PBR textures** (this uses vertex colors, not albedo/normal/metallic maps)

---

## Architecture

```
┌─────────────────┐     ┌──────────────────┐     ┌─────────────────┐     ┌─────────────┐
│  PHASE 1        │     │  PHASE 2         │     │  PHASE 3        │     │  PHASE 4    │
│  IMAGE ANALYSIS │────▶│  PROCEDURAL MESH │────▶│  TEXTURE MAPPING│────▶│  GLB EXPORT │
│  GPT-4o Vision  │     │  NumPy + Trimesh │     │  UV Projection  │     │  pygltflib  │
└─────────────────┘     └──────────────────┘     └─────────────────┘     └─────────────┘
```

1. **Image Analysis** — GPT-4o analyzes a 4-view turnaround, extracting ship dimensions, wing sweep, engine count/position, cockpit type, and color palette as structured JSON.
2. **Procedural Mesh** — Builds fuselage (lofted ellipse rings), wings (swept airfoil cross-sections), engines (cone/cylinder primitives), and cockpit (icosphere bubble) from specs.
3. **Texture Mapping** — Simple equirectangular UV projection samples colors from the source image onto vertices.
4. **Export** — Validates and exports to GLB (binary glTF 2.0) + OBJ backup.

---

## Installation

```bash
cd 3d-mesh-design/round23
python3 -m venv .venv
. .venv/bin/activate
pip install trimesh numpy pygltflib scipy Pillow requests pyrender
export OPENAI_API_KEY="sk-..."
```

---

## Usage

```bash
# Default (hellcat.jpg → hellcat.glb)
python generate_mesh.py

# Custom image + output
python generate_mesh.py --image my-ship.jpg --output my-ship.glb

# Verbose mode (shows parsed JSON specs)
python generate_mesh.py --verbose
```

**Python API:**
```python
from generate_mesh import run_pipeline
result = run_pipeline(
    image_path="turnaround.jpg",
    output_path="ship.glb",
    verbose=True
)
```

---

## Best Practices

- **4-view turnarounds work best** — front, side, top, and bottom views give GPT-4o the most context
- **Clean backgrounds help** — dark ship on black (or vice versa) makes silhouette extraction easier
- **Use `--verbose`** to inspect the parsed JSON specs — tweak them if GPT-4o misinterprets anything
- **Fallback works** — if OpenAI is unavailable or rate-limited, the script uses hardcoded generic ship specs

---

## Limitations & Gotchas

| Issue | Cause | Workaround |
|-------|-------|------------|
| No panel lines / surface detail | Procedural geometry only builds major shapes | Post-process in Blender, or use mesh densification |
| Simple vertex colors | No proper texture baking pipeline | Use xAtlas + Substance Painter for real PBR |
| Non-watertight mesh | Open surfaces (cockpit, engine intakes) | Seal holes in Blender or use TripoSG for watertight output |
| Low polygon count (~1,200 verts) | Fast procedural generation | Increase `n_sections` and `n_pts_per_ring` in code |
| Camera angle in renders | Fixed pyrender camera | Adjust `cam_pose` in render script |

---

## Render Pipeline

For offscreen rendering (no browser needed):

```python
from render_mesh import render_mesh
from PIL import Image

mesh = trimesh.load('hellcat.glb', force='mesh')
color = render_mesh(mesh, 1440, 900)
Image.fromarray(color).save('render.png')
```

---

## Results

**Mesh Stats:**
- Vertices: 1,209
- Faces: 2,344
- Format: glTF 2.0 (binary)
- File size: ~48 KB
- Visual: Vertex colors (gray hull, white accents)

**Quality Assessment:**
-  Correct overall silhouette (delta wings, bubble canopy, engine pods)
-  Symmetric geometry
-  Valid GLB that loads in Three.js / Blender
-  No surface details (panel lines, intakes, rivets)
-  No color variation (monochrome vertex colors)
-  Wingtips lack green checkerboard pattern
-  Canopy is a smooth bubble, not faceted glass

---

## Comparison to Other Approaches

| Approach | Quality | Speed | GPU Needed | Cost |
|----------|---------|-------|------------|------|
| **This (AI + Procedural)** | Medium | ~5s | No | $0.03/API call |
| TRELLIS | High | ~60s | Yes (24GB) | Free |
| Hunyuan3D-2.1 | High | ~20s | Yes (16GB) | Free |
| TripoSR | Low-Medium | <1s | Yes (6GB) | Free |
| Meshy API | Medium | ~30s | No | $/month |

---

## Files

```
round23/
├── SKILL.md              # This file
├── generate_mesh.py      # Main pipeline script
├── render_mesh.py        # PyRender offscreen renderer
├── hellcat.glb           # Generated mesh (48 KB)
├── hellcat.obj           # Wavefront OBJ backup (118 KB)
├── hellcat_texture.png   # UV texture map (172 KB)
├── viewer.html           # Three.js interactive viewer
├── desktop.png           # Rendered screenshot (1440×900)
├── mobile.png            # Rendered screenshot (390×844)
└── .venv/                # Python virtual environment
```
