# Cross-Engine Dissolve + Glowing Edge Shader (GLSL)

> Complete GLSL implementation of an organic dissolve with animated multi-layered
> edge glow. Designed to run on **OpenGL 3.3+**, **WebGL 2.0**, and **any GLSL-capable
> renderer** (three.js, libGDX, OpenTK, etc.).

---

## 1. Cross-Engine Approach

### Why GLSL-First?

GLSL is the lingua franca of real-time graphics:

| Engine / Platform   | Shader Language | GLSL Compatibility          |
|---------------------|-----------------|-----------------------------|
| OpenGL 3.3+         | GLSL            | Native                      |
| WebGL 2.0           | GLSL ES 3.00    | Subset (noted below)        |
| Vulkan              | GLSL (via SPIR-V)| Native via glslc          |
| three.js            | GLSL ES 3.00    | Via ShaderMaterial          |
| libGDX              | GLSL ES 2.0/3.0 | Native                      |
| Godot 4             | GLSL ES 3.00    | Native (ShaderMaterial)     |
| OGRE 2              | GLSL            | Native                      |

### How It Maps to Other Engines

- **Unreal Engine (HLSL):** See `DissolveGlow.hlsl` in this directory — identical algorithm,
  UE-specific pin system. GLSL here is the portable reference.
- **Unity (HLSL/Cg):** Replace `gl_FragCoord` with `gl_FragColor` output, use `Properties` block
  for uniforms, and swap `float2`→`float2` (identical). The noise functions are drop-in compatible.
- **Godot:** The fragment shader can be pasted directly into a `ShaderMaterial` under `fragment()`.
  Replace `uniform` declarations with Godot `uniform` syntax.
- **three.js:** Wrap in `ShaderMaterial` with `vertexShader` and `fragmentShader` properties.
  Uniforms become a JS `uniforms: { ... }` dict.

### GLSL vs HLSL Quick Reference

| Concept           | GLSL                  | HLSL (DX / UE)       |
|-------------------|-----------------------|-----------------------|
| Vector type       | `vec2`, `vec3`, `vec4`| `float2`, `float3`, `float4` |
| Swizzling         | `.xy`, `.rgb`, `.xyz` | `.xy`, `.rgb`, `.xyz` (same) |
| Interpolation     | `mix(a,b,t)`          | `lerp(a,b,t)`         |
| Step function     | `smoothstep(edge0,edge1,x)` | `smoothstep(edge0,edge1,x)` |
| Fract             | `fract(x)`            | `frac(x)`             |
| Floor / Ceil      | `floor(x)` / `ceil(x)`| `floor(x)` / `ceil(x)` (same) |
| Normalize         | `normalize(v)`        | `normalize(v)` (same)  |
| Dot product       | `dot(a,b)`            | `dot(a,b)` (same)      |
| Output            | `out vec4 fragColor`  | `return float4(...)`   |
| Texture sample    | `texture(samp, uv)`   | `samp.Sample(sampler, uv)` |
| Time uniform      | `uniform float uTime` | `cbuffer { float Time; }` |

### Key Design Decisions

1. **Vertex + Fragment pair** — GLSL requires both. The vertex shader is minimal (pass-through
   with UV interpolation).
2. **Uniform-based parameters** — No engine-specific pin system. Plain `uniform` declarations.
3. **No texture lookups** — Pure hash-based noise. Zero sampler uniforms needed.
4. **WebGL 2.0 compatible** — Uses `#version 300 es` and `precision` qualifiers.
5. **OpenGL 3.3 compatible** — The `#version 330 core` variant is in `DissolveGlow.glsl.desktop`.

---

## 2. Complete GLSL Code

See `DissolveGlow.glsl` (fragment) and `DissolveGlow.vert` (vertex) in this directory.

---

## 3. Coordinate Space Considerations

### UV Coordinates
- **Input:** Texture coordinates in `[0,1]` range from the mesh
- **Used for:** Noise sampling at `NoiseScale` tessellation
- **Pitfall:** If your UVs are outside `[0,1]` (e.g., atlases), the noise pattern will
  stretch. Multiply by an additional scale factor to compensate.

