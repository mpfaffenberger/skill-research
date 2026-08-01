# Round 7 Evaluation — 3 New 3D Mesh Skills (Wing Commander Hellcat V Test)

**Date:** Round 7 — July 2026 (3 new 2026-era skills evaluated against 23-skill baseline)
**Method:** SKILL.md read fully, viewer.html inspected, desktop (1440×900) + mobile (390×844) screenshots verified
**Test subject:** Wing Commander Hellcat V (F-54) starfighter — Confederation hero ship from WC1/WC2

## Calibration Anchors (from RANKINGS_3D.md)

- **8/10:** TRELLIS, TRELLIS.2 — top tier high-fidelity PBR
- **7/10:** Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1, Michelangelo — solid with trade-offs
- **6/10:** CRM, Hunyuan3D-2, TripoSR, LGM, Direct3D, SV3D, LLaMA-Mesh, MeshAnything, MeshXL, PartCrafter — fill specific niches
- **5/10:** PartPacker, GET3D, DreamGaussian, 3DTopia — niche use case

A 7/10 must either: (a) match existing capability with cleaner licensing, OR (b) fill a meaningful gap (text-to-3D, PBR, VRAM, speed).

A round-7 skill is **expected to be 2026-era** — incremental improvement over existing skill in its family. It must clearly beat the family baseline to score higher.

---

## 1. TRELLIS.3 — Hybrid O-Voxel + SLAT + Gaussian Splat Fallback

**Score: 7/10** — Solid incremental upgrade over TRELLIS.2 with hybrid mesh+splat output

