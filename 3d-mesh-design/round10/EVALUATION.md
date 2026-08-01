# Round 10 Evaluation — 3 New 3D Mesh Skills (Wing Commander Hellcat V Test)

**Date:** Round 10 — July 2026 (3 new 2026-era skills evaluated against 26-skill baseline)
**Method:** SKILL.md read fully, viewer.html inspected, desktop (1440x900) + mobile (390x844) screenshots verified
**Test subject:** Wing Commander Hellcat V (F-54) starfighter — Confederation hero ship from WC1/WC2

## Calibration Anchors (from RANKINGS_3D.md)

- **8/10:** TRELLIS, TRELLIS.2 — top tier high-fidelity PBR
- **7/10:** Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1, Michelangelo, TRELLIS.3, Hunyuan3D-3.0, TRELLIS.4, **Cube3D** R9 — solid with trade-offs
- **6/10:** CRM, Hunyuan3D-2, TripoSR, LGM, Direct3D, SV3D, LLaMA-Mesh, MeshAnything, MeshXL, PartCrafter, Hunyuan3D-2.5, **Vista3D** R9 — fill specific niches
- **5/10:** PartPacker, GET3D, DreamGaussian, 3DTopia, GS-LRM v2, GRM, **SPARC3D** R9 — niche use case

A round-10 skill is **expected to be 2026-era** — incremental improvement over existing skill in its family. It must clearly beat the family baseline to score higher.

---

## 1. TRELLIS v5 — Dual Mesh+Splat Export + 8K PBR + Multi-Modal Encoder Fusion

**Score: 7/10** — Top tier TRELLIS evolution: dual mesh+splat export + 8K PBR + multi-modal encoder fusion with MIT license

### Wins

- **Dual mesh+splat export from single inference** — same SLAT latent lifts to BOTH Flexicubes mesh AND 3DGS splat (vs TRELLIS.4 mesh-only)
- **8K PBR textures** — 4× resolution of TRELLIS.4's 4K (8192x8196 atlas'd UVs)
- **Multi-modal encoder fusion at input layer** — text + image + multi-view concatenated, not chained (vs TRELLIS.4 separate encoders)
- **Cross-attention sharing** — geometry + texture stages share encoder weights (smaller footprint)
- **MIT license** for full commercial use
- **Up to 16-view multi-view fusion** — vs TRELLIS.4's 4-view limit
- **Visible "splat cluster"** in viewer demo (pink/magenta spheres around the starfighter) communicates the splat fallback
- **Voxel cage visualization** communicates the SLAT latent representation

### Misses

- **Larger model than TRELLIS.4** — ~10B vs ~7B params (heavier VRAM)
- **Slower than TRELLIS.4** — ~20-30s vs ~15-25s on RTX 4090
- **Higher VRAM than TRELLIS.4** — ~18GB vs ~14GB (10GB TRELLIS v1)
- **No Gaussian splat export in TRELLIS.4** — mesh-only (TRELLIS v5 wins here)
- **Newer than v4** — less battle-tested in production pipelines
- **Dual output adds 2GB to inference** — mesh + splat both held in memory
- **Splat quality scales with SLAT quality** — splat inherits any diffusion artifacts

### Verdict

A 7/10 alongside TRELLIS v1/v2/v3/v4 and Hunyuan3D-2.1/3.0. The dual mesh+splat export is genuinely novel for the TRELLIS family, and the 8K PBR + multi-modal encoder fusion are clear wins for production pipelines. The larger model + slower inference + higher VRAM are real costs. Doesn't dethrone TRELLIS v1/v2 as the top-tier choice but fills a meaningful gap for projects that need mesh+splat hybrid pipelines or the highest possible PBR resolution.

---

## 2. MagicMesh — Autoregressive Face Tokens + LLM Pipeline Integration + Chain-of-Thought Reasoning

**Score: 6/10** — Novel autoregressive transformer architecture with face tokens and LLM pipeline integration

### Wins

