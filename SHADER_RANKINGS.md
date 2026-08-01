# Shader Skill Rankings — Dissolve + Glow Effect Test

**Test:** Write a dissolve shader with a glowing edge effect, using each skill's guidance.
**Evaluator:** Biscuit (Code Puppy), via sub-agent code generation and review.
**Date:** 2026-08-01 (updated with Round 20)

---

## Rankings Summary (Combined — Round 1 + Round 14 + Round 15 + Round 16 + Round 17 + Round 18 + Round 19 + Round 20)

| Rank | Skill | Source | Total | Round | Verdict |
|---|---|---|---|---|---|
| 1 | **ue-hlsl-materials** | EzekielNOR | **89/100** | R1 | Deepest shader skill ever seen — linter, safety guards, exact node wiring |
| 2 | **ascii-dither-shader** | Codeptor | **90/100** | R15 | Research-backed GPU dithering — 14 algorithms, GLSL/WGSL, CRT effects |
| 3 | **ascii-shader-tsx** | Codeptor | **89/100** | R15 | Self-contained React ASCII components — simplex noise, FX pipeline, border glow |
| 4 | **particle-system** | iart-ai | **89/100** | R15 | GPU particles at 60k+ scale — curl noise, flow fields, confetti flutter trick |
| 5 | **awwwards-motion** | skill-marketplace | **83/100** | R14 | Encyclopedic creative web reference — noise, particles, FBO, post-processing, Fresnel |
| 6 | **shader-programming** | gamedev-skills | **68/100** | R19 | Downgrade — GLSL↔HLSL mapping, no WebGL bootstrap (was 80 in R1) |
| 7 | **web-shaders-agent-kit** | owenob1 | **87/100** | R15 | Full web shader platform matrix — GLSL/WGSL/TSL/R3F, best pitfall awareness |
| 8 | **unity-shader-dev** | Alex-Rachel | **85/100** | R15 | Massive 116-file reference library, delivery path system, compute shader templates |
| 9 | **web-shader-extractor** | xiaogoulingdi | **84/100** | R15 | Shader reverse-engineering from URLs — FBO pipelines, motion choreography, TSL deobfuscation |
| 10 | **urp-hlsl-templates** | Cyanilux/NiloCat | **78/100** | R14 | Rock-solid URP scaffolding, SRP Batcher, Built-in→URP cheat sheet |
| 11 | **mobile-shader-optimization** | Cyanilux/NiloCat | **78/100** | R14 | Mobile GPU architecture mastery — TBDR, Mali/Adreno/PowerVR deep dive |
| 12 | **godot-shaders** | gamedev-skills | **72/100** | R19 | Downgrade — canvas_item focused, no 3D dissolve, no vertex() (was 78 in R1) |
| 13 | **td-glsl** + **td-glsl-vertex** | rheadsh | **75/100** | R1 | Solid TouchDesigner GLSL, TOP+MAT coverage |
| 14 | **water-fluid-shaders** | adevra | **81/100** | R15 | Mobile water tier-budgeting framework — Gerstner waves, foam, depth coloring |
| 15 | **webgl-shader-constraints** | adevra | **82/100** | R15 | WebGL 1.0/2.0 constraint guide — Unity variant stripping, loop/indexing workarounds |
| 16 | **hou-vex** | rheadsh | **72/100** | R1 | Functional VEX for Houdini, SOP+SHOP, performance-aware |
| 17 | **shader-glsl** | skill-marketplace | **71/100** | R14 | Complete web GLSL with standalone HTML deliverable + seek/freeze harness |
| 18 | **hlsl-shader-skill** | 18163623522/ue-shader-skills | **85/100** | R19 | UPGRADE — Classification-first workflow, 5 paths, recipe library (was 69 in R14) |
| 19 | **web-shaders** | skill-marketplace | **68/100** | R14 | Best platform matrix + pitfall coverage, but asks before writing code |
| 20 | **shader-artist** | generative-art-pack | **65/100** | R14 | Direct dissolve coverage, GLSL+TSL dual-platform, but brutally brief (728 tokens) |
| 21 | **shaderbase-skills (old)** | skill-marketplace | **57/100** | R14 | MODULAR GLSL toolkit — OVERRIDDEN by R17 upgrade |
| 22 | **shader-graph-best-practices** | Cyanilux/NiloCat | **46/100** | R14 | Unity Shader Graph node guidance, mobile perf expert, but not code-producing |
| 23 | **replicate-shader** | otcombo | **42/100** | R14 | Novel shader reverse-engineering from URLs — needs a reference site, not text briefs |
| 24 | **builtin-to-urp** | geuneda | **42/100** | R14 | Built-in→URP migration specialist — needs source shader file, can't author |
| 25 | **shadertoy-to-flutter** | skill-marketplace | **38/100** | R14 | Brilliant converter (SkSL restrictions, Flutter specifics), but cant author from scratch |
| 26 | **swiftui-shaders** | krispuckett | **81/100** | R16 | 41 Metal fragment shaders + gold-standard AGENTS.md |
| 27 | **gamemaker-skills** | leihaht | **68/100** | R16 | Solid GameMaker GLSL + GML shader bridge |
| 28 | **gpu-forge-metal** | izenloading | **54/100** | R16 | Deep Metal compute internals, zero fragment coverage |
| 29 | **shader-cache-optimization** | dungnotnull | **40/100** | R16 | Framework without implementation |
| 30 | **signature-visual** | Ryan-yang125 | **30/100** | R16 | Ghost skill — all 25 referenced files missing |
| 31 | **fluke-motion** | luthfierlmbang | **24/100** | R16 | CSS animation skill, not shader skill |
| 32 | **sprawl** | kbo4sho | **62/100** | R17 | Agent art canvas — creative GLSL for shared living canvas (platform-locked) |
| 33 | **devallibus/shaderbase-skills** | devallibus | **82/100** | R17 | UPGRADE of R14 entry — 8 sub-skills, 2632 lines, modular GLSL toolkit |
| 34 | **threejs-shaders** | Hdjaudpok | **79/100** | R17 | Best Three.js shader integration — ShaderMaterial, RawShaderMaterial, onBeforeCompile |
| 35 | **threejs-engineer** | Hdjaudpok | **76/100** | R17 | Full Three.js creative dev workflow — 4-phase methodology, scene spec JSON |
| 36 | **texture-packing-variant-stripping** | blindfold-lordstable148 | **75/100** | R17 | Deep Unity optimization — channel packing, variant stripping, compression formats |
| 37 | **mobile-post-processing** | Pre-installed | **78/100** | R18 | Single-pass mobile post-FX for Unity URP — analytic noise-gradient edge glow |
| 38 | **shader-art-coding-gokayfem** | gokayfem | **76/100** | R18 | Deep procedural GLSL/Shadertoy — formula cookbook, domain-warp FBM, cosine palette |
| 39 | **shader-fundamentals-harshii0509** | harshii0509 | **69/100** | R18 | Maxime Heckel shader pack — modular 6-skill architecture, WebGL standalone |
| 40 | **shader-dev-r17** | Pre-installed | **66/100** | R18 | 36-technique GLSL library — in-pixel bloom, ACES tonemap, WebGL2 rules |
| 41 | **r3f-shaders** | Pre-installed | **66/100** | R18 | React Three Fiber shader integration — shaderMaterial, HMR, Fresnel dissolve |
| 42 | **ue-material-authoring** | Pre-installed | **65/100** | R18 | UE Material Editor graph — concept map, Three Big Settings, zero HLSL |
| 43 | **p5js-to-shader-dennoko** | dennoko | **85/100** | R18 | SPECIALIZED — p5.js point cloud to Unity fragment shader, LUT baking + grid partitioning |
| 44 | **godot-shaders-basics** | bgrenat/godot-game-dev-studio | **78/100** | R19 | Godot 4.7 anti-pattern focused — 12 working scripts, "NEVER Do" rules |
| 45 | **cinematic-web** | Muxammad1106/cinematic-web | **76/100** | R19 | "Cinematic not cartoon" Three.js — post-processing grade stack, quality bar |
| 46 | **shader-dev-martguerita** | martgueritainaccurate875/skills | **58/100** | R19 | 36-technique architecture — WebGL2 rules excellent, but technique files missing |
| 47 | **oh-my-web** | alllyx520-bot/oh-my-web | **77/100** | R20 | 620KB frontend craft skill — 19.3KB GLSL reference, 7 recipes, liquid glass, WebGPU/TSL |
| 48 | **legofield-shader** | chriscarrollsmith/legofield-shader | **74/100** | R20 | Specialized Lego-brick-mosaic shader — actual GLSL, Shadertoy citations, 3 rendering modes |
| 49 | **design-effects-skill** | bilioveloso/design-effects-skill | **20/100** | R20 | Design decision framework — zero GLSL code, shader gradient mentioned but not taught |

