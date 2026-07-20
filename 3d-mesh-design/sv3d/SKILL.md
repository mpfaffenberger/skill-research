---
name: sv3d
description: Generate novel views and 3D-consistent multi-view imagery from a single image using Stability AI's SV3D open-weight model. Use when you need camera-pose-conditioned novel view synthesis (NVS) for texture baking, rotatable previews, or feeding a downstream reconstruction model. SV3D itself outputs images, not meshes — pair with SF3D/TripoSG for mesh extraction.
tags: [3d, novel-view-synthesis, sv3d, stability-ai, multi-view, image-to-3d, open-weight]
---

# Stable Video 3D (SV3D) Skill

SV3D is Stability AI's camera-pose-conditioned novel view synthesis (NVS) model. Given a single image and a target camera pose, SV3D predicts what the scene looks like from that pose. It does **not** directly produce meshes — instead, it produces a coherent set of views around an object that you feed into a downstream reconstruction model (like SF3D, TripoSG, or InstantMesh).

## When to Use

Use SV3D when you need:
- **Multi-view consistent novel views** from a single image (e.g., 16 cameras around an object)
- **Rotatable previews** before committing to a full reconstruction
- **Input for downstream reconstruction** — feed SV3D's views into SF3D/TripoSG/InstantMesh
- **Camera-pose-conditioned generation** — you specify the target view, not just "any angle"
- **Quality NVS for texture baking** (vs diffusion-only rendering like Zero123)

Skip SV3D when you need:
- **A direct mesh** — SV3D outputs images; you need a separate reconstruction pass
- **Sub-second inference** (use TripoSR instead for direct mesh)
- **Text-to-3D** (SV3D is image-conditioned)
- **Highest NVS quality** — feed SV3D into a reconstruction model like SF3D for best results

## Architecture

SV3D extends Stable Video Diffusion with **camera pose conditioning**:

1. **Input**: single RGB image + target camera pose (azimuth, elevation, distance)
2. **U-Net denoiser** with cross-attention to camera-pose embeddings
3. **Output**: 576×576 novel view at the requested camera pose
4. **Multi-view mode**: generate 16 views in a fan around the object for full 360° coverage

The model is ~1.5B params. License is **STABILITY AI COMMUNITY LICENSE** (free non-commercial, commercial on request).

## Installation

```bash
# Clone the official repo
git clone https://github.com/Stability-AI/stable-video-3d.git
cd stable-video-3d
pip install -r requirements.txt

# Download weights (via HF)
python -c "
from huggingface_hub import snapshot_download
snapshot_download('stabilityai/sv3d', local_dir='./weights')
"
```

## Code Example: Single-View → Multi-View → Reconstruction

```python
# generate.py
import torch
from PIL import Image
from sv3d import SV3D
from sv3d.utils import remove_background

# Load model
model = SV3D.from_pretrained("stabilityai/sv3d")
model.cuda()

# Preprocess
image = Image.open("reference.png").convert("RGB")
image = remove_background(image)

# Generate 16 views in a fan
azimuths = [i * (360 / 16) for i in range(16)]  # 0, 22.5, 45, ...
elevations = [15] * 16  # mild elevation
views = model.generate_multiview(
    image,
    azimuths=azimuths,
    elevations=elevations,
    num_inference_steps=30,
)
# views is a list of PIL images

# Save for downstream reconstruction
for i, view in enumerate(views):
    view.save(f"view_{i:02d}.png")
```

## Three.js Viewer (viewer.html)

The included `public/viewer.html` renders a multi-view camera rig orbiting a low-poly demo object to demonstrate SV3D's primary use case: feeding views into a downstream reconstruction pipeline. The demo shows **16 cameras around an object** with each "view" tinted differently to visualize the multi-view fan SV3D generates.

## Best Practices

- **`num_inference_steps=30`** is the sweet spot; more is dim returns
- **Always remove background** before running SV3D — it expects clean alpha cutouts
- **Generate 16 views minimum** for full 360° coverage (fewer = visible gaps in reconstruction)
- **Use `azimuth_degrees` carefully** — wraparound math: 0°=front, 90°=right, 180°=back
- **Pair with SF3D or TripoSG downstream** to convert the views into a real mesh
- **Use stable camera poses** — avoid extreme top-down or bottom-up views

## Strengths

- **Camera-pose conditioned**: you specify the target view, not just "around"
- **Multi-view consistent**: SV3D's views agree with each other (vs running Zero123 N times)
- **High resolution outputs**: 576×576 native, can upsample to 1024+
- **Stable over azimuth ranges**: 16 views in a fan stay consistent
- **Useful as preprocessing** for SF3D/TripoSG/InstantMesh (which can use multi-view)

## Limitations

- **Outputs images, not meshes** — always needs a downstream reconstruction step
- **License**: Stability AI Community License — verify commercial use
- **Single-image only** (no text-to-3D)
- **Single-object focused** (struggles with multi-object scenes)
- **Background must be removed** first (else noisy edges)
- **No built-in reconstruction** — needs pairing with another model

## Common Gotchas

- **Without background removal**, generated views have noisy alpha edges. Always call `remove_background()`.
- **Camera poses outside [-90°, +90°]** in elevation cause the model to hallucinate (top-down / bottom-up).
- **Sparse view counts** (<8 views) leave visible gaps in the final reconstruction.
- **Pair with TripoSG or SF3D** for best results — SV3D alone won't give you a mesh.
- **VRAM OOM** at 16-view fan on 8GB cards. Reduce to 8 views or use CPU offload.
