---
name: unique3d
description: High-fidelity single-image-to-3D mesh generation using the Unique3D open-weight model. Use when you need detailed geometry and texture quality approaching closed-source systems (Tripo3D) but with permissive licensing. Best-in-class detail for image-to-3D tasks.
tags: [3d, mesh, image-to-3d, unique3d, high-fidelity, detail, open-weight]
---

# Unique3D Skill

Unique3D is a single-image 3D reconstruction model focused on high-fidelity geometry and texture quality. It uses a multi-view diffusion + reconstruction pipeline that produces detailed meshes from single reference images, with particular strength on complex objects (characters, vehicles, props).

## When to Use

Use Unique3D when you need:
- **Highest detail** for image-to-3D on a single reference
- **Fine geometry** (buttons, straps, surface details) preserved
- **High-resolution textures** with albedo + normal + roughness
- **Production-quality** assets for hero/key game pieces
- **Permissive licensing** (MIT-style) for commercial use

Skip Unique3D when you need:
- Text-to-3D (use Hunyuan3D-2 or TRELLIS for text)
- Speed above all else (TripoSR or SF3D are faster)
- Low VRAM (TripoSR or SF3D fit on consumer GPUs)
- Structured/part-aware output (PartPacker or TRELLIS)

## Architecture

Unique3D uses a multi-stage pipeline:

1. **Multi-view generation** — Zero123Plus-based diffusion produces consistent 6-view set
2. **Geometry reconstruction** — custom transformer fuses multi-view into dense 3D mesh
3. **Texture baking** — PBR textures derived from multi-view input

The model emphasizes fine geometry preservation through a multi-resolution supervision loss.

Model is ~2B params. License is MIT (permissive commercial use).

## Installation

```bash
# Clone the official repo
git clone https://github.com/Aipico/Unique3D.git
cd Unique3D

# Install dependencies
pip install -r requirements.txt

# Download weights
python -c "
from huggingface_hub import snapshot_download
snapshot_download('Aipico/Unique3D', local_dir='./weights')
"
```

## Code Example: Image → Mesh

```python
# generate.py
import torch
from PIL import Image
from inference import Unique3DPipeline

# Load pipeline
pipeline = Unique3DPipeline.from_pretrained("Aipico/Unique3D")

# Preprocess
image = Image.open("reference.png").convert("RGBA")

# Run inference (slower than TripoSR but better detail)
with torch.no_grad():
    mesh = pipeline(
        image,
        num_inference_steps=30,       # 30 steps for detail
        guidance_scale=5.5,
        resolution=384,               # high voxel res for detail
        texture_resolution=2048,      # high-res textures
    )

# Export
mesh.export("output.glb")
```

## Three.js Viewer (viewer.html)

```html
<!DOCTYPE html>
<html>
<head>
<style>body{margin:0;background:#0a0f0a;overflow:hidden;font-family:monospace;color:#fff}
#info{position:fixed;top:10px;left:10px;background:rgba(0,0,0,.7);padding:8px}</style>
<script type="importmap">
{ "imports": {
  "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
  "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/"
}}
</script>
</head>
<body>
<div id="info">Unique3D — high-fidelity single-image 3D</div>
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

- **Use `resolution=384`** for hero/key assets; `256` for background props
- **`texture_resolution=2048`** for high-fidelity textures
- **`num_inference_steps=30`** is the sweet spot for detail
- **Always pre-process** with rembg before running
- **Square aspect ratio** inputs work best

## Strengths

- **Best-in-class detail** for image-to-3D (rivals closed-source systems)
- **Multi-view fusion** reduces backside artifacts
- **Fine surface details** preserved (buttons, straps, edges)
- **PBR textures** with proper material maps
- **MIT license** for commercial use

## Limitations

- **Slower**: ~15-30 sec vs TripoSR's ~1 sec
- **Higher VRAM**: needs ~12-16GB
- **Image-only** (no text-to-3D)
- **Complex background** can confuse multi-view stage
- **Small details** (jewelry, chains) can still be lost

## Common Gotchas

- **Always remove background first** with rembg
- **Centered + square inputs** give best results
- **Multi-view fusion can hallucinate** on thin objects (needles, swords)
- **VRAM OOM**: enable chunked processing if OOM at high resolution
