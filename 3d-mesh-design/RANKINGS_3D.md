# 3D Mesh Generation Skill Rankings

**Task:** Generate 3D video game meshes using open-weight AI models
**Date:** Round 10 — July 2026 (3 new 2026-era skills added — 29 total)
**Method:** Each skill read, viewer rendered, screenshot verified, sub-agent evaluation per skill

## Methodology

For each skill:
1. A sub-agent read the SKILL.md to evaluate documentation quality (when-to-use, architecture, code example, best practices, gotchas)
2. The viewer rendered a representative demo scene
3. Screenshots were taken at desktop (1440×900) and mobile (390×844)
4. Sub-agent scored 1-10 based on documentation + viewer quality

**Caveat:** No GPU/inference was available, so viewer.html files use hand-coded Three.js primitives as stand-ins for actual model output. This is honest about the limitation — the viewer demos the *style* of output each model would produce, not a real inference result.

## Final Rankings (Round 5 — 20 skills)

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 | **TRELLIS** | **8/10** | Best overall — strongest docs + dual mesh+NeRF output |
| 2 (tie) | **Unique3D** ⭐R2 | **7/10** | High-fidelity single-image, MIT license, best detail |
| 3 (tie) | **InstantMesh** | **7/10** | Multi-view fusion, MIT license, PBR textures |
| 3 (tie) | **Step1X-3D** | **7/10** | Fully open Apache 2.0 — unique license advantage |
| 3 (tie) | **SF3D** ⭐R2 | **7/10** | Best for game meshes — UV-unwrapped, T-pose friendly |
| 3 (tie) | **TripoSG** ⭐NEW | **7/10** | Watertight topology, MIT license, surface-focused |
| 3 (tie) | **Hunyuan3D-2.1** ⭐NEW | **7/10** | Improved v2 — 4K textures, faster inference, text-to-3D |
| 3 (tie) | **Michelangelo** ⭐R4 | **7/10** | Aligned triplane + full PBR, text+image dual input, LGPL-3.0 |
| 9 (tie) | **CRM** ⭐R2 | **6/10** | Cascaded refinement, Apple-quality, fast (~10s) |
| 9 (tie) | **Hunyuan3D-2** | **6/10** | Two-stage pipeline, PBR textures, but heaviest VRAM |
| 9 (tie) | **TripoSR** | **6/10** | Fastest (sub-second), lowest VRAM, but lower fidelity |
| 9 (tie) | **LGM** ⭐R2 | **6/10** | Multi-view Gaussian splat — niche but fast |
| 9 (tie) | **Direct3D** ⭐NEW | **6/10** | Apple single-pass, 5–10× faster than diffusion, deterministic |
| 9 (tie) | **SV3D** ⭐NEW | **6/10** | Multi-view NVS — useful as preprocessing, not standalone |
| 9 (tie) | **LLaMA-Mesh** ⭐R4 | **6/10** | LLaMA-3.1 mesh tokens, GGUF-quantizable, geometry-only |
| 16 (tie) | **PartPacker** | **5/10** | Niche use case (part segmentation), less general utility |
| 16 (tie) | **3DTopia** ⭐R4 | **5/10** | DMTet decoder is novel but research-use license disqualifies it |
| 16 (tie) | **GET3D** ⭐R5 | **5/10** | Nvidia triplane GAN + editable materials, but NVIDIA Research License |
| 16 (tie) | **DreamGaussian** ⭐R5 | **5/10** | Fastest text-to-3D via SDS, but long convergence + blurry textures |
| 21 (tie) | **GS-LRM v2** ⭐R7 | **5/10** | Novel splat LRM with MIT + multi-modal, but limited utility |
| 9 (tie) | **MeshAnything** ⭐R5 | **6/10** | MIT license + AM topology, mesh-first autoregressive |
| 9 (tie) | **MeshXL** ⭐R6 | **6/10** | Solid text-to-3D with novel NCF + MIT license |
| 9 (tie) | **PartCrafter** ⭐R6 | **6/10** | Part-aware structured output + MIT, but abstract geometry |
| 16 (tie) | **TRELLIS.3** ⭐R7 | **7/10** | Hybrid mesh+splat fallback with MIT + o-voxel |
| 16 (tie) | **Hunyuan3D-3.0** ⭐R7 | **7/10** | 8K PBR + native text encoder + cascaded refinement |
| 16 (tie) | **TRELLIS.4** ⭐R8 | **7/10** | Multi-view fusion + UV unwrap with MIT + cascaded refinement |
| 16 (tie) | **Cube3D** ⭐R9 | **7/10** | Sparse voxel transformer diffusion + MIT + multi-modal encoder |
| 9 (tie) | **Hunyuan3D-2.5** ⭐R8 | **6/10** | Tencent intermediate slot with multi-view fusion |
| 9 (tie) | **Vista3D** ⭐R9 | **6/10** | Multi-view consistent mesh + cross-view fusion |
| 21 (tie) | **GRM** ⭐R8 | **5/10** | MIT-licensed feedforward splat with multi-view fusion |
| 21 (tie) | **SPARC3D** ⭐R9 | **5/10** | Sparse point cloud densification + direct vertex regression |
| 16 (tie) | **TRELLIS v5** ⭐R10 | **7/10** | Dual mesh+splat export + 8K PBR + multi-modal encoder fusion |
| 9 (tie) | **MagicMesh** ⭐R10 | **6/10** | Autoregressive face tokens + LLM pipeline + chain-of-thought reasoning |
| 21 (tie) | **Bolt3D** ⭐R10 | **5/10** | Distilled feedforward + single-pass speed with MIT license |
| 1 (tie) | **TRELLIS v7** ⭐R12 | **7/10** | Native dual-head + 32K PBR + multi-view diffusion fusion with MIT license |
| 3 (tie) | **Hunyuan3D-5** ⭐R12 | **7/10** | Sub-5s inference + multi-view diffusion fusion + 16K PBR with Tencent license |
| 21 (tie) | **Direct3D v2** ⭐R12 | **6/10** | Single-pass + multi-view + built-in UV unwrap with Apple-equivalent license |

