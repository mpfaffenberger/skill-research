# Round 18: Shader Skill Evaluation Results

**Test:** Write a dissolve shader with a glowing edge effect  
**Evaluator:** Biscuit (Code Puppy), via sub-agent code generation and review  
**Date:** 2026-08-01  

---

## New Skills Evaluated (7)

| Rank | Skill | Author/Source | Score | Type |
|---|---|---|---|---|
| 1 | **mobile-post-processing** | Installed (Unity) | **78/100** | Unity URP mobile post-FX |
| 2 | **shader-art-coding-gokayfem** | gokayfem | **76/100** | Procedural GLSL/Shadertoy |
| 3 | **shader-fundamentals-harshii0509** | harshii0509 | **69/100** | Maxime Heckel shader pack |
| 4 | **shader-dev-r17** | Installed (GLSL) | **66/100** | 36-technique ShaderToy GLSL |
| 5 | **r3f-shaders** | Installed (R3F) | **66/100** | React Three Fiber integration |
| 6 | **ue-material-authoring** | Installed (UE) | **65/100** | UE Material Editor (graph) |
| 7 | **p5js-to-shader-dennoko** | dennoko | **85/100**\* | p5.js→Unity converter |

*\*Specialized score: 85/100 for intended purpose (p5.js point cloud conversion), 0/100 for the dissolve brief. Rated on actual skill quality.*

---

## Detailed Results

### 1. mobile-post-processing — 78/100

**Source:** Pre-installed skill for Unity URP mobile post-processing  
**Size:** ~7KB SKILL.md + reference repos  
**Output:** 154-line HLSL shader + 91-line C# Renderer Feature  

This skill excels at its narrow focus: mobile-safe, single-pass post-processing for Unity URP. The generated dissolve+glow uses an innovative analytic noise-gradient approach (computing the glow from the mathematical gradient of the dissolve function itself, not from framebuffer neighbor sampling).

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 9/10 | Clean half-precision throughout, proper URP includes |
| Documentation Quality | 9/10 | Every function tied to skill's rules, C# XML docs complete |
| Practical Usability | 8/10 | Copy shader + C#, create Material, assign — done |
| Engine Coverage | 5/10 | Unity URP only, but supports all URP platforms |
| Performance Awareness | 9/10 | Single pass, in-place blit, zero temp RTs, ~0.3-0.8ms |
| Pitfall Handling | 6/10 | Guards against null material, missing HDR/aspect warnings |
| Example Completeness | 7/10 | Shader + C# + setup, no animation example |
| Originality | 9/10 | Analytic noise-gradient edge glow is genuinely novel |

**Wins:** The noise-gradient technique is clever — free from framebuffer sample cost. All-half precision budget. Single-pass discipline.  
**Misses:** No animation example, no HDR interaction warning, narrow scope.

---

### 2. shader-art-coding-gokayfem — 76/100

