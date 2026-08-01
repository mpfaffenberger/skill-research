---
name: dreamgaussian
description: Generate 3D Gaussian splats (and meshes) using DreamGaussian, an open-weight fast text/image-to-3D model that uses Score Distillation Sampling (SDS) with Gaussian splatting. Use when you need the fastest text-to-3D, low VRAM, or quick iterations during prototyping before committing to a full pipeline.
tags: [3d, gaussian-splat, text-to-3d, image-to-3d, dreamgaussian, sds, fast, open-weight, game-asset]
---

# DreamGaussian Skill

DreamGaussian (Tang et al., arXiv:2309.16653, ICLR 2024) is a **fast text-to-3D and image-to-3D model** built on **3D Gaussian Splatting**. It uses Score Distillation Sampling (SDS) to optimize a Gaussian splat representation from a text prompt or input image in ~30-60 minutes (was originally 25 min, now down to ~10 min with optimizations).

## When to Use

Use DreamGaussian when you need:
- **Fast text-to-3D prototyping** (~10-30 min vs hours for TRELLIS/Hunyuan3D)
- **Gaussian splat output** directly (for splat-based rendering pipelines)
- **Lowest VRAM** for text-to-3D (Gaussian splats are compact)
- **Iterative experimentation** during creative direction
- **Mesh extraction via Marching Cubes** for downstream use

Skip DreamGaussian when you need:
- **Production-quality textures**: SDS produces blurry textures; use Michelangelo or Hunyuan3D-2.1
- **Sub-second inference**: still takes minutes — use TripoSR for fast
- **Single-image fastest**: Direct3D or TripoSR are sub-second
- **Watertight surface mesh**: TripoSG is purpose-built for this
- **Stable commercial game assets**: SDS has variance; use deterministic generation

## Architecture

DreamGaussian follows an **SDS-optimization pipeline**:

1. **Text/image encoder** (CLIP or image-conditioned encoder)
2. **Random Gaussian splat init**: 10k-100k Gaussians with position/rotation/scale/color
3. **SDS optimization**: each step, render splat from a novel view, compute SDS gradient against pretrained diffusion model (Stable Diffusion), backprop to splat parameters
4. **Mesh extraction** (optional): DMTet / Marching Cubes on density field
5. **Texture refinement** (optional): per-frame UV refinement for game-ready meshes

Unlike diffusion-based 3D models (TRELLIS, Hunyuan3D-2.1), DreamGaussian optimizes Gaussian splats directly via gradient descent on the rendered images.

## Installation

```bash
# Clone official repo
git clone https://github.com/ashawkey/dreamgaussian.git
cd dreamgaussian
pip install -r requirements.txt  # torch, diff-gaussian-rasterization, simple-knn

# Optional: install nvdiffrast for mesh refinement
pip install git+https://github.com/NVlabs/nvdiffrast.git

# Download pretrained diffusion model (for SDS)
huggingface-cli stabilityai/stable-diffusion-2-1-base
```

## Code Example: Text → Gaussian Splats

```python
# generate.py
import torch
from dreamgaussian import DreamGaussianPipeline
from PIL import Image

pipeline = DreamGaussianPipeline.from_pretrained("ashawkey/dreamgaussian")
pipeline.cuda()

# Generate from text prompt
splat_cloud, mesh = pipeline.generate(
    prompt="a wooden treasure chest with iron corners",
    num_inference_steps=2000,    # SDS iterations
    guidance_scale=50.0,         # SDS CFG
    texture_resolution=512,      # texture size after refinement
)

# Export Gaussian splat (PLY)
splat_cloud.save("chest.ply")

# OR export mesh (after DMTet)
mesh.export("chest.glb", postprocess=True)
```

## Three.js Viewer (viewer.html)

The viewer renders a procedural "cloud of Gaussian splats" — a stylized wooden treasure chest composed of many small semi-transparent spheres, demonstrating DreamGaussian's Gaussian-splat-first representation. Each "splat" is rendered as a soft sphere with subtle transparency, evoking the SDS-optimized density field before mesh extraction.

## Best Practices

- **`num_inference_steps=2000`** is default; raise to 5000 for higher quality
- **`guidance_scale=50.0`** for SDS — too low = blurry, too high = artifacts
- **`texture_resolution=512`** for fast prototyping; raise to 2048 for final
- **Always use background removal** for image input (white background)
- **Use `pipeline.enable_xformers()`** for memory-efficient attention
- **Save checkpoints**: SDS optimization is slow — checkpoint every 500 steps

## Strengths

- **Fast text-to-3D**: ~10-30 min vs hours for diffusion-based TRELLIS/Hunyuan3D
- **Low VRAM** for text-to-3D: ~6GB vs ~12GB for Hunyuan3D-2
- **Gaussian splat output**: directly compatible with splat rendering pipelines (3DGS)
- **Optional mesh extraction**: DMTet can lift to mesh after splat optimization
- **Iterative debugging**: splat optimization allows intermediate inspection
- **Creative direction**: SDS allows gradient-based control during generation

## Limitations

- **SDS variance**: different runs of the same prompt produce noticeably different results
- **Blurry textures**: SDS optimization tends to produce smoother, less crisp textures
- **Slower than diffusion**: still takes minutes (10-30 min for text-to-3D)
- **Long optimization time**: 2000+ iterations means coffee break per asset
- **NVIDIA Research License**: not all derivative models inherit this — check
- **No built-in UV unwrap**: must unwrap separately
- **Mesh quality lower than TRELLIS**: extracted mesh via DMTet has artifacts
- **Requires pretrained diffusion model**: Stable Diffusion must be downloaded separately

## Common Gotchas

- **VRAM**: Even with `enable_xformers()`, need ~6GB minimum. Lower batch size if OOM
- **SDS guidance**: too low (<25) produces blurry results, too high (>100) creates artifacts
- **Background removal**: always run rembg on image input first; noisy backgrounds ruin splat optimization
- **Long convergence**: 2000 steps is minimum; for hero assets, run 5000+
- **Checkpoint storage**: splat clouds can grow large (50-200MB PLY files)
- **License**: derivative models may have different terms — verify before commercial use
