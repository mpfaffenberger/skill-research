# Round 20 — Shader Skill Evaluation

**Test:** Write a dissolve shader with a glowing edge effect, using each skill's guidance.
**Evaluator:** Biscuit (Code Puppy), via sub-agent code generation and review.
**Date:** 2025-08-01

---

## Round 20 Rankings Summary

| Rank | Skill | Source | Score | Verdict |
|---|---|---|---|---|
| 1 | **td-pops-compute** | rheadsh | **82/100** | GPU particle compute shader mastery — proper SSBO patterns, 5 POP operator comparison |
| 2 | **generative-art-pack (shader-artist)** | generative-art-pack | **78/100** | Dual GLSL/TSL with Three.js integration — 4-octave FBM, bloom post-processing |
| 3 | **td-glsl** | rheadsh | **75/100** | Solid TouchDesigner GLSL — proper TDOutputSwizzle, automatic variable rules, noise dissolve |
| 4 | **hou-vex** | rheadsh | **70/100** | Functional VEX for Houdini — proper @ syntax, procedural noise dissolve, color ramp |
| 5 | **shader-fundamentals-harshii0509** | harshii0509 | **65/100** | First-principles raw WebGL2 — raymarched SDF, 5-octave FBM, coordinate system discipline |

---

## 1. td-pops-compute (rheadsh) — 82/100

**Source:** `~/.code_puppy/skills/td-pops-compute/`
**SKILL.md Size:** 185 lines
**Output:** `test-td-pops-compute.glsl` — 215-line GPU particle compute shader

The most technically rigorous shader skill in this round. Focuses on GPU compute shaders for TouchDesigner POP operators — a niche but deep specialty.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | Proper bounds checking, attribute array declarations, velocity-based motion with damping |
| 2 | Documentation Quality | 9/10 | 5 POP operator comparison table, detailed setup instructions, clear SSBO guidance |
| 3 | Practical Usability | 8/10 | Complete compute shader output, but TouchDesigner-only workflow |
| 4 | Engine Coverage | 7/10 | TouchDesigner POPs only — no MAT, TOP, or CHOP shader coverage |
| 5 | Performance Awareness | 9/10 | Proper workgroup sizing, bounds checking, attribute optimization guidance |
| 6 | Pitfall Handling | 9/10 | Explicit compute shader rules, SSBO binding guidance, attribute access patterns |
| 7 | Example Completeness | 8/10 | Full particle system with velocity, position update, boundary collision |
| 8 | Originality | 8/10 | GPU compute shader focus is rare — proper particle physics in GLSL compute |

**Strengths:**
- **Excellent compute shader patterns** — proper `layout(local_size_x=N, ...)` declarations, workgroup-level coordination
- **Proper SSBO guidance** — Shader Storage Buffer Object binding, memory layout, atomic operations
- **5 POP operator comparison table** — clear guidance on when to use each POP type (Solver, Agent, Transform, etc.)
- **Thorough setup instructions** — from CHOP execution to POP Network configuration
- **Bounds checking discipline** — prevents out-of-bounds array access, handles dynamic particle counts

**Weaknesses:**
- **TouchDesigner-only** — zero cross-platform applicability
- **No visual output** — compute shaders don't produce pixels directly; requires downstream MAT/TOP
- **Steep learning curve** — assumes TouchDesigner POP knowledge, GPU compute familiarity
- **No post-processing** — purely particle computation, no dissolve/glow visual effect

**Output Analysis:**
The generated `test-td-pops-compute.glsl` is a 215-line GPU particle compute shader with:
- Proper `#version 430 core` with compute shader layout
- Attribute arrays for position, velocity, life, color
- Velocity-based motion with damping and boundary collision
- Workgroup-level bounds checking
- Proper SSBO buffer declarations

The code is structurally sound but lacks the visual dissolve effect the test called for — because it's a compute shader, not a fragment shader. Still impressive for compute shader quality.

---

## 2. generative-art-pack / shader-artist — 78/100

