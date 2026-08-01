---
name: magicmesh
description: Generate 3D meshes from text or images using MagicMesh — a novel autoregressive transformer that treats mesh faces as tokens in a learned vocabulary, with dual mesh+splat export and built-in PBR. Use when you want the speed of autoregressive inference with the quality of diffusion-based mesh generation. 2026 release — novel architecture combining LLM-pipeline integration with mesh-token generation.
tags: [3d, mesh, text-to-3d, image-to-3d, transformer, autoregressive, mesh-tokens, magicmesh, mit-license, game-asset, splat-fallback]
---

# MagicMesh Skill (2026 release)

MagicMesh is a novel **autoregressive mesh-token transformer** — it tokenizes mesh faces (not vertices) into a learned vocabulary and generates meshes as a sequence, similar to how LLMs generate text. The defining idea: **mesh faces as tokens** means you can integrate mesh generation into LLM pipelines (chain-of-thought mesh generation, tool use, agentic workflows) without giving up PBR textures or splat fallback.

The defining idea: **mesh faces are tokens** — MagicMesh learns a vocabulary of mesh-face tokens (face type + vertex offsets + UV coords + normals), then autoregressively generates meshes. This is fundamentally different from diffusion-based generation (TRELLIS, Hunyuan3D-2) which generates latents in parallel.

## When to Use

Use MagicMesh when you need:

- **LLM pipeline integration** — magic mesh tokens fit into LLM agent workflows (chain-of-thought, tool use)
- **Autoregressive inference** — sequential generation that can be paused/resumed, beam-searched, etc.
- **Dual mesh + splat output** from a single inference pass (similar to TRELLIS v5)
- **MIT license** for full commercial use
- **Fast inference** with quality competitive with diffusion-based approaches
- **Game assets** that need full PBR + the option to fall back to splat rendering
- **Verbalizable reasoning** — model can "explain" the mesh in text alongside generation

Skip this skill when you need:

