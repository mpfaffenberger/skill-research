# R3F Shaders Skill Evaluation

**Skill:** `r3f-shaders`  
**Location:** `~/.code_puppy/skills/r3f-shaders/SKILL.md`  
**Evaluated by:** Biscuit   
**Date:** 2025  

---

## Scores (1–10)

| Criteria | Score |
|---|---|
| Code Templates Quality | **9** |
| Documentation Coverage | **8** |
| Practical Usability | **9** |
| Error Prevention | **8** |
| Completeness | **8** |
| Originality | **7** |
| **Weighted Average** | **8.2** |

---

## Detailed Assessment

### Code Templates Quality — 9/10

The skill provides immediately usable, copy-paste-ready templates for every major R3F shader workflow:

- **`shaderMaterial` pattern**: Clean 3-argument call (uniforms, vertex, fragment) with proper Three.js types. The template includes `extend()`, `useRef`, and `useFrame` — everything needed in one block.
- **Raw `THREE.ShaderMaterial`**: Properly wraps creation in `useMemo` to avoid recreation on re-renders. Shows the `uniforms.time.value` update pattern clearly.
- **`onBeforeCompile`**: The template for injecting into built-in materials is production-quality — shows the shader chunk replacement pattern (`#include <begin_vertex>`) and proper ref management.
- **Noise functions**: Copy-paste-ready GLSL implementations of `random()`, `noise()`, and `fbm()` — exactly what people need.
- **Dissolve effect**: Full working template with progress uniform, noise-based threshold, `discard`, and edge glow via `smoothstep`.

**Minor gaps**: No template for `shaderMaterial` with `glow` or post-processing integration. The instanced shader example uses custom `instancedBufferAttribute` which is a bit low-level for a "quick start."

### Documentation Coverage — 8/10

The skill covers the R3F shader ecosystem comprehensively:

| Topic | Covered? |
|---|---|
| `shaderMaterial` (Drei) |  Full section with HMR & TypeScript |
| `onBeforeCompile` |  With injection points |
| Raw `THREE.ShaderMaterial` |  With `useMemo` pattern |
| Uniforms (all types) |  Numbers, vectors, colors, matrices, textures, arrays |
| Varyings |  With common patterns (UV, normal, worldPosition) |
| Texture sampling |  With `useTexture` |
| Vertex displacement |  Wave example |
| Fresnel effect |  Complete example |
| Noise (random, value, FBM) |  Copy-paste GLSL |
| Dissolve effect |  With edge color |
| Gradient patterns |  Linear, radial, smooth |
| Instanced shaders |  Custom attributes |
| External `.glsl` files |  Vite + Webpack |
| Material properties |  transparent, side, blending |
| Debugging |  Shader logging, UV/normal visualization |
| Performance tips |  Mix/step, minimize uniforms |

**Missing topics that could strengthen it:**
- **GLSL `#version` / precision**: No mention of `precision mediump float;` or when it matters
- **`gl_FragDepth`**: Not covered for depth-based effects
- **Derivatives (`dFdx`, `dFdy`)**: Useful for normalized gradients, Sobel edges
- **`gl_PointSize`**: For point-based shaders
- **Lighting in custom shaders**: How to add directional/ambient light to a `ShaderMaterial`
- **Post-processing shaders**: ShaderPass patterns (references `r3f-postprocessing` but no inline example)
- **Responsive/resolution uniform updates**: Shows `resolution` uniform but not how to update it on resize (beyond viewport)

### Practical Usability — 9/10

Going from zero to working shader is genuinely easy with this skill:

1. The **Quick Start** at the top is a complete working file — you literally copy, paste, and it runs
2. Each section follows the same pattern: problem → template → explanation
3. The uniforms section maps TypeScript types to GLSL declarations, which prevents the #1 beginner mistake (mismatched types)
4. `useFrame` pattern is shown consistently across every example

**What makes it practical**: The skill shows both the Drei `shaderMaterial` path AND the raw `THREE.ShaderMaterial` path, so users who hit a limitation know the escape hatch. The `onBeforeCompile` section is gold — it's the pattern most R3F users need but struggle to find.