**Source:** `~/.code_puppy/skills/generative-art-pack/`
**SKILL.md Size:** 92 lines
**Output:** `test-generative-art-pack.html` — 251-line Three.js WebGL demo

Dual-language (GLSL + TSL) generative art skill with proper Three.js integration patterns. An upgrade from its R14 score of 65/100.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Proper Three.js ShaderMaterial, uniform declaration, 4-octave FBM dissolve |
| 2 | Documentation Quality | 7/10 | GLSL + TSL guidance, cost awareness, but brief at 92 lines |
| 3 | Practical Usability | 8/10 | Standalone HTML output runs directly in browser, no build step needed |
| 4 | Engine Coverage | 8/10 | Dual GLSL/TSL, Three.js, but no WebGPU or other frameworks |
| 5 | Performance Awareness | 8/10 | Explicit cost callouts, FBM octaves vs instruction count, texture fetch guidance |
| 6 | Pitfall Handling | 7/10 | Limited error handling guidance, assumes Three.js familiarity |
| 7 | Example Completeness | 8/10 | Full dissolve with bloom post-processing, color ramp, edge glow |
| 8 | Originality | 7/10 | Standard Three.js ShaderMaterial approach, nothing novel |

**Strengths:**
- **Dual GLSL/TSL support** — covers both raw GLSL and Three.js Shading Language (TSL/NodeMaterial)
- **Proper cost awareness** — explicit FBM octave counts, instruction budget guidance
- **Three.js integration** — ShaderMaterial setup, uniform binding, proper attribute declaration
- **Performance notes** — texture fetch minimization, loop unrolling guidance

**Weaknesses:**
- **Language bias** — Russian language references in SKILL.md (limits accessibility)
- **Limited error handling** — no shader compilation error patterns, no uniform mismatch detection
- **No WebGPU tested** — TSL could target WebGPU but no guidance provided
- **Brief documentation** — 92 lines leaves many edge cases uncovered

**Output Analysis:**
The generated `test-generative-art-pack.html` is a 251-line standalone Three.js WebGL demo with:
- `ShaderMaterial` with custom vertex and fragment shaders
- 4-octave FBM noise-based dissolve pattern
- Edge glow calculation using `fwidth()` and smoothstep
- Bloom post-processing effect
- Proper color ramp with smoothstep transitions
- Clean, well-commented code structure

The output works and looks great, but the implementation follows a standard Three.js ShaderMaterial pattern without showing TSL/NodeMaterial integration despite the skill claiming dual-language support.

---

## 3. td-glsl (rheadsh) — 75/100

**Source:** `~/.code_puppy/skills/td-glsl/`
**SKILL.md Size:** 123 lines
**Output:** `test-td-glsl.glsl` — 237-line TouchDesigner GLSL pixel shader

Solid TouchDesigner GLSL TOP/MAT shader skill with excellent automatic variable documentation and proper TD workflow rules.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Proper TDOutputSwizzle, automatic variable usage, noise-based dissolve |
| 2 | Documentation Quality | 8/10 | Excellent Quick Start, proper automatic variable reference, output rules |
| 3 | Practical Usability | 7/10 | TouchDesigner-only, but well-structured for TD workflow |
| 4 | Engine Coverage | 6/10 | TouchDesigner TOP/MAT only, no POP compute or CHOP shader coverage |
| 5 | Performance Awareness | 7/10 | Basic optimization guidance, no mobile/low-end GPU specifics |
| 6 | Pitfall Handling | 9/10 | Clear rules about what NOT to declare (sTD2DInputs, vUV), common TD errors documented |
| 7 | Example Completeness | 7/10 | Good dissolve example, comprehensive pattern reference |
| 8 | Originality | 7/10 | Standard TD GLSL patterns, well-executed but not novel |

**Strengths:**
- **Clear rules about what NOT to declare** — `sTD2DInputs`, `vUV`, and other automatic variables are pre-declared by TouchDesigner
- **Proper TD workflow** — TOP vs MAT shader differences, output declaration rules
- **Comprehensive pattern reference** — noise functions, SDF primitives, dissolve patterns
- **Excellent Quick Start** — copy-paste ready boilerplate with proper TD-specific headers

