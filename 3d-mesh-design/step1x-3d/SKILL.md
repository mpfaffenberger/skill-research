---
name: step1x-3d
description: Generate high-quality 3D meshes from text or images using Step1X-3D, an open-weight model from Stepfun AI. Use when you need a fully open (Apache 2.0) text-to-3D model with competitive quality, suitable for production game pipelines with proper licensing for commercial redistribution.
tags: [3d, mesh, text-to-3d, image-to-3d, step1x, stepfun, apache-2, open-weight, fully-open]
---

# Step1X-3D Skill

Step1X-3D is a fully-open Apache 2.0 model from Stepfun AI for text-to-3D and image-to-3D. It's designed to be a high-quality, fully-permissive alternative to commercial 3D generators.

## When to Use

Use Step1X-3D when you need:
- **Fully open licensing** (Apache 2.0 — commercial redistribution OK)
- **Text-to-3D** generation with good prompt adherence
- **High-quality geometry** comparable to Hunyuan3D-2 / TRELLIS
- **PBR textures** baked via the integrated texture stage
- **Game-ready output** with clean topology

Skip Step1X-3D when you need:
- Lowest VRAM usage (TripoSR is lighter)
- Structured/part-aware output (this is monolithic)
- The absolute highest quality (Hunyuan3D-2 may still edge it)

## Architecture

Step1X-3D uses a two-stage pipeline:

1. **Geometry generation**: Flow-matching transformer producing a mesh (no separate latent)
2. **Texture synthesis**: Diffusion-based PBR texture generation, applied per-face

~3B params total. Fully Apache 2.0 (including model + weights + training data).

## Installation

```bash
# Clone the official repo
git clone https://github.com/stepfun-ai/Step1X-3D.git
cd Step1X-3D
pip install -r requirements.txt

# Download weights (~8GB)
python -c "
from huggingface_hub import snapshot_download
snapshot_download('stepfun-ai/Step1X-3D', local_dir='./weights')
"
```

## Code Example: Text → Mesh

```python
# generate.py
import torch
from step1x3d import Step1X3DPipeline
from step1x3d.scheduler import FlowMatchEulerDiscreteScheduler

# Load pipeline
pipeline = Step1X3DPipeline.from_pretrained("stepfun-ai/Step1X-3D")
pipeline.cuda()

# Generate from text
prompt = "a stylized low-poly game tree with autumn foliage, fantasy style"
mesh = pipeline(
    prompt=prompt,
    num_inference_steps=50,        # higher step count = better quality
    guidance_scale=5.0,             # reasonable default
    texture_resolution=2048,        # high-res PBR
)

# Export
mesh.export("tree.glb", postprocess=True)
```

## Three.js Viewer (viewer.html)

```html
<!DOCTYPE html>
<html>
<head>
<style>
  body { margin: 0; background: #1a1a1a; overflow: hidden; font-family: monospace; color: #fff; }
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
<div id="info">Step1X-3D — fully-open text-to-3D</div>
<script type="module">
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';

const renderer = new THREE.WebGLRenderer({antialias:true});
renderer.setPixelRatio(devicePixelRatio);
renderer.setSize(innerWidth, innerHeight);
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.1;
document.body.appendChild(renderer.domElement);

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x1a1a1a);
scene.environment = new THREE.PMREMGenerator(renderer).fromScene(new RoomEnvironment()).texture;
const camera = new THREE.PerspectiveCamera(50, innerWidth/innerHeight, 0.1, 100);
camera.position.set(0, 1, 3);

new OrbitControls(camera, renderer.domElement);
const dir = new THREE.DirectionalLight(0xffffff, 1);
dir.position.set(3, 5, 4);
scene.add(dir);
scene.add(new THREE.AmbientLight(0xffffff, 0.3));

new GLTFLoader().load('tree.glb', g => scene.add(g.scene));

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

- **50 inference steps** is the sweet spot for quality
- **Use 2048² texture resolution** for production (1024 for mobile)
- **Always post-process** with `trimesh` to repair topology
- **Use the `low_poly` flag** for stylized/low-poly game assets (faster + cleaner geometry)
- **Pre-tokenize prompts** for batch processing (CI/automation)

## Strengths

- **Apache 2.0 license**: fully permissive, even for derivative models
- **Good quality**: competitive with TRELLIS, close to Hunyuan3D-2
- **Text-to-3D**: works from prompts alone, no image needed
- **Integrated texture stage**: no need for separate model
- **Stable outputs**: low rate of broken geometry

## Limitations

- **Larger than TripoSR**: ~3B vs ~1B params
- **Slower than TripoSR**: ~10-20 sec on H100
- **Monolithic output**: no semantic part decomposition
- **Limited fine detail**: sub-mm features are fuzzy

## Common Gotchas

- **VRAM OOM**: enable `pipeline.enable_model_cpu_offload()` if hitting OOM on consumer GPUs
- **Texture artifacts on metals**: raise `guidance_scale` to 7.5+ for reflective surfaces
- **Off-center meshes**: use `pipeline.center_output()` to normalize position
- **Y-up vs Z-up**: output is Y-up; rotate -90° on X for Unity, swap Y/Z for Unreal