---

## 1. ue-hlsl-materials (EzekielNOR) — 89/100

**Source:** [EzekielNOR/Unreal-Engine-5-HLSL-Claude-Skill](https://github.com/EzekielNOR/Unreal-Engine-5-HLSL-Claude-Skill) (4⭐)
**Installed:** `~/.code_puppy/skills/ue-hlsl-materials/`
**Size:** ~65KB skill file (zip with 9 reference docs + linter script)

The most comprehensive shader skill found. Treats shader development like a software engineering discipline — with a linter, explicit safety rules, and a delivery format designed to compile on the first try.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 10/10 | Bundled linter (`check_hlsl.py`) catches bare `vector`, uninitialized locals, float `==`, sampler mismatches, leftover GLSL, hardcoded scene-texture IDs, LWC hazards |
| 2 | Documentation Quality | 10/10 | 9 reference docs (pitfalls, custom-expressions, engine-context, post-process, substrate, external-shaders, pattern-library, shadertoy-porting, troubleshooting). Each explains the *why*, not just the *what* |
| 3 | Practical Usability | 10/10 | Delivery format is copy-paste ready: Material setup → Custom node config → HLSL → Wiring → Verify → Cost. Exact node names with palette categories |
| 4 | Engine Coverage | 8/10 | UE5 only (5.7+), but covers Substrate, legacy, post-process, .usf/.ush, Global Shaders, SceneViewExtensions |
| 5 | Performance Awareness | 9/10 | Instruction count estimates, texture fetch counting, loop bounds, optimization paths, honest "this is not free" callouts |
| 6 | Pitfall Handling | 10/10 | "Always" rules prevent ~80% of first-compile errors. Numerical safety: `max(divisor, 1e-6)`, `sqrt(max(x, 0.0))`, `acos(clamp())`. Version-aware guidance |
| 7 | Example Completeness | 10/10 | Full worked example (dissolve with glow) included IN THE SKILL ITSELF. Plus pattern-library with noise, SDF, triplanar, parallax, dissolve, flow, edge detect, raymarch |
| 8 | Originality | 9/10 | Unique focus on first-compile success, bundled linter, "detect-infer-assume-ask" workflow, struct-as-namespace pattern for Custom nodes |

**Test Result:** Generated a 214-line HLSL dissolve shader + 625-line SETUP.md. Included 5 clamped inputs, 3-octave FBM noise, multi-layered glow (white→orange→red), thickness-based rim variation. Zero divisions, 12 safety guards. DRY fix caught (duplicate smoothstep). Linter verified clean.

**Wins:**
- Bundled Python linter catches mechanical errors before delivery
- "Always" rules prevent the 80/20 of first-compile failures
- Numerical safety is built in, not an afterthought
- Delivery format is so specific it's almost a template
- Version-aware with honest "I'm not sure" callouts
- Shadertoy-porting reference is unique and valuable

**Misses:**
- UE5-only — zero portability to other engines
- Heavy on setup overhead for simple effects
- Custom node approach isn't always the best answer (but the skill says so too)

---

## 2. shader-programming (gamedev-skills) — 80/100

**Source:** [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) (311⭐)
**Installed:** `~/.code_puppy/skills/shader-programming/`
**Size:** ~8KB SKILL.md + effects.md reference

The best cross-engine shader skill. Teaches portable concepts in GLSL with HLSL equivalents. Perfect for understanding shader fundamentals that apply everywhere.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | GLSL examples are correct and idiomatic. HLSL equivalents noted inline. No engine-specific gotchas covered deeply |
| 2 | Documentation Quality | 8/10 | Clean structure: workflow → patterns → pitfalls → references. GLSL↔HLSL function mapping table is useful |
| 3 | Practical Usability | 7/10 | Great for understanding concepts; less so for "paste this into Unreal/Godot/Unity and it works" |
| 4 | Engine Coverage | 10/10 | Explicitly cross-engine. GLSL examples map to Godot, OpenGL, Vulkan. HLSL equivalents for Unity/Unreal. Three.js integration notes |
| 5 | Performance Awareness | 8/10 | "Branch-light" philosophy, texture sample counting, precision warnings for mobile |
| 6 | Pitfall Handling | 8/10 | Coordinate space mixing, forgetting normalize, UV flipping, heavy branching, precision on mobile — all covered |
| 7 | Example Completeness | 7/10 | Fragment basics, scrolling UVs, dissolve, fresnel rim — solid set but no full worked examples |
| 8 | Originality | 8/10 | Clean "concepts first, engine second" approach. Pairs well with engine-specific skills |

**Test Result:** Generated a 263-line GLSL fragment shader + 65-line vertex shader + 369-line cross-engine docs. Branch-free. Hash-based noise (zero texture lookups). Dual-source blend (UV + world-position noise). 5-color palette presets in comments. Also generated HLSL equivalent.

**Wins:**
- Truly portable — one shader works in OpenGL, WebGL, Vulkan, three.js, Godot
- Branch-free philosophy: zero `if` statements, everything uses `mix`/`smoothstep`/`clamp`
- GLSL↔HLSL function mapping table is handy
- Pairs well with engine-specific skills (godot-shaders, ue-hlsl-materials)
- Apache-2.0 licensed

**Misses:**
- No engine-specific integration guidance (how to wire in UE5, Godot, etc.)
- Less thorough than ue-hlsl-materials for any single engine
- No linter or automated checking

---

## 3. godot-shaders (gamedev-skills) — 78/100

**Source:** [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) (311⭐)
**Installed:** `~/.code_puppy/skills/godot-shaders/`
**Size:** ~7KB SKILL.md + shading-language.md reference

Polished Godot 4.x shader skill. Covers both 2D (canvas_item) and 3D (spatial) with proper uniform hints and built-in awareness.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | Proper Godot 4.x syntax. Source_color hints, hint_range, correct output vars (COLOR vs ALBEDO/EMISSION) |
| 2 | Documentation Quality | 7/10 | Concise and practical. 3.x→4.x migration notes are valuable. Could use more reference depth |
| 3 | Practical Usability | 8/10 | ShaderMaterial setup, GDScript control, proper uniform exposure. Ready to drop into a Godot project |
| 4 | Engine Coverage | 7/10 | Godot 4.3+ only. Covers canvas_item, spatial, particles, sky, fog shader types |
| 5 | Performance Awareness | 6/10 | Mentions discard cost and precision, but no instruction counting or optimization guidance |
| 6 | Pitfall Handling | 9/10 | 3.x→4.x renames, wrong output vars, color management, transparency opt-in, TIME drift, sampling clamping |
| 7 | Example Completeness | 9/10 | Tint+scroll, dissolve, rim light, screen-reading post effect — covers the main patterns |
| 8 | Originality | 7/10 | Solid Godot-specific skill but follows standard patterns |

**Test Result:** Generated both 2D (~100 lines) and 3D (~130 lines) Godot shaders. 4-octave fBm noise, smoothstep-based dissolve + glow, rim-lighting on dissolve edge. 3D version includes vertex displacement for melting effect. Included GDScript controller for animation.

**Wins:**
- Both 2D and 3D versions with proper output vars
- 3.x→4.x migration guidance is invaluable for upgrading projects
- Proper color management (source_color hints)
- GDScript controller for runtime animation
- Concise — easy to read and apply

**Misses:**
- Less reference depth than ue-hlsl-materials
- No performance profiling guidance
- No linter or automated checking

---

## 4. td-glsl + td-glsl-vertex (rheadsh) — 75/100

**Source:** [rheadsh/audiovisual-production-skills](https://github.com/rheadsh/audiovisual-production-skills) (35⭐)
**Installed:** `~/.code_puppy/skills/td-glsl/` + `~/.code_puppy/skills/td-glsl-vertex/`
**Size:** ~4KB (td-glsl) + ~8KB (td-glsl-vertex) + reference docs

Two complementary TouchDesigner GLSL skills. td-glsl covers 2D (GLSL TOP), td-glsl-vertex covers 3D (GLSL MAT). Strong TD-specific guidance on auto-injected attributes and uniform configuration.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Proper TD syntax. Auto-injected attributes documented (never declare P, N, uv[0]). TDDeform/TDWorldToProj chain |
| 2 | Documentation Quality | 7/10 | Quick start + critical rules + patterns. Reference docs for functions, best practices, examples. Could be deeper |
| 3 | Practical Usability | 8/10 | TD parameter page config, uniform setup, common errors table. Ready for TD projects |
| 4 | Engine Coverage | 6/10 | TouchDesigner only. No portability guidance |
| 5 | Performance Awareness | 6/10 | Mentions optimization but no specific instruction counting or profiling guidance |
| 6 | Pitfall Handling | 8/10 | Auto-injected attributes, TDDeform ordering, varying mismatches, layout qualifiers — TD-specific gotchas covered |
| 7 | Example Completeness | 7/10 | Basic templates, displacement, instancing, lighting. Patterns referenced but not all in-skill |
| 8 | Originality | 7/10 | Solid TD-specific skill. Vertex shader skill is more complete than fragment-only |

**Test Result:** Generated GLSL TOP (~2D, mainImage entry) and GLSL MAT (vertex + pixel with TDDeform) versions. Both use 3D FBM noise. MAT version includes vertex displacement at dissolve front. Caught and fixed a bug (vNormal vs N — TD auto-injected attribute).

**Wins:**
- Both 2D (TOP) and 3D (MAT) coverage
- TD-specific gotchas documented (auto-injected attributes, TDDeform ordering)
- Proper uniform configuration guidance (TD parameter pages)
- Varying matching between vertex→pixel documented
- Instancing support via TDInstanceID()

**Misses:**
- td-glsl (fragment-only) is quite brief — more of a quick reference
- Less polished than gamedev-skills family
- No linter or automated checking
- Performance guidance is surface-level

---

## 5. hou-vex (rheadsh) — 72/100

**Source:** [rheadsh/audiovisual-production-skills](https://github.com/rheadsh/audiovisual-production-skills) (35⭐)
**Installed:** `~/.code_puppy/skills/hou-vex/`
**Size:** ~5KB SKILL.md + reference docs

Functional VEX skill for Houdini. Covers multiple contexts (Point/Prim/Detail/Vertex Wrangle, SHOP). Good performance guidance about noise computation placement.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Proper VEX syntax. @ attributes, type prefixes, context awareness. Functions documented |
| 2 | Documentation Quality | 6/10 | Functional but brief. VEX contexts explained. References to external docs. Less polish than others |
| 3 | Practical Usability | 7/10 | Wrangle types, parameter config, expected attributes. Ready for Houdini SOP/SHOP work |
| 4 | Engine Coverage | 6/10 | Houdini only. Covers SOP, DOP, COP, SHOP contexts |
| 5 | Performance Awareness | 8/10 | Excellent guidance: compute noise in SOP (per-point), not SHOP (per-pixel). Multi-threading awareness |
| 6 | Pitfall Handling | 7/10 | Type mismatches, attribute not found, performance issues covered. Could be deeper |
| 7 | Example Completeness | 6/10 | Patterns referenced, essential functions listed. Fewer in-skill examples |
| 8 | Originality | 6/10 | Standard VEX skill. Solid but nothing unique |

**Test Result:** Generated SOP Wrangle (per-point dissolve with noise + displacement + point removal) and SHOP Shader (per-pixel surface shader with GGX specular + emissive glow + alpha). Strong performance guidance: compute noise in SOP, pass as attribute, read in SHOP.

**Wins:**
- SOP vs SHOP performance distinction is crucial and well-explained
- Multiple wrangle contexts covered (Point, Prim, Detail, Vertex)
- SHOP shader includes proper AOV output guidance for compositing
- Attribute passing between SOP→SHOP documented
- Noise-in-SOP recommendation saves orders of magnitude in computation

**Misses:**
- Briefest SKILL.md of the set — more outline than deep guide
- Less polished documentation
- Fewer worked examples
- No linter or automated checking

---

## 6. awwwards-motion (skill-marketplace) — 83/100

**Source:** Skill marketplace discovery via web search
**Installed:** `~/.code_puppy/skills/awwwards-motion/`
**Size:** ~5.9KB SKILL.md, 20 sections

Encyclopedic creative web shader reference. Covers GLSL, R3F, Three.js, post-processing, particles, Fresnel, noise, FBO, and integration with Framer Motion/GSAP. The most comprehensive creative-web shader skill found.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | GLSL examples throughout are correct. R3F + shaderMaterial wiring well-documented |
| 2 | Documentation Quality | 10/10 | 20 sections from fundamentals to anti-patterns. Best breadth of any skill |
| 3 | Practical Usability | 9/10 | Complete R3F component output with Canvas, uniforms, useFrame. Drop-in ready |
| 4 | Engine Coverage | 8/10 | R3F, Three.js, GLSL, post-processing, Framer Motion. Web-only but comprehensive |
| 5 | Performance Awareness | 7/10 | Memoize uniforms, cap dpr, additive blending, limit for-loops. No instruction counting |
| 6 | Pitfall Handling | 7/10 | Anti-patterns section is solid. Shader-specific pitfalls (fwidth, precision) thin |
| 7 | Example Completeness | 9/10 | Noise, particles, FBO, post-processing, Fresnel, refraction — nearly every technique demonstrated |
| 8 | Originality | 8/10 | Shader craft in the context of award-winning creative web design. Motion + shader + post-processing combo is unique |

**Wins:**
- Encyclopedic creative web reference with 20 sections of real code
- 7-step workflow methodology (identify → tools → math → scaffold → implement → interactivity → polish)
- Rich example library covering nearly every web shader technique

**Misses:**
- Dissolve not a primary focus (mentioned in scene transitions context)
- Breadth over depth — shader content diluted by CSS glass, Framer Motion, typography
- Zero game engine coverage

---

## 7. urp-hlsl-templates (Cyanilux/NiloCat) — 78/100

**Source:** Based on [Cyanilux/URP_ShaderCodeTemplates](https://github.com/Cyanilux/URP_ShaderCodeTemplates) + NiloCat
**Installed:** `~/.code_puppy/skills/urp-hlsl-templates/`
**Size:** ~3.3KB SKILL.md + conversion cheat sheet

Production-ready URP HLSL/ShaderLab templates. Enforces correct URP syntax, SRP Batcher compatibility, and includes a Built-in→URP conversion cheat sheet with 15 one-to-one mappings.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | Enforces correct URP syntax (HLSLPROGRAM, includes, tags). Dissolve logic inferred |
| 2 | Documentation Quality | 9/10 | Core rules, templates, cheat sheet, pitfalls, references. Very readable |
| 3 | Practical Usability | 9/10 | Drop into Unity URP project and compiles. CBUFFER, tags, passes all correct |
| 4 | Engine Coverage | 9/10 | Comprehensive URP coverage. Transform macros, texture macros, multi-compile |
| 5 | Performance Awareness | 5/10 | "Mobile-ready" label. SRP Batcher awareness. No instruction counting |
| 6 | Pitfall Handling | 8/10 | 5 common pitfalls (CBUFFER, sampler2D, ShadowCaster, DepthOnly, multi_compile) |
| 7 | Example Completeness | 8/10 | 2 complete shader templates plus conversion cheat sheet |
| 8 | Originality | 6/10 | Well-organized community knowledge. Not unique, but well curated |

**Wins:**
- Zero-boilerplate URP correctness — every generated shader uses right includes, macros, passes
- SRP Batcher enforcement — CBUFFER rule is prominent and justified
- Built-in→URP conversion table — 15 invaluable mappings

**Misses:**
- No effect-specific guidance (dissolve, glow, noise not documented)
- Thin on performance depth (no precision guidance, instruction counting)
- No worked dissolve example — user gets scaffolding but must write the logic

---

## 8. mobile-shader-optimization (Cyanilux/NiloCat) — 78/100

**Source:** Based on Unity shader optimization best practices
**Installed:** `~/.code_puppy/skills/mobile-shader-optimization/`
**Size:** ~3.0KB SKILL.md

Mobile GPU architecture mastery. Covers TBDR, Mali/Adreno/PowerVR, precision types, overdraw, baked lighting, LOD, and profiling. Best-in-class mobile shader optimization.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 7/10 | Rules produce correct optimized code. No complete shader generated |
| 2 | Documentation Quality | 10/10 | GPU architecture deep-dive, precision mapping, checklist, profiling tools. Best-documented |
| 3 | Practical Usability | 6/10 | Not drop-in. Review/audit framework, not a generator |
| 4 | Engine Coverage | 9/10 | Outstanding mobile GPU coverage: Mali, Adreno, PowerVR, Apple. TBDR explained |
| 5 | Performance Awareness | 10/10 | TBDR, instruction limits, precision, overdraw, bandwidth, profiling — all covered |
| 6 | Pitfall Handling | 9/10 | 8 hard rules (discard, branching, loops, precision, texture limits) |
| 7 | Example Completeness | 3/10 | Small snippets for precision and vertex/fragment tradeoffs. No complete shader |
| 8 | Originality | 8/10 | Genuinely unique depth on mobile GPU architecture |

**Wins:**
- Mobile GPU architecture mastery — TBDR explanation alone is worth the skill
- Actionable optimization rules — 8 hard constraints checkable mechanically
- "Never use discard on PowerVR" — front-and-center, one of the most important mobile rules

**Misses:**
- Cannot author shaders — optimizes but doesn't create
- No boilerplate or templates — zero shader scaffolding
- No dissolve-specific guidance

---

## 9. shader-glsl (skill-marketplace) — 71/100

**Source:** Skill marketplace discovery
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

--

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

**Final recommendation for a complete shader skill portfolio:**
1. **ue-hlsl-materials** — Unreal Engine (authoring)
2. **shader-programming** — Cross-engine fundamentals
3. **ascii-dither-shader** — GPU dithering (GLSL/WGSL, 14 algorithms)
4. **ascii-shader-tsx** — React/TSX ASCII components (zero-dep)
5. **web-shaders-agent-kit** — Full web platform matrix (GLSL/WGSL/TSL)
6. **unity-shader-dev** — Unity URP (116-file reference library)
7. **particle-system** — GPU particles (60k+, curl noise)
8. **awwwards-motion** — Creative web (GLSL + R3F + post-processing)
9. **urp-hlsl-templates** — Unity URP (authoring)
10. **mobile-shader-optimization** — Unity mobile (optimization, pair with #9)
11. **godot-shaders** — Godot (authoring)
12. **shader-glsl** — General web GLSL (authoring, standalone HTML)
13. **web-shaders** — Platform consultation + debugging
14. **web-shader-extractor** — When you need to reverse-engineer a website
15. **water-fluid-shaders** — Unity mobile water shaders
16. **webgl-shader-constraints** — WebGL 1.0/2.0 compatibility
17. **builtin-to-urp** — When migrating projects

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
- GitHub web search for "shader skill Swift Metal MSL", "SwiftUI shader skill", "GameMaker GLSL skill", "Metal shader skill"
- 6 new shader skills discovered and evaluated via sub-agent testing
- New sources: krispuckett/swiftui-shaders, izenloading/gpu-forge-metal, leihaht/gamemaker-skills,
  dungnotnull/universal-constructor, Ryan-yang125/skills, luthfierlmbang/fluke-motion

**Key finding R16:** swiftui-shaders (81/100) contains bcs_disintegrate.metal — a 207-line dissolve shader with glowing edges — in its 41-shader library. gpu-forge-metal (54/100) has deep MSL compute knowledge but zero fragment shader guidance. The gap is compute vs fragment — both are valid Metal skills but serve completely different use cases.

**Category map of all 31 skills tested:**
- **Game Engine (7):** ue-hlsl-materials, shader-programming, godot-shaders, td-glsl+td-glsl-vertex, hou-vex, gamemaker-skills, swiftui-shaders
- **Web/Creative (7):** awwwards-motion, shader-glsl, web-shaders, web-shaders-agent-kit, shader-artist, particle-system, web-shader-extractor
- **ASCII/Dither (2):** ascii-dither-shader, ascii-shader-tsx
- **Unity URP (6):** urp-hlsl-templates, mobile-shader-optimization, shader-graph-best-practices, unity-shader-dev, water-fluid-shaders, webgl-shader-constraints
- **HLSL/Unreal (2):** hlsl-shader-skill, ue-hlsl-materials
- **Metal/GPU Compute (2):** gpu-forge-metal, swiftui-shaders
- **Converter/Specialist (3):** replicate-shader, builtin-to-urp, shadertoy-to-flutter
- **Motion/Visual Design (2):** signature-visual, fluke-motion
- **Toolkit/Optimization (2):** shaderbase-skills, shader-cache-optimization

### Round 17 Sources
- Helios agent web search with 30+ queries for shader skills from NEW authors
- GitHub API repository search, GitHub code search, DuckDuckGo
- 32 unique repos discovered, 5 skills installed and tested
- New sources: [devallibus/shaderbase-skills](https://github.com/devallibus/shaderbase-skills) (UPGRADE), [Hdjaudpok/threejs-engineer](https://github.com/Hdjaudpok/threejs-engineer), [kbo4sho/sprawl](https://github.com/kbo4sho/sprawl), [blindfold-lordstable148/unity-shader-agent-skills](https://github.com/blindfold-lordstable148/unity-shader-agent-skills)

**Key finding R17:** devallibus/shaderbase-skills is a MASSIVE upgrade from the old version — jumped from 57 to 82/100. The old version had 2 thin files; the new version is an 8-module GLSL toolkit with 2,632 lines. Hdjaudpok's threejs-engineer family provides the best Three.js shader integration skill found (79/100 for the shader-specific sub-skill).

**New gaps identified:**
- No dedicated compute shader skill (GPGPU, raytracing, mesh shaders) — STILL MISSING
- No WebGPU/WGSL shader writing skill — shastra had code but no SKILL.md
- No dedicated post-processing pipeline skill (bloom, SSAO, DOF as a system)
- No shader for VR/XR platforms (OpenXR, WebXR)
- No Godot shader with compute/visual shader coverage

**Category map of all 36 skills tested:**
- **Game Engine (7):** ue-hlsl-materials, shader-programming, godot-shaders, td-glsl+td-glsl-vertex, hou-vex, gamemaker-skills, swiftui-shaders
- **Web/Creative (8):** awwwards-motion, shader-glsl, web-shaders, web-shaders-agent-kit, shader-artist, particle-system, web-shader-extractor, sprawl
- **Three.js (2):** threejs-shaders, threejs-engineer
- **ASCII/Dither (2):** ascii-dither-shader, ascii-shader-tsx
- **Unity URP (7):** urp-hlsl-templates, mobile-shader-optimization, shader-graph-best-practices, unity-shader-dev, water-fluid-shaders, webgl-shader-constraints, texture-packing-variant-stripping
- **HLSL/Unreal (2):** hlsl-shader-skill, ue-hlsl-materials
- **Metal/GPU Compute (2):** gpu-forge-metal, swiftui-shaders
- **Converter/Specialist (3):** replicate-shader, builtin-to-urp, shadertoy-to-flutter
- **Motion/Visual Design (2):** signature-visual, fluke-motion
- **Toolkit/GLSL Library (2):** devallibus/shaderbase-skills, shader-cache-optimization

**Updated recommendation for a complete shader skill portfolio (R17):**
1. **ue-hlsl-materials** — Unreal Engine (authoring) - 89/100
2. **ascii-dither-shader** — GPU dithering (GLSL/WGSL, 14 algorithms) - 90/100
3. **ascii-shader-tsx** — React/TSX ASCII components (zero-dep) - 89/100
4. **particle-system** — GPU particles (60k+, curl noise) - 89/100
5. **web-shaders-agent-kit** — Full web platform matrix (GLSL/WGSL/TSL) - 87/100
6. **unity-shader-dev** — Unity URP (116-file reference library) - 85/100
7. **web-shader-extractor** — Reverse-engineer shaders from URLs - 84/100
8. **awwwards-motion** — Creative web (GLSL + R3F + post-processing) - 83/100
9. **devallibus/shaderbase-skills** — Modular GLSL toolkit (8 sub-skills) - 82/100 [UPGRADED]
10. **threejs-shaders** — Three.js shader integration (ShaderMaterial, onBeforeCompile) - 79/100 [NEW]
11. **threejs-engineer** — Three.js creative dev workflow - 76/100 [NEW]
12. **urp-hlsl-templates** — Unity URP (authoring) - 78/100
13. **mobile-shader-optimization** — Unity mobile (optimization) - 78/100
14. **texture-packing-variant-stripping** — Unity optimization audit - 75/100 [NEW]
15. **godot-shaders** — Godot (authoring) - 78/100
16. **shader-glsl** — General web GLSL (standalone HTML) - 71/100

### Round 18 Sources
- Helios agent web search with 10+ queries for NEW shader skills from untested authors
- 3 new genuine shader writing skills discovered from new authors
- 4 pre-installed but unranked skills also evaluated
- New sources: [harshii0509/shader-skill-pack](https://github.com/harshii0509/shader-skill-pack) (6 sub-skills), [gokayfem/shader-skills](https://github.com/gokayfem/shader-skills) (formula cookbook), [dennoko/p5js-to-shader_skill](https://github.com/dennoko/p5js-to-shader_skill) (p5.js converter)
- Pre-installed unranked: shader-dev-r17, r3f-shaders, ue-material-authoring, mobile-post-processing

**Key finding R18:** Specialist skills outscore generalists. p5js-to-shader-dennoko (85/100) and mobile-post-processing (78/100) excel in narrow lanes because every line serves a specific purpose. The shader-art-coding-gokayfem formula-cookbook is world-class — the closest thing to a shader mathematics textbook in skill form.

**New category: Point Cloud Conversion** — dennoko's LUT baking + grid partitioning pipeline for converting p5.js point animations to Unity fragment shaders is genuinely novel. 10,000 loops → median 11.

**Category map of all 43 skills tested:**
- **Game Engine (7):** ue-hlsl-materials, shader-programming, godot-shaders, td-glsl+td-glsl-vertex, hou-vex, gamemaker-skills, swiftui-shaders
- **Web/Creative (10):** awwwards-motion, shader-glsl, web-shaders, web-shaders-agent-kit, shader-artist, particle-system, web-shader-extractor, sprawl, shader-fundamentals-harshii0509, shader-art-coding-gokayfem
- **Three.js/R3F (3):** threejs-shaders, threejs-engineer, r3f-shaders
- **ASCII/Dither (2):** ascii-dither-shader, ascii-shader-tsx
- **Unity URP (9):** urp-hlsl-templates, mobile-shader-optimization, shader-graph-best-practices, unity-shader-dev, water-fluid-shaders, webgl-shader-constraints, texture-packing-variant-stripping, mobile-post-processing
- **HLSL/Unreal (3):** hlsl-shader-skill, ue-hlsl-materials, ue-material-authoring
- **Metal/GPU Compute (2):** gpu-forge-metal, swiftui-shaders
- **Point Cloud Conversion (1):** p5js-to-shader-dennoko
- **Converter/Specialist (3):** replicate-shader, builtin-to-urp, shadertoy-to-flutter
- **Motion/Visual Design (2):** signature-visual, fluke-motion
- **Toolkit/GLSL Library (3):** devallibus/shaderbase-skills, shader-cache-optimization, shader-dev-r17

**Updated recommendation for a complete shader skill portfolio (R18):**
1. **ascii-dither-shader** — GPU dithering (GLSL/WGSL, 14 algorithms) - 90/100
2. **ue-hlsl-materials** — Unreal Engine (authoring) - 89/100
3. **ascii-shader-tsx** — React/TSX ASCII components (zero-dep) - 89/100
4. **particle-system** — GPU particles (60k+, curl noise) - 89/100
5. **p5js-to-shader-dennoko** — p5.js point cloud conversion (SPECIALIZED) - 85/100
6. **web-shaders-agent-kit** — Full web platform matrix (GLSL/WGSL/TSL) - 87/100
7. **unity-shader-dev** — Unity URP (116-file reference library) - 85/100
8. **web-shader-extractor** — Reverse-engineer shaders from URLs - 84/100
9. **awwwards-motion** — Creative web (GLSL + R3F + post-processing) - 83/100
10. **devallibus/shaderbase-skills** — Modular GLSL toolkit (8 sub-skills) - 82/100
11. **mobile-post-processing** — Unity URP mobile post-FX (NEW) - 78/100
12. **shader-art-coding-gokayfem** — Procedural GLSL/Shadertoy (NEW) - 76/100

## 47. oh-my-web (allylx520-bot/oh-my-web) — 77/100

**Source:** [allylx520-bot/oh-my-web](https://github.com/alllyx520-bot/oh-my-web) (1⭐)
**Installed:** `~/.code_puppy/skills/oh-my-web/`
**Size:** ~620KB total (47KB SKILL.md + 19.3KB glsl-patterns.md + 23 other reference files)
**Round:** 20

The largest shader-relevant skill found. Primarily a frontend craft skill for awwwards-tier web design, but includes an extensive GLSL shader reference (glsl-patterns.md) with 7 complete, copy-paste-ready shader recipes.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 8/10 | All 7 GLSL recipes are GLSL ES 3.00 compatible, WebGL2-ready. Hash, noise, fbm, palette, remap, rot helpers are solid. Liquid glass lensing shader is production-quality |
| 2 | Documentation Quality | 9/10 | 19.3KB of shader reference with tuning tips, performance budgets, anti-pattern warnings. Each recipe includes JS wiring pattern. Performance section is excellent |
| 3 | Practical Usability | 7/10 | Great for Three.js/R3F shader integration. Recipes are paste-and-wire. Less useful for standalone GLSL (all examples assume Three.js). Anti-pattern section (time-accumulation) is unique and valuable |
| 4 | Engine Coverage | 7/10 | WebGL2, Three.js, R3F, WebGPU/TSL. No Unity, no Godot, no Unreal. Has WebGL2 raw shader recipes and WebGPU section |
| 5 | Performance Awareness | 9/10 | DPR capping guidance, fbm octave limits, raymarching step budgets, sqrt avoidance, half-res offscreen buffer advice, compile-time #define for complexity. "Mac GPUs flatter you" warning |
| 6 | Pitfall Handling | 8/10 | Time-accumulation anti-pattern is brilliantly explained with working fix. Grain importance noted. Chromatic dispersion in glass lensing. Performance budget for shaders is detailed |
| 7 | Example Completeness | 8/10 | 7 complete recipes: liquid gradient, image distortion, image transition, gradient mesh, scroll-reactive glitch, raymarched scene, liquid glass lensing. Each with JS wiring |
| 8 | Originality | 8/10 | Best "anti-pattern" section of any shader skill. Liquid glass lensing implementation is unique. Scale gate (local/light/full track) prevents over-engineering. Pole A/B (Restraint vs Expression) framework |

**Test Result:** Generated a 328-line standalone WebGL2 HTML file. Atmospheric dissolve with dual-layer glow (white core + cyan halo), sparkles, void particles, film grain, vignette, Reinhard tone mapping, gamma correction. Uses FBM domain-warp from Recipe 1. Bounded directional phase (avoids time-accumulation anti-pattern). DPR capped at 1.5.

**Screenshot:** Atmospheric moody dissolve — teal/cyan clouds with bright light breaking through on the left. Film grain visible. Glow is subtle but present. Dissolve threshold animates over ~10.5s loop.

**Wins:**
- 7 complete, tested GLSL recipes — most of any shader skill found
- Performance budget section is the best of any skill (DPR, octave limits, sqrt avoidance, offscreen buffers)
- Time-accumulation anti-pattern with working fix — unique and genuinely helpful
- Liquid glass lensing implementation with chromatic dispersion — production quality
- Scale gate prevents over-engineering (local/light/full track)
- Pole A/B framework (Restraint vs Expression) is philosophically excellent
- DPR capping guidance: "heavily-warped liquid shader has no sharp edges, DPR=1 looks indistinguishable"

**Misses:**
- It's primarily a frontend design skill — shader guidance is a reference file, not the core
- All examples assume Three.js — standalone GLSL requires adaptation
- No Unity, Godot, or Unreal coverage
- No dissolve recipe specifically — had to adapt domain-warp recipe
- The 47KB main SKILL.md has very little shader content (mostly CSS/design)

---

## 48. legofield-shader (chriscarrollsmith/legofield-shader) — 74/100

**Source:** [chriscarrollsmith/legofield-shader](https://github.com/chriscarrollsmith/legofield-shader) (0⭐)
**Installed:** `~/.code_puppy/skills/legofield-shader/`
**Size:** ~65KB (SKILL.md + legofield-core.glsl + 2 HTML examples + loop detection scripts)
**Round:** 20

A highly specialized shader skill for creating Lego-brick-mosaic visual effects. Includes actual GLSL code (legofield-core.glsl) with the canonical Gijs quantization/stud rendering formulas. Covers both procedural art mode and video filter mode.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | 9/10 | legofield-core.glsl is mathematically sound. Cell quantization, stud ring masks, edge masks, shading pipeline — all correct. Smoothstep-based for numerical stability |
| 2 | Documentation Quality | 8/10 | Excellent parameter documentation with ranges. Three-stage workflow clearly defined. Citations to original Shadertoy artists (Gijs, FlexMonkey, elfprince13). Style modes explained well |
| 3 | Practical Usability | 8/10 | Copy-paste GLSL functions. Two complete HTML examples (video filter + procedural). Loop detection tool (find_loop.py) is unique and genuinely useful for creating seamless loops |
| 4 | Engine Coverage | 5/10 | WebGL2 only. No Three.js integration, no Unity, no Godot, no Unreal. Standalone raw WebGL2 canvas |
| 5 | Performance Awareness | 6/10 | Minimal performance guidance. No DPR capping advice, no instruction counting. The math is cheap (no loops, just smoothstep + length) |
| 6 | Pitfall Handling | 7/10 | "Keep cell math in normalized coordinates to avoid aspect drift." "Compute local coordinates once and reuse." "Clamp post-lighting values." "Prefer soft ring over hard binary circles to avoid aliasing." |
| 7 | Example Completeness | 8/10 | Complete GLSL function library, two HTML examples (video + procedural), loop detection script, frame capture utility. Samples include Rick Roll video and procedural plasma |
| 8 | Originality | 9/10 | Extremely niche and well-executed. The three-stage pipeline (quantize → mask → shade) is clean and modular. Citation/attribution system is exemplary. Loop detection tool is unique |

**Test Result:** Generated a 332-line standalone WebGL2 HTML file. Procedural plasma field (6-layer sine animation) quantized into Lego bricks with studs, plus a dissolve effect that periodically dissolves the Lego field. Gray-outline mode with directional Lambert lighting. 12-second seamless loop using phase-based approach.

**Screenshot:** Clear Lego brick grid with studs visible across the screen. Smooth dissolve transition from gray bricks (left) to black void (bottom-right). The grid pattern is perfectly uniform and the studs are well-defined.

**Wins:**
- Actually working GLSL code — not just descriptions or patterns
- Canonical proportions from original Shadertoy artists (studToBrickRatio = 0.60)
- Three-stage workflow (quantize → mask → shade) is clean and modular
- Citation/attribution system names original artists with Shadertoy links
- Loop detection tool (find_loop.py) for seamless animation capture
- Frame capture utility (capture.js) for deterministic frame generation
- Three rendering modes (ring, chiaroscuro, hybrid) and two outline modes

**Misses:**
- Extremely narrow scope — only Lego brick effects
- No dissolve/glow guidance — that was bolted on by the test agent
- No Three.js, Unity, Godot, or Unreal integration
- Minimal performance guidance
- No anti-pattern warnings or pitfall section
- No WebGPU/WGSL coverage

---

## 49. design-effects-skill (bilioveloso/design-effects-skill) — 20/100

**Source:** [bilioveloso/design-effects-skill](https://github.com/bilioveloso/design-effects-skill) (0⭐)
**Installed:** `~/.code_puppy/skills/design-effects-skill/`
**Size:** ~30KB (SKILL.md + examples/ + assets/)
**Round:** 20

A design decision framework for choosing visual effects in UI contexts. Mentions "shader gradient" and "liquid glass" as concepts but provides zero GLSL code or shader implementation guidance. The skill is about WHEN to use effects, not HOW to implement them.

| # | Attribute | Score | Notes |
|---|---|---|---|
| 1 | Code Correctness | N/A | No GLSL code in the skill. No shader algorithms, no noise functions, no edge detection math. Skill cannot produce shader code |
| 2 | Documentation Quality | 3/10 | Good design principles ("one hero effect per page", "never add effects for sake of effects"). But ZERO shader implementation guidance. Shader gradient mentioned in passing without code |
| 3 | Practical Usability | 1/10 | Cannot write shaders from this skill. Agent must invent all GLSL from scratch. Skill provides palette colors and timing suggestions but no actual shader algorithms |
| 4 | Engine Coverage | 0/10 | No shader engine coverage at all. Mentions Three.js as a possible framework for effects but no integration guidance |
| 5 | Performance Awareness | 3/10 | "Performance first" principle exists. Heavy effects (3D, shaders, particles) should be on hero moments. Mobile fallback guidance. But no shader-specific perf advice |
| 6 | Pitfall Handling | 2/10 | "Neumorphism and accessibility are enemies." "Glass needs a background." "Dark mode changes the material system." All design-level, not shader-level |
| 7 | Example Completeness | 0/10 | No shader examples. Examples directory contains HTML/CSS design examples, not GLSL shaders. No dissolve code, no glow code, no noise code |
| 8 | Originality | 2/10 | Good design decision framework (page-type recipes, effect selection guide). But as a shader skill, it's nonexistent |

**Test Result:** Generated a 313-line standalone WebGL2 HTML file with NO shader-specific guidance from the skill. The agent wrote all GLSL from scratch (value noise, FBM, edge detection, exponential glow, 3D noise gradient background). The shader renders BLACK at all tested timestamps (2s, 5s, 7s) due to overly dark base colors and narrow glow width.

**Screenshot:** Pure black at 5s, 2s, and 7s. The dissolve animation runs but the result is imperceptible because the "Dark OLED" palette (#000000 base, tiny cyan glow) produces near-black output. The dissolve threshold crosses the screen but the background is too dark to see anything.

**Wins:**
- Good design principles for choosing when to use effects
- Named palettes (Dreamy Periwinkle, Dark OLED) are creative
- "One hero effect per page" rule is solid
- Dark mode guidance is thoughtful

**Misses:**
- NO GLSL code anywhere in the skill
- NO shader algorithms, noise functions, or rendering guidance
- The test agent had to invent everything from scratch
- Result renders black — the skill's "Dark OLED" palette is too dark for a visible dissolve
- Cannot recommend this as a shader skill for any purpose
- This is a design curation skill, not a shader skill

---