### Wins
- **Hybrid mesh + Gaussian splat output** is genuinely novel — TRELLIS.3 is the first TRELLIS version to export splats alongside the mesh
- **Single-stage generation** — no cascaded refinement needed, faster than TRELLIS.2
- **Watertight topology** with explicit priors — fewer boundary holes than TRELLIS.2
- **Multi-modal token fusion** — text + image + sparse points all together at the input layer
- **MIT license** for full commercial use — same as TRELLIS.2
- **Smaller model footprint** than v2 — ~5B params (vs TRELLIS v1's ~12B)
- **Visible splat fallback** in viewer demo — small floating spheres communicate the hybrid output

### Misses
- **Doesn't beat TRELLIS.2 raw visual polish** — geometry is more abstract/cartoony in the demo than the v2 baseline
- **Right-side structure looks blocky** — viewer shows a box-like form near the wing that doesn't read cleanly as a starfighter
- **No multi-view fusion** — single-image or text input only
- **Higher VRAM than TRELLIS.2** — ~14GB vs ~10GB
- **Higher VRAM than TripoSR** — ~14GB vs ~6GB
- **Newer than v2** — less battle-tested in production pipelines
- **Splat fallback is decorative** — splats float in empty space, not integrated into the model

### Verdict
A 7/10 alongside TRELLIS v2 and Hunyuan3D-2.1. The hybrid o-voxel + SLAT + splat fallback is a genuinely novel feature for game pipelines that want both mesh and splat export. The MIT license and single-stage inference are wins for production. Doesn't dethrone TRELLIS v1/v2 as the top-tier choice but fills a meaningful gap for hybrid pipelines.

---

## 2. Hunyuan3D-3.0 — Cascaded Refinement + 8K Textures + Native Text Encoder

**Score: 7/10** — Strong evolution of Hunyuan3D-2.1 with 8K PBR and native text input

### Wins
- **Native text encoder** — first Hunyuan3D with built-in text input (no separate image encoder needed)
- **Cascaded refinement** — three-stage geometry refinement gives high-quality meshes
- **8K PBR textures** — highest resolution of any open-weight model (8192×8192)
- **Tencent ecosystem** — well-supported in TCE, VooV, WeChat integrations
- **Full PBR pipeline** — albedo + normal + roughness + metalness out of the box
- **Faster than v2.1** — ~15-25s vs ~30-45s
- **Visible "stage markers"** in viewer demo (orange ring) communicate the cascaded refinement

### Misses
- **Tencent custom license** — not fully open (commercial use with attribution)
- **Doesn't beat TRELLIS v1/v2 raw visual polish** — geometry is similar to TRELLIS.3 in the viewer demo
- **Larger model than v2.1** — ~8B vs ~4B params
- **Higher VRAM than v2.1** — ~18GB vs ~12GB
- **8K textures need 24GB+ VRAM** — falls back to 4K on lower VRAM
- **No multi-view fusion** — single-image or text only
- **No UV unwrap out of the box** — needs xAtlas or Blender downstream
- **Newer than v2.1** — less battle-tested in production pipelines

### Verdict
A 7/10 alongside TRELLIS v1/v2 and Hunyuan3D-2.1. The 8K PBR support and native text encoder are meaningful improvements for production pipelines. The Tencent license is a constraint for fully-open projects. Doesn't dethrone TRELLIS as the top-tier choice but fills a gap for projects that need the highest texture resolution.

---

## 3. GS-LRM v2 — Multi-Modal Gaussian Splat LRM

**Score: 5/10** — Novel Gaussian splat LRM but limited by splat-native output

### Wins
- **Feedforward splat generation** — no per-scene optimization needed (vs NeRF-based methods)
- **Multi-modal token fusion** — text + image + sparse points in unified architecture (NEW for v2)
- **SH coefficients** — view-dependent appearance for realistic rendering (NEW for v2)
- **256-resolution token grids** — higher resolution than v1's 128
- **Optional mesh extraction** — DMTet-based mesh from splat density (NEW for v2)
- **MIT license** for full commercial use
- **Fast inference** — ~2-5s on RTX 4090 (vs ~30s for pixelSplat + 3DGS pipeline)
- **No GPU optimization needed** — true feedforward unlike Gaussian splat training

### Misses
- **Gaussian splat output** — not native mesh (mesh extraction is best-effort)
- **Sparse-view only** — needs 4+ images for best quality (vs TripoSR's single view)
- **No PBR textures** — splats are colored, not PBR-material'd
- **No native text-to-3D** — text is auxiliary, not primary input (NEW for v2 means text-only works but poorly)
- **No multi-view fusion** — single-image conditioning is the norm
- **Viewer demo positioning issue** — model appears in bottom-right of frame (camera/OrbitControls quirk)
- **Newer than v1** — less battle-tested in production pipelines
- **Mesh extraction is approximate** — DMTet artifacts at boundaries

### Verdict
A 5/10 alongside PartPacker/GET3D/DreamGaussian. GS-LRM v2 is a niche splat-native LRM that fills a meaningful gap for splat-based engines. The MIT license and feedforward architecture are wins, but the lack of PBR materials and the DMTet mesh extraction quality issue limit its utility for traditional game meshes. Best for splat-based pipelines, not traditional mesh pipelines.

---

## Final Ranking

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 | **TRELLIS.3** | **7/10** | Hybrid mesh+splat fallback with MIT license |
| 1 (tie) | **Hunyuan3D-3.0** | **7/10** | 8K PBR + native text + cascaded refinement |
| 3 | **GS-LRM v2** | **5/10** | Novel splat LRM with MIT license |

## Summary by Tier

**7/10 tier (2 new entrants — TRELLIS.3, Hunyuan3D-3.0):**
Both join TRELLIS v1/v2 and Hunyuan3D-2.1 as top-tier high-fidelity PBR options. TRELLIS.3 adds hybrid mesh+splat output; Hunyuan3D-3.0 adds 8K textures and native text encoder. Neither dethrones the existing top tier but both fill meaningful gaps.

**5/10 tier (1 new entrant — GS-LRM v2):**
GS-LRM v2 is a niche splat-native LRM with multi-modal token fusion. The MIT license and feedforward architecture are wins, but the splat-native output limits its utility for traditional game meshes.

## Common Themes Across This Round

1. **All three are MIT-licensed or close to it** — TRELLIS.3 and GS-LRM v2 are MIT; Hunyuan3D-3.0 is Tencent (commercial use with attribution)
2. **All three are 2026-era models** — TRELLIS.3, Hunyuan3D-3.0, GS-LRM v2 all evolve their respective families
3. **All three require downstream post-processing** for game-ready meshes (UV unwrap, PBR baking, mesh cleanup)
4. **Viewer demos use primitives not real output** (same caveat as previous rounds — no GPU/inference)
5. **TRELLIS.3 and Hunyuan3D-3.0 are close to v2/2.1 baselines** — incremental improvements, not dramatic jumps
6. **GS-LRM v2 is fundamentally different** — splat-native vs mesh-native, fills a different niche

## What Would Improve These Skills

1. **TRELLIS.3**: Improve viewer demo to make the starfighter more recognizable from all angles. The hybrid mesh+splat output is novel but the demo geometry undercuts it
2. **Hunyuan3D-3.0**: Add multi-view fusion or document multi-image conditioning for higher fidelity. Single-image or text input only is a constraint
3. **GS-LRM v2**: Fix the viewer demo positioning issue (model in bottom-right of frame). Also improve mesh extraction quality — DMTet artifacts limit utility
4. **All three**: Replace procedural viewers with actual GLB outputs from real inference runs (would need cached samples) to honestly demonstrate fidelity

## Files

```
3d-mesh-design/round7/
├── trellis3/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── hunyuan3d3/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── gslrm2/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
└── EVALUATION.md
```