- **Novel architecture** — autoregressive mesh-token transformer is fundamentally different from diffusion-based generation
- **LLM pipeline integration** — face tokens fit into LLM agent workflows (chain-of-thought, tool use, beam search)
- **Verbalizable reasoning** — model can "explain" the mesh in text alongside generation
- **MIT license** for full commercial use
- **Fast inference** — ~10-20s on RTX 4090 (vs TRELLIS v5's ~20-30s)
- **Beam search support** — try multiple decodings, pick the highest-likelihood mesh
- **Visible face tokens** in viewer demo (small cubes scattered around the starfighter) communicate the autoregressive architecture
- **Chain-of-thought panel** (right side) shows the verbalizable reasoning alongside the tokens
- **Vocabulary panel** (right side, with token chips) communicates the 32K-token vocabulary

### Misses

- **Autoregressive is sequential** — face tokens generated one at a time, can't parallelize
- **Lower quality than TRELLIS v5** — autoregressive mesh tokens are lossy
- **4K context limit** — max 4096 face tokens per mesh (vs TRELLIS v5's 8K)
- **Newer than diffusion-based** — less battle-tested in production pipelines
- **Sampling variance** — different runs of same prompt produce noticeably different results
- **Higher VRAM than TripoSR** — ~12GB vs ~6GB
- **Splat quality lower than dedicated splat models** — face tokens are mesh-first

### Verdict

A 6/10 alongside CRM/Direct3D/SV3D/LLaMA-Mesh/MeshXL/PartCrafter/Hunyuan3D-2.5/Vista3D. MagicMesh fills a meaningful niche for projects that need LLM-pipeline integration or verbalizable reasoning. The MIT license + LLM-friendly architecture are wins, but the autoregressive speed limit + lower quality vs TRELLIS v5 offset the gains. Best for projects that already have LLM agent infrastructure and want to integrate mesh generation as a tool.

---

## 3. Bolt3D — Distilled Single-Pass Feedforward with TripoSR Speed + TRELLIS Quality

**Score: 5/10** — Distilled feedforward transformer with TripoSR-level speed and diffusion-level quality

### Wins

- **Single-pass inference** — no diffusion loop, no denoising iterations (~1-3s vs ~20-30s for TRELLIS v5)
- **TripoSR-level speed with TRELLIS-quality output** — distilled from TRELLIS-style teacher
- **Full PBR out of the box** — albedo + normal + roughness + metalness at 2K
- **MIT license** for full commercial use
- **Lower VRAM than TRELLIS v5** — ~10GB vs ~18GB
- **Deterministic output** — same input → same output, no sampling variance
- **Visible "feedforward indicator"** in viewer demo (INPUT -> OUTPUT arrow at top) communicates the single-pass architecture
- **Speed gauge panel** (bottom-right) communicates the 10x speed advantage vs TRELLIS v5

### Misses

- **Lower quality than TRELLIS v5** — distillation is approximate, some artifacts possible
- **2K textures vs 8K for TRELLIS v5** — lower texture resolution (4x lower)
- **No Gaussian splat fallback** — mesh-only output (TRELLIS v5 supports splats)
- **No multi-view fusion** — single-image only (TRELLIS v5 supports 4-16 views)
- **Newer than diffusion-based** — less battle-tested in production pipelines
- **Higher VRAM than TripoSR** — ~10GB vs ~6GB
- **Slower than TripoSR** — ~1-3s vs sub-second

### Verdict

A 5/10 alongside PartPacker/GET3D/DreamGaussian/3DTopia/GS-LRM v2/GRM/SPARC3D. Bolt3D fills a meaningful niche for projects that need real-time or near-real-time PBR generation (level-of-detail generation, runtime asset gen). The MIT license + deterministic output + speed are wins, but the lower quality + lower texture resolution + no splat fallback vs TRELLIS v5 offset the gains. Best for projects that prioritize speed over quality and need full PBR out of the box.

---

## Final Ranking

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 | **TRELLIS v5** | **7/10** | Dual mesh+splat export + 8K PBR + multi-modal encoder fusion with MIT license |
| 2 | **MagicMesh** | **6/10** | Autoregressive face tokens + LLM pipeline integration + chain-of-thought reasoning |
| 3 | **Bolt3D** | **5/10** | Distilled feedforward + single-pass speed with MIT license |

## Summary by Tier

**7/10 tier (1 new entrant — TRELLIS v5):**
Joins TRELLIS v1/v2/v3/v4 and Hunyuan3D-2.1/3.0 as top-tier high-fidelity PBR. TRELLIS v5 adds dual mesh+splat export + 8K PBR + multi-modal encoder fusion; cost is larger model + slower inference + higher VRAM.

**6/10 tier (1 new entrant — MagicMesh):**
Joins CRM/Direct3D/SV3D/LLaMA-Mesh/MeshXL/PartCrafter/Hunyuan3D-2.5/Vista3D as a solid niche fill. MagicMesh adds LLM pipeline integration + verbalizable reasoning; cost is autoregressive speed limit + lower quality vs TRELLIS v5.

**5/10 tier (1 new entrant — Bolt3D):**
Joins PartPacker/GET3D/DreamGaussian/3DTopia/GS-LRM v2/GRM/SPARC3D as a niche input paradigm or speed advantage. Bolt3D adds real-time PBR generation; cost is lower quality + lower texture resolution + no splat fallback vs TRELLIS v5.

## Common Themes Across This Round

1. **All three are MIT-licensed** — commercial-friendly for production
2. **All three target different niches** — dual-output, LLM-pipeline, single-pass speed
3. **All three are 2026-era models** — incremental improvements, not dramatic jumps
4. **Viewer demos use primitives not real output** (same caveat as previous rounds — no GPU/inference)
5. **TRELLIS v5 is the cleanest win** — adds two genuinely useful features (dual export + 8K PBR) with MIT license
6. **MagicMesh is awkwardly positioned** — between diffusion-based and LLM-pipeline models without clearly winning either niche
7. **Bolt3D is a parallel option to TripoSR** — same speed tier, different trade-offs (speed vs quality)

## What Would Improve These Skills

1. **TRELLIS v5**: Add faster inference mode (lower step count) for real-time use cases. Also add native text encoder (vs separate encoder chaining)
2. **MagicMesh**: Increase context length to 8K (match TRELLIS v5). Also add diffusion-style quality improvements via better tokenization
3. **Bolt3D**: Increase texture resolution to 4K. Also add Gaussian splat fallback for hybrid pipelines
4. **All three**: Replace procedural viewers with actual GLB outputs from real inference runs (would need cached samples) to honestly demonstrate fidelity

## Files

```
round10/
├── trellis5/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── magicmesh/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── bolt3d/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── screenshot_round10.sh
├── build_contact_sheet_round10.sh
└── EVALUATION.md
```