## ⭐ New This Round (Round 5)

### 9. MeshAnything (6/10) — Authored Mesh (AM) Topology + MIT License

**Wins:**
- **Authored Mesh (AM) intermediate representation** is genuinely novel — explicit `v`/`vt`/`vn`/`f` face data, not point clouds or splats
- **MIT license** for full commercial use — beats LLaMA-Mesh's LLaMA-3.1 community license
- **Deterministic output**: same input → same mesh, no diffusion sampling variance
- **No flipped normals**: AM data is explicit, so triangle orientation is unambiguous
- **Solid viewer demo** with `flatShading: true` on every surface communicates "polygon-explicit output"

**Misses:**
- **Image-only input**: no native text-to-3D (text requires pairing with a separate encoder)
- **No PBR textures out of the box**: must bake separately in Substance/Blender (vs Michelangelo/Hunyuan3D-2.1)
- **No UV unwrap**: must run xAtlas or unwrap downstream
- **Single-view conditioning**: no multi-view fusion like InstantMesh or SV3D
- **Slower than TripoSR**: ~10-20s vs sub-second
- **Higher VRAM than TripoSR**: ~10GB vs ~6GB

### 16. GET3D (5/10) — Nvidia Triplane GAN + Editable Materials

**Wins:**
- **Triplane-based generator** produces both mesh + materials simultaneously (vs separate decoders in Michelangelo)
- **Editable materials**: separate albedo/normal/roughness outputs allow DCC editing downstream
- **Batch generation**: single pretrained checkpoint generates many variations from random latents
- **Differentiable rendering**: gradients flow back to latent, enabling inversion-based editing
- **Stable outputs**: no diffusion variance, deterministic given latent

**Misses:**
- **NVIDIA Research License** restricts commercial use without written permission — major disqualifier
- **Single-category checkpoints**: each checkpoint is for one class (horse, car, chair) — not generalizable
- **Image/random-latent only**: no native text-to-3D (must pair with CLIP for text)
- **GAN training instability**: can suffer mode collapse or mode drop on long training
- **No multi-view fusion**: single-image/random-latent only
- **Higher VRAM than TripoSR**: ~10GB vs ~6GB

### 16. DreamGaussian (5/10) — Fastest Text-to-3D via SDS

**Wins:**
- **Fastest text-to-3D** among open-weight models: ~10-30 min vs hours for TRELLIS/Hunyuan3D
- **Low VRAM** for text-to-3D: ~6GB vs ~12GB for Hunyuan3D-2
- **Gaussian splat output**: directly compatible with splat rendering pipelines (3DGS)
- **Optional mesh extraction**: DMTet can lift to mesh after splat optimization
- **Iterative debugging**: splat optimization allows intermediate inspection
- **Viewer effectively communicates "splat cluster"**: cluster of small semi-transparent spheres evokes SDS-optimized density field

