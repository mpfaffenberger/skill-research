---
name: sf3d
description: Fast textured 3D mesh generation from a single image using Stability AI's Stable Fast 3D (SF3D) open-weight model. Use when you need UV-unwrapped, textured meshes with consistent normals in under 10 seconds. Better topology than TripoSR at similar speed.
tags: [3d, mesh, image-to-3d, sf3d, stability-ai, fast, uv-unwrapped, open-weight]
---

# Stable Fast 3D (SF3D) Skill

SF3D is Stability AI's follow-up to TripoSR. It generates textured 3D meshes from a single image with explicit UV unwrapping, consistent normals, and clean quad-friendly topology. Designed for production pipelines that need T-poseable, game-ready assets.

## When to Use

Use SF3D when you need:
- **Single-image to textured mesh** with proper UV unwrapping
- **Fast generation** (~5-10 sec on RTX 4090)
- **Game-ready topology** that imports cleanly into Unity/Unreal/Godot
- **Consistent normals** (no inverted-face flips like TripoSR)
- **T-pose / neutral pose** output by default

Skip SF3D when you need:
- Text-to-3D (use Hunyuan3D-2 or TRELLIS for text)
- Highest possible fidelity (TRELLIS or Hunyuan3D-2 produce better quality)
- Multi-view fusion (InstantMesh specializes in this)
- Part segmentation (use PartPacker)

## Architecture

SF3D uses a multi-stage pipeline:

1. **Reconstruction backbone** — fine-tuned TripoSR-like encoder/decoder for coarse geometry
2. **Normal prediction network** — predicts consistent normals (avoids face flipping)
3. **UV unwrapping** — SLAT-based parameterization that produces atlas-friendly unwraps
4. **Texture baking** — albedo + metallic/roughness derived from multi-view input

Model is ~1.2B params. License is STABILITY AI COMMUNITY LICENSE (free for non-commercial, commercial available on request — check before shipping).

## Installation

```bash
# Clone the official repo
git clone https://github.com/Stability-AI/stable-fast-3d.git
cd stable-fast-3d

# Install dependencies
pip install -r requirements.txt

# Download weights (via HF)
python -c "
from huggingface_hub import snapshot_download
snapshot_download('stabilityai/stable-fast-3d', local_dir='./weights')
"
```

## Code Example: Image → Mesh

```python
# generate.py
import torch
from PIL import Image
from sf3d.system import SF3D
from sf3d.utils import remove_background

# Load model
model = SF3D.from_pretrained("stabilityai/stable-fast-3d")
model.cuda()

# Preprocess
image = Image.open("reference.png").convert("RGB")
image = remove_background(image)  # SF3D bundles rembg

# Run inference
with torch.no_grad():
    mesh = model(image, device="cuda", texture_resolution=1024)[0]

# Export (GLB has UVs + textures baked)
mesh.export("output.glb")
```

## Three.js Viewer (viewer.html)

```html
<!DOCTYPE html>
<html>
<head>
<style>body{margin:0;background:#0e0e10;overflow:hidden;font-family:monospace;color:#fff}
#info{position:fixed;top:10px;left:10px;background:rgba(0,0,0,.7);padding:8px;z-index:10}</style>
<script type="importmap">
{ "imports": {
  "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
  "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/"
}}
</script>
</head>
<body>
<div id="info">SF3D — fast textured mesh, UV-unwrapped</div>
<script type="module">
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';

const renderer = new THREE.WebGLRenderer({antialias:true});
renderer.setPixelRatio(devicePixelRatio);
renderer.setSize(innerWidth, innerHeight);
renderer.toneMapping = THREE.ACESFilmicToneMapping;
document.body.appendChild(renderer.domElement);

const scene = new THREE.Scene();
scene.environment = new THREE.PMREMGenerator(renderer).fromScene(new RoomEnvironment()).texture;
const camera = new THREE.PerspectiveCamera(45, innerWidth/innerHeight, 0.1, 100);
camera.position.set(0, 1, 3);
new OrbitControls(camera, renderer.domElement);
new GLTFLoader().load('output.glb', g => scene.add(g.scene));
scene.add(new THREE.AmbientLight(0xffffff, 0.5));
const d = new THREE.DirectionalLight(0xffffff, 1); d.position.set(2,4,3); scene.add(d);

(function animate(){ requestAnimationFrame(animate); renderer.render(scene,camera); })();
addEventListener('resize', () => {
  camera.aspect = innerWidth/innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(innerWidth, innerHeight);
});
</script>
</body>
</html>
```

## Best Practices

- **Always pre-process** with `remove_background()` — SF3D assumes clean RGBA
- **`texture_resolution=1024`** is the sweet spot (4K is overkill for most games)
- **Use `mc_resolution=256`** for production; `128` for prototyping
- **T-pose by default** — perfect for rigging downstream
- **Single-pass output** — no separate texture stage needed

## Strengths

- **UV-unwrapped output** ready for material editing
- **Consistent normals** (no flipped-face bugs)
- **Fast**: ~5-10 sec on RTX 4090
- **T-pose friendly**: neutral pose ideal for animation
- **Slightly better topology** than TripoSR

## Limitations

- **License**: Stability AI Community License — verify commercial use
- **Single-image only** (no text-to-3D)
- **Still lower fidelity** than TRELLIS or Hunyuan3D-2
- **Texture resolution caps at 4K** (no higher)
- **No animation/rigging** built-in (downstream pipeline needed)

## Common Gotchas

- **Without background removal**, mesh has noisy backside geometry. Always call `remove_background()`.
- **Asymmetric objects** can produce warped UV islands. Use higher `texture_resolution` to mitigate.
- **Highly specular materials** (chrome, glass) can wash out — fallback to TripoSR or Hunyuan3D-2 for metals.
- **VRAM OOM**: enable `model.set_low_vram_mode(True)` for <10GB GPUs.
