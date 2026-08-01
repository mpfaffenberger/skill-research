# Shader Skill Evaluation — Dissolve With Glowing Edge

**Test Brief:** *"Write a dissolve shader with a glowing edge effect."*

**Date:** Round 14  
**Evaluator:** Biscuit 

---

## What a Good Result Looks Like

A dissolve-with-glow shader should:
1. Use noise (FBM, simplex, Worley, or hash) to create an organic dissolution mask
2. Apply a time-driven threshold to animate the dissolve progress
3. Detect the boundary between dissolved and undissolved regions (the "edge")
4. Emit colored glow along that boundary with smooth falloff (e.g., `exp(-k * distance)`)
5. Output correct alpha for compositing
6. Be well-structured and annotated

---

## 1. shadertoy-to-flutter

### Score Table

| # | Criterion             | Score | Notes |
|---|-----------------------|:-----:|-------|
| 1 | Code Correctness      |   2   | Not a code-authoring skill — it converts existing Shadertoy code. Would have nothing to convert from scratch. |
| 2 | Documentation Quality |   9   | Exceptional documentation for its actual purpose (conversion). Thorough, well-structured, ~5800 tokens. |
| 3 | Practical Usability   |   1   | Cannot fulfill the brief. No authoring templates, no dissolve recipes, no "write from scratch" path. |
| 4 | Engine/Platform Coverage | 3  | Deep Flutter-specific knowledge (Impeller, SkSL restrictions, premultiplied alpha), but this is irrelevant when there's nothing to port. |
| 5 | Performance Awareness |   5   | Mentions mobile concerns, large loop bounds, instruction counting in Shadertoy context. No authoring-time perf guidance. |
| 6 | Pitfall Handling      |   4   | Excellent for Flutter-specific gotchas (SkSL stage-2 errors, Y-flip), but zero coverage of shader-authoring pitfalls. |
| 7 | Example Completeness  |   3   | Shows conversion examples (entry-point rewrite, uniform mapping), but no worked dissolve shader or glow effect example. |
| 8 | Originality           |   8   | Niche focus (Shadertoy→Flutter bridge) is genuinely unique. No other skill does this conversion. |

### Total: 35 / 100

### Summary of What This Skill Would Generate

This skill would **fail to generate anything useful**. It is a converter, not an authoring tool. The correct invocation path requires the user to paste an existing Shadertoy shader. Given only "write a dissolve shader," the skill has no recipe, no template, no noise library to inline, and no guidance for composing a dissolve effect from primitives. The agent would likely either refuse or improvise poorly outside the skill's documented guidance.

If the user *did* provide a Shadertoy dissolve shader, the conversion quality would be excellent — the uniform mapping table is comprehensive, SkSL restrictions are proactively handled, and the output `.frag` would compile under Flutter. But that's not the test brief.

### Top 3 Wins
1. **Genuinely unique niche** — Shadertoy-to-Flutter is a real bridge with real pain points (SkSL stage-2 errors, premultiplied alpha, Y-axis flip) and this skill addresses them exhaustively.
2. **Conversion accuracy guidance** — The "change only what Flutter forces you to change" principle is excellent. It prevents over-engineering and preserves the author's intent.
3. **SkSL restriction awareness** — Documenting that `flutter build` passing ≠ shader working (stage-2 SkSL errors) is invaluable and unique to this skill.

### Top 3 Misses
1. **Cannot author shaders** — The fundamental mismatch: this is a converter, not a writer. The test brief cannot be fulfilled.
2. **No noise library in-skill** — References `references/noise_library.md` but the noise code is external and only inlined when replacing `iChannel*` noise textures. No standalone noise functions available for authoring.
3. **Zero recipe/examples for effects** — No dissolve pattern, no glow recipe, no composition guidance. Even basic "here's how to make a threshold edge" is absent.

---

## 2. shaderbase-skills

### Score Table

