# Evaluation: shader-fundamentals (Maxime Heckel)

**Skill path:** `~/.code_puppy/skills/shader-fundamentals-harshii0509/`  
**Evaluated by:** code-puppy (Biscuit )  
**Date:** 2025-07-09

---

## Scores

| Criterion | Score | Notes |
|---|---:|---|
| Code Templates Quality | **4/10** | The skill provides **zero copy-paste GLSL templates**. It describes *how* to think about shaders but doesn't ship a `sdfSphere`, `raymarch`, or `main()` skeleton. A user starting from nothing gets guidance, not code. |
| Documentation Coverage | **7/10** | Covers the key domains: SDFs, raymarching, uniforms/varyings, particles, fBm, domain warping, noise. The reference file (`foundations.md`) is more detailed than the main SKILL.md. It's a solid overview but shallow on any single topic — e.g., no formula for central-difference normals, no SDF boolean operators, no raymarch convergence details. |
| Practical Usability | **5/10** | The "Quick Start" 5-step checklist is genuinely useful for structuring your approach. However, going from zero to a working shader still requires the user to supply all the GLSL implementation. The skill is a *thinking framework*, not a scaffold. Someone unfamiliar with GLSL will hit walls quickly. |
| Error Prevention | **6/10** | The "Pitfalls" section nails the two biggest beginner traps: mixing coordinate spaces and premature loop complexity. It also warns against routing light-transport problems into this skill. Missing: precision qualifiers (`mediump`/`highp`), `fwidth` for smooth edges, aspect-ratio normalization, and common raymarch divergence issues. |
| Completeness | **6/10** | References two primary Maxime Heckel blog posts. The `foundations.md` file lists source signal keywords (`sdf`, `raymarch`, `fbm`, etc.) which is a nice index but not deep. It omits: no mention of `glslify`/`gl-matrix` toolchains, no pointer to ShaderToy or iq's repository, no discussion of WebGL1 vs WebGL2 differences. |
| Originality | **7/10** | The skill faithfully distills Heckel's pedagogical approach — "start simple, prove primitives, layer complexity" — which is genuinely effective. The domain warping / fBm octave guidance in `foundations.md` is the most original and actionable content. It doesn't add much beyond Heckel's own writing, but it curates well. |

**Overall: 5.8 / 10**

---

## Strengths

1. **Pedagogical structure.** The "Quick Start" → "Core Workflow" → "Pitfalls" flow matches how you actually learn shaders: concept, then practice, then avoid mistakes.
2. **Space-first mindset.** Emphasizing coordinate-space discipline before writing a single `if` statement is the single best advice for beginners. Most shader bugs are space-confusion bugs.
3. **Noise guidance.** The fBm + domain warping + lacunarity/gain section in `foundations.md` is genuinely useful and rarely documented at this level.
4. **Good boundary awareness.** The "Pitfalls" section correctly tells you *when not to use this skill* (light transport / refraction problems).
5. **Keyword index.** The "Source Signals To Reuse" list at the bottom of `foundations.md` serves as a useful tag cloud for retrieval.

## Weaknesses

1. **No code.** Not a single GLSL snippet. For a skill named "shader-fundamentals," I expected at least a minimal raymarching template — camera setup, SDF union, raymarch loop, normal estimation, lighting pass.
2. **Shallowness.** Each topic (SDF, particles, uniforms, noise) gets a paragraph. A user asking "how do I subtract two SDFs?" or "how do I estimate normals?" won't find the answer.
3. **Precision not addressed.** GLSL on mobile WebGPU/WebGL1 defaults to `mediump`, which breaks many raymarching scenes silently. The skill never mentions this.
4. **No aspect ratio treatment.** Full-screen shaders *always* need `uv.y` to be aspect-corrected. This is the #1 visual bug for beginners and it's absent.
5. **Minimal WebGL boilerplate.** Setting up a GL context, compiling shaders, creating a full-screen quad — this is the actual "zero to working" barrier and the skill doesn't touch it.
6. **References are external blog links.** If Maxime Heckel's blog changes URL structure, the skill's primary references rot. The skill should embed key formulas/snippets.

## Improvement Suggestions

| Priority | Action |
|---|---|
|  High | Add a minimal GLSL raymarching template (~80 lines) as a code block: camera, one SDF, raymarch loop, normals, diffuse lighting, `main()`. |
|  High | Add a WebGL boilerplate section: context creation, shader compilation, full-screen quad, `requestAnimationFrame` loop, uniform uploads. |
|  Medium | Add a "Common SDF Operations" table: `opSmoothMin`, `opMax`, `opSubtract`, `opReplicate`. |
|  Medium | Add precision guidance: when to use `highp`, `fwidth` usage, and mobile caveats. |
|  Medium | Add aspect-ratio correction snippet for UV normalization. |
|  Low | Embed a link to Inigo Quilez's (iq) raymarching resources as supplementary reading. |
|  Low | Add a "ShaderToy vs WebGL" comparison note (clip space, resolution, time uniform). |

## Verdict

This skill is best as a **mental model and workflow guide**, not as a code-reference. It's excellent at telling you *what to think about* before writing shaders, and its noise/fBm section has real value. But it falls short as a practical starting point for generating working code — which is arguably what an AI agent invoking this skill would want.

**Ideal pairing:** Combine this skill with a second skill that provides GLSL templates + WebGL boilerplate. Use `shader-fundamentals` for architectural decisions and a companion for implementation.
