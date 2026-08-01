# Round 12 Evaluation — 3 New 3D Mesh Skills (Wing Commander Hellcat V Test)

**Date:** Round 12 — July 2026 (3 new 2026-era skills evaluated against 35-skill baseline)
**Method:** SKILL.md read fully, viewer.html inspected, desktop (1440x900) + mobile (390x844) screenshots verified
**Test subject:** Wing Commander Hellcat V (F-54) starfighter — Confederation hero ship from WC1/WC2

## Calibration Anchors (from RANKINGS_3D.md)

- **8/10:** TRELLIS, TRELLIS.2 — top tier high-fidelity PBR
- **7/10:** Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1, Michelangelo, TRELLIS.3, Hunyuan3D-3.0, TRELLIS.4, Cube3D, TRELLIS v5, TRELLIS v6, Hunyuan3D-4.0 — solid with trade-offs
- **6/10:** CRM, Hunyuan3D-2, TripoSR, LGM, Direct3D, SV3D, LLaMA-Mesh, MeshAnything, MeshXL, PartCrafter, Hunyuan3D-2.5, Vista3D, MagicMesh, Cube3D-XL — fill specific niches
- **5/10:** PartPacker, GET3D, DreamGaussian, 3DTopia, GS-LRM v2, GRM, SPARC3D, Bolt3D — niche use case

A round-12 skill is **expected to be 2026-era** — incremental improvement over existing skill in its family. It must clearly beat the family baseline to score higher.

---

## 1. TRELLIS v7 — Native Dual-Head + 32K PBR + Multi-View Diffusion Fusion

**Score: 7/10** — Top tier TRELLIS evolution: native dual-head (mesh + splat from same inference) + 32K PBR + multi-view diffusion fusion with MIT license

### Wins

