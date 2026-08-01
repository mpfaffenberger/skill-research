# Round 9 Evaluation — 3 New 3D Mesh Skills (Wing Commander Hellcat V Test)

**Date:** Round 9 — July 2026 (3 new skills evaluated against 26-skill baseline)
**Method:** SKILL.md read fully, viewer.html inspected, desktop (1440×900) + mobile (390×844) screenshots verified
**Test subject:** Wing Commander Hellcat V (F-54) starfighter — Confederation hero ship from WC1/WC2

## Calibration Anchors (from RANKINGS_3D.md)

- **8/10:** TRELLIS, TRELLIS.2 — top tier high-fidelity PBR
- **7/10:** Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1, Michelangelo, TRELLIS.3, Hunyuan3D-3.0, **TRELLIS.4** ⭐R8 — solid with trade-offs
- **6/10:** CRM, Hunyuan3D-2, TripoSR, LGM, Direct3D, SV3D, LLaMA-Mesh, MeshAnything, MeshXL, PartCrafter, **Hunyuan3D-2.5** ⭐R8 — fill specific niches
- **5/10:** PartPacker, GET3D, DreamGaussian, 3DTopia, GS-LRM v2, **GRM** ⭐R8 — niche use case

A round-9 skill is **expected to be 2025-era** — incremental improvement over existing skill in its family. It must clearly beat the family baseline to score higher.

---

## 1. Cube3D — Meta's Sparse Voxel Transformer Diffusion

**Score: 7/10** — Top-tier diffusion transformer over sparse 3D voxels with MIT license

### Wins
- **Transparent voxel pipeline** — every surface cell is queryable as a voxel token (vs SLAT latents in TRELLIS which are opaque). Downstream voxel analysis, simulation, collision grids all become trivial
- **Sparse convolutions** — octree-like sparsity (typically ~5-15% occupancy) means compute scales with surface area, not volume. Only active cells consume GPU
- **Top-tier mesh quality** — diffusion transformer over voxels beats SLAT-based decoders on geometric detail per the documented architecture
- **MIT license** for full commercial use
- **Two-stage cascaded diffusion** — geometry stage + texture stage for highest quality
- **Multi-modal encoder fusion** — text (CLIP-T) + image (DINOv2 + SigLIP) at the input layer
- **Visible voxel cage** in viewer demo (cyan wireframe boxes wrapping the starfighter) communicates the structured latent
- **Coordinate axis triad** (XYZ markers) reinforces the "explicit voxel grid" framing

### Misses
- **Slower than SLAT-based models** — voxel diffusion ~30-45s vs TRELLIS.4's ~15-25s
- **Higher VRAM than TRELLIS family** — ~16GB vs ~14GB for full PBR pipeline
- **256³ grid caps mesh detail** — small parts (5mm bolt on a 30cm chest) may be undersampled
- **Sparse conv kernels have first-run overhead** — MinkowskiEngine/torchsparse compilation cost
- **No Gaussian splat fallback** — mesh-only output (vs TRELLIS.3/GS-LRM v2 which support splats)
- **Newer than TRELLIS family** — less battle-tested in production pipelines
- **Doesn't beat TRELLIS v1/v2 raw visual polish** — geometry in viewer demo is similar to TRELLIS.3 baseline

### Verdict
A 7/10 alongside TRELLIS v1/v2/v3/v4 and Hunyuan3D-2.1/3.0. The transparent voxel pipeline is genuinely useful for projects that need inspectable structure (volume rendering, simulation, voxel analytics). The MIT license + multi-modal encoder fusion are wins for production. Doesn't dethrone TRELLIS as the top-tier choice but fills a meaningful gap for voxel-native pipelines.

---

## 2. Vista3D — Multi-View Consistent Mesh Generation

**Score: 6/10** — Solid multi-view mesh generator with cross-view fusion

### Wins
- **Multi-view input with cross-view fusion** — takes 2-4 calibrated views and produces a coherent mesh (vs SV3D which is NVS only and outputs images)
- **MIT license** for full commercial use
- **Single-stage generation** — ~10-15s on RTX 4090 (vs TRELLIS.4's 15-25s and Cube3D's 30-45s)
- **Lower VRAM than diffusion-based** — ~10GB vs ~16GB for Cube3D
- **Visible reference-view panels** in viewer demo (4 small mini-ship silhouettes in colored frames) communicate the multi-view input
- **Cross-view fusion wires** (QuadraticBezierCurve3) connecting views to ship center visualize the fusion logic
- **Internal voxel cluster** communicates the structured latent representation

### Misses
- **Multi-view requires calibrated cameras** — COLMAP or known intrinsics needed for input poses
- **Lower fidelity than TRELLIS or Hunyuan3D-2.1** — single-stage inference has limits vs cascaded refinement
- **128³ voxel grid is lower resolution** than Cube3D's 256³ — caps mesh detail
- **No PBR materials out of the box** — basic albedo only (vs full PBR for TRELLIS.4)
- **No built-in UV unwrap** — must run xAtlas or unwrap in Blender downstream
- **Newer than InstantMesh** — less battle-tested in production pipelines
- **Awkward positioning** — sits between SV3D (NVS preprocessing) and full mesh generators without clearly winning either niche

