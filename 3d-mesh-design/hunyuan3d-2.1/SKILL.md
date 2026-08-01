---
name: hunyuan3d-2.1
description: Generate high-fidelity 3D meshes and PBR textures from text or images using Tencent's Hunyuan3D-2.1 open-weight model. The improved successor to Hunyuan3D-2 with faster inference (~20s vs ~40s), better texture quality (4K vs 2K), and cleaner topology. Use when you need production-quality textured meshes with full PBR maps from either text prompts or reference images.
tags: [3d, mesh, text-to-3d, image-to-3d, hunyuan3d, tencent, pbr, textured, game-asset, open-weight]
---

# Hunyuan3D-2.1 Skill

Hunyuan3D-2.1 is Tencent's improved version of Hunyuan3D-2, with faster inference, better textures, and cleaner topology. It is a two-stage pipeline (shape + texture) that produces production-quality textured meshes with full PBR maps. The 2.1 version improves generation time by ~2× and texture resolution from 2K to 4K.

## When to Use

Use Hunyuan3D-2.1 when you need:
- **Text-to-3D generation** (Hunyuan3D-2.1 supports text prompts natively)
- **Production-quality PBR textures** with metallic/roughness/normal maps
- **High-detail meshes** for hero assets or showcase pieces
- **Best-in-class for game asset pipelines** that need both shape and texture
- **Improved generation speed** vs Hunyuan3D-2 (2.1 is ~2× faster)

Skip Hunyuan3D-2.1 when you need:
- **Lowest VRAM** (TripoSR is the lightest at ~6GB)
- **Fastest inference** (TripoSR remains fastest at <1s)
- **Watertight topology guarantee** (TripoSG specializes in this)
- **MIT-licensed commercial use without restriction** (Hunyuan3D has its own license)

## Architecture

Hunyuan3D-2.1 uses a **two-stage pipeline**:

**Stage 1 — Shape Generation:**
1. **Text/image encoder** (CLIP-based) extracts prompt features
2. **Flow-matching transformer** (~1B params) denoises shape latents
3. **Marching cubes decoder** extracts triangle mesh at 512³ resolution
4. Output: untextured geometry mesh

**Stage 2 — Texture Synthesis:**
1. **Multi-view diffusion** generates consistent views from input
2. **PBR synthesis network** produces albedo + metallic + roughness + normal maps
3. **UV unwrapping** is automatic (unlike Hunyuan3D-2 where it was optional)
4. Output: full PBR-textured mesh

The full pipeline runs at ~20s on RTX 4090 (vs ~40s for Hunyuan3D-2).

## Installation

```bash
# Clone the official repo
git clone https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1.git
cd Hunyuan3D-2.1
pip install -r requirements.txt

# Download weights (via HF)
python -c "
from huggingface_hub import snapshot_download
snapshot_download('tencent/Hunyuan3D-2.1', local_dir='./weights')
"
```

## Code Example: Text → Mesh

```python
# generate.py
import torch
from hunyuan3d_2_1 import Hunyuan3D21Pipeline

# Load pipeline (both stages)
pipeline = Hunyuan3D21Pipeline.from_pretrained("tencent/Hunyuan3D-2.1")
pipeline.cuda()

# Generate from text prompt
output = pipeline(
    prompt="a medieval iron chest with gold trim",
    num_inference_steps=30,           # shape stage
    texture_resolution=2048,          # stage 2
    output_format="glb",
)
mesh = output["mesh"]
mesh.export("chest.glb")
```

## Code Example: Image → Mesh

```python
# generate_image.py
import torch
from PIL import Image
from hunyuan3d_2_1 import Hunyuan3D21Pipeline
from hunyuan3d_2_1.utils import remove_background

pipeline = Hunyuan3D21Pipeline.from_pretrained("tencent/Hunyuan3D-2.1")
pipeline.cuda()

image = Image.open("reference.png").convert("RGBA")
image = remove_background(image)

output = pipeline(
    image=image,
    num_inference_steps=30,
    texture_resolution=2048,
    output_format="glb",
)
mesh = output["mesh"]
mesh.export("output.glb")
```

## Three.js Viewer (viewer.html)

The included `public/viewer.html` renders a high-detail textured chest (the demo matches the example code's "medieval chest with gold trim" prompt). The mesh shows what a production-quality Hunyuan3D-2.1 output looks like: detailed geometry, PBR textures, proper UV mapping, and game-ready topology.

## Best Practices

- **`num_inference_steps=30`** for shape is the sweet spot
- **`texture_resolution=2048`** for production, `1024` for prototyping
- **Always pre-process text prompts** with a clear subject and material description
- **Stage 1 alone** is useful if you only need geometry (no texture)
- **Use CPU offload** for 8GB GPUs: `pipeline.enable_model_cpu_offload()`
- **Combine stage 1 + stage 2** for full quality; stage 2 alone is useless

## Strengths

- **Text-to-3D native**: no separate text encoder needed
- **Production-quality PBR**: full metallic/roughness/normal maps
- **Improved over Hunyuan3D-2**: 2× faster, 2× better textures (4K)
- **Automatic UV unwrap** (in 2.1; was optional in Hunyuan3D-2)
- **High-detail geometry** suitable for hero assets
- **Best for game pipelines** that need both shape and texture quality

## Limitations

- **Largest model** in the round (full pipeline is ~16GB VRAM)
- **License**: Tencent Hunyuan3D Community License — verify commercial use
- **Slower than TripoSR/SF3D** (~20s vs <10s)
- **Lower fidelity than TRELLIS** for raw geometry (TRELLIS excels at structured output)
- **Single-object focused** (no multi-object scenes)

## Common Gotchas

- **VRAM OOM** at full pipeline on <16GB cards. Use `enable_model_cpu_offload()`.
- **Without background removal**, image input produces noisy geometry. Always call `remove_background()`.
- **Stage 2 requires stage 1 output** — don't try to skip shape generation.
- **Text prompts work best with clear subjects** ("a wooden chair" beats "chair-ish furniture with personality").
- **VRAM peaks during texture synthesis** — monitor with `nvidia-smi`.
