# Round 19: Shader Skill Evaluation Results

**Test:** Write a dissolve shader with a glowing edge effect  
**Evaluator:** Biscuit (Code Puppy), via sub-agent code generation and review  
**Date:** 2026-08-01  

---

## New Skills Evaluated (6)

| Rank | Skill | Author/Source | Score | Type |
|---|---|---|---|---|
| 1 | **hlsl-shader-skill** | Installed (HLSL/UE) | **85/100** | UE HLSL shader authoring |
| 2 | **godot-shaders-basics** | bgrenat/godot-game-dev-studio | **78/100** | Godot 4.7 shader skill |
| 3 | **cinematic-web** | Muxammad1106/cinematic-web | **76/100** | Immersive 3D web shader skill |
| 4 | **godot-shaders** | Installed (Godot 4.x) | **72/100** | Godot 4.x canvas_item/spatial |
| 5 | **shader-programming** | Installed (cross-engine) | **68/100** | Engine-agnostic shader concepts |
| 6 | **shader-dev-martguerita** | martgueritainaccurate875/skills | **58/100** | 36-technique GLSL (incomplete) |

---

## Detailed Results

### 1. hlsl-shader-skill - 85/100

**Source:** Pre-installed HLSL shader authoring skill  
**Size:** ~10KB SKILL.md + 8 reference files  
**Output:** 271-line full HLSL shader with vertex/pixel stages, procedural noise, Fresnel rim glow  

The classification-first workflow is genuinely brilliant. By forcing you to identify which of 5 paths (A-E) your shader code belongs to, it prevents the #1 HLSL mistake: writing Custom Node code in a full-file context or vice versa.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 9/10 | Proper HLSL types, semantics (SV_POSITION/SV_TARGET), precision usage |
| Documentation Quality | 9/10 | Recipe library, troubleshooting tables, visual guides, per-path references |
| Practical Usability | 8/10 | Recipe-driven - scan recipes.md, adapt, done |
| Engine Coverage | 9/10 | UE4 SM5 + UE5 SM5/SM6, Nanite/Lumen aware, Custom node through full shaders |
| Performance Awareness | 9/10 | Half/float precision guidance, warp divergence, mobile constraints |
| Pitfall Handling | 8/10 | 6 universal rules catch the most common traps |
| Example Completeness | 8/10 | Dissolve + Fresnel + noise from recipes, but Path B template missing |
| Originality | 8/10 | Classification-first workflow is unique and effective |

**Wins:** Classification step prevents fundamental mistakes. Recipe library delivers production-quality code. Precision/performance guardrails are top-notch. Cross-references between SKILL.md and recipe/troubleshooting files work well.

**Misses:** Path B reference file (ue-usf-ush-files.md) appears to be missing from installation. SM6 WaveMath not demonstrated. No Niagara GPU shader path tested in this round.

---

### 2. godot-shaders-basics - 78/100

**Source:** bgrenat/godot-game-dev-studio (GitHub, 2 stars)  
**Size:** 423-line SKILL.md + 12 working .gdshader scripts  
**Output:** 172-line Godot 4.7 canvas_item dissolve shader with dual-layer glow

The "NEVER Do in Shaders" anti-pattern section is the crown jewel. 12 specific rules with citations to Godot docs, each explaining not just what not to do but why and what to do instead.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 8/10 | Valid Godot 4.7 GDShader, proper uniforms with hints |
| Documentation Quality | 9/10 | Anti-pattern section alone is worth the skill. Expert patterns included. |
| Practical Usability | 8/10 | 12 working .gdshader scripts to study and adapt |
| Engine Coverage | 6/10 | Godot only, but deep Godot 4.7 coverage including compute shaders |
| Performance Awareness | 9/10 | ALPHA_SCISSOR optimization, instance uniforms, batching guidance |
| Pitfall Handling | 8/10 | 12 anti-pattern rules with alternatives |
| Example Completeness | 7/10 | Dissolve + glow produced well. 12 reference scripts cover wide range. |
| Originality | 8/10 | Anti-pattern approach is fresher than "here's GLSL" tutorials |

**Wins:** Anti-pattern section is gold. Each rule has a "why" and "instead do this." Real expert patterns: compute shaders, fog volumes, shader precompilation warmup. 12 working .gdshader scripts as references.

**Misses:** The skill's own example dissolve code uses `discard` (anti-pattern #1) - contradictory. No 3D/spatial dissolve examples. No mention of ALPHA_SCISSOR_THRESHOLD. Procedural noise not covered.

---

### 3. cinematic-web - 76/100

**Source:** Muxammad1106/cinematic-web (GitHub)  
**Size:** 382-line SKILL.md + 23 reference files + CSV data  
**Output:** 365-line Three.js HTML with custom ShaderMaterial, TorusKnotGeometry, bloom + vignette + grain + ACES tone mapping

