# Detailed Shader Skill Reviews — Rounds 1 through 15

> Companion file to [SHADER_RANKINGS.md](../SHADER_RANKINGS.md)
> Full ranking table and Round 16 reviews are in the main file.

---

**Installed:** `~/.code_puppy/skills/shader-glsl/`
**Size:** ~2.6KB SKILL.md + glsl-cookbook reference

Complete GLSL fragment shader skill for web. Includes noise/fbm building blocks, SDF library, dissolve recipe, and a standalone HTML output contract with seek/freeze harness.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Solid GLSL. Glow technique combines from smoothstep + fwidth. No syntax traps |
| 2 | Documentation Quality | 9/10 | Every concept has inline code. Quick-reference table. Clear hierarchy |
| 3 | Practical Usability | 9/10 | Standalone HTML deliverable. Open in browser, done |
| 4 | Engine Coverage | 8/10 | Three.js, WebGL1/2, GLSL ES 1.00/3.00. Web-only |
| 5 | Performance Awareness | 8/10 | Dedicated mobile section: precision, pixel ratio, loop bounds |
| 6 | Pitfall Handling | 7/10 | Black canvas, NaN blowout, banding covered. Some portability gaps |
| 7 | Example Completeness | 9/10 | Noise, fbm, SDF, dissolve, glitch, Three.js wiring, seek harness |
| 8 | Originality | 7/10 | Standalone HTML + seek/freeze harness is distinctive |

**Wins:**
- Dissolve recipe is explicit and copy-paste ready
- Standalone HTML output contract — most practical deliverable format
- Complete building block library — hash, noise, fbm, SDF, domain warping

**Misses:**
- Glow aesthetic not covered (color choice, bloom compositing, multiple layers)
- No post-processing pipeline implementation
- Web-only scope

---

## 10-17. Round 14 Lower-Tier Skills (Summaries)

### hlsl-shader-skill (69/100)
5-path classification system for UE HLSL is brilliant. Recipe library includes dissolve explicitly. Heavy external dependency (recipes in references). UE-only scope.

### web-shaders (68/100)
Best platform matrix and pitfall coverage. "Ask before writing" philosophy prevents wrong-target code. But no technique recipes — you still write shader logic yourself.

### shader-artist / generative-art-pack (65/100)
Direct dissolve coverage ("dissolve/burn with edge glow" in toolkit). Output format guarantees shader + wiring + explanation. Brutally brief at 728 tokens — reads like a spec, not a guide.

### shaderbase-skills (57/100)
Modular GLSL toolkit with 7 sub-skills. All building blocks present (noise, smoothstep, glow formula, palettes). No composition guide — Lego bricks without instructions.

### shader-graph-best-practices (46/100)
Unity Shader Graph node guidance, not code. Mobile perf expert (node budgets, precision, expensive node table). Can't produce compilable shader code.

### replicate-shader (42/100)
Novel shader reverse-engineering from websites. Rigorous 5-phase methodology. Requires a URL, not a text brief. Wrong tool for "write me a shader."

### builtin-to-urp (42/100)
Built-in→URP migration specialist. Vertex stream analysis is unique. Requires source shader file. Korean documentation limits accessibility.

### shadertoy-to-flutter (38/100)
Brilliant converter with SkSL restriction awareness. "Change only what Flutter forces you to change" principle. Cannot author shaders from scratch — needs Shadertoy source.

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

