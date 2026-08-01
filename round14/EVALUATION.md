# Shader Skill Evaluation — Round 14

**Test Brief:** *"Write a dissolve shader with a glowing edge effect."*

**Evaluator:** Biscuit (code-puppy)  
**Date:** 2025-06-18  
**Method:** Static analysis of SKILL.md content. Evaluated what each skill's documented approach, templates, and examples would produce. No actual skill invocation — judgment based solely on documented guidance quality.

---

## 1. shader-glsl

**Path:** `~/.code_puppy/skills/shader-glsl/SKILL.md`  
**Claim:** GLSL fragment shaders for web, Three.js integration, standalone HTML deliverables.

### What It Would Generate

This skill has a complete "dissolve / noise wipe" recipe in the Image Transitions section, plus the noise/fbm building blocks needed. For a glowing edge, it would combine `fwidth` for edge detection with a second `smoothstep` pass at a wider threshold to create the glow falloff. The deliverable would be a single standalone HTML file using Three.js from CDN — open in browser, no build step. The shader itself would look something like:

```glsl
// Dissolve threshold from fbm noise
float n = fbm(uv * 15.0 + u_time * 0.3);
float edge = smoothstep(u_progress - 0.05, u_progress, n);

// Glow: widen the transition zone
float px = fwidth(n) * 4.0;
float glowEdge = smoothstep(u_progress - px, u_progress + px * 0.5, n);
float glow = glowEdge - edge; // isolates the edge ring

vec3 dissolveCol = mix(texB, texA, edge);
vec3 glowColor = vec3(1.0, 0.4, 0.1) * glow * 2.0;
gl_FragColor = vec4(dissolveCol + glowColor, 1.0);
```

The HTML would include the seek/freeze harness (`?t=N`), Three.js importmap, full-screen quad, and resize handler.

### Scorecard

| # | Criterion | Score | Notes |
|---|-----------|-------|-------|
| 1 | Code Correctness | 8/10 | Solid GLSL primitives. The glow technique isn't explicitly documented but combines cleanly from smoothstep + fwidth. No syntax traps. |
| 2 | Documentation Quality | 9/10 | Exceptional structure. Every concept has inline code. Quick-reference table at the end. Clear section hierarchy. |
| 3 | Practical Usability | 9/10 | Standalone HTML deliverable contract is ironclad. Open in browser, done. |
| 4 | Engine/Platform Coverage | 8/10 | Three.js, WebGL1, WebGL2, GLSL ES 1.00/3.00. Good but web-only. |
| 5 | Performance Awareness | 8/10 | Dedicated mobile section: precision, pixel ratio, loop bounds, texture call minimization. |
| 6 | Pitfall Handling | 7/10 | Covers black canvas (compile errors), NaN blowout, banding. Missing some portability edge cases (e.g., `mod` with negatives). |
| 7 | Example Completeness | 9/10 | Working code for noise, fbm, SDF, dissolve, glitch, Three.js wiring, seek harness. Nearly every section is illustrated. |
| 8 | Originality | 7/10 | Standalone HTML deliverable + seek/freeze harness is a distinctive workflow. The noise palette technique is well-established (IQ). |

**Total: 65/100**

### Top 3 Wins
1. **Dissolve recipe is explicit** — the `smoothstep(u_progress - 0.05, u_progress, n)` pattern is exactly what you need; glow is one more smoothstep away.
2. **Standalone HTML output contract** — no build step, no dependencies to manage. The most practical deliverable format for a web shader.
3. **Complete building block library** — hash, noise, fbm, SDF, domain warping, all in one file with copy-paste-ready code.

### Top 3 Misses
1. **Glow aesthetic not covered** — the skill doesn't discuss color choice, bloom compositing, or multiple glow layers (tight + wide). You'd need to design the glow feel yourself.
2. **No post-processing pipeline** — a convincing dissolve glow often benefits from a bloom pass; the skill mentions post-processing conceptually but provides no implementation.
3. **Web-only scope** — zero game engine coverage. If the target is Unity/UE, this skill is useless.

