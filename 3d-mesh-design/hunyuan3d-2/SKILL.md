---
name: hunyuan3d-2
description: Generate production-quality 3D meshes from text or images using Tencent's Hunyuan3D-2 open-weight model. Use when you need high-fidelity game-ready 3D assets with PBR textures, multi-view consistency, and clean topology from a prompt or reference image. The model supports both text-to-3D and image-to-3D pipelines with separate "shape" and "texture" stages.
tags: [3d, mesh, text-to-3d, image-to-3d, hunyuan, tencent, game-asset, pbr, open-weight]
---

# Hunyuan3D-2 Skill

Tencent's Hunyuan3D-2 is a state-of-the-art open-weight 3D generation model. It produces game-ready meshes with PBR textures in seconds.

## When to Use

Use Hunyuan3D-2 when you need:
- **High-quality 3D assets** for games (characters, props, environments)
- **Image-to-3D conversion** from concept art, sketches, or photos
- **Text-to-3D generation** from natural language prompts
- **Production-ready geometry** with clean topology and PBR materials
- **Fast iteration** (~10-30 seconds per asset on a single A100/H100)

Skip this skill when you need:
- Photorealistic scenes with full ray-traced lighting (use a renderer on top)
- Animation rigs (Hunyuan3D-2 outputs static meshes — rig in Blender)
- Real-time generation on consumer GPUs under 16GB VRAM (use TripoSR instead)

## Architecture

Hunyuan3D-2 is a two-stage pipeline:

1. **Shape Generation** (`Hunyuan3D-2mini` / `Hunyuan3D-2`) — generates a 3D shape (geometry only) using a flow-matching diffusion transformer. Outputs a `.glb` or `.obj` mesh.
2. **Texture Generation** (`Hunyuan3D-Paint` / `Hunyuan3D-2Texture`) — generates PBR textures (albedo, normal, metallic, roughness) and applies them to the mesh. Outputs a textured `.glb`.

Both stages are open-weight (Apache 2.0 + Tencent Community License).

## Installation

```bash
# Recommended: use the official ComfyUI / Hugging Face diffusers integration
pip install huggingface_hub torch torchvision torchaudio
pip install diffusers transformers accelerate safetensors
pip install trimesh pyglet numpy pillow

# Or clone the official repo
git clone https://github.com/Tencent-Hunyuan/Hunyuan3D-2.git
cd Hunyuan3D-2
pip install -r requirements.txt

# Download weights (~10GB for shape, ~5GB for texture)
huggingface-cli download tencent/Hunyuan3D-2 --local-dir ./weights
huggingface-cli download tencent/Hunyuan3D-2mini --local-dir ./weights/mini
huggingface-cli download tencent/Hunyuan3D-Paint --local-dir ./weights/paint
```

## Code Example: Text → Mesh → Three.js

```python
# generate.py
import torch
from hy3dgen.shapegen import Hunyuan3DDiTFlowMatchingConfig, Hunyuan3DDiTFlowMatching
from hy3dgen.texgen import Hunyuan3DPaintConfig, Hunyuan3DPaint
from hy3dgen.rembg import RemoveBGForegroundConfig, RemoveBGForeground

# Load shape generator
shape_config = Hunyuan3DDiTFlowMatchingConfig.from_pretrained("tencent/Hunyuan3D-2")
shape_generator = Hunyuan3DDiTFlowMatching(shape_config)

# Load texture generator
tex_config = Hunyuan3DPaintConfig.from_pretrained("tencent/Hunyuan3D-Paint")
tex_generator = Hunyuan3DPaint(tex_config)

# Generate mesh from text
prompt = "a low-poly treasure chest with brass fittings, game-ready"
mesh = shape_generator(prompt=prompt)[0]

# Apply PBR textures
mesh = tex_generator(mesh)

# Export
mesh.export("chest.glb")
print("Saved chest.glb")
```

## Three.js Viewer (viewer.html)

```html
<!DOCTYPE html>
<html>
<head>
<style>
  body { margin: 0; background: #1a1a1a; overflow: hidden; }
  canvas { display: block; }
  #info { position: fixed; top: 10px; left: 10px; color: #fff; font-family: monospace; background: rgba(0,0,0,0.7); padding: 8px; }
</style>
<script type="importmap">
{ "imports": {
  "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
  "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/"
}}
</script>
</head>
<body>
<div id="info">Hunyuan3D-2 — drag to orbit, scroll to zoom</div>
<script type="module">
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x1a1a1a);
const camera = new THREE.PerspectiveCamera(50, innerWidth/innerHeight, 0.1, 100);
camera.position.set(0, 1, 3);
const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setPixelRatio(devicePixelRatio);
renderer.setSize(innerWidth, innerHeight);
document.body.appendChild(renderer.domElement);

scene.add(new THREE.AmbientLight(0xffffff, 0.4));
const dir = new THREE.DirectionalLight(0xffffff, 1);
dir.position.set(2, 4, 3);
scene.add(dir);

const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;

const loader = new GLTFLoader();
loader.load('chest.glb', (gltf) => {
  scene.add(gltf.scene);
  animate();
});

function animate() {
  requestAnimationFrame(animate);
  controls.update();
  renderer.render(scene, camera);
}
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

- **Always post-process** with `trimesh.smoothing` and `trimesh.repair` to fix non-manifold geometry.
- **Use the mini variant** for prototyping and ideation (3-5x faster).
- **Use the full model** for final game assets (better topology).
- **Texture at 2048² or 4096²** for production; 1024² is fine for mobile.
- **Export as GLB** (not OBJ) for PBR materials.
- **Generate on GPU**, then post-process on CPU (faster overall).

## Strengths

- Highest quality open-weight 3D generator as of mid-2025
- Handles complex multi-part objects (chests, weapons, characters)
- PBR textures are production-ready out of the box
- Apache 2.0 / Community license is permissive

## Limitations

- Static meshes only (no animation/rig)
- Requires ~24GB VRAM for full pipeline
- Texture can wash out on dark metals
- Sometimes hallucinates extra geometry on fine details

## Common Gotchas

- **OOM errors**: Use mini variant or quantize with `--fp8` flag
- **Wrong scale**: Output is in meters; multiply by 100 for cm-based engines (Unity/Unreal)
- **Y-up vs Z-up**: Hunyuan3D-2 uses Y-up; rotate -90° on X for Unity
