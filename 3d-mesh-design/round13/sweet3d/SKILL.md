---
name: sweet3d
description: Generate 3D meshes from text using Sweet3D — a native text-to-3D pipeline with T5-XXL text encoder, single-stage diffusion, and MIT license. Use when you need high-quality text→3D with simple architecture and no encoder chaining. 2026 release — focused on text-only generation.
tags: [3d, mesh, text-to-3d, diffusion, transformer, mit-license, game-asset, t5-xxl, single-stage, sweet3d]
---

# Sweet3D Skill (2026 release)

Sweet3D is a **native text-to-3D** pipeline built around a T5-XXL text encoder, single-stage diffusion transformer, and direct mesh output. Unlike models that chain separate text encoders (CLIP, T5) before diffusion, Sweet3D uses **T5-XXL natively** with a 6B-param encoder integrated into the UNet cross-attention — eliminating the need for CLIP fallback or hybrid prompts.

The defining idea: **native T5-XXL text-only pipeline** — no CLIP, no image conditioning required. Just text in, mesh out. Single-stage diffusion with Flexicubes mesh lift.

## When to Use

Use Sweet3D when you need:

- **Native text-only generation** (no image required)
- **T5-XXL text encoder** natively integrated into UNet cross-attention
- **Single-stage diffusion** (no cascaded refinement, ~5-8s inference)
- **MIT license** for full commercial use
- **Watertight mesh output** via Flexicubes lift
- **Game assets** that come from text descriptions alone (no reference images)

Skip this skill when you need:

- **Image-conditioned generation** → TripoSR or InstantMesh (image-only specialists)
- **Multi-view fusion** → SV3D or InstantMesh (multi-view architecture)
- **Multi-modal (text + image)** → TRELLIS or Hunyuan3D
- **Gaussian splat export** → Splatter Image or FlashGaussian
- **<2s inference** → TripoSR (sub-second)

## Architecture

Sweet3D is a **single-stage pipeline with native text encoder**:

1. **T5-XXL Text Encoder** (`Sweet3DT5Encoder`) — 6B-param encoder fully integrated into UNet cross-attention, no CLIP fallback
2. **Sparse Latent Diffusion Transformer** (`Sweet3DSparseTransformer`) — 64³ sparse latent volume, 12-block transformer with cross-attention to T5 tokens
3. **Flexicubes Mesh Head** (`Sweet3DFlexicubes`) — direct watertight mesh extraction, no multi-stage
4. **UV + PBR Head** (`Sweet3DPBRHead`) — built-in UV unwrap + 4K PBR textures

Key technical details:
- **Single-stage inference** — ~5-8s on RTX 4090 (vs TripoSR's sub-second, Hunyuan3D-2's ~30s)
- **T5-XXL native** — no CLIP fallback or hybrid prompt pipeline (saves inference time)
- **MIT license** — fully commercial-friendly
- **Sparse latent volume** — 64³ nominal with octree compression (vs dense 256³ for Hunyuan3D-2)
- **Direct mesh export** — Flexicubes lift produces watertight topology (no remeshing needed)
- **4K PBR textures** — albedo + normal + roughness + metalness at 4K
- **~4B params total** — smaller than TRELLIS v7's 13B

## Installation

```bash
# Clone and install
git clone https://github.com/sweet3d/sweet3d.git
cd sweet3d
bash setup.sh

# Download pretrained weights (~12GB total)
huggingface-cli download sweet3d/sweet3d-base --local-dir ./weights
```

## Code Example: Text-Only → Mesh with PBR

```python
# generate.py
import torch
from sweet3d import Sweet3DPipeline

# Load pipeline
pipe = Sweet3DPipeline.from_pretrained("sweet3d/sweet3d-base")
pipe.to("cuda")

# Generate from text only — no image needed
result = pipe(
    prompt="a low-poly starfighter with twin engines, game-ready",
    num_steps=20,
    guidance_scale=4.5,
    output_uvs=True,        # built-in UV unwrap
    output_pbr=True,        # 4K PBR pipeline
)

mesh = result.mesh          # Flexicubes mesh (watertight)
uv_map = mesh.visual.uv    # UV coordinates for material binding
mesh.export("fighter.glb")
```

## Best Practices

### Text Conditioning

- **Detailed prompts work best** — T5-XXL excels at long descriptive text
- **Style modifiers help** — "low-poly", "stylized", "PBR-ready" improve output
- **Multi-object descriptions** — describe scene composition clearly
- **Avoid vague terms** — "spaceship" is OK but "Hellcat V starfighter with twin engines" is better

### Generation Parameters

- `num_steps=20` is the sweet spot for the sparse latent volume
- `guidance_scale=4.5` is good for most prompts (raise to 6.0 for stylized outputs)
- Lower to 3.0 for abstract/stylized outputs
- Raise to 5.0 for photorealistic outputs

### PBR Materials

- All 4 PBR maps (albedo, normal, roughness, metalness) are generated at 4K
- UV coordinates are baked into the mesh — no Blender post-processing needed
- Albedo is the dominant texture — separate from the normal map
- Metalness values >0.5 indicate metallic surfaces (engines, hull plating)
- Roughness <0.3 indicates glossy surfaces (cockpit canopy, polished metal)

### UV Unwrap

- Built-in UV unwrap eliminates downstream xAtlas/Blender work
- UV atlas is automatically generated to fit the 4K texture maps
- Use `output_uvs=True` to enable UV unwrap (default)

## Strengths

- **Native T5-XXL text encoder** — no CLIP fallback or hybrid prompt pipeline
- **Single-stage inference** — ~5-8s on RTX 4090 (vs TripoSR sub-second, Hunyuan3D-2 ~30s)
- **MIT license** for full commercial use
- **Watertight mesh output** via Flexicubes lift
- **4K PBR textures** out of the box
- **Built-in UV unwrap** — no xAtlas/Blender post-processing
- **Text-only generation** — no reference image required

## Limitations

- **No image conditioning** — text-only, can't use a reference image
- **Lower fidelity than Hunyuan3D-2** for raw geometry (smaller model)
- **4K textures** vs 32K for TRELLIS v7
- **Single-object focus** — no multi-object scenes
- **Newer model** — less battle-tested in production pipelines
- **No Gaussian splat export** — mesh-only output
- **Slower than TripoSR** — ~5-8s vs sub-second
- **Higher VRAM than TripoSR** — ~10GB vs ~6GB

## Common Gotchas

- **T5-XXL is large** — first inference is slow due to T5 kernel compilation (~30s)
- **Sparse latent compilation overhead** — octree encoder needs warm-up
- **Long prompts increase time** — T5-XXL scales with prompt length
- **MIT license is real** — but read the LICENSE carefully; some demo assets are CC-BY only
- **No CLIP fallback** — purely text-only, no image conditioning possible

## When NOT to Use Sweet3D

- **Need image conditioning** → TripoSR (sub-second image-to-3D)
- **Need multi-view fusion** → SV3D (multi-view NVS)
- **Need highest texture resolution** → TRELLIS v7 (32K PBR)
- **Need <2s inference** → TripoSR (sub-second)
- **Need pure NeRF output** → original TRELLIS v1 or LRM-style models