" Cinematic, not cartoon" is the one rule that matters. The skill enforces a quality bar that prevents the AI-generated WebGL toy aesthetic: no MeshBasicMaterial, no ambient-only lighting, no rainbow gradients. Every scene gets a post-processing grade.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 8/10 | Valid Three.js r160, proper ShaderMaterial, EffectComposer pipeline |
| Documentation Quality | 8/10 | Massive 23-file reference library. Quality bar doc is essential. |
| Practical Usability | 7/10 | Requires Three.js CDN or npm - not a trivial single-file skill |
| Engine Coverage | 6/10 | Three.js/R3F only, but covers full web 3D stack |
| Performance Awareness | 7/10 | DPR capping, on-demand rendering, mobile fallback guidance |
| Pitfall Handling | 7/10 | Red flags section catches common failures. "Cartoon" warnings are real. |
| Example Completeness | 8/10 | Shader + post-processing + animation + resize. Missing prefers-reduced-motion. |
| Originality | 8/10 | "Cinematic not cartoon" philosophy. 9 search domains. Knowledge base approach. |

**Wins:** Quality bar prevents toy-looking output. Post-processing grade stack transforms simple shaders into cinematic scenes. RoomEnvironment for free PBR reflections. Multi-octave noise creates organic dissolve. Charring effect near edge is a nice touch.

