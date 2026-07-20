---
name: trellis
description: Generate structured 3D assets from text or images using Microsoft's TRELLIS open-weight model. Use when you need production-quality 3D meshes with explicit per-part structure, PBR textures, and clean topology that can be cleanly separated into semantic parts (body, head, limbs, accessories). Outputs both meshes and NeRF representations from a single forward pass.
tags: [3d, mesh, text-to-3d, image-to-3d, trellis, microsoft, structured, nerf, game-asset, pbr, open-weight]
---

# TRELLIS Skill

Microsoft's TRELLIS is a unified 3D foundation model that produces both explicit meshes and implicit NeRF representations. It excels at structured, part-aware generation ideal for game pipelines.

## When to Use

Use TRELLIS when you need:
- **Structured 3D assets** with clean semantic parts (e.g., separate body / limbs / accessories)
- **Image-to-3D conversion** from a single reference photo or concept art
- **Text-to-3D generation** with multi-view consistency
- **PBR textures** with metallic and roughness maps out of the box
- **Both mesh + radiance field** outputs (use NeRF for novel-view synthesis)

Skip TRELLIS when you need:
- Real-time generation on consumer GPUs (use TripoSR)
- Extremely high-poly meshes (Hunyuan3D-2 has higher poly detail)
- Animation rigs (output is static)

## Architecture

TRELLIS uses a unified structured latent representation (`SLAT`) that decodes to both:
1. **Mesh** — explicit geometry via `Flexicubes` decoder
2. **Radiance field** — NeRF-style density + color

The model is a 12B-parameter transformer trained on 3D assets from Objaverse-XL and other sources. License is MIT (permissive).

## Installation

```bash
# Clone the official repo
git clone https://github.com/microsoft/TRELLIS.git
cd TRELLIS
pip install -r requirements.txt
pip install kaolin  # custom CUDA kernels for Flexicubes

# Download weights (~12GB)
python -c "from huggingface_hub import snapshot_download; snapshot_download('JeffreyXiang/TRELLIS-image-large', local_dir='./weights/image-large')"
python -c "from huggingface_hub import snapshot_download; snapshot_download('JeffreyXiang/TRELLIS-text-base', local_dir='./weights/text-base')"
```

## Code Example: Image → Mesh

```python
# generate.py
import torch
from trellis.pipelines import TrellisImageTo3DPipeline
from trellis.utils import render_utils, postprocessing_utils

# Load pipeline
pipeline = TrellisImageTo3DPipeline.from_pretrained("JeffreyXiang/TRELLIS-image-large")
pipeline.cuda()

# Load image
from PIL import Image
image = Image.open("reference.png").convert("RGBA")

# Generate
output = pipeline.run(
    image,
    num_inference_steps=12,           # 12 steps is the sweet spot
    guidance_scale=4.0,                # higher = more prompt adherence
    formats=["mesh", "radiance_field"]
)

# Extract mesh
mesh = output["mesh"][0]
mesh.export("character.glb", postprocess=True)

# Or render a preview
video = render_utils.render_video(output["radiance_field"][0])["normal"]
video.save("preview.mp4")
```

## Three.js Viewer (viewer.html)

```html
<!DOCTYPE html>
<html>
<head>
<style>body{margin:0;background:#0f0f12;overflow:hidden;font-family:monospace;color:#fff}
#info{position:fixed;top:10px;left:10px;background:rgba(0,0,0,.6);padding:8px;z-index:10}</style>
<script type="importmap">
{ "imports": {
  "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
  "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/"
}}
</script>
</head>
<body>
<div id="info">TRELLIS — structured 3D output</div>
<script type="module">
import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';

const renderer = new THREE.WebGLRenderer({antialias:true});
renderer.setPixelRatio(devicePixelRatio);
renderer.setSize(innerWidth, innerHeight);
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.0;
document.body.appendChild(renderer.domElement);

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x0f0f12);
scene.environment = new THREE.PMREMGenerator(renderer).fromScene(new RoomEnvironment()).texture;
const camera = new THREE.PerspectiveCamera(45, innerWidth/innerHeight, 0.1, 100);
camera.position.set(0, 1, 3);

const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;

new GLTFLoader().load('character.glb', g => scene.add(g.scene));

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

- **Use 12 inference steps** for the best quality/speed tradeoff (more = marginal gains)
- **Guidance scale 4.0** is the default; raise to 7.5 for stricter prompt adherence
- **Always export both formats** (`mesh` and `radiance_field`) — you can always fall back to the radiance field if the mesh has artifacts
- **Use `--formats mesh`** only when you need OBJ/GLB import; radiance field is higher quality for novel-view synthesis
- **Pre-process input images**: remove background, center on the object, square aspect ratio

## Strengths

- **Structured output**: each generated asset comes with semantic part labels
- **Dual representation**: mesh + radiance field from one pass
- **PBR textures**: full metallic/roughness/Normal maps out of the box
- **MIT license**: permissive commercial use
- **Best-in-class for character/scene understanding**

## Limitations

- **Larger model** than TripoSR (~12B params vs ~1B)
- **Slower**: 15-30 seconds per asset on H100
- **Max ~4096³ mesh resolution** (limited by Flexicubes decoder)
- **Struggles with fine text** (small text on signs, books, etc.)

## Common Gotchas

- **Memory**: `pipeline.cuda()` then call `pipeline.enable_model_cpu_offload()` if OOM
- **Background removal**: TRELLIS expects RGBA with transparent background. Use `rembg` first.
- **Multi-view** input works better than single view (use the official `image2multiview` script)
