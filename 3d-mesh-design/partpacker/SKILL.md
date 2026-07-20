---
name: partpacker
description: Generate part-based 3D meshes from single images using PartPacker, an open-weight model for part decomposition. Use when you need semantically-segmented 3D meshes where each part (body, limbs, accessories) is a separate editable component, ideal for character customization and game pipelines that need modular assets.
tags: [3d, mesh, image-to-3d, partpacker, part-aware, modular, segmentation, character, open-weight]
---

# PartPacker Skill

PartPacker is an open-weight model that produces part-segmented 3D meshes from a single image. Each semantic part is output as a separately editable mesh component, ideal for game character pipelines.

## When to Use

Use PartPacker when you need:
- **Part-segmented meshes** where each body part / prop is its own mesh
- **Modular game assets** that can be swapped (head, torso, arms, legs)
- **Single-image input** for reconstruction
- **Editable topology** (rigid parts separated, easy to remesh individually)
- **Character customization pipelines**

Skip PartPacker when you need:
- Text-to-3D (this is image-to-3D only — use Step1X-3D or Hunyuan3D-2 for text)
- Highest possible texture quality (TRELLIS / Hunyuan3D-2 produce better textures)
- Real-time generation (this is batch-oriented, ~10-30 sec)

## Architecture

PartPacker uses a two-stage approach:

1. **Part segmentation**: Predicts semantic part masks in 3D (body, head, limbs, accessories)
2. **Per-part generation**: Generates a separate mesh for each part, then assembles into a final GLB

Each part is output as its own mesh in the GLB (so you can swap, hide, or remesh individual parts). Model is ~2B params, MIT license.

## Installation

```bash
# Clone the official repo
git clone https://github.com/JulianStrauss/PartPacker.git
cd PartPacker

# Install dependencies
pip install -r requirements.txt
pip install trimesh scikit-learn networkx

# Download weights
python -c "
from huggingface_hub import snapshot_download
snapshot_download('JulianStrauss/PartPacker', local_dir='./weights')
"
```

## Code Example: Image → Part-Segmented Mesh

```python
# generate.py
import torch
from PIL import Image
from partpacker import PartPackerPipeline

# Load pipeline
pipeline = PartPackerPipeline.from_pretrained("JulianStrauss/PartPacker")
pipeline.cuda()

# Load image
image = Image.open("character.png").convert("RGBA")

# Generate with part segmentation
output = pipeline(
    image,
    num_inference_steps=20,
    guidance_scale=5.0,
    part_segmentation=True,        # enable semantic part split
)

# Each part is a separate mesh in output['parts']
parts = output["parts"]  # dict of {name: mesh}
for name, mesh in parts.items():
    print(f"  {name}: {len(mesh.vertices)} verts, {len(mesh.faces)} faces")

# Export full assembly
output["assembly"].export("character.glb")

# Or export individual parts
for name, mesh in parts.items():
    mesh.export(f"part_{name}.obj")
```

## Three.js Viewer (viewer.html)

```html
<!DOCTYPE html>
<html>
<head>
<style>
  body { margin: 0; background: #f5f5f5; overflow: hidden; font-family: monospace; }
  #info { position: fixed; top: 10px; left: 10px; background: rgba(255,255,255,.9); padding: 8px; color: #1a1a1a; }
  #parts { position: fixed; top: 50px; left: 10px; background: rgba(255,255,255,.9); padding: 8px; }
</style>
<script type="importmap">
{ "imports": {
  "three": "https://unpkg.com/three@0.160.0/build/three.module.js",
  "three/addons/": "https://unpkg.com/three@0.160.0/examples/jsm/"
}}
</script>
</head>
<body>
<div id="info">PartPacker — part-segmented 3D output</div>
<div id="parts"></div>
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
scene.background = new THREE.Color(0xf5f5f5);
scene.environment = new THREE.PMREMGenerator(renderer).fromScene(new RoomEnvironment()).texture;

const camera = new THREE.PerspectiveCamera(45, innerWidth/innerHeight, 0.1, 100);
camera.position.set(0, 1, 3);
new OrbitControls(camera, renderer.domElement);
const dir = new THREE.DirectionalLight(0xffffff, 1);
dir.position.set(3, 5, 4);
scene.add(dir);
scene.add(new THREE.AmbientLight(0xffffff, 0.4));

const loader = new GLTFLoader();
loader.load('character.glb', g => {
  scene.add(g.scene);
  let partsList = '<b>Detected parts:</b><br>';
  g.scene.traverse(child => {
    if (child.name) partsList += '• ' + child.name + '<br>';
  });
  document.getElementById('parts').innerHTML = partsList;
});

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

- **Always use `part_segmentation=True`** for game-ready output
- **Pre-process input**: remove background, center on subject, full body visible
- **Use the `full_body` flag** for humanoid characters (skip for objects/props)
- **Texture resolution 1024** balances quality vs file size
- **Export each part separately** if you need to remesh/replace components

## Strengths

- **Part-segmented output**: ideal for character customization
- **MIT license**: permissive commercial use
- **Modular**: each part is independently editable
- **Game-pipeline friendly**: aligns with Unity/Unreal's modular asset workflow
- **Body-aware**: understands human anatomy

## Limitations

- **Image-only** (no text-to-3D)
- **Limited to common parts**: body parts (head, torso, limbs) and simple props
- **Struggles with overlapping parts** (e.g., arm crossing torso)
- **Slower than TripoSR**: ~15-30 sec vs <1 sec

## Common Gotchas

- **Always remove background** with rembg before running
- **Full-body visible** in the input — partial views produce incomplete parts
- **Multiple subjects** confuse the model (only one character per image)
- **Non-human objects** (cars, buildings) don't get meaningful part splits
