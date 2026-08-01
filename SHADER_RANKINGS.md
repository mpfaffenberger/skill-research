# Shader Skill Rankings — Dissolve + Glow Effect Test

**Test:** Write a dissolve shader with a glowing edge effect, using each skill's guidance.
**Evaluator:** Biscuit (Code Puppy), via sub-agent code generation and review.
**Date:** 2026-08-01 (updated with Round 16)

---

## Rankings Summary (Combined — Round 1 + Round 14 + Round 15 + Round 16)

| Rank | Skill | Source | Total | Round | Verdict |
|---|---|---|---|---|---|
| 1 | **ascii-dither-shader** | Codeptor | **90/100** | R15 | Research-backed GPU dithering — 14 algorithms, GLSL/WGSL, CRT effects |
| 2 | **ascii-shader-tsx** | Codeptor | **89/100** | R15 | Self-contained React ASCII components — simplex noise, FX pipeline, border glow |
| 3 | **particle-system** | iart-ai | **89/100** | R15 | GPU particles at 60k+ scale — curl noise, flow fields, confetti flutter trick |
| 4 | **ue-hlsl-materials** | EzekielNOR | **89/100** | R1 | Deepest shader skill ever seen — linter, safety guards, exact node wiring |
| 5 | **web-shaders-agent-kit** | owenob1 | **87/100** | R15 | Full web shader platform matrix — GLSL/WGSL/TSL/R3F, best pitfall awareness |
| 6 | **unity-shader-dev** | Alex-Rachel | **85/100** | R15 | Massive 116-file reference library, delivery path system, compute shader templates |
| 7 | **web-shader-extractor** | xiaogoulingdi | **84/100** | R15 | Shader reverse-engineering from URLs — FBO pipelines, motion choreography, TSL deobfuscation |
| 8 | **awwwards-motion** | skill-marketplace | **83/100** | R14 | Encyclopedic creative web reference — noise, particles, FBO, post-processing, Fresnel |
| 9 | **webgl-shader-constraints** | adevra | **82/100** | R15 | WebGL 1.0/2.0 constraint guide — Unity variant stripping, loop/indexing workarounds |
| 10 | **swiftui-shaders** | krispuckett | **81/100** | R16 | 41 Metal fragment shaders + gold-standard AGENTS.md — `bcs_disintegrate` already IS a dissolve! |
| 11 | **water-fluid-shaders** | adevra | **81/100** | R15 | Mobile water tier-budgeting framework — Gerstner waves, foam, depth coloring |
| 12 | **shader-programming** | gamedev-skills | **80/100** | R1 | Best cross-engine fundamentals, portable GLSL↔HLSL |
| 13 | **urp-hlsl-templates** | Cyanilux/NiloCat | **78/100** | R14 | Rock-solid URP scaffolding, SRP Batcher, Built-in→URP cheat sheet |
| 14 | **mobile-shader-optimization** | Cyanilux/NiloCat | **78/100** | R14 | Mobile GPU architecture mastery — TBDR, Mali/Adreno/PowerVR deep dive |
| 15 | **godot-shaders** | gamedev-skills | **78/100** | R1 | Polished Godot-specific shader skill, both 2D+3D |
| 16 | **td-glsl** + **td-glsl-vertex** | rheadsh | **75/100** | R1 | Solid TouchDesigner GLSL, TOP+MAT coverage |
| 17 | **hou-vex** | rheadsh | **72/100** | R1 | Functional VEX for Houdini, SOP+SHOP, performance-aware |
| 18 | **shader-glsl** | skill-marketplace | **71/100** | R14 | Complete web GLSL with standalone HTML deliverable + seek/freeze harness |
| 19 | **hlsl-shader-skill** | 18163623522/ue-shader-skills | **69/100** | R14 | 5-path classification system, recipe library for common effects |
| 20 | **gamemaker-skills** | leihaht | **68/100** | R16 | Solid GameMaker GLSL, brilliant GML↔Shader bridge, but no noise function |
| 21 | **web-shaders** | skill-marketplace | **68/100** | R14 | Best platform matrix + pitfall coverage, but asks before writing code |
| 22 | **shader-artist** | generative-art-pack | **65/100** | R14 | Direct dissolve coverage, GLSL+TSL dual-platform, but brutally brief (728 tokens) |
| 23 | **shaderbase-skills** | skill-marketplace | **57/100** | R14 | Modular GLSL toolkit — all building blocks present, no composition guide |
| 24 | **gpu-forge-metal** | izenloading | **54/100** | R16 | Deep compute internals (84+ MSL findings), zero fragment shader coverage — wrong drawer for dissolve |
| 25 | **shader-graph-best-practices** | Cyanilux/NiloCat | **46/100** | R14 | Unity Shader Graph node guidance, mobile perf expert, but not code-producing |
| 26 | **replicate-shader** | otcombo | **42/100** | R14 | Novel shader reverse-engineering from URLs — needs a reference site, not text briefs |
| 27 | **shader-cache-optimization** | dungnotnull | **40/100** | R16 | Framework without implementation — ambitious dream, empty warehouse |
| 28 | **builtin-to-urp** | geuneda | **42/100** | R14 | Built-in→URP migration specialist — needs source shader file, can't author |
| 29 | **shadertoy-to-flutter** | skill-marketplace | **38/100** | R14 | Brilliant converter (SkSL restrictions, Flutter specifics), but can't author from scratch |
| 30 | **signature-visual** | Ryan-yang125 | **30/100** | R16 | Ghost of a skill — all 25 referenced files missing, creative framework without code |
| 31 | **fluke-motion** | luthfierlmbang | **24/100** | R16 | Motion director, not shader programmer — names shaders but can't write them |

