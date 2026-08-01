# Round 5 Evaluation — 3 New 3D Mesh Skills

**Date:** Round 5 — 3 new skills evaluated against 17-skill baseline
**Method:** SKILL.md read fully, viewer.html inspected, desktop + mobile screenshots verified

## Calibration Anchors (from RANKINGS_3D.md)

- **8/10:** TRELLIS (best overall)
- **7/10:** Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1, Michelangelo — must clearly beat these to score higher
- **6/10:** CRM, Hunyuan3D-2, TripoSR, LGM, Direct3D, SV3D, LLaMA-Mesh — solid with trade-offs
- **5/10:** PartPacker, 3DTopia — niche use case

A 7/10 must either: (a) match existing capability with cleaner licensing, OR (b) fill a meaningful gap (text-to-3D, PBR, VRAM, speed).

---

## 1. MeshAnything — Authored Mesh (AM) Output

**Score: 6/10** — Solid mesh-first autoregressive model with MIT license, but image-only and slower than diffusion

### Wins
- **Authored Mesh (AM) intermediate representation** is genuinely novel — explicit `v`/`vt`/`vn`/`f` face data, not point clouds or splats
- **MIT license** for full commercial use — beats LLaMA-Mesh's LLaMA-3.1 community license
- **Deterministic output**: same input → same mesh, no diffusion sampling variance
- **No flipped normals**: AM data is explicit, so triangle orientation is unambiguous
- **Viewer demonstrates polygon-explicit concept** with `flatShading: true` on every surface — intentional and well-communicated

### Misses
- **Image-only input**: no native text-to-3D (text requires pairing with a separate encoder)
- **No PBR textures out of the box**: must bake separately in Substance/Blender (vs Michelangelo/Hunyuan3D-2.1 which deliver PBR)
- **No UV unwrap**: must run xAtlas or unwrap downstream
- **No built-in UV unwrap**: must unwrap separately in Blender (vs SF3D delivers UVs out of the box)
- **Single-view conditioning**: no multi-view fusion like InstantMesh or SV3D
- **Slower than TripoSR**: ~10-20s vs sub-second
- **Higher VRAM than TripoSR**: ~10GB vs ~6GB
- **Mesh-only**: no NeRF/splat variant (TRELLIS provides both)

### Verdict
A legitimate alternative to LLaMA-Mesh with cleaner MIT license and explicit AM topology. Competes with SF3D and TripoSG for game-mesh workflows but without PBR textures. Solid 6/10 alongside LLaMA-Mesh (which it parallels architecturally).

---

## 2. GET3D — Nvidia GAN with Editable Materials

**Score: 5/10** — Niche: triplane generator with editable materials, but restricted license and single-category checkpoints

### Wins
- **Triplane-based generator** produces both mesh + materials simultaneously (vs separate decoders in Michelangelo)
- **Editable materials**: separate albedo/normal/roughness outputs allow DCC editing downstream
- **Batch generation**: single pretrained checkpoint generates many variations from random latents
- **Differentiable rendering**: gradients flow back to latent, enabling inversion-based editing
- **Nvidia-engineered**: solid code, solid docs, reproducible outputs
- **Stable outputs**: no diffusion variance, deterministic given latent

### Misses
- **NVIDIA Research License**: restricts commercial use without written permission — major disqualifier
- **Single-category checkpoints**: each checkpoint is for one class (horse, car, chair) — not generalizable
- **Image/random-latent only**: no native text-to-3D (must pair with CLIP for text)
- **GAN training instability**: can suffer mode collapse or mode drop on long training
- **No multi-view fusion**: single-image/random-latent only
- **Higher VRAM than TripoSR**: ~10GB vs ~6GB
- **Slower than TripoSR**: ~5s vs sub-second
- **Marching tetrahedra extraction**: depends on extraction resolution (low = chunky surfaces)

### Verdict
The triplane-based generator with editable materials is a unique architectural angle, but the NVIDIA Research License + single-category checkpoints put it out of reach for production game pipelines. Useful for research or prototyping where the license is acceptable.

---