| # | Criterion             | Score | Notes |
|---|-----------------------|:-----:|-------|
| 1 | Code Correctness      |   8   | All GLSL snippets are syntactically correct and well-tested. Noise, SDF, color, and math functions use standard, known-good implementations. |
| 2 | Documentation Quality |   7   | Good structure across 7 sub-skills with clear YAML frontmatter, code examples, and "See Also" cross-links. Lacks a cohesive authoring guide or composition tutorial. |
| 3 | Practical Usability   |   8   | Recipe templates produce copy-paste-ready Three.js and R3F files. GLSL snippets can be dropped directly into a `ShaderMaterial`. |
| 4 | Engine/Platform Coverage | 8  | Covers Three.js `ShaderMaterial`, R3F components, post-processing (`ShaderPass`), and the `shader.json` manifest format. |
| 5 | Performance Awareness |   6   | The noise skill has a useful cost table (hash < value < simplex < FBM < domain warp). No authoring-time guidance on instruction budgets or mobile-specific optimization. |
| 6 | Pitfall Handling      |   5   | Mentions `fwidth` requires derivative extensions, `inverse()` needs WebGL2, Three.js handles gamma automatically. Missing: precision pitfalls, NaN hazards, alpha compositing mistakes. |
| 7 | Example Completeness  |   7   | Good individual function examples (hash, simplex, SDF primitives, palette, glow). The SDF skill even has a "Glow Around SDF" recipe (`exp(-3.0 * abs(d))`). No complete dissolve workflow example. |
| 8 | Originality           |   8   | Modular composable library approach is clean. The `shader.json` manifest with provenance tracking, capability profiles, and recipe system is a novel packaging concept. |

### Total: 57 / 100

### Summary of What This Skill Would Generate

This skill would produce a **competent but partially assembled** dissolve shader. The agent would:
- Pull hash + simplex noise + FBM from `glsl-noise` for the dissolution mask
- Use `smoothstep` from `glsl-math` for the animated threshold
- Borrow `exp(-k * distance)` glow from the `glsl-sdf` "Glow Around SDF" recipe
- Color the glow with `glsl-color` cosine palettes (e.g., fire palette for orange glow)
- Wrap everything in a Three.js recipe from `shaderbase-recipes`

The output would be a working `ShaderMaterial` factory with `uTime` and `uDissolveAmount` uniforms. However, the agent would need to compose the pieces itself — no single recipe connects "noise → threshold → edge detection → glow → composite."

### Top 3 Wins
1. **All the building blocks are present** — Noise (hash, simplex, FBM, Voronoi), math (smoothstep, remap, easing), color (cosine palettes, HSV, OKLab), and even a glow recipe (`exp(-3.0 * abs(d))`). A dissolve shader is directly composable from these parts.
2. **Ready-to-use integration recipes** — The Three.js and R3F recipe patterns produce copy-paste-ready files with proper TypeScript typing, uniform defaults, and `useFrame` time updates. No boilerplate guessing.
3. **Modular skill design** — 7 focused sub-skills with cross-links. Each skill is a coherent reference on its topic. The "Performance vs Quality" table in `glsl-noise` is practical guidance most shader references skip.

### Top 3 Misses
1. **No composition guidance** — The skill provides Lego bricks but no instruction manual. How to connect noise → threshold → edge → glow → final composite is left entirely to the agent's improvisation. No worked dissolve example exists anywhere in the 7 skills.
2. **Missing anti-aliasing depth** — The `glsl-math` skill mentions `fwidth` briefly, and `glsl-sdf` shows `smoothstep(-fwidth(d), fwidth(d), d)` for AA edges, but there's no comprehensive guidance on when and how to anti-alias dissolve boundaries, handle dithering, or avoid banding on mobile.
3. **No texture/asset dissolve path** — The skills cover procedural GLSL only. A common dissolve use-case is "dissolve an input texture with a glow" (post-processing pass), but `glsl-fundamentals`'s post-processing example is minimal and the `shaderbase-recipes` post-processing pattern is complex. No guidance connects texture sampling with dissolve masks.

---

## Final Ranking

| Rank | Skill                  | Total | Verdict |
|:----:|------------------------|:-----:|---------|
|  1   | **shaderbase-skills**  |  57   | Has the building blocks; needs a composition guide to connect them. |
|  2   | **shadertoy-to-flutter** | 35  | Brilliant converter, completely wrong tool for authoring. |

### Summary

This comparison highlights a fundamental tension: **shadertoy-to-flutter** is deeply specialized and excellently documented, but its specialization is orthogonal to the test brief. It's the equivalent of testing a car mechanic by asking them to fix a bicycle. Meanwhile, **shaderbase-skills** is a general-purpose GLSL toolkit with all the raw materials for the task but no assembly instructions — it's a well-stocked hardware store without a IKEA manual.

**For the specific brief "write a dissolve shader with a glowing edge effect," shaderbase-skills wins** because it actually contains the code fragments needed (noise, smoothstep, glow formula, color palettes) and the integration recipe to make them runnable. The gap is compositional, not material.

**Recommendation for improvement:**
- *shaderbase-skills* should add a `shaderbase-effects` sub-skill with complete worked examples (dissolve, glitch, bloom, etc.) that demonstrate composition of the primitive skills.
- *shadertoy-to-flutter* should add an "authoring" companion skill for when no Shadertoy source exists, or explicitly note in its description that it requires existing Shadertoy code as input.
