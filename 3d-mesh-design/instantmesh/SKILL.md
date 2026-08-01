---
name: instantmesh
description: Generate high-quality 3D meshes from single images using Meta/Adobe's InstantMesh open-weight model. Use when you need production-quality textures and geometry from a single reference image, with optional multi-view support and clean PBR materials. Best balance of quality and speed for image-to-3D tasks.
tags: [3d, mesh, image-to-3d, instantmesh, meta, adobe, multi-view, pbr, open-weight]
---

# InstantMesh Skill

InstantMesh (Adobe + Meta research) is a state-of-the-art open-weight image-to-3D generator with multi-view diffusion support. It produces high-quality meshes with PBR textures from a single reference image.

## When to Use

Use InstantMesh when you need:
- **Higher quality** than TripoSR but faster than TRELLIS
- **Multi-view fusion** for complex objects (chars, props)
- **PBR textures** with albedo + normal + metallic + roughness
- **Clean topology** suitable for game pipelines
- **Single-image input** (not text)

Skip InstantMesh when you need:
- Text-to-3D (use Hunyuan3D-2 or TRELLIS for text-to-3D)
- Lowest VRAM usage (TripoSR is lighter)
- Real-time generation (this is batch-oriented, ~5-15 sec)

## Architecture

InstantMesh uses a 3-stage pipeline:

1. **Multi-view generation** (`zero123plus`): generates 6+ views from a single input image
2. **Reconstruction** (Large Reconstruction Model — `LRM`): fuses multi-view into 3D shape
3. **Texture synthesis** (`Syncdreamer`-style): bakes PBR textures onto the mesh

Model is ~2B params, MIT license.

## Installation

```bash
# Clone the official repo
git clone https://github.com/ashawkey/InstantMesh.git
cd InstantMesh

# Install dependencies
pip install -r requirements.txt
pip install kaolin wandb einops jaxtyping

# Download weights
mkdir -p weights
wget https://huggingface.co/ashawkey/InstantMesh/resolve/main/configs.yaml -O weights/configs.yaml
wget https://huggingface.co/ashawkey/InstantMesh/resolve/main/instantmesh_large.ckpt -O weights/instantmesh_large.ckpt
wget https://huggingface.co/ashawkey/InstantMesh/resolve/main/instantmesh_base.ckpt -O weights/instantmesh_base.ckpt
```

## Code Example: Image → Mesh

```python
# generate.py
import torch
from PIL import Image
from inference import InstantMeshPipeline

# Load pipeline
pipeline = InstantMeshPipeline.from_pretrained("ashawkey/InstantMesh")

# Generate from image
image = Image.open("reference.png").convert("RGB")
mesh = pipeline(
    image,
    num_inference_steps=20,        # 20 steps is default
    guidance_scale=5.0,             # higher = more prompt-adherent
    resolution=256,                # mesh voxel grid resolution
    texture_resolution=1024,       # texture map resolution
)

# Export
mesh.export("output.glb")
```

## Three.js Viewer (viewer.html)

```html
<!DOCTYPE html>
<html>
<head>
<style>
  body { margin: 0; background: #f0f4f8; overflow: hidden; font-family: monospace; }
  #info { position: fixed; top: 10px; left: 10px; color: #1a1a1a; background: rgba(255,255,255,.8); padding: 8px; }
</style>
<script type="importmap">
{ "imports": {
  "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
  "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/"
}}
</script>
</head>
<body>
<div id="info">InstantMesh — single-image to 3D</div>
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
scene.background = new THREE.Color(0xf0f4f8);
scene.environment = new THREE.PMREMGenerator(renderer).fromScene(new RoomEnvironment()).texture;

const camera = new THREE.PerspectiveCamera(45, innerWidth/innerHeight, 0.1, 100);
camera.position.set(0, 1, 3);
new OrbitControls(camera, renderer.domElement);

scene.add(new THREE.AmbientLight(0xffffff, 0.4));
const dir = new THREE.DirectionalLight(0xffffff, 1);
dir.position.set(2, 4, 3);
scene.add(dir);

new GLTFLoader().load('output.glb', g => scene.add(g.scene));

(function animate() {
  requestAnimationFrame(animate);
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

- **Use `instantmesh_large`** for production, `_base` for prototyping
- **20 inference steps** is the sweet spot (more = marginal gains, much slower)
- **Resolution 256** for the mesh voxel grid is good for most assets
- **Texture resolution 1024** balances quality vs file size (4K is overkill for most games)
- **Pre-process input**: remove background, center on subject, square aspect

## Strengths

- **High-quality geometry** — comparable to TRELLIS, slightly behind Hunyuan3D-2
- **Multi-view fusion** reduces artifacts on unseen sides
- **PBR textures** with proper material maps
- **MIT license**: permissive commercial use
- **Good for characters**: handles humanoids well due to multi-view fusion

## Limitations

- **Image-only** (no text-to-3D)
- **Slower than TripoSR**: ~5-15 sec vs <1 sec
- **Higher VRAM**: needs ~12-16GB for the full pipeline
- **Multi-view can hallucinate** on complex backgrounds (use rembg first)

## Common Gotchas

- **Always use `rembg` first** on the input image
- **Centered + square inputs** work best; pad to 1:1 before running
- **Multi-view fusion** can fail on very thin objects (needles, swords); raise `guidance_scale` to 7.5+ in that case
- **VRAM OOM**: enable `model.set_low_vram_mode()` and chunk the multi-view generation