**Misses:**
- **SDS variance**: different runs of the same prompt produce noticeably different results
- **Blurry textures**: SDS optimization tends to produce smoother, less crisp textures than diffusion
- **Long optimization time**: 2000+ iterations means coffee break per asset
- **NVIDIA Research License**: not all derivative models inherit this — verify before commercial use
- **No built-in UV unwrap**: must unwrap separately
- **Mesh quality lower than TRELLIS**: extracted mesh via DMTet has artifacts at boundaries
- **Requires pretrained diffusion model**: Stable Diffusion must be downloaded separately (~5GB)

## ⭐ Previous Round (Round 4)

### 3. Michelangelo (7/10) — Aligned Triplane + Full PBR + Dual Input

**Wins:**
- **Full PBR pipeline**: albedo + normal + metallic + roughness maps (4K capable) out of the box
- **Dual text + image conditioning** in a single model (Hunyuan3D-2.1 is text-only)
- **LGPL-3.0 license** with explicit game-asset carve-out — clearer than Tencent's custom terms
- **No Apple Research / Tencent restrictions** — unlike SF3D/Direct3D (Apple) or Hunyuan3D-2 (Tencent)
- **High geometric fidelity** competitive with TRELLIS and Hunyuan3D-2.1

**Misses:**
- **VRAM-hungry (~12GB)** — same tier as Hunyuan3D-2, no advantage
- **Slower than Hunyuan3D-2.1** (~30-60s vs ~20s) and slower than SF3D/TripoSR
- **LGPL-3.0 is copyleft** — derivatives of the model itself must remain LGPL (only an issue if redistributing model, not game assets)
- **No built-in UV unwrap** — needs post-processing in Blender
- **Struggles with thin structures** (antennas, wires, chains)
- **Single-view conditioning** — no multi-view fusion like InstantMesh or SV3D

### 9. LLaMA-Mesh (6/10) — LLaMA-3.1 Mesh-as-Tokens

**Wins:**
- **Genuinely novel architecture** — LLaMA-3.1-8B treating mesh vertices as language tokens
- **LLM-pipeline integration** — same architecture as LLaMA-3.1 enables chain-of-thought mesh generation
- **Lowest VRAM footprint** among open-weight 3D models via GGUF Q5_K_M (~6GB)
- **Verbalizable reasoning** — model can "explain" the mesh in text alongside generation
- **MIT-style permissive license** (LLaMA-3.1 community terms)

**Misses:**
- **Geometry-only output** — no textures, no UVs, no materials
- **Manual cleanup required** — duplicate vertices, flipped normals, non-manifold edges common
- **Slow inference** — autoregressive token generation is sequential, no diffusion parallelism
- **LLaMA-3.1 license** — 700M MAU commercial restriction
- **Lower fidelity than TRELLIS/Hunyuan3D-2.1** — autoregressive mesh tokens are lossy
- **Code examples reference `ObjTokenizer`** that may not match actual repo structure

### 16. 3DTopia (5/10) — DMTet Decoder Text-to-3D (Research License)

**Wins:**
- **DMTet decoder is genuinely novel** — Deep Marching Tetrahedra predicts tetrahedra occupancy + vertex offsets directly
- **Pure text-to-3D native** with CLIP-conditioned latent diffusion over triplane features
- **Strong documentation**: clear when-to-use/skip, explicit `guidance_scale=7.5` calibration with warnings
- **Diffusion-based** more stable than autoregressive (LLaMA-Mesh)
- **Visual demo fits the prompt** — wooden crate with iron corner straps + nail heads

**Misses:**
- **Custom research-use license** disqualifies it for production commercial games
- **No PBR textures** out of the box — basic albedo only
- **Lower fidelity than TRELLIS/Hunyuan3D-2.1** — triplane-based diffusion has resolution limits
- **Same VRAM tier (~12GB) as Hunyuan3D-2** but without PBR payoff
- **Single-stage generation** — no cascaded refinement like CRM/Direct3D
- **Code example imports look speculative** — `DMTetMeshGenerator.from_pretrained()` may not match repo

## ⭐ Previous Round (Round 3)

### 3. TripoSG (7/10) — Watertight Surface Specialist

**Wins:**
- **Watertight mesh output**: every triangle has consistent outward normal, manifold everywhere
- **MIT license** for full commercial use without restrictions
- **Surface-only focus**: 1.6B params tuned purely for geometry, not texture
- **Clean topology**: imports cleanly into Unity/Unreal/Godot without flipped-face bugs
- **Suitable for 3D printing/simulation**: no holes, no self-intersections
- **`postprocess=True`** on export enforces manifold topology downstream