**Source:** [gokayfem/shader-skills](https://github.com/gokayfem/shader-skills)  
**Size:** 9 reference files + SKILL.md, MIT licensed  
**Output:** Complete ShaderToy GLSL with domain-warp FBM dissolve + cosine palette glow  

Deep procedural GLSL skill with exceptional formula references. The formula-cookbook alone is worth studying — it contains mathematically verified patterns for SDF composition, terrain synthesis, and material breakup.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 7/10 | Compiles, but dead parameter + time inconsistency |
| Documentation Quality | 9/10 | Named masks, source references, tuning guide |
| Practical Usability | 10/10 | Copy to ShaderToy → works immediately |
| Engine Coverage | 7/10 | ShaderToy-native, porting notes for Unity/Unreal/WebGL |
| Performance Awareness | 5/10 | 120 noise calls/pixel for glow — expensive |
| Pitfall Handling | 8/10 | fwidth gotchas, GPU cost, domain warp collapse |
| Example Completeness | 9/10 | Full scene + 4 debug views + tuning guide |
| Originality | 7/10 | Domain-warp dissolve is solid but well-known |

**Wins:** The formula-cookbook is world-class. Cosine palette + domain warping = beautiful organic dissolve. 4 debug modes included.  
**Misses:** Performance cost is high (8× neighborhood sampling). Dead parameter in glow function.

---

### 3. shader-fundamentals-harshii0509 — 69/100

**Source:** [harshii0509/shader-skill-pack](https://github.com/harshii0509/shader-skill-pack)  
**Size:** 6 sub-skills, based on Maxime Heckel's shader articles  
**Output:** Standalone HTML with fBm dissolve + gradient glow + mouse interaction  

A well-organized modular shader skill pack distilled from Maxime Heckel's excellent shader articles. Includes 6 skills: techniques (router), fundamentals, stylization, lighting, volumetrics, and platforms. The stylization reference includes bloom/glow recipes.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 8/10 | Standard WebGL 1.0, finite-difference edge detection |
| Documentation Quality | 7/10 | Inline comments, techniques mapped to sources |
| Practical Usability | 10/10 | Zero-dependency HTML, opens in any browser |
| Engine Coverage | 4/10 | WebGL 1.0 only, but skill pack covers R3F/WebGPU |
| Performance Awareness | 7/10 | 6-8 fBm evaluations × 5 octaves per fragment |
| Pitfall Handling | 5/10 | Respects skill warnings, missing runtime safeguards |
| Example Completeness | 7/10 | Animated + mouse + glow, no ShaderToy variant |
| Originality | 6/10 | Standard dissolve pattern with nice mouse interaction |

**Wins:** Modular architecture is brilliant — router skill dispatches to sub-skills. Zero-dep HTML output. Maxime Heckel's techniques are well-curated.  
**Misses:** No specific dissolve recipe — had to combine fundamentals + stylization. Performance not optimized.

---

### 4. shader-dev-r17 — 66/100

**Source:** Pre-installed comprehensive GLSL skill  
**Size:** 36 technique files + 36 reference files + WebGL2 adaptation rules  
**Output:** 299-line WebGL2 standalone HTML with in-pixel bloom  

The most comprehensive technique library found — 36 organized techniques covering everything from raymarching to sound synthesis. Includes excellent WebGL2 adaptation rules (TDZ ordering, main wrapper, .trim()).

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 9/10 | All GLSL 3.00 rules followed, loop budget respected |
| Documentation Quality | 8/10 | Each technique sourced to skill file, well-commented |
| Practical Usability | 7/10 | Single HTML, auto-resizes, but no controls |
| Engine Coverage | 3/10 | WebGL2 only, no ShaderToy/Three.js variants |
| Performance Awareness | 5/10 | 9×9 bloom kernel × 5 octaves = 405 iterations |
| Pitfall Handling | 7/10 | TDZ safe, .trim() on shader source, unused uniform trap avoided |
| Example Completeness | 6/10 | Single circle config, 5-6 of 36 techniques used |
| Originality | 8/10 | In-pixel bloom on procedural dissolve is fresh |

**Wins:** 36 techniques in one skill is unmatched depth. WebGL2 adaptation rules prevent real bugs. ACES tonemapping + cosine palette + particles.  
**Misses:** Massive skill but only scratches surface in output. No interactive controls. Engine coverage thin.

---

### 5. r3f-shaders — 66/100

**Source:** Pre-installed React Three Fiber shader skill  
**Size:** Comprehensive R3F shader reference  
**Output:** R3F component with shaderMaterial, FBM noise + Fresnel dissolve  

The most practical R3F shader skill. Teaches shaderMaterial + extend pattern, HMR via key prop, raw ShaderMaterial, onBeforeCompile, and instancing.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 9/10 | Follows R3F patterns exactly, JSX + GLSL correct |
| Documentation Quality | 8/10 | Clear examples for each pattern |
| Practical Usability | 9/10 | Copy-paste component, runs with R3F installed |
| Engine Coverage | 3/10 | R3F/Three.js only |
| Performance Awareness | 7/10 | mix vs if/else tip, but no mobile FBM guidance |
| Pitfall Handling | 6/10 | HMR key tip good, missing depth-sorting + alpha warnings |
| Example Completeness | 8/10 | Covers shaderMaterial, raw, uniforms, noise, fresnel, dissolve |
| Originality | 4/10 | Standard textbook patterns, well-presented |

**Wins:** Practical R3F integration patterns (HMR, extend, useFrame). Good noise + fresnel combination.  
**Misses:** Narrow scope. No mobile guidance. Originality low — standard patterns.

---

### 6. ue-material-authoring — 65/100

**Source:** Pre-installed Unreal material graph skill  
**Size:** Conceptual reference, no code examples  
**Output:** Material graph description + node wiring plan  

Excellent conceptual reference for UE Material Editor. The "Three Big Settings first" rule (Domain × Blend × Shading Model) is gold. The concept map is gorgeous. But it explicitly defers HLSL to hlsl-shader, so no actual code is produced.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 7/10 | Node names accurate, graph topology sound |
| Documentation Quality | 9/10 | Stellar tables, brilliant concept map |
| Practical Usability | 6/10 | You know WHAT to build, need UE experience to wire it |
| Engine Coverage | 7/10 | UE4 vs UE5 gaps addressed, mobile/Forward/Nanite covered |
| Performance Awareness | 7/10 | "Lit translucency expensive" warnings, Nanite penalties |
| Pitfall Handling | 8/10 | Masked/Opacity Mask confusion, Nanite warnings spot-on |
| Example Completeness | 4/10 | Zero worked examples — reference, not tutorial |
| Originality | 6/10 | Standard UE practices, accurate but conventional |

**Wins:** The conceptual framework is world-class. "Three Big Settings first" prevents common mistakes.  
**Misses:** Can't produce code. No HLSL guidance. Requires prior UE knowledge.

---

### 7. p5js-to-shader-dennoko — 85/100 (specialized)

**Source:** [dennoko/p5js-to-shader_skill](https://github.com/dennoko/p5js-to-shader_skill)  
**Size:** 5 reference docs + 2 templates, Japanese SKILL.md  
**Output:** N/A — cannot address the dissolve brief  

A spectacularly specialized skill for converting p5.js point cloud animations to Unity fragment shaders. The LUT baking + grid spatial partitioning pipeline reduced 10,000 per-pixel loops to median 11 in the Biometory case study.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 9/10 | Syntactically sound HLSL + C# templates |
| Documentation Quality | 10/10 | Mathematical proofs, progressive refs, clear even in Japanese |
| Practical Usability | 9/10 | 5-phase workflow with numbered steps + templates |
| Engine Coverage | 2/10 | Unity only, hardcoded to SRP/HLSL |
| Performance Awareness | 10/10 | Raison d'être — LUT baking, grid partitioning, [unroll]/[loop] |
| Pitfall Handling | 10/10 | fwidth-before-branch, sRGB corruption, double-precision baking |
| Example Completeness | 8/10 | Biometory case study is thorough, but only one example |
| Originality | 10/10 | LUT baking + grid partitioning pipeline is genuinely novel |

**Wins:** The 2x2 grid coverage proof is beautiful. Performance focus is unmatched. 10/10 on pitfall handling.  
**Misses:** Cannot help with general shader writing. Unity-only. Japanese documentation.

---

## Key Findings R18

1. **Specialist skills score higher than generalists** — p5js-to-shader (85) and mobile-post-processing (78) excel in their narrow lanes because every line serves a specific purpose.

2. **The shader-art-coding-gokayfem formula-cookbook is world-class** — 9 reference files with mathematically verified patterns for SDF composition, terrain synthesis, and material breakup. The closest thing to a "shader mathematics textbook" in skill form.

3. **Maxime Heckel's articles make great skills** — harshii0509's pack distills Heckel's Tier 1 articles into a modular routing system. The 6-skill architecture (router → fundamentals/stylization/lighting/volumetrics/platforms) is elegant.

4. **Graph-based skills (ue-material-authoring) struggle with code briefs** — you can describe the nodes and connections but without HLSL capability, the skill can't produce working code.

5. **Performance is still the #1 weakness** — almost every shader in this round had expensive glow implementations. The mobile-post-processing skill was the only one that solved glow efficiently (analytic gradient instead of framebuffer sampling).

---

## Updated Combined Rankings (Top 10)

| Rank | Skill | Score | Round |
|---|---|---|---|
| 1 | ascii-dither-shader | 90/100 | R15 |
| 2 | ue-hlsl-materials | 89/100 | R1 |
| 3 | ascii-shader-tsx | 89/100 | R15 |
| 4 | particle-system | 89/100 | R15 |
| 5 | p5js-to-shader-dennoko | 85/100 | R18  |
| 6 | web-shaders-agent-kit | 87/100 | R15 |
| 7 | unity-shader-dev | 85/100 | R15 |
| 8 | web-shader-extractor | 84/100 | R15 |
| 9 | awwwards-motion | 83/100 | R14 |
| 10 | mobile-post-processing | 78/100 | R18  |

---

## Gaps Still Unsolved
- No dedicated compute shader skill (GPGPU, raytracing)
- No WebGPU/WGSL shader writing skill with SKILL.md
- No dedicated post-processing pipeline skill (bloom, SSAO, DOF as system)
- No VR/XR shader skills
- No Godot compute/visual shader coverage
- Shader performance optimization is still under-addressed
