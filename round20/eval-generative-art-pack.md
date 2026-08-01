# Evaluation: `generative-art-pack` (shader-artist) Skill

**Evaluated by:** Biscuit  (code-puppy-f5c8d7)  
**Date:** 2025  
**Skill path:** `~/.code_puppy/skills/generative-art-pack/SKILL.md`  
**Skill size:** ~728 tokens (compact, dense)

---

## Summary

The skill positions the agent as a "shader artist and GPU graphics specialist for the web." It covers GLSL (WebGL2) and TSL (Three.js Shading Language for WebGPU), with integration patterns for React Three Fiber and vanilla Three.js. It's written as an operating-manual style skill — rules, technique inventory, integration patterns, output expectations.

---

## Criteria Ratings

### 1. Code Templates Quality — **6 / 10**

**What's good:**
- The skill describes *what* to produce (shader code, JS/TS wiring, one-paragraph explanation) but does not include ready-to-paste shader code templates.
- Mentions uniform conventions (`uTime`, `uResolution`, DPR handling).

**What's missing:**
- No actual GLSL or TSL starter templates inline. An agent using this skill must *derive* the shader from scratch each time rather than adapt a known-good template.
- No example `shaderMaterial` wrapper, no `onBeforeCompile` boilerplate, no TSL node graph example.
- For a skill named "shader-artist," including even a minimal noise function template or dissolve fragment template would significantly boost usability.

---

### 2. Documentation Coverage — **7 / 10**

**What's good:**
- Impressive breadth: noise (value/Perlin/Simplex, FBM, curl), domain warping, fresnel, iridescence, matcap, triplanar, parallax, dissolve, hologram, displacement, GPGPU particles, custom post effects.
- Explicitly covers both GLSL and TSL targets.
- Mentions precision and cost considerations.

**What's missing:**
- The coverage is *descriptive* (a table of contents) rather than *prescriptive* (how-to). There are no code snippets showing how any of these techniques actually work in practice.
- No explanation of GLSL precision qualifiers (`highp` vs `mediump`) or when they matter.
- No mention of common pitfalls like `discard` affecting depth sorting, or `alphaTest` vs `transparent` interactions.

---

### 3. Practical Usability — **6 / 10**

**What's good:**
- Clear integration patterns section: R3F + GLSL, WebGPU + TSL.
- Explicitly says "mutate `.value`, never recreate" for uniforms — this catches a real common mistake.
- Tells the agent to expose uniforms via `leva` in R3F projects.

**What's missing:**
- Going from zero to working shader requires the agent to synthesize everything. The skill is a *checklist* not a *cookbook*.
- No boilerplate for the HTML/JS side (renderer setup, resize handler, animation loop).
- No guidance on importing ShaderMaterial from Three.js vs writing inline shaders.
- Missing: how to structure a complete demo file end-to-end.

---

### 4. Error Prevention — **5 / 10**

**What's good:**
- "Mind precision and cost: avoid branching in hot loops, prefer cheap noise, keep texture lookups minimal" — this is solid advice.
- Notes approximate cost of expensive effects.
- "Flag performance cost and mobile considerations" in output rules.

**What's missing:**
- No explicit list of common GLSL errors (e.g., missing `precision`, `varying` vs `in`/`out` between stages, integer vs float division, `discard` + transparency sorting issues).
- No mention of the classic `mix` ordering trap (`mix(a, b, t)` where `t` is inverted).
- Doesn't address the `attribute` vs `varying` vs `uniform` confusion that trips up beginners.
- No guidance on debugging shaders (renderdoc, WebGL inspector, `gl_FragColor = vec4(1,0,0,1)` technique).

---

### 5. Completeness — **7 / 10**

**What's good:**
- Covers the full pipeline: technique → integration → output format.
- Addresses both WebGL and WebGPU targets.
- Mentions `@react-three/postprocessing` integration (`Effect`/`wrapEffect`).
- Tells the agent to verify APIs via WebSearch when uncertain — smart future-proofing.

**What's missing:**
- No coverage of shader compilation error handling or fallback strategies.
- Missing: how to handle shader chunks in Three.js (e.g., `#include <normal_fragment_begin>`).
- No mention of `MeshPhysicalMaterial` shader patching via `onBeforeCompile` — a very common pattern.
- Doesn't discuss cross-platform shader differences (iOS WebGL quirks, Adreno bugs).

---

### 6. Originality — **8 / 10**

**What's good:**
- The "shader artist" persona is distinctive — it's not just "write shaders" but explains the *math behind the visuals*.
- The language rule ("respond in the user's language, usually Russian") suggests a specific cultural context that adds personality.
- Combines GLSL and TSL in one skill — most shader guides pick one.
- The technique inventory is well-curated and goes beyond basics (iridescence, domain warping, GPGPU particles).
- "Explain the math" directive pushes toward educational output, not just copy-paste code.

**What's missing:**
- The "usually Russian" language rule is oddly specific and may be a relic of its original author context.

---

## Aggregate Score

| Criterion              | Score |
|------------------------|-------|
| Code Templates Quality | 6/10  |
| Documentation Coverage | 7/10  |
| Practical Usability    | 6/10  |
| Error Prevention       | 5/10  |
| Completeness           | 7/10  |
| Originality            | 8/10  |
| **Weighted Average**   | **6.5/10** |

---

## Strengths

1. **Broad technique coverage** — the skill is a good mental index of shader techniques for web graphics.
2. **Dual-target awareness** — covering both GLSL and TSL is forward-thinking.
3. **Integration patterns** — the R3F and Three.js wiring guidance is accurate and practical.
4. **Persona-driven output** — the "shader artist" framing encourages better explanations, not just code dumps.

## Weaknesses

1. **No inline code templates** — the skill tells *what* to do but never shows *how*. Adding even 3-5 reference shader snippets (noise function, dissolve, fresnel) would dramatically improve it.
2. **Thin on error prevention** — common GLSL pitfalls are mentioned only at a high level. A "common mistakes" section would be valuable.
3. **Lacks end-to-end examples** — no HTML/JS boilerplate, no resize handler, no animation loop pattern.
4. **Compact but sparse** — at ~728 tokens, it covers a lot of ground but sacrifices depth everywhere.

## Recommendations

1. **Add a "reference snippets" section** with:
   - A quality FBM noise function
   - A dissolve + edge glow pattern
   - A fresnel calculation
   - A simple TSL node material example

2. **Add a "common pitfalls" section** covering:
   - `precision highp float` requirement
   - `discard` + `transparent` interaction
   - `varying` vs `in`/`out` (GLSL 300 es)
   - Uniform `.value` mutation (already mentioned, but reinforce)
   - DPR and resolution handling

3. **Add a minimal Three.js demo template** showing renderer setup, resize handler, and animation loop.

4. **Expand `onBeforeCompile` guidance** — this is the most powerful pattern for augmenting existing materials, and deserves a concrete example.

5. **Consider splitting into two skills**: one for GLSL fundamentals, one for TSL/WebGPU, to allow deeper coverage in each.

---

*Evaluation complete. The shader-artist skill is a solid conceptual framework that would benefit significantly from inline code examples and a stronger error-prevention section.*
