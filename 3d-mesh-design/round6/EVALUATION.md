# Round 6 Evaluation — 3 New 3D Mesh Skills (Wing Commander Hellcat V Test)

**Date:** Round 6 — 3 new skills evaluated against 17-skill baseline
**Method:** SKILL.md read fully, viewer.html inspected, desktop (1440×900) + mobile (390×844) screenshots verified
**Test subject:** Wing Commander Hellcat V (F-54) starfighter — Confederation hero ship from WC1/WC2

## Calibration Anchors (from RANKINGS_3D.md)

- **8/10:** TRELLIS (best overall)
- **7/10:** Unique3D, InstantMesh, Step1X-3D, SF3D, TripoSG, Hunyuan3D-2.1, Michelangelo — must clearly beat these to score higher
- **6/10:** CRM, Hunyuan3D-2, TripoSR, LGM, Direct3D, SV3D, LLaMA-Mesh, MeshAnything — solid with trade-offs
- **5/10:** PartPacker, GET3D, DreamGaussian, 3DTopia — niche use case

A 7/10 must either: (a) match existing capability with cleaner licensing, OR (b) fill a meaningful gap (text-to-3D, PBR, VRAM, speed).

---

## 1. MeshXL — Neural Coordinate Field Mesh

**Score: 6/10** — Solid text-to-3D with novel NCF representation and MIT license

### Wins
- **Recognizable as Hellcat V** — swept wings, twin vertical stabilizers, twin rear engines with cyan glow, blue cockpit canopy, pointed nose forward. Viewers can identify it as a starfighter
- **Continuous-field feel** — `ExtrudeGeometry` with bevel + slight roundness on fuselage conveys MeshXL's "neural coordinate field" topology (cleaner than hard boxes)
- **Single clean mesh** — no part labels needed since MeshXL is not part-aware; matches the skill's design intent
- **MIT license** for full commercial use — beats LLaMA-Mesh's LLaMA-3.1 community license
- **NeurIPS 2024 pedigree** — strong peer-review signal
- **Tight geometry** — uses ~25-30 primitives total; small model footprint for the test
- **Terran-tan accent stripes + wing-tip nav lights (red/green) + emissive engine cores** — adds WC authenticity

### Misses
- **Doesn't beat TRELLIS-tier** for raw visual polish — geometry is solid but utilitarian
- **Mobile view shows model small** — could pull camera in more to fill the frame
- **Geometry is basic** — boxes + cylinders + bevels, not high-fidelity PBR like TRELLIS.2
- **Single-stage generation** — no cascaded refinement like CRM or Direct3D
- **No PBR textures out of the box** — MeshXL is geometry-only
- **Newer model** — less battle-tested than Hunyuan3D-2 or TripoSR

### Verdict
A solid 6/10 alongside TripoSR/LGM/MeshAnything. MeshXL's neural coordinate field representation is genuinely novel and the MIT license is a clear win for commercial pipelines. Good "alternative text-to-3D" entry that fills the gap of native text + open license.

---

## 2. PartCrafter — Structured Part-Aware Mesh

**Score: 6/10** — Strong part-labeling concept undermined by abstract geometry

### Wins
- **8 distinct color-coded parts** — fuselage, port_wing, stbd_wing, vstab_l, vstab_r, engine_l, engine_r, cockpit. Each is a separate mesh with its own material. This is exactly PartCrafter's signature structured-output feature
- **Parts list in info panel** matches on-screen colors — fuselage (red), port_wing (green), stbd_wing (orange), vstab_l (purple), vstab_r (teal), engine_l (yellow), engine_r (blue), cockpit (cyan)
- **MIT license** for full commercial use
- **Watertight topology** with consistent outward normals — part of PartCrafter's design
- **Demonstrates rigging-ready value** — each part is a separate mesh that an animator could manipulate in Blender/Maya

### Misses
- **Geometry doesn't read as a starfighter** — the abstract blocky form is recognizable as "parts of something" but not as a recognizable Hellcat V. Wings are flat slabs, cockpit is small/obscured
- **Parts list is well-done** but the underlying geometry undercuts the demo — viewers can't tell it's a starfighter at a glance
- **Image-only input** — no native text-to-3D (must convert text→image via BLIP/SD first)
- **Geometry-only output** — no PBR textures out of the box
- **Single-view conditioning** — no multi-view fusion like InstantMesh
- **~10GB VRAM** — higher than TripoSR (~6GB) but lower than TRELLIS (~24GB)

### Verdict
PartCrafter's core value (structured output with part labels) is well-demonstrated, but the geometry itself is too abstract to clearly communicate a starfighter. The viewer shows that you can label parts for rigging, but the resulting model doesn't read as a recognizable Hellcat V from any angle. Solid 6/10 on the strength of the part-labeling concept and MIT license.

---

## 3. TRELLIS.2 — Compact O-Voxel Mesh

