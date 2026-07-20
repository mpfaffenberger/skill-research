---
name: michelangelo
description: Generate high-quality 3D meshes from text or images using Michelangelo, an open-weight model that uses aligned triplane features for shape and PBR textures. Use when you need production-grade geometry quality with strong text-to-3D and image-to-3D capabilities, when full PBR maps (albedo/normal/metallic/roughness) are required, or when you want a non-Apple/non-Tencent alternative to TRELLIS.
tags: [3d, mesh, text-to-3d, image-to-3d, michelangelo, triplane, pbr, open-weight, game-asset]
---

# Michelangelo Skill

Michelangelo (Maikou/Zhao et al., arXiv:2306.17115, AAAI 2024) is a high-quality text-and-image-to-3D model using **aligned triplane features** as a unified latent representation. It produces meshes with full PBR textures (albedo, normal, metallic, roughness) and supports both text and image conditioning.

## When to Use

Use Michelangelo when you need:
- **High geometric fidelity** with PBR textures (albedo + normal + metallic + roughness)
- **Either text or image input** — natively supports both modes
- **Production-grade game assets** ready for Unity/Unreal/Godot
- **An open alternative** to closed-source Tripo3D / Meshy

Skip Michelangelo when you need:
- **Sub-second inference** (use TripoSR or Direct3D)
- **Smallest VRAM** (Michelangelo needs ~12GB full pipeline)
- **Single-image fastest** (SF3D/TripoSR beat it for image-only)
- **Watertight-only output** (TripoSG is purpose-built for watertight topology)

## Architecture

Michelangelo uses a **two-stage unified architecture** built on aligned triplanes:

1. **Image encoder** (CLIP/DINOv2-based) → 2D features
2. **Triplane VAE** lifts features to 3D via learned triplane representations
3. **Shape decoder** (transformer-based, ~600M params) → SDF/mesh
4. **Texture decoder** → PBR maps (albedo, normal, metallic, roughness)
5. **Marching cubes** extraction at inference time

The model is trained on a curated subset of Objaverse. License is **LGPL-3.0** — open but with copyleft terms that require derivative works to also be LGPL.

## Installation

```bash
# Clone the official repo
git clone https://github.com/keplerc/HiP-Strange-One-Three.git
cd HiP-Strange-One-Three
pip install -r requirements.txt

# Download weights (full pipeline is ~6GB)
python -c "
from huggingface_hub import snapshot_download
snapshot_download('Maikou/Michelangelo', local_dir='./weights')
"
```

## Code Example: Text → Mesh with PBR

```python
# generate.py
import torch
from michelangelo import MichelangeloPipeline
from PIL import Image

# Load pipeline
pipeline = MichelangeloPipeline.from_pretrained("Maikou/Michelangelo")
pipeline.cuda()

# Generate from text
mesh, pbr = pipeline.generate_text(
    prompt="a steampunk helmet with brass goggles",
    num_inference_steps=50,
    guidance_scale=4.0,
    texture_resolution=2048,   # PBR map output size
)

# Export mesh + PBR textures
mesh.export("helmet.glb", postprocess=True)
for k, v in pbr.items():
    v.save(f"helmet_{k}.png")  # albedo, normal, metallic, roughness
```

## Three.js Viewer (viewer.html)

The viewer renders a procedural steampunk helmet (rounded helmet shell + visor band + small goggles) with PBR shading to demonstrate Michelangelo's typical output — high-quality geometry with full PBR textures ready for game engines.

## Best Practices

- **`num_inference_steps=50`** — sweet spot for SDF→mesh quality
- **`guidance_scale=4.0`** for prompts, 7.5 for stricter adherence
- **`texture_resolution=2048`** is default; raise to 4096 for hero assets
- **Always run `remove_background`** when using image input
- **Use `pipeline.cuda()` + `enable_model_cpu_offload()`** if VRAM-constrained
- **Export mesh separately from PBR** — `pipeline.generate_text()` returns both

## Strengths

- **Full PBR pipeline**: albedo + normal + metallic + roughness out of the box
- **Text + image conditioning**: single model supports both
- **High geometric fidelity**: competitive with Hunyuan3D-2.1 and TRELLIS
- **Open license** (LGPL-3.0): usable in commercial work with attribution
- **No Apple Research restrictions**: unlike SF3D, Direct3D, CRM
- **No Tencent license**: unlike Hunyuan3D-2/2.1

## Limitations

- **LGPL-3.0 license**: copyleft, requires derivative works to also be LGPL
- **VRAM-hungry**: ~12GB for full PBR pipeline
- **Slower than SF3D/TripoSR**: ~30-60s per asset
- **No built-in UV unwrap**: must unwrap separately in Blender
- **Struggles with thin structures** (antennas, wires, chains)
- **Limited multi-view fusion**: single-view conditioning only

## Common Gotchas

- **VRAM**: Full pipeline OOMs on 8GB cards. Use `enable_model_cpu_offload()` or `enable_sequential_cpu_offload()`.
- **Background removal**: Always run rembg on image input first.
- **Texture resolution**: 4096+ may not fit in VRAM. Test 2048 first.
- **License**: LGPL-3.0 means if you distribute a derivative model, it must also be LGPL. Game assets using outputs are unaffected.
- **Y-up vs Z-up**: Output is Y-up. Rotate 90° on X for Unreal/Godot.