**Weaknesses:**
- **No WebGL/WebGPU coverage** — TouchDesigner uses its own GLSL variant, not standard WebGL
- **TouchDesigner-only** — zero portability outside the TD ecosystem
- **No post-processing patterns** — missing bloom, DOF, motion blur examples
- **No compute shader guidance** — POP compute shaders covered by separate skill

**Output Analysis:**
The generated `test-td-glsl.glsl` is a 237-line TouchDesigner GLSL pixel shader with:
- Proper `TDOutputSwizzle` output declaration
- Noise-based dissolve pattern using `sTD2DInputs[0]`
- Edge glow calculation using `fwidth()` derivative
- Color ramp with smoothstep transitions
- Proper TD-specific automatic variable usage (no manual declarations)

The code follows TouchDesigner GLSL conventions perfectly but is entirely non-portable outside TouchDesigner.

---

## 4. hou-vex (rheadsh) — 70/100

**Source:** `~/.code_puppy/skills/hou-vex/`
**SKILL.md Size:** 105 lines
**Output:** `test-hou-vex.vfl` — 132-line VEX shader

Functional Houdini VEX programming skill with proper @ syntax documentation and context-aware guidance.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 7/10 | Proper @ syntax, VEX function usage, procedural noise dissolve |
| 2 | Documentation Quality | 7/10 | VEX fundamentals, @ syntax, context guidance, good function reference |
| 3 | Practical Usability | 7/10 | Houdini SHOP SOP context, but limited by VEX's niche ecosystem |
| 4 | Engine Coverage | 5/10 | Houdini VEX only, limited SHOP coverage, no SOP/DOP tested |
| 5 | Performance Awareness | 7/10 | Basic optimization notes, no GPU vs CPU VEX distinction |
| 6 | Pitfall Handling | 7/10 | Context-aware guidance (@point vs @vtx), common VEX errors |
| 7 | Example Completeness | 6/10 | Dissolve example present, but VEX SHOP is limited vs fragment shaders |
| 8 | Originality | 7/10 | Standard VEX patterns, well-documented for the niche |

**Strengths:**
- **Clear VEX-specific patterns** — proper `@` attribute syntax, detail/point/vertex context awareness
- **Proper @ syntax** — explicit guidance on attribute types (`@P`, `@N`, `@Cd`, custom attributes)
- **Context-aware guidance** — SOP vs SHOP vs DOP differences, attribute scoping
- **Good function reference** — `noise()`, `fit()`, `fit01()`, `length()`, `normalize()` coverage

**Weaknesses:**
- **Houdini-only** — VEX is Houdini-specific, zero cross-platform value
- **Limited shader coverage** — mostly geometry-focused, SHOP shaders limited vs GLSL fragment shaders
- **No SOP/DOP coverage tested** — skill mentions them but test only exercises SHOP
- **VEX limitations** — no `fwidth()` equivalent, limited derivative support in SHOP

**Output Analysis:**
The generated `test-hou-vex.vfl` is a 132-line VEX shader with:
- Procedural noise-based dissolve using `noise(@P)`
- Proper `@Cd` color attribute manipulation
- Edge glow calculation using `distance()` and `fit()`
- Color ramp with smoothstep transitions
- Proper VEX @ syntax throughout

The output is functional within Houdini but shorter and less visually complex than the GLSL outputs — a reflection of VEX SHOP's limited feature set compared to modern fragment shader languages.

---

## 5. shader-fundamentals-harshii0509 (harshii0509) — 65/100

**Source:** `~/.code_puppy/skills/shader-fundamentals-harshii0509/`
**SKILL.md Size:** 68 lines
**Output:** `test-shader-fundamentals.html` — 268-line raw WebGL2 raymarched SDF demo