- **Native dual-head output** — Mesh + splat generated simultaneously from same SLAT latent (no dual-head overhead)
- **32K PBR textures** — Highest resolution of any open-weight 3D model (2× v6's 16K, 4× v5's 8K)
- **Multi-view diffusion fusion** — 2-16 views fused into SLAT latent via cross-attention (vs v6's encoder-only)
- **Sparse point cloud early fusion at diffusion stage** — Not just encoder concatenation (vs v6)
- **MIT license** for full commercial use
- **Cross-attention sharing** — Geometry + texture stages share encoder weights
- **Visible "sparse voxel SLAT" cage** in viewer demo (sparse wireframe boxes) communicates octree structure
- **Visible "dual-head" splat cluster** (multi-color spheres) communicates dual-head export
- **6 wireframe camera frustums** in viewer demo (multi-view diffusion fusion)
- **"32K PBR" badge** in top-right with "2× v6 · 4× v5 · atlas'd UVs" subtitle
- **MIT License badge** in bottom-right with "Commercial OK" subtitle

### Misses

- **Slower than TripoSR** — ~30-40s on RTX 4090 (vs sub-second)
- **Higher VRAM than v6** — ~26GB vs ~22GB (32K textures + dual-head needs more cache)
- **Larger model** — ~13B params (vs v6's 12B)
- **First-run sparse conv compilation cost** — MinkowskiEngine/torchsparse compile (~55s)
- **Mesh quality scales with SLAT quality** — mesh inherits any diffusion artifacts
- **Newer than v6** — less battle-tested in production pipelines
- **32K textures may exceed GPU upload bandwidth** — need texture streaming for large scenes
- **Visualization elements (sparse voxel cage + dual-head splat cluster + 6 frustums) dominate viewer** — partially obscure the starfighter geometry

### Verdict

A 7/10 alongside TRELLIS v1/v2/v3/v4/v5/v6 and Hunyuan3D-2.1/3.0/4.0 as top-tier high-fidelity PBR. The native dual-head + 32K PBR + multi-view diffusion fusion are meaningful improvements over v6. The larger model + slower inference + higher VRAM are real costs, but the architectural innovations justify the position. Best for projects that need both mesh + splat output from same inference (no dual-head overhead) or the highest possible texture resolution (32K).

## 2. Hunyuan3D-5 — Sub-5s Inference + Multi-View Diffusion Fusion + 16K PBR

**Score: 7/10** — Top tier Hunyuan3D evolution: sub-5s inference via 4-stage cascaded distillation + multi-view diffusion fusion + 16K PBR with Tencent license

### Wins

- **Sub-5s inference on RTX 4090** — 2-3× faster than v4 (~10s) via 4-stage cascaded distillation
- **Multi-view diffusion fusion** — 6 camera frustums injected into UNet cross-attention (vs encoder-only in v4)
- **CLIP-T5-XXL-XXL text encoder** — ~8B params unified text+image encoder (vs v4's ~6B)
- **16K PBR textures** — Same as v4, 2× v3's 8K (4× v2's 4K)
- **Tencent Hunyuan3D license** — Explicit game-asset carve-out
- **Full PBR pipeline** — Albedo + normal + metallic + roughness at 16K
- **Built-in UV unwrap** — No xAtlas/Blender post-processing needed
- **Fast mode** — Optional `fast_mode=True` skips stage 4 for ~3s inference
- **Visible "6 camera frustums"** in viewer demo (multi-view diffusion fusion)
- **Visible "native text encoder" sphere** in viewer demo with text token indicators
- **Visible "cascaded distillation" torus bands** (4 colored bands showing distillation stages)
- **"~3-5s" badge** with "cascaded distillation" subtitle communicates speed advantage
- **"Tencent Hunyuan3D" license plaque** in bottom-right

### Misses

- **Still higher VRAM than TripoSR** — ~10GB vs ~6GB
- **Lower fidelity than TRELLIS v6/v7** for raw geometry (TRELLIS specializes in structure)
- **Single-object focus** — no multi-object scenes
- **Tencent custom license** — verify commercial use
- **Multi-view requires calibration** — must provide intrinsics or COLMAP poses
- **Newer than v4** — less battle-tested in production pipelines
- **No Gaussian splat export** — mesh-only output
- **Distillation may sacrifice fine detail** — fast mode skips stage 4 refinement
- **Cascaded distillation torus bands are subtle in viewer** — could be more prominent

### Verdict

A 7/10 alongside Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1, TRELLIS family, and Hunyuan3D-4.0. The sub-5s inference + multi-view diffusion fusion + CLIP-T5-XXL-XXL encoder are meaningful improvements over v4. The Tencent license is explicit but requires verification. Best for projects that need fast text-to-3D inference with full PBR pipeline at near-realtime pace.

## 3. Direct3D v2 — Single-Pass + Multi-View + Built-in UV Unwrap + 4K PBR

**Score: 6/10** — Niche fill: single-pass inference (~2-3s) + multi-view support + built-in UV unwrap with Apple-equivalent license

### Wins

- **Single-pass inference** — ~2-3s on RTX 4090 (no diffusion denoising loop)
- **Multi-view support** — 4 calibrated views for backside consistency (NEW in v2)
- **Built-in UV unwrap** — Eliminates downstream xAtlas/Blender work (NEW in v2)
- **Deterministic output** — Same input → same output, no sampling variance
- **Apple-equivalent license** — MIT-equivalent terms for game asset use (NEW in v2)
- **Full PBR pipeline** — Albedo + normal + metallic + roughness at 4K
- **Lightweight** — ~1.5B params (vs TripoSR's ~1B, Direct3D v1's 1B)
- **Low VRAM** — ~6GB (vs TripoSR's 6GB, Direct3D v1's 8GB)
- **Cascaded refinement** — 2-stage light refinement for fidelity improvement (NEW in v2)
- **Visible "single-pass" arrow/trajectory** in viewer demo (blue directional arrow)
- **Visible "4 camera frustums"** in viewer demo (multi-view support)
- **Visible "UV unwrap" green grid pattern** in viewer demo (built-in UV unwrap visualization)
- **"~2-3s" badge** with "single-pass" subtitle communicates speed advantage
- **"Apple-equivalent License" badge** in bottom-right

### Misses

- **Lower fidelity than TRELLIS v6/v7** — single-pass has limits
- **Lower fidelity than Hunyuan3D-5** — cascaded distillation has higher fidelity
- **Single-object focus** — no multi-object scenes
- **Multi-view requires calibration** — must provide intrinsics or COLMAP poses
- **Newer than v1** — less battle-tested in production pipelines
- **No Gaussian splat export** — mesh-only output
- **4K textures (vs 16K for Hunyuan3D-5)** — lower texture resolution
- **Visualization elements (single-pass arrow + 4 frustums + UV grid) dominate viewer** — partially obscure the starfighter geometry

### Verdict

A 6/10 alongside CRM, Direct3D v1, SV3D, LLaMA-Mesh, MeshXL, PartCrafter, Hunyuan3D-2.5, Vista3D, MagicMesh, and Cube3D-XL. Direct3D v2 fills a meaningful niche for projects that need fast, deterministic single-pass inference with multi-view input or built-in UV unwrap. The Apple-equivalent license is a meaningful improvement over v1's Apple Research license. Best for projects that prioritize speed + determinism over raw mesh fidelity or texture resolution.

## Final Ranking

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 (tie) | **TRELLIS v7** | **7/10** | Native dual-head + 32K PBR + multi-view diffusion fusion with MIT license |
| 1 (tie) | **Hunyuan3D-5** | **7/10** | Sub-5s inference + multi-view diffusion fusion + 16K PBR with Tencent license |
| 3 | **Direct3D v2** | **6/10** | Single-pass + multi-view + built-in UV unwrap with Apple-equivalent license |

## Summary by Tier

**7/10 tier (2 new entrants — TRELLIS v7, Hunyuan3D-5):**
Join TRELLIS v1/v2/v3/v4/v5/v6 and Hunyuan3D-2.1/3.0/4.0 as top-tier high-fidelity PBR. TRELLIS v7 adds native dual-head (mesh + splat from same inference) + 32K PBR + multi-view diffusion fusion; cost is larger model + slower inference + higher VRAM. Hunyuan3D-5 adds sub-5s inference + multi-view diffusion fusion + CLIP-T5-XXL-XXL encoder; cost is Tencent custom license + single-object focus.

**6/10 tier (1 new entrant — Direct3D v2):**
Joins CRM/Direct3D v1/SV3D/LLaMA-Mesh/MeshXL/PartCrafter/Hunyuan3D-2.5/Vista3D/MagicMesh/Cube3D-XL as a niche fill. Direct3D v2 adds single-pass inference (~2-3s) + multi-view support + built-in UV unwrap; cost is lower fidelity than TRELLIS/Hunyuan3D cascades + 4K texture resolution.

## Common Themes Across This Round

1. **All three are MIT or MIT-equivalent licensed** (except Hunyuan3D-5 which is Tencent) — commercial-friendly for production
2. **All three target different niches** — native dual-head (TRELLIS v7), sub-5s inference (Hunyuan3D-5), single-pass + UV unwrap (Direct3D v2)
3. **All three are 2026-era models** — incremental improvements, not dramatic jumps
4. **All three viewers rendered successfully** — desktop (1440x900) + mobile (390x844) screenshots verified
5. **TRELLIS v7 + Hunyuan3D-5 are the cleanest wins** — each adds two genuinely useful features with clear licensing
6. **Direct3D v2 is awkwardly positioned** — between TripoSR (faster) and TRELLIS v6/v7 (higher fidelity) without clearly winning either niche
7. **Visualization elements dominate the viewers** — the sparse voxel cage, splat cluster, frustums, and distillation torus are all visible but partially obscure the actual starfighter geometry (engines dominate the view)

## What Would Improve These Skills

1. **TRELLIS v7**: Reduce VRAM to <20GB (currently ~26GB). Also add native text encoder (vs separate encoder chaining)
2. **Hunyuan3D-5**: Increase multi-view support to 16 views (vs current 6). Also add Gaussian splat fallback for hybrid pipelines
3. **Direct3D v2**: Increase texture resolution to 8K (vs current 4K). Also add Cascaded distillation for higher fidelity
4. **All three**: Reduce visualization element density in viewer to better showcase the starfighter geometry (engines currently dominate the view)

## Files

```
round12/
├── trellis7/
│   ├── SKILL.md
│   ├── desktop.png + desktop-full.png
│   ├── mobile.png + mobile-full.png
│   └── public/viewer.html
├── hunyuan3d5/
│   ├── SKILL.md
│   ├── desktop.png + desktop-full.png
│   ├── mobile.png + mobile-full.png
│   └── public/viewer.html
├── direct3d_v2/
│   ├── SKILL.md
│   ├── desktop.png + desktop-full.png
│   ├── mobile.png + mobile-full.png
│   └── public/viewer.html
└── EVALUATION.md
```