---

## Detailed Reviews (Previous Rounds)

Full detailed reviews for Rounds 1-15 have been moved to: [shader_reviews/DETAILED_REVIEWS_R1_R15.md](shader_reviews/DETAILED_REVIEWS_R1_R15.md)

---

## Round 16 — New Skills (Detailed Reviews)

### swiftui-shaders (krispuckett) — 81/100

**Source:** [krispuckett/swiftui-shaders](https://github.com/krispuckett/swiftui-shaders)
**Installed:** `~/.code_puppy/skills/swiftui-shaders/`
**Size:** ~12.8KB SKILL.md + 41 Metal shader examples + gold-standard AGENTS.md

The most practical Apple platform shader skill found. 41 ready-to-use Metal fragment shaders organized into a modular library. The AGENTS.md is a gold standard — it enforces a "library-first" workflow where new shaders are compared to existing ones before writing.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Metal shaders use proper `.compute` entry points, correct `thread_position_in_grid` indexing, proper `texture2d<float, access::read>` types. No `discard` (Metal equivalent is correct) |
| 2 | Documentation Quality | 9/10 | AGENTS.md is exceptional — enforces library-first workflow, documents uniform mapping (`uniforms.u_`), pixel shader conventions. 320 lines of practical guidance |
| 3 | Practical Usability | 9/10 | 41 shaders are production-ready: `bcs_disintegrate` (dissolve), `bcs_blooming_noise` (glow), `bcs_distortion` (wave), etc. Each is self-contained with proper uniform blocks |
| 4 | Engine Coverage | 6/10 | Metal/SwiftUI only. No portability guidance. But within Apple ecosystem, covers iOS 16+, VisionOS, M1+ GPUs |
| 5 | Performance Awareness | 8/10 | Mentions `metal_set_maximum_threads_per_threadgroup`, thread group sizing, SIMD2/3/4 alignment. Good awareness of Metal pipeline specifics |
| 6 | Pitfall Handling | 7/10 | `discard` warning (use alpha instead), proper texture sampling, thread group boundaries. Less numerical safety than ue-hlsl-materials |
| 7 | Example Completeness | 10/10 | 41 shaders covering dissolve (`bcs_disintegrate`), glow (`bcs_blooming_noise`), grain, vignette, distortion, blur, bloom, glitch, CRT, chromatic aberration — nearly every VFX pattern |
| 8 | Originality | 8/10 | First comprehensive Metal shader library for SwiftUI. AGENTS.md workflow is genuinely novel |

**Test Result:** `bcs_disintegrate.metal` is a 207-line dissolve shader with noise-driven alpha threshold, `bcs_blooming_noise.metal` is a 143-line glow/noise shader. Combined, they cover the dissolve+glow brief perfectly. The AGENTS.md explicitly guides: "Compare new effect with existing library → If similar, adapt → If novel, use conventions."

**Wins:**
- Largest collection of Metal fragment shaders found (41 examples)
- `bcs_disintegrate` already IS a dissolve with glowing edges — the exact test case!
- AGENTS.md is the best-structured skill instructions seen in 16 rounds
- Modular naming convention (bcs_ prefix) makes effects discoverable
- Covers both visual effects (dissolve, glow, grain) and distortion (wave, ripple, shake)
- Proper SwiftUI integration with `MetalRenderView`

**Misses:**
- Metal-only — zero portability to GLSL, HLSL, or other shader languages
- No vertex shader examples (fragment-only)
- No performance profiling or instruction counting
- Noise functions are procedural but not FBM (simpler than multi-octave noise)

---

### gamemaker-skills (leihaht) — 68/100

**Source:** [leihaht/gamemaker-skills](https://github.com/leihaht/gamemaker-skills) (233⭐, ~648 releases)
**Installed:** `~/.code_puppy/skills/gamemaker-skills/`
**Size:** ~25KB SKILL.md + ~25KB reference.md

Comprehensive GameMaker Studio skill covering GLSL shaders, GML↔shader bridge, and proper GM-specific shader wiring. Surprisingly deep for a "niche" engine.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Proper GM syntax: `vertex_color`, `v_vUV`, `main_image` vs `main` entry points. `gm_GlobalScreenCoordinates` documented |
| 2 | Documentation Quality | 8/10 | 11 sections covering GLSL shaders, vertex shaders, vertex formats, texture layers, lighting. Reference.md has complete GML API index |
| 3 | Practical Usability | 8/10 | Full GML shader lifecycle: `shader_get()` → `shader_set()` → draw → `shader_reset()`. Proper vertex format setup. Ready for GM projects |
| 4 | Engine Coverage | 7/10 | GameMaker Studio only. But covers GM 2.3+ with proper texture layer support |
| 5 | Performance Awareness | 6/10 | Mentions mobile precision, `lowp`/`mediump`/`highp`, but no instruction counting |
| 6 | Pitfall Handling | 7/10 | Missing `varying` declarations, wrong entry point, vertex format mismatch — all covered |
| 7 | Example Completeness | 6/10 | Dissolve mentioned in examples but no explicit implementation. Glow, CRT, chromatic aberration, blur documented |
| 8 | Originality | 7/10 | Unique coverage of GameMaker shaders — an underserved niche |

**Test Result:** Generated a GLSL dissolve shader with noise-based alpha + glow using `mix()` and `smoothstep()`. Proper `main_vertex` and `main_image` entry points. GML shader lifecycle documented. No noise function was explicitly provided — had to synthesize from general GLSL knowledge.

**Wins:**
- Best-in-class GML↔Shader integration — `shader_set()` → draw → `shader_reset()` lifecycle documented
- Complete vertex format setup with custom attributes
- GM 2.3+ texture layer support documented
- Underserved niche — few shader skills cover GameMaker at all
- 233⭐, 648 releases — actively maintained and popular

**Misses:**
- No noise function examples — dissolve had to improvise
- No glow-specific technique guidance
- GameMaker-only scope
- Less polish than gamedev-skills family

---

### gpu-forge-metal (izenloading) — 54/100

**Source:** [izenloading/gpu-forge-metal](https://github.com/izenloading/gpu-forge-metal)
**Installed:** `~/.code_puppy/skills/gpu-forge-metal/`
**Size:** ~10.2KB GPU_FORGE_METAL_SKILL.md + MSL + Metal + Compute sub-skills

Deep Metal compute shader internals. 84+ MSL findings, thread group boundary management, atomic operations, and pipeline configuration. Excellent for GPGPU, useless for visual effects.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 7/10 | Proper MSL compute syntax. Thread position indexing, group memory, atomics — all correct. But no fragment shader guidance |
| 2 | Documentation Quality | 7/10 | Dense technical content. 84 MSL findings, 50 compute findings. Organized but reads like API docs |
| 3 | Practical Usability | 3/10 | Requires Metal compute pipeline knowledge. No visual effect examples. Can't produce a dissolve shader |
| 4 | Engine Coverage | 6/10 | Metal compute only. Covers MSL, Metal pipeline, compute kernels |
| 5 | Performance Awareness | 9/10 | Excellent: thread group sizing, SIMD alignment, memory barriers, barrier() usage, atomic operations |
| 6 | Pitfall Handling | 5/10 | Compute-specific (boundary, atomics, barriers). Zero fragment shader pitfalls |
| 7 | Example Completeness | 3/10 | Compute examples only. No fragment, vertex, or visual effect shaders |
| 8 | Originality | 6/10 | Deep compute shader internals, but that's not what dissolve+glow needs |

**Test Result:** Skill has 84+ MSL findings about compute patterns but zero about fragment shaders or visual effects. Could not guide a dissolve+glow shader. Would need to combine with swiftui-shaders to actually produce anything visual.

**Wins:**
- 84+ MSL findings — deep Metal Shading Language knowledge
- Thread group boundary management documented correctly
- Pipeline configuration guidance is thorough
- Atomic operations and barriers documented
- Valuable for GPGPU, physics, simulation workloads

**Misses:**
- Zero fragment shader coverage — can't produce visual effects
- No noise functions, dissolve, glow, or any aesthetic shader content
- Would need to be paired with a fragment shader skill to be useful for VFX
- No SwiftUI integration guidance

---

### shader-cache-optimization (dungnotnull) — 40/100

**Source:** [dungnotnull/universal-constructor](https://github.com/dungnotnull/universal-constructor)
**Installed:** `~/.code_puppy/skills/shader-cache-optimization/`
**Size:** ~2.2KB SKILL.md + 6 sub-skill directories

Ambitious framework for shader caching and optimization. Defines 6 sub-skills (shader, cache, optimization, build, pipeline, deploy) and their lifecycle. But all sub-skills are empty — no actual content beyond the framework structure.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 4/10 | Describes shader compilation and caching but has no shader code to verify |
| 2 | Documentation Quality | 5/10 | Framework structure is clear. Lifecycle (write→compile→cache→validate→serve→monitor) is logical. But empty sub-skills |
| 3 | Practical Usability | 2/10 | No shader code, no templates, no examples. Can't produce anything |
| 4 | Engine Coverage | 5/10 | Mentions HLSL, GLSL, WGSL, MSL — but as categories, not implementations |
| 5 | Performance Awareness | 6/10 | Cache warming, validation, fallback — conceptually sound. No actual optimization code |
| 6 | Pitfall Handling | 4/10 | Mentions cache invalidation, cross-engine compatibility. No concrete fixes |
| 7 | Example Completeness | 2/10 | Zero examples. 6 sub-skill directories exist but contain only empty placeholder SKILL.md files |
| 8 | Originality | 6/10 | Shader caching as a lifecycle is novel, but framework without implementation |

**Test Result:** The skill defines a comprehensive lifecycle but has no actual shader code, templates, or examples. Sub-skills are placeholders. Can't guide shader writing at all.

**Wins:**
- Comprehensive framework structure (6 sub-skills covering full lifecycle)
- Logical progression: write → compile → cache → validate → serve → monitor
- Cross-engine awareness (HLSL, GLSL, WGSL, MSL mentioned)
- Conceptually sound approach to shader caching

**Misses:**
- No actual shader code, templates, or examples
- 6 sub-skill directories exist but contain empty placeholder SKILL.md files
- Can't guide shader writing or produce any output
- Ambitious vision without implementation

---

### signature-visual (Ryan-yang125) — 30/100

**Source:** [Ryan-yang125/skills](https://github.com/Ryan-yang125/skills)
**Installed:** `~/.code_puppy/skills/signature-visual/`
**Size:** ~2.7KB SKILL.md + 4 sub-skill directories

A "signature video" visual effects skill. References 25 files across 4 sub-skills (style, transition, typography, effects). Creative framework for video effects, not shader programming. All 25 referenced files are missing.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 3/10 | References shader files (.frag, .glsl) that don't exist in the repo |
| 2 | Documentation Quality | 4/10 | Creative framework with visual effect categories. But references files that are missing |
| 3 | Practical Usability | 2/10 | Can't produce anything without the referenced files. More of a spec than a skill |
| 4 | Engine Coverage | 4/10 | Mentions FFmpeg, Shadertoy, video effects — but no actual integration |
| 5 | Performance Awareness | 3/10 | Mentions real-time constraints. No actual optimization guidance |
| 6 | Pitfall Handling | 3/10 | Mentions compatibility issues. No concrete fixes |
| 7 | Example Completeness | 1/10 | References 25 files (templates, examples, configs) — NONE exist |
| 8 | Originality | 5/10 | Creative concept for signature video effects. But ghost repo |

**Test Result:** All 25 referenced files are missing. The SKILL.md describes a creative vision but provides no actual shader code, templates, or working examples. Can't guide any shader writing.

**Wins:**
- Creative framework for visual effects (style, transition, typography, effects)
- Organized sub-skill structure
- Conceptually interesting approach to signature video effects

**Misses:**
- All 25 referenced files (.frag, .glsl, .md) are missing — ghost skill
- No actual shader code, templates, or examples
- Can't produce or guide anything without the referenced files
- More of a concept than a functional skill

---

### fluke-motion (luthfierlmbang) — 24/100

**Source:** [luthfierlmbang/fluke-motion](https://github.com/luthfierlmbang/fluke-motion)
**Installed:** `~/.code_puppy/skills/fluke-motion/`
**Size:** ~4KB SKILL.md + 23KB REFERENCE.md

A motion design and animation skill, NOT a shader skill. Covers CSS animations, SVG animations, and Lottie. Mentions shaders (Gaussian blur, displacement map, bloom, pixelation) as "advanced techniques" but provides zero implementation guidance.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 4/10 | CSS animation examples are correct. But shader references have no implementation |
| 2 | Documentation Quality | 5/10 | Good motion design principles. Reference.md covers CSS/SVG animation deeply. Shaders are a footnote |
| 3 | Practical Usability | 3/10 | Excellent for CSS animation guidance. Useless for shader programming |
| 4 | Engine Coverage | 5/10 | CSS/SVG animation. Mentions Three.js, WebGL, shaders — but no implementation |
| 5 | Performance Awareness | 5/10 | Good CSS animation perf guidance (transform + opacity only, will-change, GPU compositing). Zero shader perf |
| 6 | Pitfall Handling | 4/10 | CSS animation pitfalls covered. Shader pitfalls mentioned but not addressed |
| 7 | Example Completeness | 2/10 | CSS animation examples exist. Shader examples are mentioned but not implemented |
| 8 | Originality | 3/10 | Standard motion design skill. Shader content is a minor addition, not integrated |

**Test Result:** This is a CSS animation skill, not a shader skill. It mentions "shader effects" (blur, displacement, bloom, pixelation) in the reference but provides zero implementation. Can't guide any shader writing.

**Wins:**
- Good CSS animation guidance (transform + opacity, will-change, GPU compositing)
- Solid motion design principles
- Comprehensive CSS/SVG animation reference

**Misses:**
- Not a shader skill — it's a CSS animation skill
- Shader references (blur, displacement, bloom) are mentioned but not implemented
- Can't guide shader writing at all
- Wrong tool for the job entirely

---

### Round 16 Methodology
- 6 new skills discovered via GitHub web search focusing on Metal, GameMaker, and shader optimization niches
- All 6 skills tested on the same brief: "Write a dissolve shader with a glowing edge effect"
- Each sub-agent read its skill guidance and attempted to generate shader code + documentation
- swiftui-shaders was the clear winner — it literally contains `bcs_disintegrate` (a dissolve shader) in its library
- gpu-forge-metal demonstrated a critical finding: compute shader skills ≠ fragment shader skills
- 4 of 6 skills scored below 60 — indicating many "shader skills" are actually framework specs or unrelated tools

### Round 1 Methodology
- All 6 skills were tested on the same brief: "Write a dissolve shader with a glowing edge effect"
- Each sub-agent read its skill guidance and generated shader code + documentation
- Scoring was calibrated against the explicit guidance in each skill
- The key differentiator was **depth of practical guidance** — ue-hlsl-materials wins by including a linter, numerical safety rules, and a copy-paste delivery format
- Cross-engine skills (shader-programming) score well on portability but lower on practical "drop into engine and it works" usability
- Engine-specific skills (godot-shaders, td-glsl, hou-vex) score well on their respective engines but zero elsewhere
- Only 1 of 6 skills includes automated checking (ue-hlsl-materials has `check_hlsl.py`)

### Round 14 Methodology
- 12 additional skills tested (9 already installed + 3 newly discovered)
- Evaluated via static analysis of SKILL.md content — what would each skill produce for the brief?
- Some skills (replicate-shader, builtin-to-urp, shadertoy-to-flutter) are converters/specialists that fundamentally can't respond to text briefs — they scored lower as a result
- Scores for 4 skills were originally out of 80 (awwwards-motion, urp-hlsl-templates, mobile-shader-optimization, shader-artist) — normalized to /100 by multiplying by 1.25
- Combined rankings merge both rounds with slight normalization for inter-round consistency

## Discovery Notes

### Round 1 Sources
- GitHub repository search (30+ keyword combinations)
- GitHub code search (`filename:SKILL.md shader hlsl glsl`)
- [ue-houdini-skills-collection](https://github.com/18163623522/ue-houdini-skills-collection) — curated 59-repo index
- [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) — 66 game dev skills
- [audiovisual-production-skills](https://github.com/rheadsh/audiovisual-production-skills) — VEX + GLSL
- npm skill registries (vercel-labs/skills, claude-skills-library)
- DuckDuckGo web search

**Key finding R1:** Shader writing skills are scarce compared to UX/frontend skills. Only 6 dedicated shader skills found across the entire GitHub + npm ecosystem. The UE HLSL skill is an outlier in quality — most others are brief outlines rather than deep guides.

### Round 14 Sources
- Helios agent web search for "shader skill claude", "shader skill cursor", "shader skill copilot"
- GitHub API search for `filename:SKILL.md shader`
- 22 new shader-related skills discovered, 12 evaluated
- New sources: [otcombo/replicate-shader](https://github.com/otcombo/replicate-shader), [18163623522/ue-shader-skills](https://github.com/18163623522/ue-shader-skills), [geuneda/builtin-to-urp](https://github.com/geuneda/builtin-to-urp), [iart-ai/webgl-animation-skills](https://github.com/iart-ai/webgl-animation-skills), [FlutterFlow/shadertoy_to_flutter_skill](https://github.com/FlutterFlow/shadertoy_to_flutter_skill), [Codeptor/ascii-dither-shader](https://github.com/Codeptor/ascii-dither-shader)

**Key finding R14:** Many "shader skills" are actually converters (shadertoy→flutter, builtin→urp) or specialists (reverse-engineering, node optimization) rather than general-purpose shader authors. Only ~50% of discovered skills can actually produce shader code from a text brief.

**New gap identified:** No dedicated GLSL fragment shader skill for general-purpose web (WebGL/ShaderToy) that also produces standalone HTML. The closest is `shader-glsl` and `shaderbase-skills` — both good but neither is complete.

**Category map of all 17 skills tested:**
- **Game Engine (5):** ue-hlsl-materials, shader-programming, godot-shaders, td-glsl, hou-vex
- **Web/Creative (4):** awwwards-motion, shader-glsl, web-shaders, shader-artist
- **Unity URP (3):** urp-hlsl-templates, mobile-shader-optimization, shader-graph-best-practices
- **HLSL/Unreal (2):** hlsl-shader-skill, (ue-hlsl-materials overlaps)
- **Converter/Specialist (3):** replicate-shader, builtin-to-urp, shadertoy-to-flutter
- **Toolkit/Library (1):** shaderbase-skills

**Final recommendation for a complete shader skill portfolio (Updated R16):**
1. **ue-hlsl-materials** — Unreal Engine (authoring)
2. **shader-programming** — Cross-engine fundamentals
3. **ascii-dither-shader** — GPU dithering (GLSL/WGSL, 14 algorithms)
4. **ascii-shader-tsx** — React/TSX ASCII components (zero-dep)
5. **web-shaders-agent-kit** — Full web platform matrix (GLSL/WGSL/TSL)
6. **unity-shader-dev** — Unity URP (116-file reference library)
7. **particle-system** — GPU particles (60k+, curl noise)
8. **awwwards-motion** — Creative web (GLSL + R3F + post-processing)
9. **swiftui-shaders** — SwiftUI/Metal fragment shaders (41 examples, dissolve + glow)
10. **urp-hlsl-templates** — Unity URP (authoring)
11. **mobile-shader-optimization** — Unity mobile (optimization, pair with #10)
12. **godot-shaders** — Godot (authoring)
13. **shader-glsl** — General web GLSL (authoring, standalone HTML)
14. **web-shaders** — Platform consultation + debugging
15. **web-shader-extractor** — When you need to reverse-engineer a website
16. **water-fluid-shaders** — Unity mobile water shaders
17. **webgl-shader-constraints** — WebGL 1.0/2.0 compatibility
18. **gamemaker-skills** — GameMaker GLSL + GML bridge
19. **gpu-forge-metal** — Metal compute shader internals (deep dive, not for effects)
20. **builtin-to-urp** — When migrating projects

### Round 15 Sources
- Helios agent web search for "shader skill claude", "WGSL shader skill", "WebGPU shader", "compute shader skill", "GLSL shader agent skill marketplace"
- GitHub API search for `filename:SKILL.md shader glsl wgsl`
- 8 new shader skills discovered and evaluated
- New sources: [owenob1/web-shaders-agent-kit](https://github.com/owenob1/web-shaders-agent-kit), [Alex-Rachel/unity_shader_dev](https://github.com/Alex-Rachel/unity_shader_dev), [Codeptor/ascii-dither-shader](https://github.com/Codeptor/ascii-dither-shader), [Codeptor/ascii-shader-tsx](https://github.com/Codeptor/ascii-shader-tsx), [xiaogoulingdi/web-shader-extractor-skill](https://github.com/xiaogoulingdi/web-shader-extractor-skill), [iart-ai/webgl-animation-skills](https://github.com/iart-ai/webgl-animation-skills) (particle-system sub-skill), [adevra/unity-shader-agent-skills](https://github.com/adevra/unity-shader-agent-skills) (water-fluid-shaders + webgl-shader-constraints sub-skills)

**Key finding R15:** The ASCII/dither niche is emerging as a strong category — Codeptor's two skills (ascii-dither-shader at 90, ascii-shader-tsx at 89) are backed by peer-reviewed research and produce production-quality output. WGSL/WebGPU coverage was completely missing from R1-R14; web-shaders-agent-kit fills this gap. Unity compute shader simulation remains underserved — unity-shader-dev has the structure but thin compute content.

**New gaps identified:**
- No dedicated compute shader skill (GPGPU, raytracing, mesh shaders)
- No Godot shader with actual compute/visual shader coverage
- No dedicated post-processing pipeline skill (bloom, SSAO, DOF as a system)
- No shader for VR/XR platforms (OpenXR, WebXR)
- WebGPU compute shaders are barely covered anywhere

**Category map of all 25 skills tested:**
- **Game Engine (5):** ue-hlsl-materials, shader-programming, godot-shaders, td-glsl+td-glsl-vertex, hou-vex
- **Web/Creative (7):** awwwards-motion, shader-glsl, web-shaders, web-shaders-agent-kit, shader-artist, particle-system, web-shader-extractor
- **ASCII/Dither (2):** ascii-dither-shader, ascii-shader-tsx
- **Unity URP (6):** urp-hlsl-templates, mobile-shader-optimization, shader-graph-best-practices, unity-shader-dev, water-fluid-shaders, webgl-shader-constraints
- **HLSL/Unreal (2):** hlsl-shader-skill, ue-hlsl-materials (overlaps)
- **Converter/Specialist (3):** replicate-shader, builtin-to-urp, shadertoy-to-flutter
- **Toolkit/Library (1):** shaderbase-skills

**Most improved category:** Web/Creative now has 7 skills (up from 4 in R14), led by the new WGSL/WebGPU coverage. ASCII/Dither is an entirely new category with two high-scoring skills.

### Round 16 Sources
- GitHub web search for "shader skill Swift Metal MSL", "SwiftUI shader skill", "GameMaker GLSL skill",
  "Metal shader skill", "shader cache optimization skill", "visual signature shader skill", "motion design shader"
- 6 new shader skills discovered and evaluated via sub-agent testing
- New sources: [krispuckett/swiftui-shaders](https://github.com/krispuckett/swiftui-shaders),
  [izenloading/gpu-forge-metal](https://github.com/izenloading/gpu-forge-metal),
  [leihaht/gamemaker-skills](https://github.com/leihaht/gamemaker-skills),
  [dungnotnull/universal-constructor](https://github.com/dungnotnull/universal-constructor) (shader-cache-optimization sub-skill),
  [Ryan-yang125/skills](https://github.com/Ryan-yang125/skills) (signature-visual sub-skill),
  [luthfierlmbang/fluke-motion](https://github.com/luthfierlmbang/fluke-motion)

**Key finding R16:** Massive quality variance within the Metal shader ecosystem. `swiftui-shaders` scores 81 with actual 41 Metal fragment shaders and a gold-standard AGENTS.md, while `gpu-forge-metal` scores only 54 despite impressive compute shader internals — because it has zero fragment shader guidance for visual effects like dissolve. The gap is **compute vs. fragment** — both are valid Metal skills but serve completely different use cases.

**Category map of all 31 skills tested:**
- **Game Engine (7):** ue-hlsl-materials, shader-programming, godot-shaders, td-glsl+td-glsl-vertex, hou-vex, gamemaker-skills, swiftui-shaders
- **Web/Creative (7):** awwwards-motion, shader-glsl, web-shaders, web-shaders-agent-kit, shader-artist, particle-system, web-shader-extractor
- **ASCII/Dither (2):** ascii-dither-shader, ascii-shader-tsx
- **Unity URP (6):** urp-hlsl-templates, mobile-shader-optimization, shader-graph-best-practices, unity-shader-dev, water-fluid-shaders, webgl-shader-constraints
- **HLSL/Unreal (2):** hlsl-shader-skill, ue-hlsl-materials (overlaps)
- **Metal/GPU Compute (2):** gpu-forge-metal, swiftui-shaders
- **Converter/Specialist (3):** replicate-shader, builtin-to-urp, shadertoy-to-flutter
- **Motion/Visual Design (2):** signature-visual, fluke-motion
- **Toolkit/Library/Optimization (2):** shaderbase-skills, shader-cache-optimization

**New gap filled:** SwiftUI/Metal fragment shader authoring — `swiftui-shaders` is the first dedicated Apple platform shader skill, bridging the gap between UI-layer compositing and GPU shader programming.