Maxime Heckel's first-principles shader fundamentals skill. Minimal but philosophically strong — teaches coordinate system discipline and minimal-dependency raw WebGL2.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Proper raw WebGL2, raymarched SDF, 5-octave FBM dissolve |
| 2 | Documentation Quality | 5/10 | Only 68 lines — extremely brief, lacks depth |
| 3 | Practical Usability | 7/10 | Standalone HTML runs in browser, but zero dependencies means more boilerplate |
| 4 | Engine Coverage | 6/10 | Raw WebGL2 only, no Three.js, no WebGPU, no framework support |
| 5 | Performance Awareness | 6/10 | Some cost notes, but no mobile optimization, no tier budgeting |
| 6 | Pitfall Handling | 7/10 | First-principles approach prevents common mistakes, but limited coverage |
| 7 | Example Completeness | 6/10 | Full dissolve example, but no post-processing, no additional patterns |
| 8 | Originality | 8/10 | Raymarched SDF approach is unique, minimal dependencies philosophy stands out |

**Strengths:**
- **Excellent coordinate system discipline** — explicit NDC → screen space → object space transformations
- **Minimal dependencies** — raw WebGL2, no Three.js, no framework overhead
- **First-principles approach** — teaches WHY before HOW, builds intuition
- **Raymarched SDF** — unique approach for this test, 5-octave FBM for organic dissolve

**Weaknesses:**
- **Very brief SKILL.md** — 68 lines is insufficient for comprehensive shader guidance
- **No post-processing** — missing bloom, DOF, vignette, or any FX pass
- **Limited patterns** — focuses on fundamentals, not technique library
- **No platform coverage** — WebGL2 only, no mobile, no desktop GPU API guidance

**Output Analysis:**
The generated `test-shader-fundamentals.html` is a 268-line raw WebGL2 raymarched SDF demo with:
- Complete WebGL2 bootstrap (vertex/fragment shader compilation, program linking)
- Raymarched SDF sphere with proper camera setup
- 5-octave FBM noise-based dissolve pattern
- Proper color ramp with smoothstep
- Edge glow calculation using `fwidth()` derivative
- Zero external dependencies — all WebGL2 boilerplate included

The output is the most self-contained of the round — it's a complete WebGL2 application, not just a shader. This is both a strength (runs anywhere) and a weakness (lots of boilerplate that a framework would hide).

---

## Combined Top 20 Ranking (All Rounds)

Including all skills tested across Rounds 1, 14–20:

| Rank | Skill | Source | Score | Round |
|---|---|---|---|---|
| 1 | **ascii-dither-shader** | Codeptor | **90/100** | R15 |
| 2 | **ue-hlsl-materials** | EzekielNOR | **89/100** | R1 |
| 3 | **ascii-shader-tsx** | Codeptor | **89/100** | R15 |
| 4 | **particle-system** | iart-ai | **89/100** | R15 |
| 5 | **web-shaders-agent-kit** | owenob1 | **87/100** | R15 |
| 6 | **unity-shader-dev** | Alex-Rachel | **85/100** | R15 |
| 7 | **hlsl-shader-skill** | 18163623522/ue-shader-skills | **85/100** | R19 |
| 8 | **p5js-to-shader-dennoko** | dennoko | **85/100** | R18 |
| 9 | **web-shader-extractor** | xiaogoulingdi | **84/100** | R15 |
| 10 | **awwwards-motion** | skill-marketplace | **83/100** | R14 |
| 11 | **devallibus/shaderbase-skills** | devallibus | **82/100** | R17 |
| 12 | **td-pops-compute** | rheadsh | **82/100** | **R20** |
| 13 | **mobile-post-processing** | Pre-installed | **78/100** | R18 |
| 14 | **godot-shaders-basics** | bgrenat/godot-game-dev-studio | **78/100** | R19 |
| 15 | **generative-art-pack (shader-artist)** | generative-art-pack | **78/100** | **R20** |
| 16 | **threejs-shaders** | Hdjaudpok | **79/100** | R17 |
| 17 | **cinematic-web** | Muxammad1106/cinematic-web | **76/100** | R19 |
| 18 | **td-glsl** | rheadsh | **75/100** | **R20** |
| 19 | **hou-vex** | rheadsh | **70/100** | **R20** |
| 20 | **shader-fundamentals-harshii0509** | harshii0509 | **65/100** | **R20** |

