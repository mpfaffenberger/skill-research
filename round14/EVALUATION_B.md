# Shader Skill Evaluation — Round 14
## Test Brief: "Write a dissolve shader with a glowing edge effect."

Each skill was assessed on what it would realistically generate given this prompt, based on
its documented guidance, templates, examples, and rules.

---

## 1. urp-hlsl-templates

**Path:** `~/.code_puppy/skills/urp-hlsl-templates/SKILL.md`
**Focus:** Production-ready URP HLSL/ShaderLab code templates with SRP Batcher compatibility for Unity.
**Size:** 3,292 tokens

### What It Would Generate

A complete URP-unlit shader using `HLSLPROGRAM` with proper `CBUFFER_START`/`CBUFFER_END` for
SRP Batcher compatibility. The dissolve would be a fragment shader effect driven by a `_Dissolve`
uniform (0 to 1), using a noise texture to create the dissolve mask. Edge glow would be computed
via `fwidth()` or `ddx/fdy()` to find the transition zone, then colored with a `_GlowColor` and
`_GlowWidth` uniform. ShadowCaster and DepthOnly passes included per template. The skill would
NOT provide the dissolve-specific logic directly -- that would come from general shader knowledge -- but
the scaffolding (includes, transforms, texture sampling, struct conventions, pass structure) would
be rock-solid and immediately compilable in URP.

### Score Table

| Criterion              | Score | Notes |
|------------------------|:-----:|-------|
| Code Correctness       |   8   | Enforces correct URP syntax rules (HLSLPROGRAM, includes, tags). Dissolve logic inferred, not templated. |
| Documentation Quality  |   9   | Excellent structure: core rules, templates, cheat sheet, pitfalls, references. Very readable. |
| Practical Usability    |   9   | Drop into a Unity URP project and it compiles. CBUFFER, tags, passes all correct. |
| Platform Coverage      |   9   | Comprehensive URP coverage. Transform macros, texture macros, multi-compile directives all covered. |
| Performance Awareness  |   5   | "Mobile-ready" label on unlit template. SRP Batcher awareness. No instruction counting or precision guidance. |
| Pitfall Handling       |   8   | 5 common pitfalls listed (CBUFFER, sampler2D, ShadowCaster, DepthOnly, multi_compile). Solid for URP. |
| Example Completeness   |   8   | 2 complete shader templates plus conversion cheat sheet. No dissolve-specific example. |
| Originality            |   6   | Well-organized community knowledge (Cyanilux/NiloCat patterns). Not unique, but well curated. |

**Total: 62 / 80**

### Top 3 Wins
1. **Zero-boilerplate URP correctness** -- Every generated shader uses the right includes, transform
   macros, texture sampling, and pass structure. Saves hours of debugging for URP beginners.
2. **SRP Batcher enforcement** -- The CBUFFER rule is prominent and justified. This is a real
   performance win many tutorials skip entirely.
3. **Built-in to URP conversion table** -- Invaluable reference. 15 one-to-one mappings that save
   googling.

### Top 3 Misses
1. **No effect-specific guidance** -- Dissolve, glow, noise -- none of it is documented. The skill
   provides scaffolding, not shader artistry.
2. **Thin on performance depth** -- No precision type guidance, no instruction counting, no fillrate
   awareness. "Mobile-ready" is claimed but barely justified.
3. **No worked dissolve example** -- The user gets a correct empty house but must furnish it
   themselves.

---

## 2. mobile-shader-optimization

**Path:** `~/.code_puppy/skills/mobile-shader-optimization/SKILL.md`
**Focus:** GPU architecture, precision types, fillrate, overdraw, baked lighting, and LOD optimization
for Unity mobile/WebGL shaders.
**Size:** 2,975 tokens

### What It Would Generate

This skill is an optimization advisor, not a shader author. Given the brief, it would likely say
"Here are the mobile considerations for a dissolve shader" and then list rules:
use `half` precision for the glow color, avoid `discard` on iOS (use alpha blending for dissolve
instead), move the fresnel/rim calculation to the vertex shader, limit noise to vertex sampling
where possible, keep texture samples at 4 or fewer, etc. It might generate a few optimized code snippets
showing vertex vs fragment tradeoffs (it has a great rim-factor example). But it would NOT produce
a complete dissolve shader from scratch -- that requires shader authoring templates this skill
does not provide.

### Score Table