### World Position
- **Input:** Vertex position in world space (model transform applied)
- **Used for:** Secondary noise source (`xz` plane only) for depth-aware dissolve
- **Why `xz`?** Using `yz` or `xy` rotates the noise flow. `xz` is a good default for
  terrain-aligned objects. Use `xy` for wall-mounted objects.

### View Direction
- **Input:** Camera look direction or vector from fragment to camera
- **Used for:** Rim/fresnel calculation (`1 - |N·V|`) at grazing angles
- **Coordinate space:** Must match `WorldNormal` (both world space)
- **Pitfall:** Mixing view-space normals with world-space view direction gives garbage N·V.
  Always normalize both before dotting.

### Normal Vectors
- **Input:** World-space normals (vertex normals transformed by normal matrix or model ITN)
- **Pitfall:** If you supply tangent-space normals, convert to world space first using
  the TBN matrix. Using untransformed vertex normals with world-space positions is the
  #1 cause of "my rim lighting looks wrong".

---

## 4. Uniform Parameters

| Uniform            | Type    | Default | Range       | Description                          |
|--------------------|---------|---------|-------------|--------------------------------------|
| `uProgress`        | float   | 0.0     | [0.0, 1.0]  | Dissolve progress (0=solid, 1=gone)  |
| `uEdgeWidth`       | float   | 0.15    | [0.001, 0.5]| Glow band thickness                  |
| `uNoiseScale`      | float   | 4.0     | [0.5, 20.0] | Noise tessellation frequency         |
| `uGlowIntensity`   | float   | 3.0     | [0.0, 10.0] | Glow brightness multiplier           |
| `uThickness`       | float   | 1.0     | [0.0, 5.0]  | Rim variation influence              |
| `uColorCore`       | vec3    | (1,.6,.2)| —          | Inner glow color (core)              |
| `uColorHot`        | vec3    | (1,.95,.8)| —         | Hot glow color (bright center)       |
| `uColorOuter`      | vec3    | (.9,.2,.05)| —        | Outer glow color (edge)              |
| `uTime`            | float   | 0.0     | [0, ∞)      | Animation time for noise drift       |

### Output Varyings (from vertex → fragment)

| Varying  | Type   | Description                              |
|----------|--------|------------------------------------------|
| `vUV`    | vec2   | Interpolated texture coordinates         |
| `vWorldPos` | vec3 | Interpolated world-space position       |
| `vWorldNormal` | vec3 | Interpolated world-space normal      |
| `vViewDir` | vec3 | Interpolated view direction            |

---

## 5. HLSL Equivalent Notes

The existing `DissolveGlow.hlsl` in this directory is the UE5-specific HLSL version.
The algorithm is **identical** — these are the translation notes:

### Structural Differences

| Aspect              | GLSL (this file)            | HLSL (DissolveGlow.hlsl)      |
|---------------------|-----------------------------|--------------------------------|
| Entry point         | `main()` in vertex + fragment | Free-floating code in Custom node |
| Uniforms            | `uniform float uName`       | `Expression[0]...Expression[n]` |
| Varyings            | `in/out` qualifiers         | Implicit via pin names         |
| Output              | `out vec4 fragColor`        | Assign output variable names   |
| Noise functions     | Same algorithm, `vec` types | Same algorithm, `float` types  |
| Math functions      | `mix`, `fract`              | `lerp`, `frac`                 |

### Noise Function Parity

The hash functions, value noise, and FBM are **algorithmically identical**.
Only type names and function names differ:

```glsl
// GLSL
float hash(vec2 p) {
    return fract(dot(p, vec2(127.1, 311.7)) * 43758.5453123);
}
```

```hlsl
// HLSL
float hash_float2(float2 p) {
    return frac(dot(p, float2(127.1, 311.7)) * 43758.5453123);
}
```

### Glow Color Configuration

Both shaders support the same color palettes (fire, electric, magic).
In GLSL, pass them as uniform `vec3` values. In HLSL, they're hardcoded
constants (but can be made into parameters).

