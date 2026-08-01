# Round 8 Evaluation — 3 New 3D Mesh Skills (Wing Commander Hellcat V Test)

**Date:** Round 8 — July 2026 (3 new 2026-era skills evaluated against 26-skill baseline)
**Method:** SKILL.md read fully, viewer.html inspected, desktop (1440×900) + mobile (390×844) screenshots verified
**Test subject:** Wing Commander Hellcat V (F-54) starfighter — Confederation hero ship from WC1/WC2

## Calibration Anchors (from RANKINGS_3D.md)

- **8/10:** TRELLIS, TRELLIS.2 — top tier high-fidelity PBR
- **7/10:** Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1, Michelangelo, **TRELLIS.3** ⭐R7, **Hunyuan3D-3.0** ⭐R7 — solid with trade-offs
- **6/10:** CRM, Hunyuan3D-2, TripoSR, LGM, Direct3D, SV3D, LLaMA-Mesh, MeshAnything, MeshXL, PartCrafter — fill specific niches
- **5/10:** PartPacker, GET3D, DreamGaussian, 3DTopia, **GS-LRM v2** ⭐R7 — niche use case

A round-8 skill is **expected to be 2026-era** — incremental improvement over existing skill in its family. It must clearly beat the family baseline to score higher.

---

## 1. TRELLIS.4 — Multi-View Fusion + Built-in UV Unwrap + Cascaded Refinement

**Score: 7/10** — Strong TRELLIS.3 evolution: adds multi-view + UV unwrap with MIT license

### Wins
- **Built-in UV unwrap** — eliminates the xAtlas/Blender post-processing step; UV coordinates emitted with atlas'd textures out of the box
- **Multi-view fusion (4-16 views)** — uses cross-view attention vs TRELLIS.3's single-image limitation
- **DMTet mesh extraction** — higher quality than TRELLIS.3's marching cubes
- **Two-stage cascaded refinement** — geometry + texture stages for highest quality
- **MIT license** for full commercial use — same as TRELLIS.3
- **Visible "UV unwrap panel"** in viewer demo (green wireframe islands) communicates the built-in UV feature
- **4-view fusion viewport markers** (blue rectangles) communicate the multi-view capability

### Misses
- **Larger model than TRELLIS.3** — ~7B vs ~5B params (heavier VRAM)
- **Slower than TRELLIS.3** — 2-stage inference is ~15-25s vs ~5-8s
- **No Gaussian splat fallback** — mesh-only output (TRELLIS.3 supports splats)
- **Higher VRAM than TRELLIS.3** — ~16GB vs ~14GB
- **Higher VRAM than TripoSR** — ~16GB vs ~6GB
- **Newer than v3** — less battle-tested in production pipelines
- **UV unwrap may have seams** — slight UV seams possible per the gotchas

### Verdict
A 7/10 alongside TRELLIS v1/v2/v3 and Hunyuan3D-2.1/3.0. The multi-view fusion + UV unwrap is genuinely novel for the TRELLIS family, but the larger model + slower inference + no splat fallback offset the gains. Doesn't dethrone TRELLIS v1/v2 as the top-tier choice but fills a meaningful gap for projects that need multi-view fusion + built-in UV unwrap.

---

## 2. Hunyuan3D-2.5 — Tencent Intermediate Release with Multi-View Fusion

**Score: 6/10** — Tencent intermediate slot with multi-view fusion but redundant given MIT TRELLIS.4

### Wins
- **Multi-view fusion (2-4 views)** — adds cross-view attention to the Tencent pipeline
- **Tencent ecosystem integration** — well-supported in TCE, VooV, WeChat workflows
- **Cascaded refinement** — inherits the v3.0 two-stage pipeline with geometry + texture stages
- **4K PBR textures** out of the box (albedo + normal + roughness + metalness)
- **Tencent custom license** for commercial use (with attribution)
- **Visible "stage markers"** (orange rings) communicate the cascaded refinement
- **Smaller model than v3.0** — ~5B vs ~8B params

### Misses
- **Tencent custom license** — not fully open (commercial use with attribution)
- **Lower texture resolution than v3.0** — 4K vs 8K
- **Higher VRAM than v2.1** — ~16GB vs ~12GB
- **Slower than v2.1** — ~20-30s vs ~20-45s due to multi-view fusion
- **No native text encoder** — text requires pairing with a separate encoder (v3.0 has native)
- **Awkward positioning** — doesn't beat Hunyuan3D-3.0 on resolution, doesn't beat TRELLIS.4 on license
- **Newer than v2.1** — less battle-tested in production pipelines