### Error Prevention — 8/10

The skill proactively addresses several common pain points:

| Common Mistake | Addressed? |
|---|---|
| Forgetting `key={Material.key}` for HMR |  Dedicated HMR section |
| Recreating ShaderMaterial every render |  `useMemo` in raw example |
| Wrong uniform type mapping |  TypeScript types + GLSL declaration mapping |
| Forgetting `extend()` |  Shown in every shaderMaterial example |
| `if/else` performance trap |  Performance tips with `mix/step` alternative |
| Shader not updating |  Shows both direct and `uniforms.value` update patterns |

**Gaps**:
- Doesn't warn about **`transparent: true` requiring proper alpha** in fragment shader
- No mention of **`depthWrite: false`** issues with transparent shaders (z-fighting)
- Doesn't address **HMR limitations** (when changes still require refresh)
- No warning about **`glsl` template literals vs external files** and debugging differences

### Completeness — 8/10

The skill covers the full R3F shader workflow from creation to optimization. The section cross-references (`r3f-materials`, `r3f-postprocessing`, `r3f-textures`) show awareness of the broader ecosystem.

**What's missing for "complete" coverage:**
- No **compute/transform feedback** mention (GPGPU patterns in R3F)
- No **`THREE.MeshPhysicalMaterial` extension** via `onBeforeCompile` (very common request)
- No **shader cross-fading** or morphing between shader materials
- No **vertex shader lighting** (Phong/Gouraud in custom shaders)
- No **`tonemapping` interaction** with custom shaders (bright values get crushed)
- **WebGPU** / `@react-three/fiber` WebGPU compatibility notes are absent

### Originality — 7/10

The R3F-specific approach brings genuine value:

- **`shaderMaterial` abstraction**: Wrapping GLSL in a React-friendly API with typed uniforms is unique to Drei/R3F and makes shader development significantly more ergonomic
- **HMR via `key` prop**: This is an R3F-specific pattern that dramatically improves shader development DX
- **`extend()` for JSX integration**: Turning Three.js materials into JSX elements is uniquely R3F
- **`onBeforeCompile` injection**: While this exists in vanilla Three.js, the skill shows how to do it in React's lifecycle (`useEffect`) which is a genuinely useful pattern

**Why not higher**: The underlying GLSL concepts (noise, fresnel, dissolve) are not original — they're standard shader techniques. The skill's originality is in the R3F *integration* patterns, not the shader techniques themselves. That said, the integration patterns ARE the main value proposition of the skill.

---

## Strengths Summary

1. **Immediate usability** — Every template is copy-paste runnable
2. **Dual-path coverage** — Both Drei `shaderMaterial` and raw `THREE.ShaderMaterial`
3. **HMR awareness** — Only shader skill that emphasizes live editing
4. **TypeScript integration** — Proper `Object3DNode` type declarations
5. **`onBeforeCompile` patterns** — Production-quality shader injection examples
6. **Cross-referenced ecosystem** — Links to related skills for post-processing, textures, materials

## Improvement Suggestions

1. Add a **lighting in custom shaders** section (directional + ambient light math)
2. Include **`depthWrite: false` / transparent** best practices
3. Add **post-processing ShaderPass** inline example
4. Cover **`dFdx`/`dFdy`** derivatives for edge detection
5. Add **common GLSL errors** section (precision issues, division by zero, out-of-bounds texture)
6. Include **performance profiling** tips (sampler count limits, instruction budget)
7. Add a **WebGPU compatibility** note

## Verdict

**8.2/10** — This is a high-quality, practical skill that genuinely accelerates R3F shader development. The templates are production-ready and the coverage is broad. The strongest aspect is the R3F-specific integration patterns (HMR, `extend`, `shaderMaterial` API) that aren't available in vanilla Three.js tutorials. It would benefit from deeper coverage of lighting, post-processing, and edge cases around transparency and depth.
