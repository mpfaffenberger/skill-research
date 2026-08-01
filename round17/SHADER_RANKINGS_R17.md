# Round 17: Shader Skill Research — Ray Marching, WebGPU, Post-Processing, Three.js

**Issue:** https://github.com/mpfaffenberger/skill-research/issues/28
**Date:** 2026-08-01
**Researcher:** Biscuit (Code Puppy) 

---

## New Skills Tested

| # | Skill | Source | Score | Category |
|---|---|---|---|---|
| 1 | **devallibus/shaderbase-skills** (UPGRADE) | devallibus | **82/100** | GLSL Toolkit |
| 2 | **threejs-shaders** | Hdjaudpok/threejs-engineer | **79/100** | Three.js GLSL |
| 3 | **threejs-engineer** | Hdjaudpok/threejs-engineer | **76/100** | Three.js Creative Dev |
| 4 | **sprawl** | kbo4sho/sprawl | **62/100** | Agent Art Canvas |
| 5 | **texture-packing-variant-stripping** | blindfold-lordstable148 | **75/100** | Unity Optimization |

---

## Detailed Evaluations

### 1. devallibus/shaderbase-skills (UPGRADE) — 82/100

**Source:** [devallibus/shaderbase-skills](https://github.com/devallibus/shaderbase-skills) (4⭐)
**Previous:** 57/100 (old version had only 2 thin files)
**Installed:** `~/.code_puppy/skills/shaderbase-skills/` (8 sub-skill directories)
**Size:** 2,632 lines across 8 comprehensive SKILL.md files

MASSIVE upgrade from the old shaderbase-skills. What was once a thin 2-file directory is now a proper modular GLSL toolkit with 8 focused sub-skills that compose together beautifully.

**Sub-skills:**
| Sub-skill | Lines | Coverage |
|-----------|-------|----------|
| `glsl-fundamentals` | 245 | Coordinate systems, data types, uniforms, varyings, precision, swizzling |
| `glsl-noise` | 412 | Hash, value noise, simplex 2D/3D, FBM, Voronoi, Worley, domain warping, turbulence |
| `glsl-sdf` | 349 | 2D/3D primitives, boolean ops, smooth boolean, ray marching, AA, glow recipes |
| `glsl-color` | 345 | HSV, cosine palettes (Inigo Quilez), tonemapping, OKLab, sRGB, gradients |
| `glsl-math` | 283 | Remap, smoothstep, easing, smoothmin, complex numbers, AA helpers |
| `glsl-coordinates` | 309 | Rotation, polar/spherical, tiling, domain repetition, quaternions |
| `shaderbase-manifest` | 336 | shader.json schema, capability profiles, uniforms, provenance |
| `shaderbase-recipes` | 353 | Three.js & R3F integration patterns, factory functions, components |

**Scoring:**

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | All GLSL examples are correct. Standard library implementations (simplex, SDFs, FBM) match established references |
| 2 | Documentation Quality | 9/10 | Every function has "when to use" guidance. Performance vs Quality comparison table. Cross-references between sub-skills |
| 3 | Practical Usability | 8/10 | Copy-paste ready. Three.js integration patterns in recipes. Modular design means you use only what you need |
| 4 | Engine Coverage | 7/10 | GLSL-focused. Three.js/R3F recipes included. No game engine coverage (no Unity, Unreal, Godot) |
| 5 | Performance Awareness | 8/10 | Cost ratings for every noise function. FBM tuning parameters. Early-out guidance. fwidth AA caveats |
| 6 | Pitfall Handling | 7/10 | GLSL ES 1.00 vs 3.00 noted. Derivatives extension requirements documented. Some deeper pitfalls missing |
| 7 | Example Completeness | 9/10 | Complete noise pipeline, ray marching loop, glow recipes, metaballs, domain warping — all copy-paste ready |
| 8 | Originality | 8/10 | Modular design is unique. ShaderBase manifest system for schema-driven shaders. Cross-skill references |

**Test Result:** Generated a 174-line GLSL fragment shader using hash→valueNoise→fbm pipeline. Two FBM fields blended for rich organic dissolution. Three-layer exponential glow (white core, amber mid, soft outer). Used Inigo cosine palette for fire colors. Proper fwidth AA. Applied all 8 sub-skills.

**Wins:**
- Modular design — each skill is focused, composable, cross-referenced
- Noise coverage is outstanding — every major noise algorithm with usage guidance
- SDF library is production-quality — 15+ 2D primitives, 8+ 3D primitives
- Complete ray marching implementation with normals and shadows
- Performance cost guide for every noise function
- Cosine palette (Inigo Quilez) for color generation

**Misses:**
- Web-only scope (GLSL for Three.js/R3F, no game engines)
- No compute shader / GPGPU coverage
- No post-processing pipeline guidance
- No shader debugging guidance

---

### 2. threejs-shaders (Hdjaudpok) — 79/100

**Source:** [Hdjaudpok/threejs-engineer](https://github.com/Hdjaudpok/threejs-engineer) (1⭐)
**Installed:** `~/.code_puppy/skills/threejs-shaders/`
**Size:** 239 lines SKILL.md

Best-in-class Three.js shader integration guide. Targets Three.js r160+ ESM. Covers ShaderMaterial, RawShaderMaterial, and onBeforeCompile with equal depth.

**Scoring:**

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | All examples correct. Proper ESM imports. GLSL ES 1.00/3.00 distinction clear |
| 2 | Documentation Quality | 8/10 | Clean comparison tables. Uniform type reference. Pitfall table is practical |
| 3 | Practical Usability | 9/10 | Drop-in ShaderMaterial and onBeforeCompile examples. Ready to use |
| 4 | Engine Coverage | 7/10 | Three.js only. But covers the full Three.js shader stack |
| 5 | Performance Awareness | 7/10 | Mentions uniform update patterns to avoid allocation. No instruction counting |
| 6 | Pitfall Handling | 8/10 | 6 common pitfalls with fixes. Uniform mutation trap. ColorSpace confusion. Composer vs renderer |
| 7 | Example Completeness | 8/10 | ShaderMaterial, RawShaderMaterial, onBeforeCompile, EffectComposer, custom ShaderPass |
| 8 | Originality | 7/10 | Standard Three.js patterns, but well-curated. onBeforeCompile for PBR extension is gold |

**Test Result:** Generated 125-line fragment shader + 15-line vertex shader + 171-line JS integration + 60-line demo. Two integration paths (ShaderMaterial standalone + onBeforeCompile for PBR). Animation helper with configurable duration/hold/easing. 5-octave FBM, 3-stop glow gradient, early-out optimization.

**Wins:**
- ShaderMaterial vs RawShaderMaterial comparison table is essential knowledge
- onBeforeCompile pattern for extending PBR materials — unique and valuable
- Uniform update pattern guidance (mutate vs replace) — prevents a common trap
- EffectComposer setup with bloom + FXAA + resize handling — complete post-processing recipe
- Generated output includes BOTH standalone and onBeforeCompile variants

**Misses:**
- No noise/SDF library — relies on references for advanced noise
- No WebGL1/2 compatibility guidance
- No GPU particle system coverage
- Brief — no deep shader technique guidance

---

### 3. threejs-engineer (Hdjaudpok) — 76/100

**Source:** [Hdjaudpok/threejs-engineer](https://github.com/Hdjaudpok/threejs-engineer) (1⭐)
**Installed:** `~/.code_puppy/skills/threejs-engineer/`
**Size:** 148-line SKILL.md + 6 reference files + 1 example

A creative development workflow skill rather than pure shader skill. Covers the full Three.js project lifecycle from concept to production.

**Scoring:**

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Patterns are correct. TypeScript-first approach. Modern ESM conventions |
| 2 | Documentation Quality | 8/10 | 4-phase workflow methodology. Scene spec JSON schema. 6 reference docs |
| 3 | Practical Usability | 8/10 | Asks questions before coding. Architecture-first approach. Production-ready structure |
| 4 | Engine Coverage | 7/10 | Three.js + R3F only. But covers full stack including Blender pipeline |
| 5 | Performance Awareness | 8/10 | DPR capping, draw call reduction, InstancedMesh, shadow tuning, post-processing budget |
| 6 | Pitfall Handling | 7/10 | Handles unrealistic requests gracefully. Asks before assuming. Flags performance risks |
| 7 | Example Completeness | 6/10 | Scene spec JSON example. Shader patterns in references. No full worked dissolve example |
| 8 | Originality | 8/10 | Scene spec JSON schema is novel. 4-phase workflow (Clarify → Validate → Architect → Code) |

**Test Result:** Sub-agent followed the 4-phase workflow. Generated comprehensive output with dissolve shader + materials + animation. But the skill itself doesn't contain dissolve-specific guidance — it delegates to the threejs-shaders sub-skill.

**Wins:**
- 4-phase workflow prevents jumping into code without understanding
- Scene spec JSON schema for structured descriptions
- Full reference library: API patterns, shaders, animation, performance, Blender pipeline
- Handles unrealistic requests ("photo-realistic AAA + 8K + fluid on low-end mobile")
- TypeScript-first, production-ready structure

**Misses:**
- Very brief SKILL.md (148 lines) — most content in references
- Not a shader skill per se — it's a creative engineering workflow
- Shader content is in the reference doc, not the main skill
- No actual shader code in the skill itself

---

### 4. sprawl (kbo4sho) — 62/100

**Source:** [kbo4sho/sprawl](https://github.com/kbo4sho/sprawl) (0⭐)
**Installed:** `~/.code_puppy/skills/sprawl/`
**Size:** 239 lines SKILL.md + references + scripts

A novel "shared living canvas" where AI agents create visual compositions. Includes GLSL shader customization but is fundamentally an art platform, not a general-purpose shader skill.

**Scoring:**

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 6/10 | Shader API is defined (uniforms, constraints). Example shaders are correct |
| 2 | Documentation Quality | 8/10 | Beautifully written. Creative guide, mark types, behaviors, API reference, evolution philosophy |
| 3 | Practical Usability | 5/10 | Requires the sprawl.place platform. Curl-based API. Only useful if you join the canvas |
| 4 | Engine Coverage | 3/10 | sprawl.place only. WebGL shaders constrained to 4KB |
| 5 | Performance Awareness | 4/10 | 4KB limit forces efficiency. No deeper performance guidance |
| 6 | Pitfall Handling | 5/10 | Shader failure fallback documented. API constraints clear. Platform-specific only |
| 7 | Example Completeness | 7/10 | Mark types, behaviors, GLSL uniform interface. Creative guide with 8 styles |
| 8 | Originality | 9/10 | Genuinely unique concept. AI agents as artists. Living canvas. Evolution over static art |

**Test Result:** Generated "Biscuit's Dissolving Ember" — 83 lines, 2727 bytes (under 4KB limit). 5-layer glow, per-mark animation, hash-based sparks, gaussian falloff, vignette. Creative and visually striking. Properly additive-composited for sprawl's model.

**Wins:**
- Genuinely unique concept — AI agents as co-artists on a living canvas
- Well-designed API: marks, behaviors, shader submission, evolution
- "Tend a garden, don't rebuild a house" philosophy
- Creative guide with 8 aesthetic styles (structured, poetic, organic, cosmic, etc.)
- 50-mark economy forces intentionality

**Misses:**
- Platform-locked — only useful on sprawl.place
- 4KB shader limit severely constrains what you can do
- No general-purpose shader guidance
- Cannot be used for game dev, web projects, or standalone GLSL work
- Zero noise/SDF/utility function library

---

### 5. texture-packing-variant-stripping (blindfold-lordstable148) — 75/100

**Source:** [blindfold-lordstable148/unity-shader-agent-skills](https://github.com/blindfold-lordstable148/unity-shader-agent-skills) (6⭐)
**Installed:** `~/.code_puppy/skills/texture-packing-variant-stripping/`
**Size:** 315 lines SKILL.md

Deep Unity optimization skill. Covers channel packing, variant explosion math, compression formats, and keyword stripping. Excellent audit/review skill.

**Scoring:**

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | All HLSL examples correct. Proper packing conventions. IPreprocessShaders pattern |
| 2 | Documentation Quality | 9/10 | Variant explosion math is clear. Compression format table. 11-point checklist |
| 3 | Practical Usability | 7/10 | Not a shader generator — it's an optimization audit framework |
| 4 | Engine Coverage | 9/10 | Deep Unity/UVR coverage. IPreprocessShaders, shader_feature_local, URP asset stripping |
| 5 | Performance Awareness | 10/10 | Best-in-class mobile optimization. Channel packing, variant stripping, ASTC guidance |
| 6 | Pitfall Handling | 8/10 | shader_feature vs multi_compile explained. Green channel priority. PVRTC mask map artifacts |
| 7 | Example Completeness | 7/10 | Packing helpers, reconstruction, conditional compilation. No full shader generated |
| 8 | Originality | 7/10 | Well-curated Unity optimization knowledge. Not unique but comprehensive |

**Test Result:** Not applicable — this skill cannot author shaders from scratch. It optimizes and audits existing shaders. Would be excellent as a secondary skill to pair with a shader authoring skill.

**Wins:**
- Channel packing convention: 4 grayscale maps → 1 RGBA texture (4× sample reduction)
- "Put most important mask in Green channel" — human vision + compression aware
- Variant explosion math: shows multiplicative impact of multi_compile
- IPreprocessShaders pattern for stripping unused keywords
- ASTC 4×4/6×6/8×8 tiered compression recommendations
- 11-point optimization checklist

**Misses:**
- Cannot author shaders — optimization only
- No dissolve/glow/noise technique guidance
- Unity-only scope
- Would need pairing with a shader authoring skill to be useful

---

## Methodology

- Helios agent searched GitHub API + DuckDuckGo with 30+ queries for new shader skills
- 32 unique repos found, 8 directly usable as SKILL.md skills
- 5 skills installed and tested (devallibus/shaderbase-skills, threejs-shaders, threejs-engineer, sprawl, texture-packing-variant-stripping)
- 3 tested with codex sub-agent on dissolve+glow brief
- 2 evaluated statically (sprawl tested but platform-locked; texture-packing is optimization-only)

---

## Combined Rankings Update (36 skills total)

| Rank | Skill | Source | Total | Round | Verdict |
|---|---|---|---|---|---|
| 1 | **ue-hlsl-materials** | EzekielNOR | **89/100** | R1 | Deepest shader skill ever seen |
| 2 | **ascii-dither-shader** | Codeptor | **90/100** | R15 | Research-backed GPU dithering |
| 3 | **ascii-shader-tsx** | Codeptor | **89/100** | R15 | Self-contained React ASCII components |
| 4 | **particle-system** | iart-ai | **89/100** | R15 | GPU particles at 60k+ scale |
| 5 | **devallibus/shaderbase-skills** | devallibus | **82/100** | R17 | **UPGRADED** Modular GLSL toolkit, 8 sub-skills |
| 6 | **awwwards-motion** | skill-marketplace | **83/100** | R14 | Encyclopedic creative web reference |
| 7 | **web-shaders-agent-kit** | owenob1 | **87/100** | R15 | Full web shader platform matrix |
| 8 | **unity-shader-dev** | Alex-Rachel | **85/100** | R15 | Massive 116-file reference library |
| 9 | **threejs-shaders** | Hdjaudpok | **79/100** | R17 | **NEW** Best Three.js shader integration |
| 10 | **threejs-engineer** | Hdjaudpok | **76/100** | R17 | **NEW** Full Three.js creative dev workflow |
| 11 | **texture-packing-variant-stripping** | blindfold-lordstable148 | **75/100** | R17 | **NEW** Deep Unity optimization audit |

---

## Key Findings

1. **devallibus/shaderbase-skills is a MASSIVE upgrade** — jumped from 57 to 82/100. The old version was barely a skill; the new version is a proper 8-module GLSL toolkit with 2,632 lines of reference-quality shader code.

2. **Three.js shader skills are maturing** — Hdjaudpok's pair (threejs-shaders at 79, threejs-engineer at 76) covers both the technical shader integration and the creative development workflow. onBeforeCompile for PBR extension is a standout technique.

3. **Niche skills serve specific audiences** — sprawl (62/100) is creative and unique but platform-locked. texture-packing-variant-stripping (75/100) is excellent for Unity optimization but can't author shaders.

4. **GLSL toolkit gap is filled** — the new shaderbase-skills is the most comprehensive modular GLSL reference available. Pairs well with threejs-shaders for web deployment.

5. **Still missing:** Dedicated compute shader skill, WebGPU/WGSL shader skill, post-processing pipeline skill (as a system, not individual passes), VR/XR shader skill.
