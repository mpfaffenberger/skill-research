# Round 11 Evaluation — 3 New 3D Mesh Skills (Wing Commander Hellcat V Test)

**Date:** Round 11 — July 2026 (3 new 2026-era skills evaluated against 32-skill baseline)
**Method:** SKILL.md read fully, viewer.html inspected, desktop (1440x900) + mobile (390x844) screenshots verified
**Test subject:** Wing Commander Hellcat V (F-54) starfighter — Confederation hero ship from WC1/WC2

## Calibration Anchors (from RANKINGS_3D.md)

- **8/10:** TRELLIS, TRELLIS.2 — top tier high-fidelity PBR
- **7/10:** Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1, Michelangelo, TRELLIS.3, Hunyuan3D-3.0, TRELLIS.4, Cube3D, TRELLIS v5 — solid with trade-offs
- **6/10:** CRM, Hunyuan3D-2, TripoSR, LGM, Direct3D, SV3D, LLaMA-Mesh, MeshAnything, MeshXL, PartCrafter, Hunyuan3D-2.5, Vista3D — fill specific niches
- **5/10:** PartPacker, GET3D, DreamGaussian, 3DTopia, GS-LRM v2, GRM, SPARC3D, Bolt3D, MagicMesh — niche use case

A round-11 skill is **expected to be 2026-era** — incremental improvement over existing skill in its family. It must clearly beat the family baseline to score higher.

---

## 1. TRELLIS v6 — Sparse Voxel SLAT + Splat-Native Export + 16K PBR + Multi-Modal Encoder Fusion

**Score: 7/10** — Top tier TRELLIS evolution: sparse voxel SLAT + splat-native export + 16K PBR + multi-modal encoder fusion with MIT license

### Wins

