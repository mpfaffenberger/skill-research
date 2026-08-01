# Round 4 Evaluation — 3 New 3D Mesh Skills

**Date:** Round 4 — 3 new skills evaluated against 14-skill baseline
**Method:** SKILL.md read fully, viewer.html inspected, desktop + mobile screenshots verified

## Calibration Anchors (from RANKINGS_3D.md)

- **8/10:** TRELLIS (best overall)
- **7/10:** Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1 — must clearly beat these to score higher
- **6/10:** CRM, Hunyuan3D-2, TripoSR, LGM, Direct3D, SV3D — solid with trade-offs
- **5/10:** PartPacker — niche use case

A 7/10 must either: (a) match existing capability with cleaner licensing, OR (b) fill a meaningful gap (text-to-3D, PBR, VRAM, speed).

---

## 1. 3DTopia — Text-to-3D Diffusion (DMTet Decoder)

**Score: 5/10** — Niche: novel DMTet decoder undermined by research-only license and weak differentiation

### Wins
- **DMTet decoder is genuinely novel** among open-weight text-to-3D models — Deep Marching Tetrahedra predicts tetrahedra occupancy + vertex offsets directly, giving cleaner topology than vanilla marching cubes
- **Pure text-to-3D native** with CLIP-conditioned latent diffusion over triplane features (no reference image needed)
- **Strong documentation**: clear when-to-use/skip, honest about VRAM (~12GB) and limitations, includes guidance_scale=7.5 calibration with warnings about <5 or >10
- **Visual demo fits the prompt** — wooden crate with iron corner straps + nail heads matches "wooden crate with iron corners" perfectly
- **Diffusion-based** is more stable than autoregressive (LLaMA-Mesh) for text-to-3D

### Misses
- **Custom research-use license** disqualifies it for production commercial games alongside MIT/Apache 7/10 skills
- **No PBR textures out of the box** — basic albedo only, while competitors like Hunyuan3D-2.1 deliver full PBR pipelines
- **Lower fidelity than TRELLIS/Hunyuan3D-2.1** — triplane-based diffusion has resolution limits
- **Same VRAM tier (~12GB) as Hunyuan3D-2** but without the PBR payoff
- **Single-stage generation** — no cascaded refinement like CRM/Direct3D
- **Code example imports look speculative** — `DMTetMeshGenerator.from_pretrained("3DTopia/3DTopia")` may not match actual repo module structure

### Verdict
A genuinely interesting technical contribution (DMTet for mesh extraction) but undermined by research-only license and weak real-world differentiation vs Hunyuan3D-2.1 which already dominates text-to-3D with PBR + better speed.

---

## 2. LLaMA-Mesh — Autoregressive Mesh Tokens

**Score: 6/10** — Solid niche: unique LLM-integration value, but geometry-only and slow

### Wins
- **Genuinely unique architecture** — LLaMA-3.1-8B treating mesh vertices as language tokens is the most novel approach in this round
- **LLaMA-pipeline integration** — same architecture as LLaMA-3.1 means chain-of-thought mesh generation alongside chat completions (verbalizable reasoning)
- **Lowest VRAM footprint** among open-weight 3D models via GGUF Q5_K_M (~6GB) — significantly better than Hunyuan3D-2.1's ~12GB
- **GGUF quantization path** is well-documented (`llama-server -m LLaMA-Mesh-Q5_K_M.gguf`) for low-VRAM deployment
- **Honest gotchas**: notes Y-up vs Z-up, duplicate vertex cleanup, coordinate system differences for Unity/Unreal/Godot
- **Visual demo reinforces concept**: `flatShading: true` on chest geometry communicates "low-poly token output"

### Misses
- **Geometry-only output** — no textures, no UVs, no materials; competes with full PBR pipelines from Hunyuan3D-2.1 and TRELLIS
- **Manual cleanup required** — duplicate vertices, flipped normals, non-manifold edges (explicitly acknowledged in SKILL.md)
- **LLaMA-3.1 community license** has 700M MAU restriction — restrictive for large-scale commercial products
- **Slow inference** — autoregressive token generation is sequential, no diffusion parallelism
- **Lower fidelity than TRELLIS/Hunyuan3D-2** — autoregressive mesh tokens are inherently lossy
- **Code example references `ObjTokenizer`** that may not exist as a separate package — speculative import structure

### Verdict
Real value for LLM-pipeline integration and low-VRAM scenarios, but the geometry-only constraint + slow autoregressive inference vs full PBR pipelines keeps it below the 7/10 tier. Best suited for prototypes or text-to-mesh conversational workflows, not production game assets.

---

