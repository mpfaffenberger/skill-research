---
name: triposr
description: Fast single-image-to-3D mesh generation using Stability AI's TripoSR open-weight model. Use when you need to quickly convert a single reference image into a 3D mesh in under 1 second on a consumer GPU. Optimized for speed and low VRAM (under 8GB) at the cost of some texture quality and detail fidelity.
tags: [3d, mesh, image-to-3d, triposr, stability-ai, fast, low-vram, consumer-gpu, open-weight]
---

# TripoSR Skill

Stability AI's TripoSR is a lightweight transformer-based model for single-image 3D reconstruction. Optimized for speed and low VRAM, it's the go-to choice for consumer GPUs.

## When to Use

Use TripoSR when you need:
- **Fast turnaround** (~0.5-1 second per asset on RTX 4090)
- **Consumer-grade hardware** (works on 6GB+ VRAM)
- **Single-image-to-3D** from a reference photo or concept art
- **Texture + mesh** output with no separate texture stage
- **Quick iteration** for prototyping and ideation

Skip TripoSR when you need:
- Text-to-3D (TripoSR requires an input image — use Hunyuan3D-2 or TRELLIS for text)
- Highest possible quality (Hunyuan3D-2 or TRELLIS produce better meshes)
- Structured/part-aware output (TripoSR is monolithic)

## Architecture

TripoSR uses a single-stage encoder-decoder:
- **Encoder**: LRM-style transformer encoder (224x224 input → 3D tokens)
- **Decoder**: Flexicubes (Marching Cubes-based) for explicit mesh extraction
- **Texture**: baked from input image via UV unwrapping

Model size is ~1B params (vs ~12B for TRELLIS). License is MIT.

## Installation

```bash
# Clone the official repo
git clone https://github.com/VAST-AI-Research/TripoSR.git
cd TripoSR

# Install dependencies
pip install -r requirements.txt

# Download weights
python -c "
from huggingface_hub import snapshot_download
snapshot_download('stabilityai/TripoSR', local_dir='./weights')
"
```

## Code Example: Image → Mesh

```python
# generate.py
import torch
from PIL import Image
from tsr.utils import remove_background, save_video
from tsr.system import TSR

# Load model
model = TSR.from_pretrained("stabilityai/TripoSR", config_name="config.yaml", weight_name="model.ckpt")
model.cuda()

# Load and preprocess image
image = Image.open("input.png").convert("RGB")
image = remove_background(image)  # Built-in rembg

# Run inference (fast!)
with torch.no_grad():
    mesh = model(image, device="cuda")[0]

# Export
mesh.export("output.glb")
```

## Three.js Viewer (viewer.html)

```html
<!DOCTYPE html>
<html>
<head>
<style>
  body { margin: 0; background: #111; overflow: hidden; font-family: monospace; color: #fff; }
  #info { position: fixed; top: 10px; left: 10px; background: rgba(0,0,0,.7); padding: 8px; }
</style>
<script type="importmap">
{ "imports": {
  "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
  "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/"
}}
</script>
</head>
<body>
<div id="info">TripoSR — single-image to 3D in &lt;1s</div>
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
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;

scene.add(new THREE.AmbientLight(0xffffff, 0.5));
const key = new THREE.DirectionalLight(0xffffff, 1);
key.position.set(3, 5, 4);
scene.add(key);

new GLTFLoader().load('output.glb', g => {
  scene.add(g.scene);
});

(function animate() {
  requestAnimationFrame(animate);
  controls.update();
  renderer.render(scene, camera);
})();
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

- **Always pre-process** with `remove_background()` for best results
- **Use the fast variant** (`mc_resolution=128`) for prototyping, full (`256`) for production
- **No need to denoise** — TripoSR produces clean geometry by default
- **Center on the object** before running; TripoSR expects ~85% subject coverage
- **Square aspect ratio** inputs work best; pad/resize to 224x224 minimum
- **Single-light setups** confuse the model — diffuse lighting is best

## Strengths

- **Blazing fast**: ~0.5s on RTX 4090
- **Low VRAM**: works on 6GB consumer GPUs
- **MIT license**: fully permissive
- **No separate texture stage** — textures baked directly
- **Easy to integrate** in CI/automation pipelines

## Limitations

- **No text-to-3D** — needs an input image
- **Lower detail** than Hunyuan3D-2 or TRELLIS
- **Texture can wash out** on metal/glass surfaces
- **Single-view only** — multi-view requires running the model per view and fusing
- **Topology** is mesh-y (no semantic parts)

## Common Gotchas

- **Without background removal**, results are noisy. Always call `remove_background()`.
- **Small objects** (< 100px in input) generate poorly. Resize to ~512px subject first.
- **Symmetric objects** can hallucinate extra geometry on the unseen side. Use multiple views if critical.
- **VRAM < 8GB**: use `model.set_low_vram_mode(True)` flag to enable chunked processing.