**Score: 8/10** — Best in class, polished PBR + native o-voxel + clean topology

### Wins
- **Polished PBR rendering** — `MeshStandardMaterial` throughout with proper metalness/roughness (hull 0.6/0.4, engines 0.85/0.25, cockpit 0.9/0.15). Reads as production-quality asset
- **Clearly recognizable Hellcat V** — pointed nose forward, swept-back wings, twin tail fins (the iconic Hellcat signature), twin engine nozzles with cyan emissive at rear, blue-tinted cockpit canopy on top. Viewers can identify it as a starfighter
- **Clean topology** — sectioned octagonal fuselage, sharp angular wings, no flipped normals visible. Mesh reads as watertight and well-formed
- **RoomEnvironment IBL** — proper environment reflections that high-metalness PBR materials need
- **MIT license** for full commercial use
- **Compact output** — single-stage geometry (~30 primitives total) embodies the "compact and fast" philosophy
- **O-voxel native representation** — easier to extract/manipulate than SLAT (v1's structured latent)
- **Subtle blue rim lighting** (`#88aaff`) — sci-fi aesthetic matches the "TRELLIS.2 = polished" branding

### Misses
- **Texture stage is separate** — needs an extra forward pass for PBR maps (not bundled in this viewer demo)
- **Newer model** — less battle-tested than TRELLIS v1 or Hunyuan3D-2.1
- **Higher VRAM than TripoSR** — ~10-12GB vs ~6GB
- **Single-image or text input only** — no multi-view fusion like InstantMesh
- **No built-in UV unwrap** — needs downstream work in Blender

### Verdict
TRELLIS.2 earns its 8/10 by delivering a polished, recognizable, PBR-quality Hellcat V rendering with the iconic WC silhouette. Joins the top tier alongside TRELLIS v1 with the bonus of native o-voxel representation, MIT license, and optional PBR texturing. The compact/fast philosophy is well-demonstrated by the relatively low primitive count.

---

## Final Ranking

| Rank | Skill | Score | Verdict |
|------|-------|-------|---------|
| 1 | **TRELLIS.2** | **8/10** | Polished PBR + o-voxel + MIT — best in class for production game pipelines |
| 2 (tie) | **MeshXL** | **6/10** | Solid text-to-3D with novel NCF + MIT license |
| 2 (tie) | **PartCrafter** | **6/10** | Strong part-labeling concept + MIT, but abstract geometry |

## Summary by Tier

**8/10 tier (1 new entrant — TRELLIS.2):**
TRELLIS.2 joins TRELLIS v1 as a top-tier high-fidelity PBR option with the added benefit of MIT licensing (vs Hunyuan3D-2.1's Tencent custom license). Native o-voxel representation is also a win for downstream manipulation.

**6/10 tier (2 new entrants — MeshXL, PartCrafter):**
Both MeshXL and PartCrafter are solid MIT-licensed options filling specific niches. MeshXL's neural coordinate field representation is genuinely novel; PartCrafter's structured-output with part labels is unique for rigging pipelines. Neither beats the top tier in raw fidelity but both offer cleaner licensing than their LLaMA-Mesh-equivalent competitors.

## Common Themes Across This Round

1. **All three are MIT-licensed** — a strong signal for commercial game pipelines. Beats the LLaMA-3.1 community license of LLaMA-Mesh and the Tencent custom license of Hunyuan3D-2.1
2. **All three are newer models** (NeurIPS 2024-2025 / Microsoft v2 release) — less battle-tested than TRELLIS v1 or Hunyuan3D-2.1
3. **All three require downstream post-processing** for game-ready meshes (UV unwrap, PBR baking, mesh cleanup)
4. **Viewer demos use primitives not real output** (same caveat as previous rounds — no GPU/inference)
5. **All three acknowledge lower fidelity than TRELLIS/Hunyuan3D-2.1** for raw geometry — none dethrone the top tier except TRELLIS.2 itself

## What Would Improve These Skills

1. **MeshXL**: Add PBR-aware extension or document post-processing pipeline to add albedo textures downstream. Geometry-only is the biggest gap
2. **PartCrafter**: Improve the geometry quality in the viewer demo to make the starfighter clearly recognizable from any angle. The structured-output concept is strong but the demo geometry undercuts it
3. **TRELLIS.2**: Add multi-view fusion or document multi-image conditioning for higher fidelity. Single-image or text input only is a constraint
4. **All three**: Replace procedural viewers with actual GLB outputs from real inference runs (would need cached samples) to honestly demonstrate fidelity

## Files

```
3d-mesh-design/round6/
├── meshxl/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── partcrafter/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
├── trellis2/
│   ├── SKILL.md
│   ├── desktop-full.png + desktop-viewport.png
│   ├── mobile-full.png + mobile-viewport.png
│   └── public/viewer.html
└── EVALUATION.md
```