| Criterion              | Score | Notes |
|------------------------|:-----:|-------|
| Code Correctness       |   7   | Rules would produce correct optimized code, but no complete shader generated. |
| Documentation Quality  |  10   | Exceptional. GPU architecture deep-dive, precision mapping, optimization checklist, profiling tools. Best-documented skill tested. |
| Practical Usability    |   6   | Not drop-in usable. It is a review/audit framework, not a generator. Needs another skill for boilerplate. |
| Platform Coverage      |   9   | Outstanding mobile GPU coverage: Mali, Adreno, PowerVR, Apple. TBDR explained thoroughly. |
| Performance Awareness  |  10   | This is the entire point. TBDR, instruction limits, precision, overdraw, bandwidth, profiling -- all covered in depth. |
| Pitfall Handling       |   9   | 8 hard rules covering discard, branching, loops, precision, texture limits. Comprehensive. |
| Example Completeness   |   3   | Small code snippets for precision and vertex/fragment tradeoffs. No complete shader example. |
| Originality            |   8   | Genuinely unique depth on mobile GPU architecture. Hard to find this level of TBDR understanding. |

**Total: 62 / 80**

### Top 3 Wins
1. **Mobile GPU architecture mastery** -- The TBDR explanation alone is worth the skill. Mali tiles,
   Adreno flexibility, PowerVR HSR -- this is expert-level knowledge accessible in one doc.
2. **Actionable optimization rules** -- 8 hard constraints that can be checked mechanically. The
   vertex vs fragment tradeoff table is immediately useful.
3. **Discard/alpha-test guidance for iOS** -- "Never use discard on PowerVR" is one of the most
   important mobile shader rules, and it is front-and-center.

### Top 3 Misses
1. **Cannot author shaders** -- This is the fatal flaw for the test brief. It optimizes but does not
   create. A user asking for a dissolve shader would get advice, not code.
2. **No boilerplate or templates** -- Zero shader scaffolding. No `SubShader`, no `HLSLPROGRAM`, no
   struct definitions to start from.
3. **No dissolve-specific guidance** -- Even if it could author, it does not mention dissolve, edge
   detection, glow, or noise-driven effects anywhere.

---

## 3. shader-artist (generative-art-pack)

**Path:** `~/.code_puppy/skills/generative-art-pack/SKILL.md`
**Focus:** Write and debug SHADERS for the web -- GLSL for WebGL, TSL for WebGPU.
**Size:** 728 tokens

### What It Would Generate

This skill explicitly lists "dissolve/burn with edge glow" in its toolkit -- it is a direct match.
It would generate GLSL fragment and vertex shaders using a noise function (from `glsl-noise`) as the
dissolve mask, comparing against a `uDissolveAmount` uniform. Edge glow would use `fwidth()` or a
gradient around the threshold zone, colored by a `uGlowColor` uniform. Output includes the shader
code, the JS/TS wiring (using drei `shaderMaterial` or R3F `ShaderMaterial`), and a paragraph
explaining which uniforms control what. It would also flag mobile performance considerations. The
GLSL would be standard web-shader GLSL with `varying`, `uniform`, and `gl_FragColor` -- compile-ready
for a Three.js project.

### Score Table

| Criterion              | Score | Notes |
|------------------------|:-----:|-------|
| Code Correctness       |   8   | GLSL would be correct. Output format is well-specified (shader + wiring + explanation). No syntax rules for pitfalls. |
| Documentation Quality  |   7   | Clear and well-organized but very brief (728 tokens). Covers a lot of territory in few words. |
| Practical Usability    |   8   | Output format guarantees shader code plus JS/TS wiring. Ready for R3F/WebGL deployment. |
| Platform Coverage      |   7   | WebGL (GLSL) and WebGPU (TSL) covered. R3F integration patterns documented. Desktop-only focus. |
| Performance Awareness  |   6   | "Flag performance cost and mobile considerations" is in the rules. But no specific guidance on instruction counts, precision, etc. |
| Pitfall Handling       |   4   | "Avoid branching in hot loops, prefer cheap noise" -- good but minimal. No gotcha list. |
| Example Completeness   |   5   | No worked examples in the skill itself. Output format promises explanation but no reference code. |
| Originality            |   7   | Direct dissolve coverage is rare among these skills. The TSL/WebGPU angle is forward-looking. |

**Total: 52 / 80**

### Top 3 Wins
1. **Direct dissolve coverage** -- "dissolve/burn with edge glow" is explicitly listed in the toolkit.
   No other skill names this effect directly.
2. **Output format guarantees completeness** -- Shader code plus wiring plus explanation of uniform
   behavior. You get everything needed to use it.
3. **Dual-platform (GLSL + TSL)** -- Covers both WebGL and WebGPU, future-proofing shader work.

### Top 3 Misses
1. **Brutally brief** -- 728 tokens for an entire shader artistry toolkit. It reads like a spec, not a
   guide. A user learning from this gets told WHAT to do but not HOW.
2. **No worked examples** -- Zero reference code, zero noise function implementations, zero dissolve
   snippets. The toolkit lists techniques but does not demonstrate them.
3. **Surface-level guidance** -- "Flag mobile considerations" without explaining what those are. The
   skill assumes the AI already knows everything and just needs direction.

---

## 4. awwwards-motion