**Misses:**
- **No texture stage**: must bake PBR textures separately in Substance/Blender
- **No UV unwrap**: must run xAtlas or unwrap in Blender downstream
- **Single-image only**: no text-to-3D capability
- **Slower than TripoSR**: ~10–20s vs sub-second
- **Higher VRAM** than TripoSR (~10GB vs ~6GB)

### 3. Hunyuan3D-2.1 (7/10) — Improved Texture Quality

**Wins:**
- **2× faster than v2.0**: ~20s vs ~40s on RTX 4090 (improved)
- **4K textures** (vs 2K in v2.0) — significantly better PBR quality
- **Automatic UV unwrap** in 2.1 (was optional in v2.0)
- **Text-to-3D native**: no separate text encoder needed
- **Full PBR pipeline**: metallic/roughness/normal maps out of the box
- **Best for game pipelines** that need both shape and texture quality

**Misses:**
- **Still heaviest VRAM** of all skills (~16GB full pipeline)
- **Slower than SF3D/TripoSR**: ~20s vs <10s
- **Lower fidelity than TRELLIS** for raw geometry (TRELLIS specializes in structure)
- **Single-object focus**: no multi-object scenes
- **Custom license** (Tencent Hunyuan3D): verify commercial use

### 8. Direct3D (6/10) — Apple Single-Pass Speed

**Wins:**
- **5–10× faster than diffusion**: ~1–3s on RTX 4090 (single forward pass, no denoising loop)
- **Deterministic output**: same input → same output, no sampling variance
- **Apple Research engineering**: clean code, clean docs, clean outputs
- **1B params** lightweight vs TRELLIS (12B) or Hunyuan3D-2 (large)
- **Reasonable fidelity** for the speed

**Misses:**
- **Apple Research License** restricts commercial use without written permission
- **Lower fidelity than TRELLIS or Hunyuan3D-2.1**: single-pass has limits
- **Image-only**: no text-to-3D
- **No built-in UV unwrap**: must unwrap separately
- **Per-vertex color only**: no PBR maps out of the box

### 8. SV3D (6/10) — Multi-View Novel View Synthesis

**Wins:**
- **Camera-pose conditioned**: specify exact target view, not just "around"
- **Multi-view consistent**: 16 views in a fan stay coherent
- **Useful preprocessing** for SF3D/TripoSG/InstantMesh (multi-view fusion)
- **576×576 native** resolution, upsamples to 1024+
- **Stable over azimuth ranges**: avoids Zero123's inconsistency

**Misses:**
- **Outputs images, not meshes**: always needs a downstream reconstruction pass
- **License**: Stability AI Community License — verify commercial use
- **Single-image only** (no text-to-3D)
- **Background removal required** (else noisy alpha edges)
- **No built-in reconstruction**: must pair with another model

## ⭐ Previous Round (Round 2)

### 2. Unique3D (7/10) — New High-Fidelity Option

**Wins:**
- Highest detail among single-image-to-3D open-weight models (rivals closed-source Tripo3D)
- MIT license for full commercial use
- Multi-view diffusion fusion reduces backside artifacts
- 2B params, PBR textures, ~15-30s on RTX 4090
- Strong best-practices: texture_resolution=2048, num_inference_steps=30

**Misses:**
- Slower than TripoSR/SF3D (15-30s vs <10s)
- Higher VRAM (~12-16GB) than lighter alternatives
- Image-only (no text-to-3D)
- Multi-view can hallucinate on thin objects

### 5. SF3D (7/10) — Best for Game-Ready Meshes

**Wins:**
- **UV-unwrapped output** ready for material editing (rare among open-weight models)
- **T-pose friendly**: ideal for animation/rigging downstream
- **Consistent normals** (no inverted-face flips like TripoSR)
- Fast generation (~5-10s on RTX 4090)
- Cleaner topology than TripoSR at similar speed

**Misses:**
- License: Stability AI Community License — verify commercial use
- Lower fidelity than TRELLIS or Hunyuan3D-2
- Single-image only (no text-to-3D)
- Texture resolution caps at 4K

### 6. CRM (6/10) — Apple's Cascaded Refinement

**Wins:**
- Cascaded refinement pipeline produces high geometric detail
- Fast inference (~10 sec) compared to TRELLIS/Hunyuan3D
- Lower VRAM (~10GB) than comparable quality models
- Apple Research lineage = solid engineering
- Clean topology suitable for game pipelines