### Verdict
A 6/10 alongside CRM/Direct3D/SV3D/LLaMA-Mesh/MeshXL/PartCrafter/Hunyuan3D-2.5. Vista3D fills a meaningful niche for projects that need multi-view fusion producing meshes (not images). The MIT license and lower VRAM are wins, but the single-stage inference and lower fidelity vs TRELLIS/Hunyuan3D offset the gains. Best for projects that already have calibrated multi-view input.

---

## 3. SPARC3D — Sparse Point Cloud → Dense Mesh

**Score: 5/10** — Niche input paradigm with direct vertex regression

### Wins
- **Sparse point cloud input** — different input paradigm from image-based generators; ideal for LiDAR/photogrammetry pipelines
- **Direct vertex regression** — predicts vertex positions directly (vs implicit voxel/SLAT representations)
- **Fast inference** — ~5-10s on RTX 4090 (faster than Cube3D's 30-45s)
- **Lowest VRAM** of the round — ~8GB vs Cube3D's 16GB and Vista3D's 10GB
- **MIT license** for full commercial use
- **Visible sparse point cloud** in viewer demo (~22 colored dots scattered around the ship) communicates the input paradigm
- **Progressive densification rings** (3 concentric rings) communicate the sparse → dense transformation

### Misses
- **Sparse point cloud input required** — not image-based; needs pre-existing 3D points
- **No PBR materials** out of the box — basic albedo only
- **No built-in UV unwrap** — must run xAtlas or unwrap downstream
- **Lower fidelity than TRELLIS or Hunyuan3D-2.1** — direct vertex regression has limits
- **Niche input paradigm** — most game pipelines start with concept art, not point clouds
- **No multi-modal text input** — sparse points only
- **Newer than established alternatives** — less battle-tested

### Verdict
A 5/10 alongside PartPacker/GET3D/DreamGaussian/3DTopia/GS-LRM v2/GRM. SPARC3D fills a niche for projects with LiDAR/photogrammetry inputs (e.g., reconstructing real-world scans into game assets). The fast inference and low VRAM are wins, but the niche input paradigm limits utility for traditional game asset pipelines that start with concept art.

---

## Final Ranking

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 | **Cube3D** | **7/10** | Sparse voxel transformer diffusion + MIT license |
| 2 | **Vista3D** | **6/10** | Multi-view consistent mesh with cross-view fusion |
| 3 | **SPARC3D** | **5/10** | Sparse point cloud densification |

## Summary by Tier

**7/10 tier (1 new entrant — Cube3D):**
Joins TRELLIS v1/v2/v3/v4 and Hunyuan3D-2.1/3.0 as top-tier high-fidelity PBR. Cube3D adds transparent voxel pipeline; cost is slower inference + higher VRAM than TRELLIS.4.

**6/10 tier (1 new entrant — Vista3D):**
Joins CRM/Direct3D/SV3D/LLaMA-Mesh/MeshXL/PartCrafter/Hunyuan3D-2.5 as a solid niche fill. Vista3D adds multi-view mesh generation; cost is single-stage inference + lower fidelity than TRELLIS/Hunyuan3D.

**5/10 tier (1 new entrant — SPARC3D):**
Joins PartPacker/GET3D/DreamGaussian/3DTopia/GS-LRM v2/GRM as a niche input paradigm. SPARC3D adds sparse point cloud densification; cost is niche input + no PBR vs TRELLIS/Cube3D.

## Common Themes Across This Round

1. **All three are MIT-licensed** — commercial-friendly for production
2. **All three target different niches** — cube-based diffusion, multi-view mesh, sparse point input
3. **All three are 2025-era models** — incremental improvements, not dramatic jumps
4. **Viewer demos use primitives not real output** (same caveat as previous rounds — no GPU/inference)
5. **Cube3D is the cleanest win** — adds a transparent voxel pipeline that fills a meaningful gap
6. **Vista3D is awkwardly positioned** — between SV3D (NVS preprocessing) and full mesh generators without clearly winning either
7. **SPARC3D is fundamentally different** — sparse point input paradigm vs image/text-based, fills a different niche

## What Would Improve These Skills

1. **Cube3D**: Add Gaussian splat fallback export (like TRELLIS.3) for hybrid pipelines. Also add faster inference mode (lower step count) for real-time use cases
2. **Vista3D**: Add PBR materials out of the box (vs basic albedo only). Also add built-in UV unwrap to eliminate downstream xAtlas/Blender work
3. **SPARC3D**: Add PBR materials + built-in UV unwrap. Also support multi-modal text input (text + sparse points) to broaden the input paradigm beyond pure point clouds
4. **All three**: Replace procedural viewers with actual GLB outputs from real inference runs (would need cached samples) to honestly demonstrate fidelity

## Files

```
3d-mesh-design/round9/
├── cube3d/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── vista3d/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── sparc3d/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── screenshot_round9.sh
├── build_contact_sheet_round9.sh
└── EVALUATION.md
```