## 3. Michelangelo — Aligned Triplane + Full PBR

**Score: 7/10** — High-fidelity PBR alternative with text+image dual conditioning and clear license

### Wins
- **Full PBR pipeline out of the box**: albedo + normal + metallic + roughness maps (4K capable at `texture_resolution=2048`) — same tier as Hunyuan3D-2.1
- **Dual text + image conditioning** in a single model — Hunyuan3D-2.1 is text-only, Hunyuan3D-2 supports image but less cleanly
- **LGPL-3.0 license** is open with explicit "Game assets using outputs are unaffected" — clearer than Hunyuan3D-2.1's Tencent custom license and avoids Apple Research restrictions
- **No Apple Research / Tencent restrictions** — explicit win the SKILL.md calls out vs Direct3D/SF3D (Apple) and Hunyuan3D-2 (Tencent)
- **High geometric fidelity** competitive with TRELLIS and Hunyuan3D-2.1 per SKILL.md claims
- **Strong documentation**: clear when-to-use/skip, both pip and git installation paths, explicit `enable_model_cpu_offload()` for VRAM-constrained setups
- **Visual demo effectively shows PBR intent** — helmet shell with brass goggles + visor band demonstrates the full PBR stack (metallic 0.45 + roughness 0.55)

### Misses
- **LGPL-3.0 is copyleft** — derivatives of the model must also be LGPL (only an issue if redistributing the model itself, not game assets)
- **VRAM-hungry (~12GB)** — same tier as Hunyuan3D-2 but not game-changing vs alternatives
- **Slower than SF3D/TripoSR** (~30-60s) — Hunyuan3D-2.1 is now ~20s, so Michelangelo loses on speed
- **No built-in UV unwrap** — needs downstream work in Blender, while SF3D delivers UVs out of the box
- **Struggles with thin structures** (antennas, wires, chains) — acknowledged limitation
- **Single-view conditioning** — no multi-view fusion like InstantMesh or SV3D

### Verdict
Closest competitor to Hunyuan3D-2.1 with comparable PBR pipeline, dual text+image input, and a clearer license story (LGPL-3.0 with explicit game-asset carve-out vs Tencent custom). Slightly slower and VRAM-heavier, but the dual-conditioning angle is a genuine differentiator. Earns 7/10 alongside the other high-fidelity PBR options.

---

## Final Ranking

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 (tie) | **Michelangelo** | **7/10** | Full PBR + text/image dual input + clear LGPL-3.0 — competitive with Hunyuan3D-2.1 |
| 2 (tie) | **LLaMA-Mesh** | **6/10** | Unique LLM-integration value, but geometry-only and slow |
| 3 | **3DTopia** | **5/10** | Novel DMTet decoder but research-use license is disqualifying |

## Summary by Tier

**7/10 tier (1 new entrant — Michelangelo):**
Michelangelo joins Hunyuan3D-2.1 as a high-fidelity PBR option with text+image conditioning and a cleaner license than Tencent's custom terms.

**6/10 tier (1 new entrant — LLaMA-Mesh):**
LLaMA-Mesh is the most architecturally novel model in the round but limited to geometry-only. Worth knowing for LLM-pipeline integration use cases.

**5/10 tier (1 new entrant — 3DTopia):**
3DTopia's DMTet approach is technically interesting but the research-use license and lack of PBR keep it niche.

## Common Themes Across This Round

1. **All three are text-to-3D** — none support image input (3DTopia) or are dual-mode (Michelangelo is the exception)
2. **License quality varies widely**: LGPL-3.0 (Michelangelo) > LLaMA-3.1 community (LLaMA-Mesh) > research-use (3DTopia)
3. **All three acknowledge lower fidelity than TRELLIS/Hunyuan3D-2.1** — none dethrone the top tier
4. **Viewer demos use primitives not real output** (same caveat as Round 3 — no GPU/inference)
5. **Code examples remain partially speculative** — `DMTetMeshGenerator`, `ObjTokenizer`, and module names may not match actual repo structures

## What Would Improve These Skills

1. **3DTopia**: Clarify the actual license (NeurIPS 2024 paper + code may be more permissive than "research-use"). If Apache or MIT, this would jump to 7/10 immediately.
2. **LLaMA-Mesh**: Add PBR-aware extension or document post-processing pipeline to add albedo textures downstream. The geometry-only constraint is the biggest gap.
3. **Michelangelo**: Add built-in UV unwrap (or document a recommended post-process) — SF3D already wins this for game pipelines.
4. **All three**: Replace procedural viewers with actual GLB outputs from real inference runs (would need cached samples) to honestly demonstrate fidelity.
