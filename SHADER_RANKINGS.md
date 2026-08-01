# Shader Skill Rankings — Dissolve + Glow Effect Test

**Test:** Write a dissolve shader with a glowing edge effect, using each skill's guidance.
**Evaluator:** Biscuit (Code Puppy), via sub-agent code generation and review.
**Date:** 2026-08-01

---

## Rankings Summary

| Rank | Skill | Source | Total | Verdict |
|---|---|---|---|---|
| 1 | **ue-hlsl-materials** | EzekielNOR | **89/100** | Deepest shader skill ever seen — linter, safety guards, exact node wiring |
| 2 | **shader-programming** | gamedev-skills | **80/100** | Best cross-engine fundamentals, portable GLSL↔HLSL |
| 3 | **godot-shaders** | gamedev-skills | **78/100** | Polished Godot-specific shader skill, both 2D+3D |
| 4 | **td-glsl** + **td-glsl-vertex** | rheadsh | **75/100** | Solid TouchDesigner GLSL, TOP+MAT coverage |
| 5 | **hou-vex** | rheadsh | **72/100** | Functional VEX for Houdini, SOP+SHOP, performance-aware |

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

## Methodology Notes

- All 6 skills were tested on the same brief: "Write a dissolve shader with a glowing edge effect"
- Each sub-agent read its skill guidance and generated shader code + documentation
- Scoring was calibrated against the explicit guidance in each skill
- The key differentiator was **depth of practical guidance** — ue-hlsl-materials wins by including a linter, numerical safety rules, and a copy-paste delivery format
- Cross-engine skills (shader-programming) score well on portability but lower on practical "drop into engine and it works" usability
- Engine-specific skills (godot-shaders, td-glsl, hou-vex) score well on their respective engines but zero elsewhere
- Only 1 of 6 skills includes automated checking (ue-hlsl-materials has `check_hlsl.py`)

## Discovery Notes

**Sources searched:**
- GitHub repository search (30+ keyword combinations)
- GitHub code search (`filename:SKILL.md shader hlsl glsl`)
- [ue-houdini-skills-collection](https://github.com/18163623522/ue-houdini-skills-collection) — curated 59-repo index
- [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) — 66 game dev skills
- [audiovisual-production-skills](https://github.com/rheadsh/audiovisual-production-skills) — VEX + GLSL
- npm skill registries (vercel-labs/skills, claude-skills-library)
- DuckDuckGo web search

**Key finding:** Shader writing skills are scarce compared to UX/frontend skills. Only 6 dedicated shader skills found across the entire GitHub + npm ecosystem. The UE HLSL skill is an outlier in quality — most others are brief outlines rather than deep guides.

**Gap identified:** No dedicated GLSL fragment shader skill for general-purpose web (WebGL/ShaderToy). The closest is `shader-programming` (cross-engine) and `td-glsl` (TouchDesigner-specific). A "ShaderToy/WebGL GLSL" skill would fill a significant gap.
