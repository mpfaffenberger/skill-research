---
name: lgm
description: Direct multi-view to 3D Gaussian generation using the LGM (Large Geometry Model) open-weight model. Use when you need fast generation of 3D Gaussian splats from a small number of input views (2-4), with optional mesh extraction via post-processing.
tags: [3d, gaussian-splat, multi-view, lgm, large-geometry-model, open-weight]
---

# LGM (Large Geometry Model) Skill

LGM is a transformer-based model that predicts 3D Gaussian splat representations directly from multi-view images. Unlike image-to-3D models that go through mesh extraction, LGM predicts Gaussian parameters directly, making it fast and well-suited for novel view synthesis and game asset prototyping.

## When to Use

Use LGM when you need:
- **Multi-view input → 3D** (2-4 input views)
- **Fast generation** (~5 sec on RTX 4090)
- **Gaussian splat output** (real-time rendering)
- **Optional mesh extraction** (via post-process or external tools)
- **Lower VRAM** than diffusion-based approaches

Skip LGM when you need:
- Single-image input only (use TripoSR or SF3D)
- Text-to-3D (use Hunyuan3D-2 or TRELLIS for text)
- Production-ready UV-unwrapped meshes (use SF3D or TRELLIS)
- Highest possible texture quality (use Unique3D)

## Architecture

LGM uses a transformer-based architecture:

1. **Multi-view encoder** — projects 2D features into a unified 3D space
2. **Cross-attention transformer** — fuses multi-view features into coherent 3D representation
3. **Gaussian decoder** — predicts per-Gaussian position, scale, rotation, color, opacity

Model size is ~3B params. License is MIT (permissive commercial use).

## Installation

```bash
# Clone the official repo
git clone https://github.com/3DTopia/LGM.git
cd LGM

# Install dependencies
pip install -r requirements.txt
pip install gsplat  # custom CUDA kernels for Gaussian splatting

# Download weights
python -c "
from huggingface_hub import snapshot_download
snapshot_download('3DTopia/LGM', local_dir='./weights')
"
```

## Code Example: Multi-View → Gaussian Splat

```python
# generate.py
import torch
from PIL import Image
from inference import LGMPipeline

# Load pipeline
pipeline = LGMPipeline.from_pretrained("3DTopia/LGM")

# Load multi-view inputs
views = [Image.open(f"view_{i}.png").convert("RGB") for i in range(4)]

# Run inference
with torch.no_grad():
    gaussians = pipeline(
        views,
        num_inference_steps=12,        # fast generation
        guidance_scale=3.0,
    )

# Export to PLY or splat format
gaussians.save("output.ply")  # for splat rendering
# Or extract mesh via post-processing
```

## Three.js Viewer (viewer.html)

```html
<!DOCTYPE html>
<html>
<head>
<style>body{margin:0;background:#08080c;overflow:hidden;font-family:monospace;color:#fff}
#info{position:fixed;top:10px;left:10px;background:rgba(0,0,0,.7);padding:8px}</style>
<script type="importmap">
{ "imports": {
  "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
  "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/"
}}
</script>
</head>
<body>
<div id="info">LGM — multi-view to Gaussian splats</div>
<script type="module">
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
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

// Gaussian splat point cloud demo
for (let i = 0; i < 2000; i++) {
  const sphere = new THREE.Mesh(
    new THREE.SphereGeometry(0.02, 4, 4),
    new THREE.MeshStandardMaterial({
      color: new THREE.Color().setHSL(0.1, 0.7, 0.5 + Math.random() * 0.3),
    })
  );
  const theta = Math.random() * Math.PI * 2;
  const phi = Math.acos(2 * Math.random() - 1);
  const r = 0.8 + Math.random() * 0.4;
  sphere.position.set(
    r * Math.sin(phi) * Math.cos(theta),
    r * Math.sin(phi) * Math.sin(theta),
    r * Math.cos(phi)
  );
  scene.add(sphere);
}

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

- **Use 2-4 input views** for best results (more views = better fusion)
- **Camera poses** should be evenly distributed (use COLMAP if unknown)
- **`num_inference_steps=12`** is the sweet spot
- **`guidance_scale=3.0`** for typical scenes
- **Export to PLY** for splat rendering or extract mesh downstream

## Strengths

- **Fast generation**: ~5 sec on RTX 4090
- **Direct Gaussian output** (no post-processing needed for splats)
- **Multi-view fusion** reduces artifacts
- **MIT license**: permissive commercial use
- **Lower VRAM** than diffusion-based approaches (~10GB)

## Limitations

- **Multi-view input required** (not single-image)
- **Gaussian splats** require specialized rendering (not standard GLB/OBJ)
- **Mesh extraction** is post-hoc and may lose detail
- **Texture quality** lower than UV-unwrapped meshes (SF3D)
- **Camera poses required** for multi-view fusion

## Common Gotchas

- **Without COLMAP camera poses**, multi-view fusion fails. Use a calibrated capture setup.
- **Sparse views** (<2) won't work. Always provide 2+ views.
- **Gaussian splat viewers** are separate from standard Three.js — need specialized renderer.
- **For traditional mesh workflows**, post-process with Marching Cubes or similar.