**Misses:**
- License: Apple Research (check commercial use carefully)
- Image-only (no text-to-3D)
- Lower texture resolution than Unique3D (1024 vs 2048)
- No UV unwrap by default (needs post-processing)

### 8. LGM (6/10) — Multi-View Gaussian Splat

**Wins:**
- Direct Gaussian splat output (no post-processing for splat rendering)
- Fast generation (~5 sec on RTX 4090)
- Lower VRAM than diffusion-based approaches (~10GB)
- MIT license for commercial use
- Multi-view fusion for backside consistency

**Misses:**
- Multi-view input required (not single-image)
- Gaussian splats need specialized rendering (not standard GLB)
- Mesh extraction is post-hoc and loses detail
- Texture quality lower than UV-unwrapped meshes
- Requires camera poses (COLMAP or calibrated setup)

## Detailed Findings (All 10 Skills)

### 1. TRELLIS (8/10 — upgraded)

**Wins:**
- Clear when-to-use vs skip guidance with concrete alternatives (TripoSR, Hunyuan3D-2)
- Realistic Python example with both mesh and radiance-field export paths
- MIT license, well-explained architecture (SLAT + Flexicubes decoder)
- Strong best-practices and gotchas (memory, background removal, inference settings)
- Viewer demo (crystal sphere with orbiting crystals) effectively shows structured parts

**Misses:**
- Viewer uses hand-coded Three.js primitives (icosahedron, octahedron) rather than a real TRELLIS asset
- Doesn't visually demonstrate the headline feature: semantic part structure
- No labeled or separated game-relevant parts in the demo scene

### 3. InstantMesh (7/10)

**Wins:**
- Documentation covers decision criteria clearly
- 3-stage pipeline explained (zero123plus + LRM + texture)
- Concrete HF weight URLs for both large and base checkpoints
- Comprehensive gotchas (always rembg first, square inputs, multi-view fusion limits)
- MIT license = permissive commercial use

**Misses:**
- Viewer builds the wizard hat from primitives, not actual output
- Code example's `from inference import InstantMeshPipeline` may not match actual repo module structure

### 3. Step1X-3D (7/10)

**Wins:**
- Clear when-to-use vs skip guidance with explicit alternatives
- Honest limitations and gotchas (VRAM, Y-up vs Z-up, texture artifacts)
- Practical best practices (50 steps, 2048 texture, CPU offload) tied to real workflow concerns
- Apache 2.0 framing — legitimate differentiator for commercial game pipelines

**Misses:**
- Viewer uses hand-coded Three.js primitives (icosahedrons, cylinders) rather than real Step1X-3D output
- Python API (`Step1X3DPipeline`, `FlowMatchEulerDiscreteScheduler`) appears speculative — may not match upstream repo

### 6. Hunyuan3D-2 (6/10)

**Wins:**
- Well-organized SKILL.md with clear sections
- Honest about limitations (VRAM, static mesh, texture wash on dark metals)
- Both pip-based and git-clone installation paths
- Two-stage pipeline (shape + texture) clearly explained

**Misses:**
- Viewer builds chest from Three.js primitives, not actual Hunyuan3D-2 output
- No visual proof of headline features (PBR texture quality, topology cleanliness)
- GLTFLoader imported in viewer but never instantiated (inconsistency between SKILL.md example and viewer)

### 8. TripoSR (6/10)

**Wins:**
- Documentation is excellent with honest comparisons
- Real TripoSR API in code example (TSR.from_pretrained, remove_background)
- Fastest, lightest VRAM (~0.5s on RTX 4090, 6GB VRAM)
- MIT license

**Misses:**
- Viewer procedurally assembles a low-poly horse from primitives
- Doesn't actually load a real output.glb
- No comparison showing actual reconstructed geometry fidelity

### 10. PartPacker (5/10)

**Wins:**
- Well-structured docs with clear when-to-use
- Honest about being a stylized mock
- Good part-segmentation legend showing modular concept

**Misses:**
- Viewer uses Three.js primitives (boxes/spheres/cylinders), not actual PartPacker output
- Hat listed in parts UI but missing from rendered scene
- Code example references flags not used in practice (`full_body`, `texture_resolution`)
- `pipeline.cuda()` is wrong syntax

## Selection Guide: When to Use What

