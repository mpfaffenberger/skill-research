---
name: crm
description: Cascaded Refinement Model (CRM) from Apple Research for high-quality single-image-to-3D mesh generation. Use when you need strong geometric detail and consistency on single-image inputs, especially for objects with clean topology requirements.
tags: [3d, mesh, image-to-3d, crm, apple, cascaded-refinement, high-fidelity, open-weight]
---

# CRM (Cascaded Refinement Model) Skill

CRM is Apple Research's cascaded refinement approach to single-image 3D reconstruction. It uses a multi-stage refinement pipeline that progressively upsamples geometry and refines textures, producing high-fidelity meshes from a single reference image.

## When to Use

Use CRM when you need:
- **High geometric detail** from a single image
- **Cascaded refinement** for progressive detail
- **Clean topology** suitable for game pipelines
- **PBR textures** with albedo + normal + roughness
- **Fast inference** (~10 sec on RTX 4090)

Skip CRM when you need:
- Text-to-3D (use Hunyuan3D-2 or TRELLIS for text)
- Multi-view input (use LGM for multi-view)
- Highest texture resolution (Unique3D goes higher)
- UV-unwrapped output (use SF3D)

## Architecture

CRM uses a cascaded refinement pipeline:

1. **Coarse reconstruction** — initial mesh from input image (low-poly)
2. **Geometric refinement** — progressive upsampling with shape priors
3. **Texture synthesis** — PBR texture baking at multiple resolutions
4. **Final polish** — normal + displacement refinement

Model size is ~2.5B params. License is Apple Research (research use, check commercial licensing).

## Installation

```bash
# Clone the official repo
git clone https://github.com/THU-LY/CRM.git
cd CRM

# Install dependencies
pip install -r requirements.txt

# Download weights
python -c "
from huggingface_hub import snapshot_download
snapshot_download('THU-LY/CRM', local_dir='./weights')
"
```

## Code Example: Image → Mesh

```python
# generate.py
import torch
from PIL import Image
from inference import CRMPipeline

# Load pipeline
pipeline = CRMPipeline.from_pretrained("THU-LY/CRM")

# Preprocess
image = Image.open("reference.png").convert("RGB")

# Run inference (cascaded refinement)
with torch.no_grad():
    mesh = pipeline(
        image,
        num_inference_steps=20,       # 20 steps for refinement
        guidance_scale=5.0,
        resolution=256,               # base voxel resolution
        texture_resolution=1024,
    )

# Export
mesh.export("output.glb")
```

## Three.js Viewer (viewer.html)

```html
<!DOCTYPE html>
<html>
<head>
<style>body{margin:0;background:#08080a;overflow:hidden;font-family:monospace;color:#fff}
#info{position:fixed;top:10px;left:10px;background:rgba(0,0,0,.7);padding:8px}</style>
<script type="importmap">
{ "imports": {
  "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
  "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/"
}}
</script>
</head>
<body>
<div id="info">CRM — cascaded refinement</div>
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

scene.add(new THREE.AmbientLight(0xffffff, 0.4));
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

- **Use `resolution=256`** for production; `128` for prototyping
- **`texture_resolution=1024`** is the sweet spot
- **`num_inference_steps=20`** for refinement quality
- **Always pre-process** with rembg before running
- **Square aspect ratio** inputs work best

## Strengths

- **High geometric detail** from cascaded refinement
- **Fast inference**: ~10 sec on RTX 4090
- **Clean topology** suitable for game pipelines
- **PBR textures** with proper material maps
- **Lower VRAM** than some alternatives (~10GB)

## Limitations

- **Image-only** (no text-to-3D)
- **License**: Apple Research (check commercial use)
- **Lower texture resolution** than Unique3D (1024 vs 2048)
- **No UV unwrap** by default (needs post-processing)
- **Slower than TripoSR** (10 sec vs 1 sec)

## Common Gotchas

- **Without background removal**, mesh has noisy backside geometry
- **Complex backgrounds** can confuse the cascaded stages — use rembg first
- **Asymmetric objects** can produce warped results
- **VRAM OOM**: enable chunked processing if OOM at high resolution
