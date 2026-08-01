#  Dissolve Shader with Glowing Edge — GLSL MAT Version (3D Geometry Effect)

## What This Does
A dissolve/burn-away effect for 3D geometry in TouchDesigner, with a hot glowing edge tracing the dissolving boundary. Works with any geometry — spheres, planes, text extrusions, your crumpled geo from that noise displace COMP.

The vertex shader displaces geometry at the dissolve front (vertices rise and crumble), while the pixel shader renders the glow.

---

## TouchDesigner Setup

```
[COMP MAT]
 ├── glslMAT  ← paste shaders below here
       │
 └── materialOutput (auto-created by GLSL MAT)

[COMP GEO]
 ├── sphere / grid / text3D / any geometry
       │
 ├── transform (position it)
       │
 └── merge (output)

[COMP COMP]
 ├── camera
 ├── merge (camera + geo)
 └── render
```

### Key Points:
- Apply the GLSL MAT to your geometry by setting its **Material** parameter to the GLSL MAT
- The shader uses TouchDesigner's MAT attribute injection: `P` (position), `N` (normal), `uv[0]` (UV), `Cd` (color)
- For instancing: the shader reads `gl_InstanceID` via `TDInstanceID()`

### Uniforms to Configure in the GLSL MAT's Parameters:

| Parameter Name  | Type       | Default | Range     | Description                          |
|-----------------|------------|---------|-----------|--------------------------------------|
| `uDissolve`     | FLOAT      | `0.0`   | `0-1`     | Dissolve progress (0=none, 1=gone)   |
| `uDissolveAxis` | FLOAT      | `0.5`   | `0-1`     | Direction of dissolve front          |
| `uJitter`       | FLOAT      | `0.4`   | `0-1`     | Edge noise/chatter intensity          |
| `uDisplacement`  | FLOAT      | `0.05`  | `0-0.2`   | Vertex displacement at dissolve front |
| `uGlowIntensity` | FLOAT      | `1.5`   | `0-5`     | How bright the glow blazes            |
| `uGlowWidth`    | FLOAT      | `0.05`  | `0.01-0.2`| Width of the glow band                |
| `uGlowColor`    | COLOR      | `1 0.4 0`| —        | Glow color (default: hot orange)     |
| `uNoiseScale`   | FLOAT      | `5.0`   | `1-20`    | Noise detail/scale                    |
| `uTime`         | FLOAT      | `0.0`   | auto      | Connect to OPABSOLUTE.TIMESECONDS    |

> **Pro Tip:** Set `uTime` expression to `abs(TimeSeconds)` on the GLSL MAT.

---

## Critical td-glsl-vertex Rules

These are NOT optional. Breaking them will cause silent failures:

1. **NEVER declare `P`, `N`, `uv[0]`, `Cd`, or `T`** — TD injects these automatically
2. **ALWAYS call `TDDeform(P)` before `TDWorldToProj()`** — the pipeline depends on it
3. **Pass varyings from vertex to pixel via matching `varying` declarations** — exact name match
4. **Use `TDInstanceID()` for per-instance data** — not `gl_InstanceID` directly
5. **Return `P` from the vertex shader** — TD expects the deformed position

---

## The Shader Code

See: `dissolve_glow_mat.glsl` — contains both vertex and pixel shaders in TD's combined MAT format.

Paste the **vertex shader section** (everything between `void vertexShader()` and its closing brace) into the GLSL MAT's **Custom Vertex Shader** parameter.

Paste the **pixel shader section** (everything between `void pixelShader()` and its closing brace) into the GLSL MAT's **Custom Pixel Shader** parameter.

The shared noise functions and uniform declarations go at the **top** of the GLSL MAT's shader panel (before either entry point).

---

## Common Errors & How to Avoid Them

### 1. Declaring `P`, `N`, `uv[0]`, `Cd`, or `T`
**Symptom:** Compile error about duplicate definitions or unexpected behavior.
**Fix:** Remove any `in vec3 P;`, `in vec3 N;`, `in vec2 uv[0];` etc. from your shader code. TD injects these as built-in attributes. You READ them, you don't declare them.

### 2. Calling `TDWorldToProj()` before `TDDeform(P)`
**Symptom:** Geometry appears in wrong position, or deformation is ignored.
**Fix:** The order matters. First deform, then project:
```glsl
vec3 P = TDDeform(P);       // First: apply deformations
gl_Position = TDWorldToProj(TDObjectToWorld() * vec4(P, 1.0));  // Then: project
```

### 3. Varying names don't match between vertex and pixel
**Symptom:** Pixel shader receives garbage/zeros for interpolated values. Glow looks wrong or doesn't appear.
**Fix:** Every `varying` declaration must use the EXACT same name in both shaders:
```glsl
// Vertex shader (output)
varying float vDissolveValue;
vDissolveValue = alpha;

// Pixel shader (input) — SAME NAME
varying float vDissolveValue;
float alpha = vDissolveValue;  // receives interpolated value
```

### 4. Geometry disappears entirely
**Symptom:** Nothing renders when the material is applied.
**Fix:** Check that `gl_Position` is set in the vertex shader. Also verify `gl_FragColor` is set in the pixel shader. If using alpha-based dissolving, check that your renderer has alpha blending enabled and that the geometry isn't being culled by `discard` or alpha-to-coverage.

### 5. Glow doesn't respond to camera distance
**Symptom:** Glow looks flat or wrong at different camera positions.
**Fix:** The depth-based glow boost in the pixel shader uses `TDWorldToView()` to compute camera distance. Make sure your scene has a proper Camera COMP and the Render COMP references it. Without a camera, world-to-view transforms can produce incorrect results.

### 6. Dissolve noise looks inconsistent across faces
**Symptom:** Adjacent triangles have different dissolve states, creating visible seams.
**Fix:** This shader uses world-space noise (`fbm3D(worldP * ...)`) specifically to avoid this. If you switch to object-space or UV-space noise, seams can appear where geometry UVs are discontinuous. Keep the noise in world space for seamless dissolving.

### 7. `TDInstanceID()` returns wrong values with instancing
**Symptom:** Instanced geometry all dissolve the same way instead of uniquely.
**Fix:** Use `TDInstanceID()` (not `gl_InstanceID`) to get the instance index. Then seed your noise with it:
```glsl
float instanceIdx = TDInstanceID();
float dissolveNoise = fbm3D(worldP * uNoiseScale + vec3(instanceIdx, 0.0, uTime));
```

---

## Performance Tips

- **Vertex displacement is cheap** but increases fragmentation. Keep `uDisplacement` modest (`0.02-0.08` is usually plenty).
- **3D FBM at 4 octaves = 64 noise3D calls per vertex.** If your geo is dense, this adds up. Reduce octaves or switch to a 2D noise sampled on a projection plane.
- **Pixel-level noise refinement** (the `mix(alpha, pixelNoise, 0.3)` line) trades sharpness for performance. Dial `0.3` down to `0.0` for vertex-only (faster, softer) or up to `1.0` for pixel-only (slower, sharper).
- **Geometry density matters more than resolution here.** A 10K-triangle sphere will dissolve smoother than a 100-triangle one, regardless of render resolution. Subdivide your geo for best results.
- **Use LOD geometry.** Dissolve far-away objects with lower-poly versions — the glow effect masks detail loss beautifully.