**Path:** `~/.code_puppy/skills/awwwards-motion/SKILL.md`
**Focus:** Build Awwwards-quality web experiences with spring physics, GLSL shaders, R3F,
post-processing, particles.
**Size:** 5,919 tokens

### What It Would Generate

A complete GLSL dissolve shader embedded in an R3F component. The dissolve would use noise
(comprehensive noise section covers Perlin, Simplex, FBM) to create an organic mask thresholded by
a `u_time`-driven uniform. Edge glow would use the fresnel technique documented in section 8
(`pow(1.0 - abs(dot(eyeVector, worldNormal)), power)`) combined with a gradient around the dissolve
threshold. The output would include the vertex shader (with possible noise-based displacement),
fragment shader, the R3F `<shaderMaterial>` wrapper, `useFrame` to drive the dissolve uniform over
time, and performance notes from section 18. The workflow from section 19 would guide a structured
approach: scaffold, basic dissolve, add glow, polish with fwidth AA, add interactivity.

### Score Table

| Criterion              | Score | Notes |
|------------------------|:-----:|-------|
| Code Correctness       |   8   | GLSL code examples throughout are correct. R3F + shaderMaterial wiring is well-documented. No syntax pitfalls section. |
| Documentation Quality  |  10   | Massive, encyclopedic. 20 sections, from GLSL fundamentals to anti-patterns. Best breadth of any skill. |
| Practical Usability    |   9   | Complete R3F component output with Canvas, uniforms, useFrame. Drop into a Next.js/R3F project and it runs. |
| Platform Coverage      |   8   | R3F, Three.js, GLSL, post-processing, Framer Motion, GSAP. Web-only but comprehensive within web. |
| Performance Awareness  |   7   | Section 18 has concrete tips: memoize uniforms, cap dpr, additive blending for particles, limit for-loops. No instruction counting. |
| Pitfall Handling       |   7   | Section 20 has solid anti-patterns. Shader-specific pitfalls are thin (no fwidth, no precision guidance). |
| Example Completeness   |   9   | Extensive worked examples: particles, FBO, post-processing, refraction, Fresnel, noise. Nearly every concept demonstrated. |
| Originality            |   8   | Unique angle: shader craft in the context of award-winning creative web design. The motion + shader + post-processing combo is distinctive. |

**Total: 66 / 80**

### Top 3 Wins
1. **Encyclopedic creative web reference** -- 20 sections covering everything from spring physics to
   CMYK halftone. If you build shader-heavy web experiences, this is your playbook.
2. **Complete workflow methodology** -- Section 19's 7-step approach (identify, tools, math,
   scaffold, implement, interactivity, polish) is a repeatable creative process.
3. **Rich example library** -- Noise, particles, FBO, post-processing, Fresnel, refraction -- nearly
   every web shader technique has a code snippet.

### Top 3 Misses
1. **Dissolve is not a primary focus** -- Mentioned briefly in "scene transitions" context but not
   treated as a first-class effect like particles or post-processing.
2. **Breadth over depth** -- At 5,919 tokens it covers 20 topics. The shader-specific depth is diluted
   by CSS glass, Framer Motion, and typography sections (great for web devs, tangential for shader
   artists).
3. **No Unity/engine coverage** -- Completely web-focused. If the user needs a Unity dissolve, this
   skill is useless.

---

## Final Ranking Table

| Rank | Skill                          | Code | Docs | Usable | Cover | Perf | Pitfalls | Examps | Origin | **Total** |
|:----:|:-------------------------------|:----:|:----:|:------:|:-----:|:----:|:--------:|:------:|:------:|:---------:|
|  1   | **awwwards-motion**            |  8   | 10   |   9    |   8   |  7   |    7     |   9    |   8    |  **66**   |
|  2   | **urp-hlsl-templates**         |  8   |  9   |   9    |   9   |  5   |    8     |   8    |   6    |  **62**   |
|  3   | **mobile-shader-optimization** |  7   | 10   |   6    |   9   | 10   |    9     |   3    |   8    |  **62**   |
|  4   | **shader-artist**              |  8   |  7   |   8    |   7   |  6   |    4     |   5    |   7    |  **52**   |

### Key Takeaway

No skill scored above 66/80, which reveals a structural gap: the skills specialize in different
layers of the shader creation process but none is a complete end-to-end author.

- `awwwards-motion` is the best overall (breadth + examples + workflow) but dilutes shader depth
  with CSS/animation content.
- `urp-hlsl-templates` and `mobile-shader-optimization` tie at 62 but are complementary -- one
  provides scaffolding, the other provides optimization rules. Together they would score much higher.
- `shader-artist` is the most directly relevant to the test brief but is too brief to be truly
  useful on its own. It reads like a table of contents rather than a skill.

**Recommendation:** `shader-artist` needs 3-4x expansion with worked examples. `awwwards-motion`
should get a dedicated dissolve section. `urp-hlsl-templates` and `mobile-shader-optimization`
should be paired for Unity mobile shader work.