## 3. DreamGaussian — SDS + Gaussian Splat Generation

**Score: 5/10** — Niche: fastest text-to-3D via SDS, but long convergence time and blurry textures

### Wins
- **Fastest text-to-3D** among open-weight models: ~10-30 min vs hours for TRELLIS/Hunyuan3D
- **Low VRAM** for text-to-3D: ~6GB vs ~12GB for Hunyuan3D-2
- **Gaussian splat output**: directly compatible with splat rendering pipelines (3DGS)
- **Optional mesh extraction**: DMTet can lift to mesh after splat optimization
- **Iterative debugging**: splat optimization allows intermediate inspection
- **Viewer effectively communicates "splat cluster"**: cluster of small semi-transparent spheres evokes the SDS-optimized density field

### Misses
- **SDS variance**: different runs of the same prompt produce noticeably different results
- **Blurry textures**: SDS optimization tends to produce smoother, less crisp textures than diffusion
- **Long optimization time**: 2000+ iterations means coffee break per asset
- **NVIDIA Research License**: not all derivative models inherit this — verify before commercial use
- **No built-in UV unwrap**: must unwrap separately
- **Mesh quality lower than TRELLIS**: extracted mesh via DMTet has artifacts at boundaries
- **Requires pretrained diffusion model**: Stable Diffusion must be downloaded separately (~5GB)

### Verdict
Useful for creative-direction prototyping and splat-rendering pipelines, but the SDS variance + long inference time make it unsuitable for production commercial assets. Best suited for research or splat-specific workflows.

---

## Final Ranking

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 (tie) | **MeshAnything** | **6/10** | MIT license + AM topology; image-only mesh-first autoregressive |
| 2 (tie) | **GET3D** | **5/10** | Triplane generator + editable materials, but NVIDIA Research License |
| 3 (tie) | **DreamGaussian** | **5/10** | Fastest text-to-3D via SDS, but long convergence + blurry textures |

## Summary by Tier

**6/10 tier (1 new entrant — MeshAnything):**
MeshAnything joins LLaMA-Mesh as a mesh-first autoregressive option with explicit AM topology. MIT license is the clearest advantage for commercial pipelines.

**5/10 tier (2 new entrants — GET3D, DreamGaussian):**
GET3D brings a triplane GAN approach with editable materials, but the NVIDIA Research License and single-category checkpoints limit general utility. DreamGaussian is the fastest text-to-3D via SDS optimization, useful for prototyping but not production.

## Common Themes Across This Round

1. **All three fill real gaps** in the existing 17-skill landscape:
   - MeshAnything: MIT-licensed mesh-first autoregressive (vs LLaMA-Mesh's LLaMA-3.1 community license)
   - GET3D: Triplane GAN + editable materials (vs Hunyuan3D-2's two-stage pipeline)
   - DreamGaussian: Fastest text-to-3D via SDS (vs TRELLIS's diffusion-based generation)
2. **License quality varies widely**: MIT (MeshAnything) > NVIDIA Research License (GET3D, DreamGaussian)
3. **All three acknowledge lower fidelity than TRELLIS/Hunyuan3D-2.1** for raw geometry — none dethrone the top tier
4. **Viewer demos use primitives not real output** (same caveat as previous rounds — no GPU/inference)
5. **All three require downstream post-processing** for game-ready meshes (UV unwrap, PBR baking, mesh cleanup)

## What Would Improve These Skills

1. **MeshAnything**: Add PBR-aware extension or document post-processing pipeline to add albedo textures downstream. The geometry-only constraint is the biggest gap.
2. **GET3D**: Generalize across categories or document the per-category checkpoint limitation. Single-category checkpoints limit production use.
3. **DreamGaussian**: Add a faster convergence mode or quantization path to bring inference time below 5 min. 10-30 min is still slow.
4. **All three**: Replace procedural viewers with actual GLB outputs from real inference runs (would need cached samples) to honestly demonstrate fidelity.

## Files

```
3d-mesh-design/round5/
├── meshanything/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── get3d/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── dreamgaussian/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
└── EVALUATION.md
```
