---
name: llama-mesh
description: Generate 3D meshes directly from text using LLaMA-Mesh, an open-weight model that treats mesh vertices as language tokens. Use when you want text-only 3D generation without needing a reference image, when integrating mesh generation into an LLM-based pipeline, or when you need zero-shot mesh output that shares the reasoning chain of an underlying LLaMA-3.1 model.
tags: [3d, mesh, text-to-3d, llama-mesh, llama, mesh-tokens, llm, open-weight, game-asset]
---

# LLaMA-Mesh Skill

LLaMA-Mesh (Zhengyi et al., NVIDIA, arXiv:2411.09595) is a novel approach that **treats 3D mesh vertices as language tokens**. Built on LLaMA-3.1, it generates meshes directly from text prompts by predicting vertex coordinates as if they were a regular text sequence. Output is a raw OBJ/mesh file with vertex + face data, no textures.

## When to Use

Use LLaMA-Mesh when you need:
- **Text-only 3D generation** without a reference image (text-to-3D native)
- **Integration with LLM pipelines** — same architecture as LLaMA-3.1 means you can chain mesh gen with chat completions
- **Lightweight inference** via GGUF quantizations (Q4_K_M is ~4GB)
- **Fast iteration** for prototyping — single autoregressive pass
- **Reasoning transparency** — the model can verbalize its mesh-building process

Skip LLaMA-Mesh when you need:
- **Highest fidelity geometry** (TRELLIS or Hunyuan3D-2.1 produce better meshes)
- **PBR textures out of the box** (LLaMA-Mesh is geometry-only)
- **Image conditioning** (text-only; use SF3D or TripoSG for image-to-3D)
- **Watertight/manifold output** (autoregressive mesh tokenization has artifacts)

## Architecture

LLaMA-Mesh finetunes **LLaMA-3.1-8B** to emit OBJ-format mesh data directly:

1. **Token vocabulary** extended with special mesh tokens (`<|mesh_start|>`, `<|vertex|>`, etc.) — vertices serialized as decimal strings
2. **Autoregressive generation** — model predicts mesh tokens left-to-right conditioned on text prompt
3. **ObjTokenizer** decodes the token stream into vertices + faces
4. **No diffusion / no NeRF** — pure language-model approach

License: **LLaMA-3.1 community license** (commercial use allowed below 700M MAU; non-commercial otherwise). Weights are on HuggingFace under `Zhengyi/LLaMA-Mesh` and `bartowski/LLaMA-Mesh-GGUF`.

## Installation

```bash
# Option 1: Use quantized GGUF via llama.cpp (easiest, lowest VRAM)
# Download a Q4_K_M or Q5_K_M quant from bartowski/LLaMA-Mesh-GGUF
llama-server -m LLaMA-Mesh-Q5_K_M.gguf --chat llama-mesh

# Option 2: Full PyTorch (HF Transformers)
git clone https://github.com/MarbleResearch/LLaMA-Mesh.git
cd LLaMA-Mesh
pip install -r requirements.txt
python -c "from huggingface_hub import snapshot_download; snapshot_download('Zhengyi/LLaMA-Mesh', local_dir='./weights')"
```

## Code Example: Text → Mesh

```python
# generate.py
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer
from objtokenizer import ObjTokenizer  # included in the repo

# Load model
model = AutoModelForCausalLM.from_pretrained(
    "Zhengyi/LLaMA-Mesh",
    torch_dtype=torch.bfloat16,
    device_map="auto",
)
tokenizer = AutoTokenizer.from_pretrained("Zhengyi/LLaMA-Mesh")
obj_tok = ObjTokenizer()

# Generate mesh tokens
prompt = "a low-poly treasure chest with iron bands"
inputs = tokenizer(prompt, return_tensors="pt").to(model.device)
with torch.no_grad():
    tokens = model.generate(
        **inputs,
        max_new_tokens=8192,        # meshes are token-heavy
        do_sample=True,
        temperature=0.7,
    )

# Decode tokens to OBJ
obj_text = obj_tok.decode(tokens[0])
with open("output.obj", "w") as f:
    f.write(obj_text)
```

## Three.js Viewer (viewer.html)

The viewer renders a procedural treasure chest (chest body + iron-band lid + gold clasp) to demonstrate LLaMA-Mesh's typical output style — simple low-poly geometry produced via token sampling, suitable for game props.

## Best Practices

- **`temperature=0.7`** — high temperature gives wild geometry; this is the sweet spot for "reasonable shapes"
- **`max_new_tokens=8192+`** — meshes need thousands of tokens; truncating too early produces partial geometry
- **Use GGUF Q5_K_M quantization** — full BF16 needs ~16GB; Q5 brings it to ~6GB
- **Always post-process** in Blender/Meshlab — autoregressive mesh output often has duplicate vertices or non-manifold edges
- **Batch multiple prompts** — generation is autoregressive, so batching is easy and amortizes overhead

## Strengths

- **Text-only generation** — no need for reference images
- **LLaMA architecture** — integrates naturally with other LLM pipelines (chain-of-thought mesh gen)
- **Smallest VRAM footprint** among open-weight 3D models (~6GB at Q5_K_M)
- **Verbalizable reasoning** — model can "explain" the mesh in text alongside generation
- **MIT-style permissive license** (LLaMA-3.1 community terms) for commercial use below MAU threshold

## Limitations

- **Geometry-only output** — no textures, no UVs, no materials
- **Lower fidelity than TRELLIS/Hunyuan3D-2** — autoregressive mesh tokens are inherently lossy
- **Manual cleanup needed** — duplicate vertices, flipped normals, and non-manifold edges are common
- **Slow inference** — autoregressive token generation is sequential, no diffusion-style parallelism
- **LLaMA-3.1 license** — commercial use restricted above 700M MAU

## Common Gotchas

- **Truncation**: `max_new_tokens` too low produces truncated geometry. Always set at least 4096 for a basic object.
- **Sampling temperature**: >0.9 produces nonsensical geometry; <0.5 produces repetitive patterns.
- **Coordinate system**: OBJ output is Y-up by default. Unity = Y-up (good), Unreal/Godot = Z-up (rotate 90° on X).
- **Duplicate vertices**: Two vertices at the same position are common. Run `mesh.mergeVertices()` in three.js or Blender's merge-by-distance before importing.
- **No background removal needed**: text-only input means no image preprocessing.