---

## 6. Performance Notes

### Cost Profile

| Metric               | Value           | Category  |
|----------------------|-----------------|-----------|
| ALU Instructions     | ~150–200        | Medium    |
| Texture Lookups      | 0               | None      |
| Branches             | 0               | Branch-free |
| Shader Model         | GLSL 3.30 / ES 3.00 | Standard |
| Compile Time         | Instant (GPU)   | N/A       |

### Cost Breakdown

```
NOISE (3-octave FBM × 2 sources):
  hash × 12 calls    × ~5 ALU   =  60 ALU
  value_noise × 6    × ~15 ALU  =  90 ALU
  FBM math × 2       × ~20 ALU  =  40 ALU
  Subtotal:                                ~190 ALU

DISSOLVE + RIM:
  normalize × 2:     ~10 ALU
  smoothstep × 5:    ~50 ALU
  mix/max/clamp:     ~30 ALU
  Subtotal:                                ~90 ALU

GLOW COLOR BLEND:
  vec3 math:         ~20 ALU
  Subtotal:                                ~20 ALU

GRAND TOTAL:                       ~300 ALU instructions (per pixel)
```

### Scaling Guidelines

| Scenario                | Status      | Recommendation                    |
|-------------------------|-------------|-----------------------------------|
| 1 dissolving mesh       | Excellent   | No changes                        |
| 3–5 dissolving meshes   | Good        | Acceptable on all platforms       |
| 10–20 dissolving meshes | Moderate    | Monitor frame budget              |
| 20+ dissolving meshes   | Caution     | Switch to texture-based noise     |
| Mobile (Adreno/Mali)    | Caution     | Reduce to 2 FBM octaves           |
| VR                      | Moderate    | Pre-bake noise to texture atlas   |
| WebGL / Canvas          | Good        | Same shader works with no changes |

### Optimization Options

**A. Reduce FBM Octaves (easiest, ~40% savings):**
```glsl
// Change from 3 octaves to 2:
float fbm(vec2 p) {
    float value = 0.0;
    float amp   = 0.667;
    float freq  = 1.0;
    value += noise(p * freq) * amp;
    amp *= 0.333; freq *= 2.0;
    value += noise(p * freq) * amp;
    return value;
}
```

**B. Texture-Based Noise (~90% savings, trades memory for ALU):**
```glsl
uniform sampler2D uNoiseTexture;
// Replace fbm() calls with:
float combinedNoise = texture(uNoiseTexture, vUV * uNoiseScale).r;
```

**C. LOD Dissolve (distance-based quality):**
```glsl
// At > 50 units: use 1-octave noise
// At > 100 units: use single smoothstep, no glow
// At > 200 units: just discard, no shader work
```

---

## 7. Common Pitfalls to Avoid

### Pitfall 1: Mixing Coordinate Spaces
**Symptom:** Rim glow appears in wrong places or rotates with camera
**Cause:** World-space normal dotted with view-space view direction (or vice versa)
**Fix:** Ensure `vWorldNormal` and `vViewDir` are **both in world space** before `dot()`

### Pitfall 2: Forgetting to Normalize
**Symptom:** N·V values look "off" — rim is too strong or too weak
**Cause:** Interpolated normals lose unit length across the triangle
**Fix:** Always `normalize()` the interpolated normal and view direction before dotting

### Pitfall 3: Branching in Fragment Shader
**Symptom:** Stuttering, uneven performance, or compiler warnings
**Cause:** Using `if (alpha < 0.5) discard` or `if/else` in the hot path
**Fix:** Use `mix()`, `smoothstep()`, `clamp()` — they're branch-free on the GPU
```glsl
// BAD: branching
if (alpha < 0.5) discard;

// GOOD: branch-free
// Let alpha drive opacity naturally, or use:
fragColor.a = alpha;
```

### Pitfall 4: EdgeWidth Too Narrow
**Symptom:** Banding, jagged dissolve edge
**Cause:** `uEdgeWidth < 0.05` creates transitions narrower than a pixel
**Fix:** Keep `uEdgeWidth >= 0.08` for antialiased results