**Misses:** No prefers-reduced-motion support (skill's own checklist requires it). No mobile fallback. No loading state. GSAP easing not used despite shader reference recommending it. Heavy dependency on Three.js ecosystem.

---

### 4. godot-shaders - 72/100

**Source:** Pre-installed Godot 4.x shader skill  
**Size:** ~5KB SKILL.md + references/shading-language.md  
**Output:** 132-line Godot 4.3+ canvas_item dissolve shader with fBm noise + dual-smoothstep glow

Solid intermediate Godot shader skill. The pitfall documentation is excellent, especially the 3.x to 4.x migration guide. Pattern examples are immediately usable.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 8/10 | Valid Godot 4.3+ GDShader, proper 4.x conventions |
| Documentation Quality | 7/10 | Pitfall section is excellent. Pattern examples are clear. |
| Practical Usability | 9/10 | Copy-paste patterns, GDScript integration example included |
| Engine Coverage | 5/10 | Godot only, canvas_item focused, limited spatial coverage |
| Performance Awareness | 6/10 | Mentions discard cost, but no deep optimization guidance |
| Pitfall Handling | 8/10 | 3.x to 4.x renames, color hint migration, UV repeat, precision drift |
| Example Completeness | 6/10 | Dissolve + glow produced well. No vertex displacement, no 3D dissolve. |
| Originality | 5/10 | Standard Godot shader patterns, well-presented but conventional |

**Wins:** Pitfall documentation is top-notch. 3.x to 4.x migration notes saved real time. Pattern examples are copy-paste ready. GDScript integration example included.

**Misses:** No 3D/spatial dissolve example. No vertex() function examples. Procedural noise not covered - assumes external NoiseTexture2D. No render mode hints for 2D transparency.

---

### 5. shader-programming - 68/100

**Source:** Pre-installed cross-engine shader fundamentals  
**Size:** ~4KB SKILL.md + references/effects.md  
**Output:** 282-line standalone HTML with WebGL GLSL, procedural noise, layered glow

The most cross-engine shader skill available. Teaches concepts that port across GLSL and HLSL. The dissolve recipe (discard + smoothstep edge + mix glow) is immediately usable.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 8/10 | Valid WebGL GLSL, proper vertex/fragment pipeline |
| Documentation Quality | 6/10 | Good pitfall section. HLSL mapping table is useful. |
| Practical Usability | 6/10 | Needs WebGL bootstrap boilerplate (not provided by skill) |
| Engine Coverage | 9/10 | Engine-agnostic concepts. HLSL equivalents throughout. |
| Performance Awareness | 7/10 | Branch-light guidance, precision warnings, discard caveats |
| Pitfall Handling | 7/10 | Coordinate space mixing, normalize, UV origin, branching, precision |
| Example Completeness | 7/10 | Dissolve + glow + vignette + grid. No animation guidance. |
| Originality | 5/10 | Standard shader concepts, well-curated but conventional |

**Wins:** HLSL mapping table (mix/lerp, fract/frac, etc.) is practical. Cross-engine framing avoids becoming stale. Pitfall section covers real-world gotchas.

**Misses:** No procedural noise pattern - assumes external texture. No WebGL bootstrap guidance. `discard` recommendation contradicts pitfall warning. No animation guidance.

---

### 6. shader-dev-martguerita - 58/100

**Source:** martgueritainaccurate875/skills (GitHub, 5 stars)  
**Size:** 299-line SKILL.md (describes 36 technique files that DON'T EXIST)  
**Output:** 373-line WebGL2 HTML - impressive output but largely from LLM's own knowledge, not the skill

The framework is top-notch, but the content is missing. The SKILL.md reads like a really well-designed syllabus for a shader course - but the textbook chapters haven't been written yet.

| Attribute | Score | Notes |
|---|---|---|
| Code Correctness | 6/10 | Output compiles, but skill didn't guide the implementation |
| Documentation Quality | 7/10 | Excellent structure, routing table, WebGL2 rules. But technique files missing. |
| Practical Usability | 4/10 | Technique files don't exist. No code templates to use. |
| Engine Coverage | 5/10 | WebGL2 only. No game engine coverage. |
| Performance Awareness | 6/10 | Budget numbers in SKILL.md but not applied (missing technique files) |
| Pitfall Handling | 7/10 | TDZ warning, function ordering, macro limits - all real and useful |
| Example Completeness | 3/10 | Routing table maps techniques but they don't exist |
| Originality | 7/10 | 36-technique architecture is ambitious. WebGL2 adaptation rules are gold. |

**Wins:** WebGL2 Adaptation Rules are excellent (gl_FragCoord vs fragCoord, mainImage wrapper, #version 300 es). TDZ warning prevents white screen crashes. Performance budget has concrete numbers. Technique routing table is well-designed.

**Misses:** The referenced technique files (techniques/procedural-noise.md, etc.) DON'T EXIST. No actual code templates. No dissolve-specific guidance. The skill tells you WHAT techniques to use but not HOW to implement them.

---

## Key Findings R19

1. **Classification-first skills win** - hlsl-shader-skill's 5-path classification (A-E) prevents fundamental mistakes before they happen. The recipe library delivers production-quality code.

2. **Anti-pattern documentation is underrated** - godot-shaders-basics's "NEVER Do" section with 12 specific rules and alternatives is worth more than most paid shader courses. The irony: its own example code violates rule #1 (uses discard).

3. **Quality bars transform shader output** - cinematic-web's "cinematic, not cartoon" philosophy produces results that look 10x better than standard AI shader output. The post-processing grade stack (bloom + vignette + grain + ACES) is 80% of the difference.

4. **Incompleteness hurts ambition** - shader-dev-martguerita has the best-designed architecture (36 techniques, routing table, WebGL2 rules) but the technique files don't exist. Without actual code templates, the skill is mostly a skeleton.

5. **Cross-engine skills need WebGL bootstrap** - shader-programming teaches GLSL concepts perfectly but doesn't show how to run them in a browser. The JS boilerplate is a separate learning hurdle that the skill ignores.

6. **Godot shader skills are maturing** - Two Godot skills tested this round. The basics skill (78) outperforms the general one (72) because of its anti-pattern focus and 12 working reference scripts.

---

## Updated Combined Rankings (Top 15)

| Rank | Skill | Score | Round | Notes |
|---|---|---|---|---|
| 1 | ascii-dither-shader | 90/100 | R15 | Research-backed GPU dithering |
| 2 | ue-hlsl-materials | 89/100 | R1 | Deepest shader skill ever seen |
| 3 | ascii-shader-tsx | 89/100 | R15 | Self-contained React ASCII components |
| 4 | particle-system | 89/100 | R15 | GPU particles at 60k+ scale |
| 5 | web-shaders-agent-kit | 87/100 | R15 | Full web shader platform matrix |
| 6 | unity-shader-dev | 85/100 | R15 | Massive 116-file reference library |
| 6 | hlsl-shader-skill | 85/100 | R19 | **NEW** Classification-first HLSL workflow |
| 8 | p5js-to-shader-dennoko | 85/100 | R18 | Specialized p5.js converter |
| 9 | web-shader-extractor | 84/100 | R15 | Web shader extraction tool |
| 10 | awwwards-motion | 83/100 | R14 | Encyclopedic creative web reference |
| 11 | devallibus/shaderbase-skills | 82/100 | R17 | Modular GLSL toolkit, 8 sub-skills |
| 12 | mobile-post-processing | 78/100 | R18 | Unity URP mobile post-FX |
| 12 | godot-shaders-basics | 78/100 | R19 | **NEW** Godot 4.7 anti-pattern focused |
| 14 | cinematic-web | 76/100 | R19 | **NEW** "Cinematic not cartoon" Three.js |
| 15 | threejs-shaders | 79/100 | R17 | Best Three.js shader integration |

---

## Gaps Still Unsolved

- No dedicated compute shader skill (GPGPU, raytracing)
- No WebGPU/WGSL shader writing skill with SKILL.md
- No dedicated post-processing pipeline skill (bloom, SSAO, DOF as system)
- No VR/XR shader skills
- Shader performance optimization is still under-addressed
- No TouchDesigner shader skills tested yet (td-glsl, td-pops-compute installed but untested)
- No Houdini/VEX shader skills tested yet (hou-vex installed but untested)