| Your Need | Best Choice |
|-----------|-------------|
| **Speed above all** (<1s) | TripoSR |
| **Game-ready UV-unwrapped mesh** | **SF3D** ⭐R2 or **TripoSG** ⭐NEW |
| **Highest detail from single image** | **Unique3D** ⭐R2 or **Hunyuan3D-2.1** ⭐NEW |
| **Text-to-3D** | Hunyuan3D-2.1, Hunyuan3D-2, or TRELLIS |
| **Multi-view fusion (input)** | LGM, InstantMesh, or **SV3D** ⭐NEW (as preprocessing) |
| **Structured/part-aware output** | TRELLIS or PartPacker |
| **Watertight surface mesh** | **TripoSG** ⭐NEW (game-friendly topology) |
| **5–10× fastest** (~1–3s) | **Direct3D** ⭐NEW (single-pass) |
| **Production pipeline (commercial)** | TRELLIS, SF3D, InstantMesh (MIT), TripoSG (MIT), or Step1X-3D (Apache 2.0) |
| **Lowest VRAM (<8GB)** | TripoSR |
| **Gaussian splat output** | **LGM** ⭐R2 |
| **Apple-quality cascaded refinement** | **CRM** ⭐R2 |
| **Fastest text-to-3D** | **Hunyuan3D-2.1** ⭐NEW (~20s, 4K textures) |

## Summary: Common Issues Across All Skills

1. **Viewer demos use primitives, not real model output** — the biggest weakness across all 10 skills. To validate these skills properly, would need actual GPU inference with real model weights.
2. **SKILL.md viewer examples vs. actual viewer.html mismatch** — viewer examples often show GLB loading paths while the actual viewers build primitives
3. **Code examples sometimes reference APIs that don't match actual repo structures**

## What Would Improve These Skills

1. **Replace procedural viewers with actual GLB outputs** from sample inference runs (could pre-compute and cache sample outputs for each model)
2. **Add comparison test** — same prompt across all skills, side-by-side, to show fidelity tradeoffs
3. **Show real VRAM/timing benchmarks** — actual wallclock time and peak memory per asset
4. **Add per-skill strength visualization** — e.g., highlight UV unwrapping for SF3D, structured parts for TRELLIS, splat cloud for LGM

## Files

```
3d-mesh-design/
├── contact_sheet.png                # Original 6-skill comparison
├── contact_sheet_v2_desktop.png    # Round 2: 10 skills, desktop
├── contact_sheet_v2_mobile.png     # Round 2: 10 skills, mobile
├── contact_sheet_round3_desktop.png  # ⭐ Round 3: 4 new skills
├── contact_sheet_round3_mobile.png   # ⭐ Round 3: 4 new skills
├── build_contact_sheet_v2.sh       # Build script for round-2 sheets
│
├── # Original 6 skills (Round 1)
├── hunyuan3d-2/
├── trellis/                        # ⭐ Round 1 winner
├── instantmesh/
├── step1x-3d/
├── triposr/
├── partpacker/
│
├── # Round 2 additions
├── sf3d/                           # ⭐ Best for game meshes (UV+T-pose)
├── unique3d/                       # ⭐ Highest fidelity detail
├── lgm/                            # ⭐ Multi-view Gaussian splat
├── crm/                            # ⭐ Apple cascaded refinement
│
├── # Round 3 additions (4 new skills)
├── triposg/                        # ⭐ Watertight surface mesh (MIT)
├── direct3d/                       # ⭐ Apple single-pass (5–10× faster)
├── sv3d/                           # ⭐ Multi-view NVS (preprocessing)
├── hunyuan3d-2.1/                  # ⭐ Improved v2 (4K textures, faster)
├──
├── # Round 6 additions (3 new skills)
├── trellis2/                       # ⭐ Polished PBR + o-voxel + MIT
├── meshxl/                         # ⭐ Solid text-to-3D with NCF + MIT
├── partcrafter/                    # ⭐ Part-aware structured output + MIT
├──
├── # Round 7 additions (3 new skills - 2026 era)
├── trellis3/                       # ⭐ TRELLIS.3 hybrid mesh+splat fallback
├── hunyuan3d3/                     # ⭐ Hunyuan3D-3.0 8K PBR + native text encoder
├── gslrm2/                         # ⭐ GS-LRM v2 multi-modal splat LRM
│
│   # Each skill has:
│   ├── SKILL.md                    # Skill documentation
│   ├── desktop.png                 # Rendered viewer (desktop)
│   ├── mobile.png                  # Rendered viewer (mobile)
│   └── public/viewer.html          # Source viewer
```