### Pitfall 5: UV Coordinates Outside [0,1]
**Symptom:** Noise pattern stretches or repeats unexpectedly
**Cause:** UV atlas coordinates can go outside `[0,1]`
**Fix:** Scale UV input by atlas cell size, or use world-position noise instead

### Pitfall 6: Wrong View Direction
**Symptom:** Rim glow looks like it's from a light, not from the camera
**Cause:** Using a static light direction instead of per-pixel view direction
**Fix:** Compute `viewDir = normalize(cameraWorldPos - vWorldPos)` per fragment

### Pitfall 7: Progress Outside [0,1]
**Symptom:** Shader shows garbage or nothing dissolves
**Cause:** Animation overshoots 0–1 range
**Fix:** Clamp on the CPU side, or rely on the shader's internal `clamp()`

### Pitfall 8: Premature Discard
**Symptom:** Glow disappears at the dissolve edge
**Cause:** Using `discard` before computing the glow color
**Fix:** Compute glow FIRST, then apply alpha. The glow IS the visible edge.

---

## 8. Integration Examples

### three.js
```js
const material = new THREE.ShaderMaterial({
    vertexShader:   document.getElementById('vertexShader').textContent,
    fragmentShader: document.getElementById('fragmentShader').textContent,
    uniforms: {
        uProgress:      { value: 0.0 },
        uEdgeWidth:     { value: 0.15 },
        uNoiseScale:    { value: 4.0 },
        uGlowIntensity: { value: 3.0 },
        uThickness:     { value: 1.0 },
        uColorCore:     { value: new THREE.Color(1.0, 0.6, 0.2) },
        uColorHot:      { value: new THREE.Color(1.0, 0.95, 0.8) },
        uColorOuter:    { value: new THREE.Color(0.9, 0.2, 0.05) },
        uTime:          { value: 0.0 },
        uViewPos:       { value: camera.position }
    },
    transparent: true,
    side: THREE.DoubleSide,
    depthWrite: true // Use Masked behavior; set depthWrite:false for Translucent
});
```

### OpenGL (C++)
```cpp
// In your render loop:
glUseProgram(shaderProgram);
glUniform1f(glGetUniformLocation(shaderProgram, "uProgress"), progress);
glUniform1f(glGetUniformLocation(shaderProgram, "uEdgeWidth"), edgeWidth);
glUniform1f(glGetUniformLocation(shaderProgram, "uNoiseScale"), noiseScale);
glUniform1f(glGetUniformLocation(shaderProgram, "uGlowIntensity"), glowIntensity);
glUniform1f(glGetUniformLocation(shaderProgram, "uThickness"), thickness);
glUniform1f(glGetUniformLocation(shaderProgram, "uTime"), currentTime);
glUniform3f(glGetUniformLocation(shaderProgram, "uViewPos"), camX, camY, camZ);
// ... bind VAO and draw
```

### Godot 4
```gdshader
shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float progress = 0.0;
uniform float edge_width = 0.15;
uniform float noise_scale = 4.0;
uniform float glow_intensity = 3.0;
uniform float thickness = 1.0;
uniform vec3 color_core = vec3(1.0, 0.6, 0.2);
uniform vec3 color_hot = vec3(1.0, 0.95, 0.8);
uniform vec3 color_outer = vec3(0.9, 0.2, 0.05);

// Paste the fragment shader's main() body here, replacing uniform names
// with Godot's syntax (no 'u' prefix, use _ instead).
```

---

## File Index

| File                    | Description                                |
|-------------------------|--------------------------------------------|
| `DissolveGlow.glsl`     | GLSL fragment shader (WebGL 2.0 + OpenGL)  |
| `DissolveGlow.vert`     | GLSL vertex shader (pass-through)          |
| `DissolveGlow.hlsl`     | HLSL version for UE5 Custom Expression     |
| `SETUP.md`              | UE5 integration guide                      |
| `README.md`             | This file — cross-engine documentation     |

---

Author: Biscuit (code-puppy) 
License: Apache-2.0
Version: 1.0.0