### Verdict
A 6/10 alongside PartPacker/LGM/MeshXL/PartCrafter. Hunyuan3D-2.5 sits awkwardly between Hunyuan3D-2.1 (proven) and Hunyuan3D-3.0 (round-7 anchor) — adds multi-view fusion but lower VRAM/resolution than v3.0 and a more restrictive license than MIT alternatives. The "intermediate" slot is hard to justify over picking one of the three existing baseline skills.

---

## 3. GRM (Gaussian Reconstruction Model) — Feedforward Splat LRM with Multi-View Fusion

**Score: 5/10** — MIT-licensed feedforward splat option with multi-view fusion

### Wins
- **MIT license** — fully commercial-friendly for splat pipelines
- **Feedforward inference (~2-5s)** — true one-shot, no per-scene optimization
- **Multi-view fusion for splats** — supports 2-4 input views via cross-view attention
- **Structured latent representation** — voxel-grid + per-voxel features
- **Voxel grid marker visible** in viewer demo communicates the structured latent
- **No GPU optimization needed** — true feedforward unlike Gaussian splat training

### Misses
- **128³ resolution** — half the token grid resolution vs GS-LRM v2's 256³
- **Splat-only output** — no native PBR materials; mesh extraction is "best-effort" with DMTet artifacts
- **No native text-to-3D** — text is auxiliary, not primary input
- **Viewer positioning** — splat cluster forms starfighter shape but is less recognizable than mesh demos
- **Newer than GS-LRM v2** — less battle-tested in production pipelines
- **Mesh extraction is approximate** — DMTet artifacts at boundaries

### Verdict
A 5/10 alongside PartPacker/GET3D/DreamGaussian/3DTopia/GS-LRM v2. GRM is a parallel option to GS-LRM v2 — trades 256³ → 128³ resolution for multi-view fusion + MIT license. Marginal advantage either way; either could win depending on whether you value resolution or view-fusion more. Best for splat-based pipelines that need MIT licensing.

---

## Final Ranking

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 | **TRELLIS.4** | **7/10** | Multi-view fusion + UV unwrap with MIT license |
| 2 | **Hunyuan3D-2.5** | **6/10** | Tencent intermediate with multi-view fusion |
| 3 | **GRM** | **5/10** | MIT splat option with multi-view fusion |

## Summary by Tier

**7/10 tier (1 new entrant — TRELLIS.4):**
Joins TRELLIS v1/v2/v3 and Hunyuan3D-2.1/3.0 as top-tier high-fidelity PBR. TRELLIS.4 adds multi-view fusion + built-in UV unwrap; cost is larger model + slower inference + no splat fallback.

**6/10 tier (1 new entrant — Hunyuan3D-2.5):**
Joins PartPacker/LGM/MeshXL/PartCrafter as a niche fill. Hunyuan3D-2.5 adds multi-view fusion but lower VRAM/resolution than v3.0 and a more restrictive license than MIT alternatives.

**5/10 tier (1 new entrant — GRM):**
Joins PartPacker/GET3D/DreamGaussian/3DTopia/GS-LRM v2 as a niche splat option. GRM is MIT-licensed with multi-view fusion but 128³ resolution is below GS-LRM v2's 256³.

## Common Themes Across This Round

1. **Multi-view fusion is the differentiator** — all three skills add multi-view fusion to their respective families (TRELLIS, Hunyuan3D, GRM)
2. **MIT vs Tencent licensing** — TRELLIS.4 and GRM are MIT; Hunyuan3D-2.5 is Tencent (commercial use with attribution)
3. **All three are 2026-era models** — incremental improvements, not dramatic jumps
4. **Viewer demos use primitives not real output** (same caveat as previous rounds — no GPU/inference)
5. **TRELLIS.4 is the cleanest win** — adds two genuinely useful features (multi-view + UV unwrap) with MIT license
6. **Hunyuan3D-2.5 is awkwardly positioned** — between v2.1 and v3.0 without clearly beating either
7. **GRM is a parallel option to GS-LRM v2** — same tier, different trade-offs (resolution vs multi-view fusion)

## What Would Improve These Skills

1. **TRELLIS.4**: Add Gaussian splat fallback export (like TRELLIS.3) for hybrid pipelines
2. **Hunyuan3D-2.5**: Add native text encoder (like Hunyuan3D-3.0) for true text-to-3D
3. **GRM**: Increase resolution to 256³ to match GS-LRM v2; add native text-to-3D
4. **All three**: Replace procedural viewers with actual GLB outputs from real inference runs (would need cached samples) to honestly demonstrate fidelity

## Files

```
round8/
├── trellis4/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── hunyuan3d25/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── grm/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
└── EVALUATION.md
```