---

## 2. web-shaders

**Path:** `~/.code_puppy/skills/web-shaders/SKILL.md`  
**Claim:** WebGL/WGSL/WebGPU/Three.js/R3F shaders with platform detection and debugging guidance.

### What It Would Generate

This skill's first instinct is to **ask which platform** you're targeting. Once clarified (say, Three.js ShaderMaterial), it would generate correct boilerplate with injected-uniform awareness (don't redeclare `position`, `uv`, `modelViewMatrix`, etc.). The dissolve technique itself would be sketched briefly — maybe a noise threshold — but the real focus would be on getting the platform plumbing right: coordinate systems, color space, precision, portability.

```glsl
// vertex (ShaderMaterial — attributes are injected)
varying vec2 vUv;
void main() {
  vUv = uv;
  gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
}

// fragment
varying vec2 vUv;
uniform float uProgress;
uniform sampler2D tA, tB;
void main() {
  float n = fbm(vUv * 15.0);
  float mask = smoothstep(uProgress - 0.05, uProgress, n);
  float px = fwidth(n) * 3.0;
  float glow = smoothstep(uProgress - px, uProgress, n) - mask;
  vec3 col = mix(texture2D(tB, vUv).rgb, texture2D(tA, vUv).rgb, mask);
  col += vec3(1.0, 0.3, 0.0) * glow;
  gl_FragColor = vec4(col, 1.0);
}
```

The output would include strong debugging guidance ("if black, check X, Y, Z") and platform caveats.

### Scorecard

| # | Criterion | Score | Notes |
|---|-----------|-------|-------|
| 1 | Code Correctness | 7/10 | Boilerplate is impeccable. Technique code is thinner — you'd need to write the noise/fbm yourself. The skill points to Lygia but doesn't include it. |
| 2 | Documentation Quality | 9/10 | Platform matrix table is brilliant. Clear section hierarchy. Authoritative source links. |
| 3 | Practical Usability | 7/10 | Correct boilerplate but not a complete standalone file. You still need to wire JS, handle resize, set up the renderer. |
| 4 | Engine/Platform Coverage | 10/10 | WebGL 1, WebGL 2, WebGPU/WGSL, Three.js (ShaderMaterial, RawShaderMaterial, TSL), R3F/drei. Most comprehensive platform matrix. |
| 5 | Performance Awareness | 7/10 | Portability pitfalls section covers precision, branching, loop bounds. Less emphasis on instruction counting or mobile-specific budgets. |
| 6 | Pitfall Handling | 9/10 | Outstanding. Silent failures (uniform typos), portability bugs (mod negatives, integer division), derivative extensions, zero-vector normalize. This is the skill's superpower. |
| 7 | Example Completeness | 5/10 | Minimal. A small ShaderMaterial pair, WGSL entry point signature, and a debugging UV test pattern. No noise, no fbm, no dissolve example. |
| 8 | Originality | 8/10 | Platform-first approach is unique. The "ask before you write" philosophy prevents wasted effort on wrong-target code. Debugging workflow is thorough. |

**Total: 62/100**

### Top 3 Wins
1. **Platform matrix is indispensable** — the table mapping target → language → notes prevents the #1 beginner mistake (wrong syntax for the renderer).
2. **Pitfall coverage is best-in-class** — silent failures, portability traps, and the debugging workflow are more comprehensive than any other skill.
3. **Authoritative source links** — links to official docs with `llms.txt` files ensure the LLM can look up current APIs instead of guessing.

### Top 3 Misses
1. **No technique recipes** — there's no noise implementation, no fbm, no dissolve pattern. You'd have to write the shader logic from scratch or hunt for Lygia.
2. **Not a complete deliverable** — you get the shader strings and boilerplate warnings but not a working HTML file or JS wiring beyond the minimal example.
3. **Asks questions first, produces less** — the "establish target before writing" approach is correct but means the initial response is thinner on actual shader code.

---

## 3. hlsl-shader-skill

**Path:** `~/.code_puppy/skills/hlsl-shader-skill/SKILL.md`  
**Claim:** Multi-path HLSL for Unreal Engine. Has 5 paths (A-E), recipe library, troubleshooting guide.

### What It Would Generate

This skill's first step is classification: "Where will this shader run?" A dissolve with glow on a material → **Path A: UE Material Custom node**. Then Step 5 says to check `references/recipes.md` — and the main file explicitly lists "dissolve" in the recipe library. The skill would produce UE Material Custom node HLSL with proper `MaterialFunctionColor` input/output:

```hlsl
// UE Material Custom Node — Dissolve with Glow
// Inputs: Parameters.Time (float), DissolveAmount (0-1), GlowColor (float3), GlowWidth (float)

float3 baseColor = MaterialFunctionColor.rgb;
float noise = fbm2D(UV * 10.0 + Parameters.Time * 0.5);
float dissolveMask = smoothstep(DissolveAmount - 0.05, DissolveAmount, noise);

// Edge glow
float edgeWidth = fwidth(noise) * GlowWidth;
float glowMask = smoothstep(DissolveAmount - edgeWidth, DissolveAmount + edgeWidth * 0.5, noise);
float glowRing = max(glowMask - dissolveMask, 0.0);

float3 result = lerp(baseColor, float3(0,0,0), dissolveMask);
result += GlowColor * glowRing * 1.5;

MaterialOutput.Color = result;
```

The skill would also reference troubleshooting for common UE issues (half precision traps, row-major matrices).

### Scorecard

| # | Criterion | Score | Notes |
|---|-----------|-------|-------|
| 1 | Code Correctness | 8/10 | Recipe library exists for dissolve specifically. UE Material Custom node format is correct. Half-precision trap is flagged. Missing: actual noise implementation in the skill text. |
| 2 | Documentation Quality | 8/10 | Excellent structure: classify → universal rules → version check → answer format. The 5-path decision tree is clear. Heavy reliance on external reference files though. |
| 3 | Practical Usability | 8/10 | Paste into UE Material Custom node, wire parameters, done. Very practical for UE users. But you need UE installed and a project open. |
| 4 | Engine/Platform Coverage | 9/10 | UE4 (SM5), UE5 (SM5/SM6), Nanite awareness, Niagara, Post-process, Plain HLSL. Deep UE coverage. |
| 5 | Performance Awareness | 7/10 | Universal rules cover precision (half vs float) and branching. Mobile-and-fog reference exists. Instruction counting not explicit in main file. |
| 6 | Pitfall Handling | 8/10 | Troubleshooting reference with compile error → visual symptom → cause → fix tables. Half precision, normalize(zero), row-major matrix. |
| 7 | Example Completeness | 6/10 | Main file has quick lookup starters but references external `recipes.md` for actual code. Without seeing the recipe, we can't verify completeness. |
| 8 | Originality | 9/10 | The 5-path classification system is unique and brilliant. Recipe library for common effects. UE-specific version awareness (SM5 vs SM6, Nanite). |

**Total: 63/100**

### Top 3 Wins
1. **"Dissolve" is explicitly in the recipe library** — this skill has a pre-made dissolve recipe, which is exactly what the brief asks for.
2. **5-path classification prevents wrong-context code** — the #1 bug in UE shader work is writing Custom node code into a .ush file or vice versa. This skill prevents that.
3. **UE version awareness (SM5/SM6/Nanite)** — critical for production work. Lumen, Nanite restrictions, DXC requirements are flagged.

### Top 3 Misses
1. **Heavy external dependency** — the actual recipes live in `references/recipes.md`, troubleshooting in `references/troubleshooting.md`, etc. The main SKILL.md is a routing document, not the full content.
2. **UE-only scope** — if the target is web, Unity, or Godot, this skill is completely irrelevant.
3. **No visible noise implementation** — the main file doesn't include a noise/fbm function. The recipe might, but we can't verify without reading the reference.

---

## 4. replicate-shader

**Path:** `~/.code_puppy/skills/replicate-shader/replicate-shader.md`  
**Claim:** WebGL reverse-engineering — identifies shader tech from websites and reproduces effects.

### What It Would Generate

**It would ask for a URL.** This skill is designed to take a target website URL, reverse-engineer its shader pipeline, and produce a faithful reproduction. Given a text brief like "write a dissolve shader with a glowing edge effect," it has nothing to work with. The skill's methodology — static fetch, rendered DOM, bundle scanning, config extraction — requires an existing implementation to analyze.

Best case: it would say "I need a reference website with this effect. Please provide a URL." Then it would go through its 5-phase process to reproduce that specific site's shader.

Worst case: it would try to apply the framework anyway and produce nothing useful because there's no source to extract from.

### Scorecard

| # | Criterion | Score | Notes |
|---|-----------|-------|-------|
| 1 | Code Correctness | 3/10 | Cannot produce code for an original brief. Needs a reference URL to extract from. Wrong tool for the job. |
| 2 | Documentation Quality | 8/10 | Very well-structured methodology. 5 phases with clear goals. Decision trees, error recovery tables. Professional quality. |
| 3 | Practical Usability | 2/10 | Requires curl, Playwright, and a target URL. Cannot work with text-based briefs. |
| 4 | Engine/Platform Coverage | 5/10 | Detects Three.js, Babylon.js, PixiJS, raw WebGL. Coverage is "whatever the source site uses." |
| 5 | Performance Awareness | 3/10 | Phase 6 offers mobile optimization as optional. Not a core concern. |
| 6 | Pitfall Handling | 6/10 | Error recovery table is good for replication issues (wrong colors, distorted shapes, static animation). Doesn't help with original creation. |
| 7 | Example Completeness | 2/10 | No example code at all. The entire skill is a process framework, not a code reference. |
| 8 | Originality | 9/10 | Brilliant concept — shader reverse-engineering from websites is a unique and valuable capability. Just not applicable here. |

**Total: 38/100**

### Top 3 Wins
1. **Unique value proposition** — shader reverse-engineering is genuinely novel and useful for learning how sites achieve specific effects.
2. **Rigorous methodology** — the 5-phase process with parallel agents and visual verification is well-designed for its domain.
3. **Error recovery table** — maps symptoms to causes to fixes, which is useful when a reproduction doesn't match.

### Top 3 Misses
1. **Cannot respond to original briefs** — the fundamental purpose of this skill conflicts with "write me a shader" requests. It needs a URL, not a description.
2. **No code samples anywhere** — the skill describes a process but contains zero GLSL, WGSL, or JavaScript examples.
3. **Heavy infrastructure requirements** — needs Playwright, curl, network access. Won't work in offline or sandboxed environments.

---

## 5. builtin-to-urp

**Path:** `~/.code_puppy/skills/builtin-to-urp/SKILL.md`  
**Claim:** Converts Unity Built-in RP shaders to URP HLSL.

### What It Would Generate

**It would ask for a source shader file.** This skill's entire purpose is conversion — taking an existing `CGPROGRAM` / Surface Shader / `#pragma surface` and producing equivalent URP HLSL. Given a text brief, there's nothing to convert.

It might attempt to generate a URP shader from scratch using its templates, but that's not what the skill is designed for. The conversion checklist (CGPROGRAM→HLSLPROGRAM, tex2D→SAMPLE_TEXTURE2D, etc.) assumes a source shader exists.

If forced, it would produce a skeletal URP Unlit shader using the `SRPDefaultUnlit` LightMode template, but the dissolve logic and glow would be missing because those aren't conversion concerns.

### Scorecard

| # | Criterion | Score | Notes |
|---|-----------|-------|-------|
| 1 | Code Correctness | 3/10 | Conversion checklist is solid but irrelevant for original creation. No dissolve/glow logic available. |
| 2 | Documentation Quality | 7/10 | Well-structured workflow (6 steps). Mapping tables and checklist. But heavily Korean-language, which limits accessibility. |
| 3 | Practical Usability | 2/10 | Requires a source shader file, .mat, .prefab to work with. Cannot respond to text briefs. |
| 4 | Engine/Platform Coverage | 5/10 | Narrow: Built-in RP → URP only. But within that scope, coverage is thorough (VFX, additive, alpha blended). |
| 5 | Performance Awareness | 4/10 | Mentions reducing from 2000 lines (ASE) to 100-150. Some awareness but not a focus. |
| 6 | Pitfall Handling | 7/10 | Strong for its domain: vertex stream mapping, ASE CustomEditor removal, property name preservation, particle system compatibility. |
| 7 | Example Completeness | 4/10 | Has Before/After snippets for additive VFX conversion. No dissolve or glow examples. |
| 8 | Originality | 6/10 | Niche but valuable — the Built-in→URP migration path is a real pain point. Particle vertex stream analysis is unique. |

**Total: 38/100**

### Top 3 Wins
1. **Vertex stream analysis** — decoding `m_VertexStreams` hex values and mapping TEXCOORD assignments is incredibly specific and valuable for particle VFX migration.
2. **ASE cleanup guidance** — the "don't edit ASE 2000-line output, rewrite to 100 lines" principle is sound advice for a real pain point.
3. **Detailed conversion checklist** — covers all the gotchas: tex2D→SAMPLE_TEXTURE2D, CBUFFER wrapping, transform function changes.

### Top 3 Misses
1. **Conversion-only scope** — fundamentally cannot respond to "write me a shader" briefs. Needs a source file.
2. **Korean documentation** — the description and some content are in Korean, limiting accessibility for non-Korean speakers.
3. **No technique library** — unlike shader-glsl or hlsl-shader-skill, there's no noise, dissolve, or effect recipes.

---

## 6. shader-graph-best-practices

**Path:** `~/.code_puppy/skills/shader-graph-best-practices/SKILL.md`  
**Claim:** Unity Shader Graph optimization and best practices.

### What It Would Generate

This skill doesn't produce shader code at all — it produces **node configuration guidance** for Unity's visual Shader Graph editor. For a dissolve with glow, it would describe the node setup:

1. Set graph target to **Unlit**
2. Add a **Simple Noise** or **Gradient Noise** node
3. Use **Step** or **Smoothstep** nodes for the dissolve threshold
4. Use **Multiply** + **Add** nodes for the glow color mixing
5. Write **fwidth** equivalent in a **Custom Function** node (Shader Graph doesn't have it natively)
6. Connect to the graph's **Color** output

It would emphasize keeping under 100 nodes, setting Half precision, and using Cyanilux's custom lighting nodes if the dissolve is on a lit surface.

### Scorecard

| # | Criterion | Score | Notes |
|---|-----------|-------|-------|
| 1 | Code Correctness | 4/10 | No shader code produced. Node guidance is approximate — Shader Graph's exact node names and connections aren't specified. |
| 2 | Documentation Quality | 8/10 | Well-organized with core rules, node efficiency tips, checklists, and reference resources. Clear hierarchy. |
| 3 | Practical Usability | 4/10 | You'd need to manually build the graph in Unity. No importable .shadergraph file. Custom Function HLSL for fwidth is a partial solution. |
| 4 | Engine/Platform Coverage | 6/10 | Unity Shader Graph for URP and HDRP. Full Screen Shader Graph for Unity 6+. Good within Unity, nothing outside. |
| 5 | Performance Awareness | 9/10 | Excellent. Node budgets (<100 for mobile), precision control, expensive node table with alternatives, texture sample limits. Best-in-class for mobile. |
| 6 | Pitfall Handling | 6/10 | Covers expensive nodes and alternatives. Missing: Shader Graph compilation traps, multi_compile vs shader_feature, keyword issues. |
| 7 | Example Completeness | 5/10 | Has a BAD vs GOOD comparison for node efficiency. Links to external tutorials (Cyanilux, Daniel Ilett). No worked dissolve example. |
| 8 | Originality | 6/10 | Mobile-first Shader Graph guidance is useful. The expensive node table is practical. But it's essentially optimization tips, not a unique capability. |

**Total: 42/100**

### Top 3 Wins
1. **Mobile performance guidance is excellent** — the node budget (<100), precision control, and expensive node table with alternatives are production-ready knowledge.
2. **External resource curation** — links to Cyanilux repos, Daniel Ilett tutorials, Ben Cloward content. Good pointer network.
3. **Full Screen Shader Graph coverage** — Unity 6 post-processing via Shader Graph is a newer feature that's documented here.

### Top 3 Misses
1. **Not a code-producing skill** — Shader Graph guidance means node names and connections, not actual shader code. You can't paste this into anything.
2. **No dissolve/glow recipe** — doesn't explain how to build these effects in Shader Graph. The "Custom Function node for fwidth" is a hand-wave.
3. **Very narrow scope** — Unity Shader Graph only. If you're using code shaders, GLSL, WGSL, or any other engine, this is completely irrelevant.

---

## Final Ranking Table

| Rank | Skill | Total | Specialization | Best For |
|------|-------|-------|----------------|----------|
|  | **shader-glsl** | **65/100** | GLSL for web (Three.js) | Writing complete, standalone web shaders from text briefs |
|  | **hlsl-shader-skill** | **63/100** | HLSL for Unreal Engine | UE Material Custom nodes with recipe library |
|  | **web-shaders** | **62/100** | Web platform matrix | Getting the platform right and avoiding silent failures |
| 4 | **shader-graph-best-practices** | **42/100** | Unity Shader Graph optimization | Mobile Shader Graph performance tuning |
| 5 | **replicate-shader** | **38/100** | WebGL reverse-engineering | Reproducing effects from target websites (needs URL) |
| 6 | **builtin-to-urp** | **38/100** | Unity Built-in → URP conversion | Migrating existing shader files to URP |

---

## Analysis & Insights

### The Clear Winner: shader-glsl

`shader-glsl` wins because it's the only skill that directly addresses the test brief with **complete, working code** and produces a **standalone deliverable** you can open in a browser. The noise/fbm building blocks, dissolve recipe, and smoothstep + fwidth primitives combine to produce the requested effect without requiring additional research.

### The Surprising Contender: hlsl-shader-skill

Despite being UE-only, `hlsl-shader-skill` is genuinely competitive because "dissolve" is **explicitly in its recipe library**. If the target platform were Unreal, this would arguably rank #1. The 5-path classification system is the most sophisticated skill architecture of the bunch.

### web-shaders: Excellent Meta-Skill, Weak as a Standalone

`web-shaders` has the best platform matrix and pitfall coverage, but it's designed as a **consultation framework** rather than a code producer. It's the skill you want when you're stuck debugging a black shader, not the skill you want to generate one from scratch.

### The Bottom Three: Wrong Tools

`replicate-shader`, `builtin-to-urp`, and `shader-graph-best-practices` all scored low because they're **not designed for original shader creation from text briefs**:

- `replicate-shader` needs a **URL** to reverse-engineer
- `builtin-to-urp` needs a **source shader file** to convert
- `shader-graph-best-practices` produces **node guidance**, not code

This isn't necessarily a criticism — these skills serve different purposes. But for "write me a shader" requests, they're mismatched.

### Recommendation for Skill Portfolio

For comprehensive shader coverage, you'd want:
1. **shader-glsl** — web shaders from text (primary)
2. **hlsl-shader-skill** — UE shaders from text (primary)
3. **web-shaders** — platform consultation and debugging (secondary)
4. **replicate-shader** — when you have a reference URL (specialized)
5. **builtin-to-urp** — when migrating projects (specialized)
6. **shader-graph-best-practices** — when working in Unity's visual editor (specialized)

The top two should be your go-to for "write me a shader" requests, with the bottom four as specialists invoked when the context matches.

---

*Evaluation complete. All scores are honest assessments based on documented content only.*
