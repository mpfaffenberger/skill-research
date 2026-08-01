---

## Round 15 — 8 New Skills Discovered

### ascii-dither-shader (Codeptor) — 90/100

**Source:** [Codeptor/ascii-dither-shader](https://github.com/Codeptor/ascii-dither-shader) (0 stars, Mar 2026)
**Installed:** `~/.code_puppy/skills/ascii-dither-shader/`
**Size:** ~13KB SKILL.md + 5 reference files (58KB total)

Research-backed GPU dithering engine. Grounded in peer-reviewed papers (Bayer 1973, Floyd-Steinberg 1976, Ulichney 1987, Krahmer 2024). Covers 14 dithering algorithms, 9 art styles, 40+ charsets, GLSL/WGSL/WebGL/WebGPU shaders, CRT/bloom/glitch effects, OKLAB color science, and video pipeline.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | GLSL/WGSL implementations mathematically sound. Unified kernel interface clean. Bit-interleaved Bayer computation is elegant |
| 2 | Documentation Quality | 9.5/10 | Research citations ground everything. Decision tree maps user intent to exact reference sections |
| 3 | Practical Usability | 8.8/10 | Quick decision tree excellent. Needs a "hello world" in main SKILL.md for faster onboarding |
| 4 | Algorithm Coverage | 9.6/10 | 14 dithering algorithms, 9 art styles, halftone, multi-level quantization |
| 5 | Performance Awareness | 9/10 | Animation vs static algorithm guidance. Half-res bloom FBO. Missing: mobile precision |
| 6 | Pitfall Handling | 8.5/10 | sRGB linearization, aspect ratio, temporal shimmer covered. Missing: WebGL mediump vs highp |
| 7 | Example Completeness | 8.2/10 | Reference code thorough but spread across files |
| 8 | Originality | 9.3/10 | Research depth impressive. Bayer bit-interleaving, spatiotemporal blue noise, Hilbert curve |

**Test Result:** 420-line WebGL2 HTML. Procedural fBm, Bayer 8x8 dithering, noise dissolve, Sobel edge glow, two-pass Gaussian bloom, CRT scanlines, vignette, film grain.

**Wins:** Research-backed, GPU-aware (serial vs parallel), cross-platform (TS/Python/GLSL/WGSL), authentic CRT shader, blue noise optimality
**Misses:** No "starter kit" in main SKILL.md, WGSL less mature, no mobile precision guidance

---

### ascii-shader-tsx (Codeptor) — 89/100

**Source:** [Codeptor/ascii-shader-tsx](https://github.com/Codeptor/ascii-shader-tsx) (3 stars, Mar 2026)
**Installed:** `~/.code_puppy/skills/ascii-shader-tsx/`
**Size:** ~9KB SKILL.md + 10 reference files

Self-contained React/TSX component generator for ASCII/dither effects. Zero external dependencies. 9 art styles, 8 dither algorithms, 6 FX presets. Three modes: generative, source, hybrid.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | Simplex noise, bloom, border glow all reference-faithful |
| 2 | Documentation Quality | 9.5/10 | Exceptional reference docs. Clear intent-to-file mapping. Output checklist |
| 3 | Practical Usability | 9/10 | Zero-dependency. "Read only what you need" prevents context overload |
| 4 | Pattern Coverage | 9.5/10 | 9 art styles, 8 dither, 6 FX, 7 value fields, 5 particle behaviors, 8 color modes |
| 5 | Performance Awareness | 8.5/10 | Float32Array, precomputed LUTs, grid caps. Missing: canvas pooling for bloom |
| 6 | Pitfall Handling | 8/10 | Cleanup, reduced-motion, HiDPI. Missing: context loss, concurrent resize |
| 7 | Example Completeness | 8.5/10 | Generative example nearly complete. Could use source-mode example |
| 8 | Originality | 9/10 | Direction system, FX composition order, three-mode architecture |

**Test Result:** 436-line self-contained HTML (Babel standalone). Simplex3 domain warping, hash-seeded dissolve, border glow, bloom, scanlines, vignette, HSV coloring.

**Wins:** Full Simplex 2D/3D, 7 procedural fields, particle systems, CRT with RGB subpixel, proper bloom pipeline
**Misses:** Bloom creates temp canvases per frame, no source-mode example

---

### web-shaders-agent-kit (owenob1) — 87/100

**Source:** [owenob1/web-shaders-agent-kit](https://github.com/owenob1/web-shaders-agent-kit) (1 star, Jul 2026)
**Installed:** `~/.code_puppy/skills/web-shaders-agent-kit/`
**Size:** ~7KB SKILL.md

The only shader skill covering the full web platform matrix including WGSL and WebGPU TSL. GLSL, WGSL, raw WebGL2/WebGPU, Three.js, R3F.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | GLSL 300 es spot-on. WGSL std140 alignment, no implicit conversions |
| 2 | Documentation Quality | 10/10 | Platform matrix table is MVP-level. §4 coordinate/color is gold |
| 3 | Practical Usability | 9/10 | Working code first try. Three.js ShaderMaterial section excellent |
| 4 | Platform Coverage | 8/10 | WebGL1/2, WebGPU, Three.js, R3F. TSL mentioned but no code example |
| 5 | Performance Awareness | 7/10 | Branching avoidance mentioned. Could go deeper |
| 6 | Pitfall Handling | 9/10 | §5 silent-failure traps worth its weight in debug time |
| 7 | Example Completeness | 7/10 | Minimal Three.js example. No raw WebGL2, WGSL, or TSL examples |
| 8 | Originality | 8/10 | Platform matrix table is genuinely useful |

**Test Result:** 240-line raw WebGL2 HTML. 5-octave FBM dissolve, white-orange-red glow, bloom, Reinhard tone-mapping, gamma correction. Zero deps.

**Wins:** Platform matrix table, "fail silently" pitfalls, color space guidance, llms.txt links
**Misses:** No raw WebGL2 example, no WGSL example, no TSL example, no post-processing example

---

### unity-shader-dev (Alex-Rachel) — 85/100

**Source:** [Alex-Rachel/unity_shader_dev](https://github.com/Alex-Rachel/unity_shader_dev) (13 stars, Apr 2026)
**Installed:** `~/.code_puppy/skills/unity-shader-dev/`
**Size:** SKILL.md + 116 reference files (1.7MB total)

URP-first Unity shader engineering. Three delivery paths (Material/Surface, Fullscreen/Post, Persistent Simulation). Massive reference library.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | Templates compile, URP conventions, CBUFFER correct |
| 2 | Documentation Quality | 9/10 | Extremely thorough. Porting rules, debugging, performance first-rate |
| 3 | Practical Usability | 8.5/10 | Routing table makes navigation easy. Windows paths in README hurt |
| 4 | Engine Coverage | 8/10 | URP-first. Compute path thin. No HDRP/Built-in |
| 5 | Performance Awareness | 8/10 | Mobile precision table excellent |
| 6 | Pitfall Handling | 8/10 | Debugging workflow great. GLSL→HLSL rules prevent porting mistakes |
| 7 | Example Completeness | 8/10 | 5 solid examples. Could use more, especially compute |
| 8 | Originality | 9/10 | Delivery path architecture is genuinely clever |

**Test Result:** 472-line URP dissolve shader. FBM dissolve, white-orange-red glow, rim lighting, URP tags, CBUFFER, 3 passes, instancing.

**Wins:** Delivery path system, 116-file reference library, actionable porting rules, mobile precision tables
**Misses:** Compute shader skeleton, Windows paths, bilingual README (Chinese primary), minimal Noise.hlsl

---

### web-shader-extractor (xiaogoulingdi) — 84/100

**Source:** [xiaogoulingdi/web-shader-extractor-skill](https://github.com/xiaogoulingdi/web-shader-extractor-skill) (7 stars, Jun 2026)
**Installed:** `~/.code_puppy/skills/web-shader-extractor/`
**Size:** ~210-line SKILL.md + 13 reference files (67KB total)

Shader reverse-engineering from websites. Chrome DevTools MCP for WebGL interception, deobfuscation, rebuild. Covers FBO pipelines, TSL node graph reconstruction, motion choreography.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Methodology Quality | 9/10 | WebGL interception at shaderSource/bindFramebuffer/uniform/draw is correct |
| 2 | Documentation | 8/10 | 13 reference files. Bilingual creates slight inconsistency |
| 3 | Practical Usability | 8/10 | Rebuild guidance excellent. Chrome DevTools MCP dependency is friction |
| 4 | Coverage of Scenarios | 9/10 | TSL extraction, Unicorn Studio, shaders.com, onBeforeCompile — all covered |
| 5 | Pitfall Handling | 9/10 | "Find root cause, don't tweak parameters" wisdom |
| 6 | Originality | 9/10 | Motion choreography as extraction target is novel |

**Test Result:** 662-line WebGL2 HTML demo. 3-pass FBO (background→dissolve→glow composite), mouse interaction, phase-based animation.

**Wins:** Beyond "grab GLSL" — FBO pipelines, color space, timing, layering. TSL deobfuscation unique. FBO debugging table is gold.
**Misses:** Hard Chrome DevTools MCP dependency, dense docs (67KB), bilingual inconsistency

---

### particle-system (iart-ai) — 89/100

**Source:** [iart-ai/webgl-animation-skills](https://github.com/iart-ai/webgl-animation-skills) (4 stars, Jun 2026)
**Installed:** `~/.code_puppy/skills/particle-system/`
**Size:** ~230-line SKILL.md

GPU particle systems. Three.js Points, flow-field/curl-noise, confetti, snow, smoke, connected-dot networks. Frame-rate independent. Seeded PRNG.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Semi-implicit Euler, clamped dt, softening. gl_PointSize limits missing |
| 2 | Documentation Quality | 9/10 | Well-structured. Quick reference table. "When to use" guidance |
| 3 | Practical Usability | 9/10 | Standalone HTML contract. Seek/freeze for deterministic screenshots |
| 4 | Pattern Coverage | 10/10 | 8 patterns: confetti, snow, smoke, sparks, flow field, curl noise, constellation, GPU Points |
| 5 | Performance Awareness | 8/10 | Spatial grid O(n), GPU Points, half-float. Missing: texture atlases |
| 6 | Pitfall Handling | 8/10 | Stalled tab, NaN prevention. Missing: context loss, version compat |
| 7 | Example Completeness | 9/10 | Full runnable systems for every pattern |
| 8 | Originality | 9/10 | Confetti flutter trick, seek/freeze harness, seeded PRNG |

**Test Result:** 585-line HTML. 60k-particle GPU system. Curl-noise flow field, noise dissolve cycle, multi-layer bloom, frame-rate independent, seek/freeze.

**Wins:** 8 particle patterns, seek/freeze determinism, confetti flutter trick, curl noise for newcomers
**Misses:** No GPGPU ping-pong, no gl_PointSize limits, no texture atlas guidance

---

### water-fluid-shaders (adevra) — 81/100

**Source:** [adevra/unity-shader-agent-skills](https://github.com/adevra/unity-shader-agent-skills) (8 stars, Mar 2026)
**Installed:** `~/.code_puppy/skills/water-fluid-shaders/`

Mobile-optimized water shaders for Unity URP. Depth coloring, foam, Gerstner waves. Tier-based cost framework.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | Template compiles, URP conventions, CBUFFER/tags |
| 2 | Documentation Quality | 8/10 | Well-structured, good comments |
| 3 | Practical Usability | 9/10 | Copy-paste template, tier-based budgeting |
| 4 | Mobile Awareness | 9/10 | Constraint rules, texture budgeting, precision |
| 5 | Performance Guidance | 10/10 | Tier system outstanding. Cost estimates actionable |
| 6 | Pitfall Handling | 7/10 | Depth texture overhead. Missing: UV seam, z-fighting |
| 7 | Example Completeness | 7/10 | Template + Gerstner. Missing: dissolve, caustics |
| 8 | Originality | 7/10 | Solid aggregation, good reference table |

**Test Result:** 308-line mobile URP HLSL. Gerstner waves (2-octave), depth coloring, foam at dissolve edges, half precision.

**Wins:** Tier-based cost framework (Tier 1: ~0.5ms → Tier 4: desktop), mobile-first, production-ready template, 6 mobile constraints
**Misses:** Zero dissolve guidance, no analytic wave normal, missing common pitfalls

---

### webgl-shader-constraints (adevra) — 82/100

**Source:** [adevra/unity-shader-agent-skills](https://github.com/adevra/unity-shader-agent-skills) (8 stars, Mar 2026)
**Installed:** `~/.code_puppy/skills/webgl-shader-constraints/`

WebGL 1.0/2.0 restrictions, variant stripping, loop/indexing rules, browser deployment workarounds for Unity.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Constraints accurate. All examples HLSL — zero raw GLSL/JS |
| 2 | Documentation Quality | 9/10 | Clean structure, great comparison table |
| 3 | Practical Usability | 7/10 | Unity-focused. Raw WebGL devs need more |
| 4 | Constraint Coverage | 9/10 | Loop/indexing great. GLSL syntax gaps |
| 5 | Performance Awareness | 9/10 | Thread blocking, memory, compression |
| 6 | Pitfall Handling | 8/10 | Unity pitfalls. Raw WebGL (context loss) missing |
| 7 | Example Completeness | 7/10 | Good HLSL. Zero JS/GLSL |
| 8 | Originality | 9/10 | IPreprocessShaders pattern useful |

**Test Result:** 381-line WebGL 1.0 HTML. Warped FBM dissolve, white-orange-red glow. GLSL ES 1.00 syntax. Counting for loops, constant bounds, no dynamic arrays.

**Wins:** WebGL 1.0 vs 2.0 table, loop/indexing workarounds, shader compilation blocking tip, texture compression
**Misses:** All HLSL examples, missing GLSL ES syntax, no context loss handling