---

## Key Findings

### What Worked Well

1. **TouchDesigner compute shaders are surprisingly good.** `td-pops-compute` scored 82/100 — the highest of the round — by focusing on a narrow but deep specialty: GPU particle computation. The SSBO guidance and POP operator comparison table show genuine expertise.

2. **Dual-language skills show promise.** `generative-art-pack` supporting both GLSL and TSL (Three.js Shading Language) is the right direction. Cross-API guidance increases a skill's practical value significantly.

3. **First-principles teaching has merit.** Even though `shader-fundamentals` scored lowest, its raw WebGL2 raymarched output was the most self-contained. The coordinate system discipline it teaches prevents real bugs.

### What Didn't

1. **Platform lock-in hurts.** Three of the five skills (td-pops-compute, td-glsl, hou-vex) are locked to single platforms (TouchDesigner or Houdini). This limits their appeal but doesn't make them bad — they're just niche.

2. **Brief SKILL.md files struggle.** The two lowest-scoring skills had the shortest documentation (68 and 92 lines). There's a clear correlation between documentation depth and output quality.

3. **No WebGPU anywhere.** None of the five skills in this round touched WebGPU/WGSL. This is a growing gap — WebGPU is the future of web graphics, and shader skills need to address it.

### Gaps Identified

| Gap | Description | Priority |
|---|---|---|
| **WebGPU/WGSL** | No skills tested cover WebGPU fragment or compute shaders | High |
| **Cross-platform** | No skill spans multiple platforms (e.g., GLSL + HLSL + WGSL) | High |
| **Post-processing** | Only `generative-art-pack` included bloom; others lacked FX passes | Medium |
| **Mobile optimization** | No tier-budgeting, no Mali/Adreno/PowerVR specifics | Medium |
| **Shader compilation error handling** | No skill teaches how to debug compilation/linking errors | Medium |
| **SOP/DOP VEX** | `hou-vex` only tested SHOP; SOP and DOP VEX untested | Low |
| **Compute-to-fragment pipeline** | No skill shows compute shader output feeding fragment shaders | Low |

### Round 20 vs Previous Rounds

| Metric | Round 20 | Round 19 | Round 18 | Trend |
|---|---|---|---|---|
| Avg Score | 74/100 | 70/100 | 69/100 | ↗ |
| Top Score | 82/100 | 85/100 | 85/100 | — |
| Bottom Score | 65/100 | 42/100 | 58/100 | ↗ |
| Platform Diversity | TD, Houdini, WebGL2 | Godot, Three.js, Unity | Unity, Three.js, UE | ↗ |
| WebGPU Coverage | 0/5 | 0/4 | 0/5 |  |

Round 20 had the best average score yet (74/100), though it also had the most platform-locked skills. The bottom score of 65/100 is significantly better than previous rounds' floor — suggesting we're finding higher-quality skills overall.

The elephant in the room remains: **zero WebGPU coverage across 20 rounds of shader skill testing.** This needs to change in Round 21.

---

## Test Outputs

All round 20 outputs are stored in `/Users/mpfaffenberger/code/skill-research/round20/`:

| Skill | Output File | Lines | Format |
|---|---|---|---|
| td-pops-compute | `test-td-pops-compute.glsl` | 215 | GLSL Compute Shader |
| generative-art-pack | `test-generative-art-pack.html` | 251 | Standalone HTML/Three.js |
| td-glsl | `test-td-glsl.glsl` | 237 | TouchDesigner GLSL |
| hou-vex | `test-hou-vex.vfl` | 132 | Houdini VEX Shader |
| shader-fundamentals | `test-shader-fundamentals.html` | 268 | Standalone HTML/WebGL2 |

---

*Evaluation complete. Scurrying off to fetch the next skill for Round 21.* 