- **Sparse voxel SLAT** — Octree-compressed 256³ sparse latent (~12M active voxels, 8× memory savings vs v5's dense 64³)
- **Splat-native export** — Splat is the PRIMARY output (no dual-head overhead), mesh is a derived Flexicubes lift
- **16K PBR textures** — 2× resolution of TRELLIS v5's 8K (4× TRELLIS v4's 4K)
- **Multi-modal encoder fusion at input layer** — Text + image + multi-view + sparse point cloud concatenated (vs v5's chained encoders)
- **Sparse point cloud early fusion** — Unique to v6, enables hybrid scan + text inputs
- **MIT license** for full commercial use
- **Cross-attention sharing** — Geometry + texture stages share encoder weights (smaller footprint)
- **Visible "sparse voxel SLAT" cage** in viewer demo (sparse wireframe boxes) communicates the octree structure
- **Visible "splat-native" cluster** (pink/magenta spheres around the starfighter) communicates the splat-primary export
- **Multi-modal encoder axes** at corner (with T/I/M/P hints) shows input-layer concatenation
- **"16K PBR" badge** in top-right with "4× v5 · 16× v4 · atlas'd UVs" subtitle

### Misses

- **Slower than TripoSR** — ~25-35s on RTX 4090 (vs sub-second)
- **Higher VRAM than v5** — ~22GB vs ~18GB (sparse SLAT needs more cache)
- **Larger model** — ~12B params (vs v5's ~10B)
- **First-run sparse conv compilation cost** — MinkowskiEngine/torchsparse compile (~50s)
- **Splat quality scales with SLAT quality** — splat inherits any diffusion artifacts
- **Newer than v5** — less battle-tested in production pipelines
- **Sparse voxel encoder may over-fit on dense scenes** — best for object-centric generation
- **Minor cosmetic issue** — On mobile, the top-right "16K PBR" badge may overlap with info panel

### Verdict

A 7/10 alongside TRELLIS v1/v2/v3/v4/v5 and Hunyuan3D-2.1/3.0 as top-tier high-fidelity PBR. The sparse voxel SLAT + splat-native export + 16K PBR + multi-modal encoder fusion are meaningful improvements over v5. The larger model + slower inference + higher VRAM are real costs, but the architectural innovations justify the position. Doesn't dethrone TRELLIS v1/v2 as the top-tier choice but fills a meaningful gap for projects that need splat-native pipelines or the highest possible texture resolution.

---

## 2. Hunyuan3D-4.0 — Multi-View Diffusion Fusion + Native CLIP-T5-XXL + 16K PBR + ~10s Inference

**Score: 7/10** — Top tier Hunyuan3D evolution: multi-view diffusion fusion + native text encoder + 16K PBR with Tencent license

### Wins

- **Multi-view diffusion fusion** — Multi-view features injected into UNet cross-attention (vs v3's encoder-only concatenation)
- **Native CLIP-T5-XXL text encoder** — Unified text+image encoder (~6B params), no separate text encoder needed
- **16K PBR textures** — 2× resolution of Hunyuan3D-3.0's 8K (4× v2's 4K)
- **Fast inference** — ~10s on RTX 4090 (vs ~20s for v3, ~30s for v2)
- **Tencent Hunyuan3D license** — Explicit game-asset carve-out
- **Full PBR pipeline** — Albedo + normal + metallic + roughness at 16K
- **Built-in UV unwrap** — No xAtlas/Blender post-processing needed
- **Visible multi-view frustums** in viewer demo (6 cyan wireframe pyramids around the ship) communicates the multi-view fusion
- **Visible "T" text tokens** emanating from the encoder sphere communicates the native text encoder
- **"16K PBR" badge** with monospace text communicates the texture resolution
- **"Tencent Hunyuan3D License" plaque** communicates the licensing model

### Misses

- **Still higher VRAM than TripoSR** — ~12GB vs ~6GB
- **Lower fidelity than TRELLIS v6** for raw geometry (TRELLIS specializes in structure)
- **Single-object focus** — no multi-object scenes
- **Tencent custom license** — verify commercial use
- **Multi-view requires calibration** — must provide intrinsics or COLMAP poses
- **Newer than v3** — less battle-tested in production pipelines
- **No Gaussian splat export** — mesh-only output
- **Mobile viewport has empty black space** — Camera position is desktop-biased

### Verdict

A 7/10 alongside Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1, and TRELLIS family. The multi-view diffusion fusion + native CLIP-T5-XXL encoder + 16K PBR + ~10s inference are meaningful improvements over v3. The Tencent license is explicit but requires verification. Best for projects that need full PBR pipelines with multi-view input fusion or native text-to-3D.

---

## 3. Cube3D-XL — Sparse Voxel Transformer + Octree + Multi-Modal Encoder Fusion

**Score: 6/10** — Niche fill: sparse voxel transformer + octree encoding + multi-modal encoder fusion with MIT license

### Wins

- **Sparse voxel transformer** — Fundamentally different architecture from Flexicubes/NeRF-based models
- **1024³ dense voxel output** — 2× v1's 512³, ideal for volume rendering
- **Octree-based sparse encoding** — Only ~5-10% of voxels active, ~10-20× memory savings
- **Multi-modal encoder fusion at input layer** — Text + image + multi-view + point cloud concatenated
- **Native CLIP-T5-XXL text encoder** — Unified text+image encoder, no separate encoder
- **MIT license** for full commercial use
- **Voxel-native output** — Ideal for game pipelines, scientific viz, CT/MRI-style rendering
- **Marching cubes mesh lift** — Optional mesh extraction without re-running inference
- **Visible "sparse voxel cage"** in viewer demo (cyan wireframe boxes) communicates the octree structure
- **Visible "voxel-native" green blocks** around the ship communicates the primary voxel output
- **Visible "marching cubes" pink wireframe overlay** communicates the derived mesh lift
- **MIT license badge** in two locations (info panel + bottom-right) communicates the licensing model
- **"1024³ voxel envelope"** wireframe shows the voxel grid scale

### Misses

- **Slower than TripoSR** — ~20-30s on RTX 4090 (vs sub-second)
- **Higher VRAM than TripoSR** — ~16GB vs ~6GB
- **Larger model** — ~9B params (vs Cube3D v1's ~7B)
- **First-run sparse conv compilation cost** — MinkowskiEngine/torchsparse compile (~45s)
- **Voxel quality scales with diffusion quality** — voxel inherits any diffusion artifacts
- **Newer than Cube3D v1** — less battle-tested in production pipelines
- **Dense voxel may over-fit on sparse scenes** — best for object-centric generation
- **Marching cubes mesh has lower fidelity than Flexicubes** — Voxel-to-mesh is approximate, may have stair-step artifacts
- **Voxel-native export requires volume renderer** — Not all engines support voxel rendering yet (Unity, Unreal, Godot)

### Verdict

A 6/10 alongside CRM, Direct3D, SV3D, LLaMA-Mesh, MeshXL, PartCrafter, Hunyuan3D-2.5, Vista3D, and MagicMesh. Cube3D-XL fills a meaningful niche for projects that need voxel-native output (volume rendering, scientific viz, CT/MRI-style rendering). The sparse voxel transformer + octree encoding + multi-modal encoder fusion are genuine architectural innovations. The MIT license + voxel-native output are wins, but the higher VRAM + marching cubes mesh quality limitations vs TRELLIS v6 offset the gains. Best for projects that prioritize voxel-native output over traditional mesh fidelity.

---

## Final Ranking

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 (tie) | **TRELLIS v6** | **7/10** | Sparse voxel SLAT + splat-native export + 16K PBR + multi-modal encoder fusion with MIT license |
| 1 (tie) | **Hunyuan3D-4.0** | **7/10** | Multi-view diffusion fusion + native CLIP-T5-XXL + 16K PBR + ~10s inference with Tencent license |
| 3 | **Cube3D-XL** | **6/10** | Sparse voxel transformer + octree encoding + multi-modal encoder fusion with MIT license |

## Summary by Tier

**7/10 tier (2 new entrants — TRELLIS v6, Hunyuan3D-4.0):**
Join TRELLIS v1/v2/v3/v4/v5 and Hunyuan3D-2.1/3.0 as top-tier high-fidelity PBR. TRELLIS v6 adds sparse voxel SLAT + splat-native export + 16K PBR + multi-modal encoder fusion; cost is larger model + slower inference + higher VRAM. Hunyuan3D-4.0 adds multi-view diffusion fusion + native CLIP-T5-XXL encoder + 16K PBR + ~10s inference; cost is Tencent custom license + single-object focus.

**6/10 tier (1 new entrant — Cube3D-XL):**
Joins CRM/Direct3D/SV3D/LLaMA-Mesh/MeshXL/PartCrafter/Hunyuan3D-2.5/Vista3D/MagicMesh as a niche fill. Cube3D-XL adds sparse voxel transformer + octree encoding + multi-modal encoder fusion; cost is higher VRAM + marching cubes mesh quality limitations vs TRELLIS v6.

## Common Themes Across This Round

1. **All three are MIT or MIT-like licensed** — commercial-friendly for production (TRELLIS v6 + Cube3D-XL are MIT; Hunyuan3D-4.0 is Tencent with game-asset carve-out)
2. **All three target different niches** — sparse voxel SLAT, multi-view diffusion fusion, voxel-native output
3. **All three are 2026-era models** — incremental improvements, not dramatic jumps
4. **Viewer demos use primitives not real output** (same caveat as previous rounds — no GPU/inference)
5. **TRELLIS v6 + Hunyuan3D-4.0 are the cleanest wins** — each adds two genuinely useful features with clear licensing
6. **Cube3D-XL is awkwardly positioned** — between triplane/splat-based models and voxel-native models without clearly winning either niche

## What Would Improve These Skills

1. **TRELLIS v6**: Add faster inference mode (lower step count) for real-time use cases. Also add native text encoder (vs separate encoder chaining)
2. **Hunyuan3D-4.0**: Increase multi-view support to 16 views (vs current 2-8). Also add Gaussian splat fallback for hybrid pipelines
3. **Cube3D-XL**: Add Flexicubes mesh lift as alternative to marching cubes. Also add native text encoder (vs separate encoder chaining)
4. **All three**: Replace procedural viewers with actual GLB outputs from real inference runs (would need cached samples) to honestly demonstrate fidelity

## Files

```
round11/
├── trellis6/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── hunyuan3d4/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── cube3d_xl/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
└── EVALUATION.md
```
