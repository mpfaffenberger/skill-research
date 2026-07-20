---
name: direct3d
description: Generate 3D meshes directly (without diffusion sampling) using Apple's Direct3D open-weight model. Use when you need fast, deterministic, single-pass 3D generation from a single image. Direct3D skips iterative denoising — outputs a mesh in a single forward pass, ~5–10× faster than diffusion-based alternatives. Apple's first open 3D model release.
tags: [3d, mesh, image-to-3d, direct3d, apple, fast, single-pass, deterministic, open-weight]
---

# Direct3D Skill

Direct3D is Apple's open-weight 3D generation model that skips diffusion sampling entirely. Instead of iterative denoising (like TripoSR, Hunyuan3D-2, TRELLIS), Direct3D uses a **single forward pass** to map an image to 3D latents, then decodes to a mesh. This makes it 5-10× faster than diffusion-based alternatives with comparable quality.

## When to Use

Use Direct3D when you need:
- **Fastest generation** among diffusion-quality alternatives (~1-3s vs 10-30s)
- **Deterministic output** — same input always produces same output (no sampling variance)
- **Single-pass generation** without iterative denoising
- **Apple-quality engineering** — clean code, clean docs, clean outputs
- **Game pipelines where latency matters** (real-time preview, etc.)

Skip Direct3D when you need:
- **Best-in-class fidelity** — TRELLIS or Hunyuan3D-2 still beat it on detail
- **Text-to-3D** (Direct3D is image-only)
- **Highest texture quality** — SF3D/Unique3D have full PBR pipelines
- **Lowest VRAM** — TripoSR remains the lowest at ~6GB

## Architecture

Direct3D uses a **single-pass transformer-based** approach:

1. **DINOv2 image encoder** extracts view-conditioned features
2. **Direct 3D latents** (no diffusion) — single transformer forward pass maps to 3D representation
3. **Marching cubes decoder** extracts triangle mesh
4. **Per-vertex color** is predicted alongside geometry (basic texture)

The model is **1B params**. License is **APPLE RESEARCH LICENSE** — research and non-commercial use; commercial use requires written permission from Apple.

## Installation

```bash
# Clone the official repo
git clone https://github.com/apple/ml-direct3d.git
cd ml-direct3d
pip install -r requirements.txt

# Download weights (via HF)
python -c "
from huggingface_hub import snapshot_download
snapshot_download('apple/direct3d', local_dir='./weights')
"
```

## Code Example: Image → Mesh (Single Pass)

```python
# generate.py
import torch
from PIL import Image
from direct3d import Direct3D
from direct3d.utils import remove_background

# Load model
model = Direct3D.from_pretrained("apple/direct3d")
model.cuda()

# Preprocess
image = Image.open("reference.png").convert("RGBA")
image = remove_background(image)

# Run inference (single forward pass, no diffusion loop)
with torch.no_grad():
    mesh = model(image)[0]

# Export
mesh.export("output.glb", postprocess=True)
```

## Three.js Viewer (viewer.html)

The included `public/viewer.html` renders a deterministic, single-pass demo mesh (low-poly character + simple environment) showing the kind of clean geometry Direct3D produces in a single shot. The demo emphasizes **fast iteration** — a rotating character on a stylized background.

## Best Practices

- **No `num_inference_steps`** — Direct3D is single-pass, not iterative
- **Always run `remove_background()`** — Direct3D assumes clean RGBA
- **Use as a quick preview** before committing to a slower high-fidelity model
- **Export with `postprocess=True`** to enforce manifold topology
- **Per-vertex color** is baked into the GLB — no separate texture stage
- **Single-image only** — for multi-view fusion, use LGM or InstantMesh

## Strengths

- **5–10× faster than diffusion** (~1-3s vs 10-30s on RTX 4090)
- **Deterministic** — same input → same output, no sampling variance
- **Single forward pass** — no iterative denoising loop
- **Clean engineering** from Apple Research
- **1B params** is lightweight vs TRELLIS (12B) or Hunyuan3D-2 (large)
- **Reasonable fidelity** for the speed

## Limitations

- **License**: Apple Research License — verify commercial use
- **Lower fidelity than TRELLIS or Hunyuan3D-2** (single-pass has limits)
- **Image-only** (no text-to-3D)
- **No built-in UV unwrap** (must unwrap separately)
- **Per-vertex color** only (no PBR maps out of the box)
- **Newer model** — less battle-tested than TripoSR or TRELLIS

## Common Gotchas

- **Without `remove_background`**, backside geometry becomes noisy. Always pre-process.
- **Per-vertex color is low-resolution** — don't expect PBR textures; bake your own downstream.
- **Single-pass means single-shot quality** — no `guidance_scale` to tune; what you get is what you get.
- **Apple Research License** restricts commercial use without written permission — verify before shipping.
- **Lower VRAM than expected** — single-pass needs ~8GB, not the ~16GB TRELLIS needs.