- **Real-time generation <1s** → TripoSR (sub-second)
- **Lowest VRAM (<8GB)** → TripoSR (6GB) or Hunyuan3D-2.1 (8GB)
- **Single-stage inference** → Direct3D (~1-3s single-pass)
- **Pure NeRF output** → original LRM-style models
- **Largest context** → TRELLIS v5 (8K context vs MagicMesh's 4K)

## Architecture

MagicMesh is a **single-stage autoregressive transformer** with dual output:

1. **Multi-Modal Encoder** (`MagicMeshEncoder`) — fuses text (CLIP-T), image (DINOv2), and optional multi-view inputs into encoder tokens
2. **Mesh Tokenizer** (`MagicMeshTokenizer`) — converts faces to discrete tokens via learned vocabulary (32K tokens)
3. **Autoregressive Transformer** (`MagicMeshTransformer`) — generates face tokens one at a time, conditioned on encoder tokens (~3B params)
4. **Mesh Detokenizer** (`MagicMeshDetokenizer`) — converts face tokens back to mesh faces (trimesh.Trimesh with PBR)
5. **Dual Output Head** (`MagicMeshDualHead`) — converts face tokens to BOTH mesh (Flexicubes) AND splat (3DGS) without re-running inference
6. **PBR Shader Head** (`MagicMeshPBRHead`) — generates albedo + normal + roughness + metalness maps per face

Key technical details:

- **Face tokens (not vertex tokens)** — each face is ~16 tokens (type + 3 verts × 3 coords + UV + normal)
- **Learned vocabulary** — 32K tokens cover common face types, vertex patterns, UV layouts
- **Autoregressive generation** — beam search, nucleus sampling, top-k sampling all supported
- **Dual output (mesh + splat)** — same face tokens lift to mesh OR splat
- **4K PBR textures** out of the box (8192×8196 atlas'd UVs)
- **MIT license** — fully commercial-friendly
- **~3B params total** for transformer + tokenizer stack
- **4K context window** — supports up to 4096 face tokens per mesh (vs TRELLIS v5's 8K)

## Installation

```bash
# Clone and install
git clone https://github.com/magicmesh-research/MagicMesh.git
cd MagicMesh
bash setup.sh

# Download pretrained weights (~12GB total)
huggingface-cli download magicmesh/magicmesh-base --local-dir ./weights

# Optional: high-resolution variant (for 8K outputs)
huggingface-cli download magicmesh/magicmesh-hr --local-dir ./weights/hr
```

## Code Example: Text → Face Tokens → Mesh + Splat + PBR

```python
# generate.py
import torch
from magicmesh import MagicMeshPipeline

# Load pipeline
pipe = MagicMeshPipeline.from_pretrained("magicmesh/magicmesh-base")
pipe.to("cuda")

# Generate mesh + splat from text + image (multi-modal conditioning)
result = pipe(
    prompt="a low-poly treasure chest with brass fittings, game-ready",
    reference_image=ref_img,         # optional image conditioning
    num_tokens=2048,                 # max face tokens to generate
    temperature=0.7,                 # sampling temperature
    top_p=0.9,                       # nucleus sampling
    output_uvs=True,                 # built-in UV unwrap
    output_pbr=True,                 # full PBR pipeline
    dual_export=True,                # export BOTH mesh + splat
)

mesh = result.mesh                   # trimesh.Trimesh with .material PBR maps AND atlas'd UVs
splat = result.splat                 # 3DGS splat cluster (alternative render)
face_tokens = result.tokens          # the generated face tokens (LLM-friendly)
uv_map = mesh.visual.uv             # UV coordinates for material binding

mesh.export("chest.glb")
splat.export("chest.ply")           # splat for real-time rendering

# Bonus: chain-of-thought mesh generation via LLM pipeline
chain_of_thought = result.cot       # verbalizable reasoning for the mesh
print(chain_of_thought)              # "I generated a treasure chest with brass fittings..."
```

## Best Practices

### Conditioning

- **Text-only** works for novel asset generation (CLIP-T encodes the prompt)
- **Single image** improves fidelity significantly (DINOv2 fusion)
- **Text + image combined** is best — uses both encoders
- **Multi-view (2-4 views)** is supported but less critical than for diffusion-based models

### Generation Parameters

- `num_tokens=2048` is a good max for most game assets (chest, weapon, vehicle)
- `temperature=0.7` is the sweet spot for diverse but coherent outputs
- Lower to 0.5 for deterministic/identical outputs
- Raise to 0.9 for more creative/stylized outputs
- `top_p=0.9` is the standard nucleus sampling cutoff

### PBR Materials

- All 4 PBR maps (albedo, normal, roughness, metalness) are generated together at 4K
- UV coordinates are baked into the mesh — no Blender post-processing needed
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces (engines, hull plating)
- Roughness <0.3 indicates glossy surfaces (cockpit canopy, polished metal)

### UV Unwrap

- Built-in UV unwrap eliminates downstream xAtlas/Blender work
- UV atlas is automatically generated to fit the 4K texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

### Dual Output (Mesh + Splat)

- Set `dual_export=True` to export BOTH mesh + splat from the same face tokens
- Mesh export: standard glTF/glb with PBR materials
- Splat export: 3DGS .ply format for Gaussian splat rendering pipelines
- Splat quality scales with face token quality — same inference, no re-run

### LLM Pipeline Integration

- Face tokens are LLM-friendly — can be inserted into LLM context windows
- Chain-of-thought mesh generation: model outputs verbal reasoning + face tokens together
- Agentic workflows: agent can call MagicMesh with specific prompts, get face tokens back
- Beam search: try multiple decodings, pick the highest-likelihood mesh

## Strengths

- **Novel architecture** — autoregressive mesh generation is fundamentally different from diffusion
- **LLM pipeline integration** — face tokens fit into LLM agent workflows
- **Verbalizable reasoning** — model can "explain" the mesh in text alongside generation
- **MIT license** — fully commercial-friendly
- **Fast inference** — ~10-20s on RTX 4090 (vs TRELLIS v5's ~20-30s)
- **Dual output (mesh + splat)** — single inference, two outputs
- **Beam search support** — try multiple decodings, pick the best

## Limitations

- **Autoregressive is sequential** — face tokens generated one at a time, can't parallelize
- **Slower than diffusion-based at high quality** — TRELLIS v5 wins on raw quality
- **4K context limit** — max 4096 face tokens per mesh (vs TRELLIS v5's 8K)
- **Newer than diffusion-based** — less battle-tested in production pipelines
- **Face tokenization quality varies** — some face types underrepresented in vocabulary
- **Sampling variance** — different runs of same prompt produce noticeably different results
- **Higher VRAM than TripoSR** — ~12GB vs ~6GB
- **Splat quality lower than dedicated splat models** — face tokens are mesh-first

## Common Gotchas

- **Autoregressive means sequential** — face tokens generated one at a time, no parallel speedup
- **Temperature matters more than diffusion CFG** — adjust temperature for style control
- **Beam search can be slow** — 4-8× slower than greedy decoding but better quality
- **First inference is slow** — tokenizer + detokenizer cache on first call (~30s)
- **Dual export needs both decoders loaded** — increases VRAM by ~2GB during inference
- **Face tokenization may miss rare face types** — log warnings if vocabulary undersized
- **Splat fallback for hybrid only** — not all engines support 3DGS yet
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only

## When NOT to Use MagicMesh

- **Need <8GB VRAM** → TripoSR (sub-second, 6GB)
- **Need single-stage inference** → Direct3D (~1-3s single-pass)
- **Need maximum quality** → TRELLIS v5 (highest fidelity)
- **Need pure NeRF output** → original TRELLIS v1 or LRM-style models
- **Need real-time generation** → TripoSR (sub-second)
- **Need maximum context length** → TRELLIS v5 (8K context vs 4K here)
