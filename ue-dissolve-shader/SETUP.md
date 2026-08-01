# UE5 Dissolve + Glowing Edge Effect

Organic dissolve shader with animated edge glow for Unreal Engine 5.7.
Uses a Custom Expression node with hand-written HLSL (no plugin needed).

---

## 1. Material Setup

### Create the Material

1. Content Browser -> right-click -> **Material** -> name it `M_DissolveGlow`
2. Open in Material Editor
3. Set **Material Domain** to `Surface`
4. Set **Shading Model** to `Lit`
5. Set **Blend Mode** to `Masked`
   - `Masked` gives clean transparency at the dissolve front
   - If you need soft edges, use `Translucent` instead and wire `DissolveAlpha` to `Opacity`

### Material Settings Summary

| Property | Value |
|---|---|
| Material Domain | Surface |
| Shading Model | Lit |
| Blend Mode | Masked |
| Two Sided | True (recommended - back faces visible during dissolve) |

---

## 2. Custom Expression Node Configuration

### Add the Node

In the Material Editor graph, add a **Custom** node (search "Custom").

### Configure the Custom Node

Select the Custom node and set these properties in the Details panel:

**General:**
- Type: `Custom`
- Material Type: `Surface Material`
- Auto Generate Code: `Unchecked` (we write our own)
- Expression is a Function: `Unchecked` (free-floating code)

**Headers:**
- Include Expression Header: `Checked`
- Include Path: `Material.h`
- Includes: `#include "Runtime/Core/Public/Math/UnrealMathUtility.h"`

**Expression Text:**
Paste the entire contents of `DissolveGlow.hlsl` here.

### Input Pins

Add these inputs in the Custom node (click the node, find "Expressions" in Details):

| Name | Type | Description |
|---|---|---|
| `Progress` | Scalar | Dissolve progress [0.0 = solid, 1.0 = gone] |
| `EdgeWidth` | Scalar | Glow band thickness [0.001 - 0.5] |
| `NoiseScale` | Scalar | Noise tesselation [0.5 - 20.0] |
| `GlowIntensity` | Scalar | Glow brightness multiplier [0.0 - 10.0] |
| `Thickness` | Scalar | Rim variation influence [0.0 - 5.0] |
| `UV` | Vector2 | Primary UV coordinate |
| `WorldPosition` | Vector | World space position |
| `WorldNormal` | Vector | World space normal |
| `ViewDirection` | Vector | Direction to camera |

### Output Pins

Add these outputs in the Custom node:

| Name | Type | Description |
|---|---|---|
| `DissolveAlpha` | Scalar | Final alpha for visibility |
| `DissolveColor` | Vector | RGB emissive glow color |
| `DissolveMask` | Scalar | Raw noise value (for chaining) |

### How UE5 Maps Pins to Code

When the Custom node compiles, UE5 generates this mapping automatically:

```
Input scalars (in order added):
  Expression[0] = Progress
  Expression[1] = EdgeWidth
  Expression[2] = NoiseScale
  Expression[3] = GlowIntensity
  Expression[4] = Thickness

Input vectors (by name):
  UV, WorldPosition, WorldNormal, ViewDirection

Output variables (by name):
  DissolveAlpha, DissolveColor, DissolveMask
```

The HLSL code reads from `Expression[]` and writes to the output variable names.

---

## 3. Complete HLSL Code

File: `DissolveGlow.hlsl` (in this directory)

### Architecture Overview

```
INPUTS (Expression[] + vectors)
  |
  v
+---------------------------+
| SAFETY CLAMPS             |  <-- All inputs validated
| - progress [0,1]          |
| - edgeWidth [0.001,0.5]   |
| - noiseScale >= 0.5       |
+---------------------------+
  |
  v
+---------------------------+
| NOISE GENERATION          |  <-- Zero texture lookups
| - 3-octave FBM (UV)       |
| - 3-octave FBM (WorldXZ)  |
| - 60/40 blend             |
+---------------------------+
  |
  v
+---------------------------+
| RIM VARIATION             |  <-- Thickness effect
| - NdotV calculation       |
| - Edge-earlier dissolve   |
+---------------------------+
  |
  v
+---------------------------+
| ALPHA TRANSITION          |  <-- Main dissolve
| - Noise-modulated         |
| - Smoothstep-based        |
+---------------------------+
  |
  v
+---------------------------+
| GLOW COLOR                |  <-- Multi-layered
| - White core              |
| - Orange mid              |
| - Red edge                |
+---------------------------+
  |
  v
OUTPUTS (DissolveAlpha, DissolveColor, DissolveMask)
```

### Safety Features

Every input is clamped before use. This prevents:
- `EdgeWidth = 0` causing degenerate smoothstep (range: 0.001 - 0.5)
- `NoiseScale = 0` causing infinite-frequency noise (min: 0.5)
- `Progress` outside [0,1] causing undefined behavior
- Negative `GlowIntensity` inverting the glow

No divisions exist in the shader, eliminating divide-by-zero risks entirely.

---

## 4. Wiring Instructions

### Required Connections

```
                  +--- Material Graph ---+

  [Scalar Parameter: Progress]  0.0
           |------------------------->|
  [Scalar Parameter: EdgeWidth] 0.15       +-----------------+
           |------------------------->|   |                 |
  [Scalar Parameter: NoiseScale] 4.0      |   Custom Node   |
           |------------------------->|   |  (Dissolve HLSL)|
  [Scalar Parameter: GlowIntensity] 3.0   |                 |
           |------------------------->|   +--------+--------+
  [Constant: Thickness] 1.0               |        |        |
           |------------------------->|   |        |        |
  [TexCoord (0,0)]                 ----> |        |        |
  [WorldPosition]                  ----> |        |        |
  [WorldNormal]                    ----> |        |        |
  [SceneTexture: ViewDir]  --------> |   |        |        |
                                     |   v        v        v
                                     |  Di       Di       Di
                                     |  sso      sso      sso
                                     |  lve      lve      lve
                                     |  Alpha    Color    Mask
                                     |   |        |        |
                                     v   v        v        |
                              +------+------+        |      |
                              | Opacity     |        |      |
                              | Mask        |        |      |
                              +------------+        |      |
                                                    v      |
                                           +----------+    |
                                           | Emissive  |   |
                                           | Color     |   |
                                           +-----------+   |
                                                           |
                                                   (optional)
                                                   +--------+--------+
                                                   | Drive particles,|
                                                   | roughness, etc. |
                                                   +-----------------+
```

### Pin-by-Pin Wiring

**Custom Node Inputs (left side):**

```
1. Progress (Scalar)
   <- Scalar Parameter node named "Progress"
   <- Default value: 0.0

2. EdgeWidth (Scalar)
   <- Scalar Parameter node named "EdgeWidth"
   <- Default value: 0.15

3. NoiseScale (Scalar)
   <- Scalar Parameter node named "NoiseScale"
   <- Default value: 4.0

4. GlowIntensity (Scalar)
   <- Scalar Parameter node named "GlowIntensity"
   <- Default value: 3.0

5. Thickness (Scalar)
   <- Constant node: 1.0
   (or Scalar Parameter if you want runtime control)

6. UV (Vector2)
   <- Texture Coordinate node (0, 0)

7. WorldPosition (Vector)
   <- World Position node

8. WorldNormal (Vector)
   <- World Normal node

9. ViewDirection (Vector)
   <- Scene Texture Sample node
      Scene Texture: SceneDepth
      (then use the view direction, OR)
   <- Alternately: use a pre-computed View Direction
```

**Custom Node Outputs (right side):**

```
1. DissolveAlpha (Scalar)
   -> Material Opacity Mask
   (This is the main dissolve control. Pixels with alpha < 0.5
    become transparent in Masked blend mode.)

2. DissolveColor (Vector)
   -> Material Emissive Color
   (The glow color. Set Emissive Exposure to 1.0 for full brightness.)

3. DissolveMask (Scalar) [Optional]
   -> Can drive other effects:
   -> Material Roughness (increase roughness at dissolve front)
   -> Material Metallic (change surface properties)
   -> Niagara particle emission probability
```

### Additional Material Settings

**Two-Sided Rendering:**
- Set `Two Sided` to `True` on the material
- Required because dissolving exposes back faces

**Material Culling:**
- Set `Material Culling` to `Off` (default)
- Ensures both sides render during dissolve

---

## 5. Material Instance Setup

For per-instance control (recommended for gameplay):

1. Right-click `M_DissolveGlow` -> **Create Material Instance**
2. Name it `MI_DissolveGlow_Default`
3. In the Material Instance editor, set parameter defaults:
   - `Progress`: 0.0 (start fully visible)
   - `EdgeWidth`: 0.15
   - `NoiseScale`: 4.0
   - `GlowIntensity`: 3.0
4. Assign the Material Instance to your mesh

### Why Material Instances?

Material Instances are cheap to create and allow runtime parameter changes
without recompiling shaders. Each instance that changes a parameter creates
one shader permutation. Since we have 4 animated parameters, plan for a small
shader compile budget at first spawn.

---

## 6. Animating the Dissolve

### Method A: Timeline Component (Simple)

In Blueprint:
```
1. Add Timeline component to your Actor
2. Add Float track: "DissolveTrack"
3. Add keys: 0.0 at 0s, 1.0 at 2s
4. Bind Completed event for cleanup
5. Each tick, call SetScalarParameterValue on the Material Instance
```

In C++:
```cpp
// In your actor header
UPROPERTY()
UMaterialInstanceDynamic* DissolveMaterial;

UPROPERTY()
FTimeline DissolveTimeline;

// In BeginPlay
DissolveMaterial = Mesh->CreateAndSetMaterialInstanceDynamic(0);
FOnFloatChanged TimelineProgress;
TimelineProgress.BindUFunction(this, "SetDissolveProgress");
DissolveTimeline.AddInterpFloat(DissolveCurveFloat, TimelineProgress);
DissolveTimeline.SetLooping(false);
DissolveTimeline.SetPlayRate(1.0f);
DissolveTimeline.PlayFromStart();

// Callback
void SetDissolveProgress(float Value)
{
    if (DissolveMaterial)
        DissolveMaterial->SetScalarParameterValue(TEXT("Progress"), Value);
}
```

### Method B: Material Parameter Collection (Multiple Meshes)

For synchronizing dissolves across many objects:
```
1. Create Material Parameter Collection (MPC)
2. Add Float parameter: "GlobalDissolveProgress"
3. In material: Collection Parameter -> GlobalDissolveProgress -> Custom.Progress
4. Animate the MPC from gameplay code
5. ALL meshes using this material dissolve together
```

---

## 7. Verification Steps

### Step 1: Compile Check

1. Paste `DissolveGlow.hlsl` into the Custom Expression node
2. Click **Compile** in the Material Editor toolbar
3. Expected output: green checkmark, no errors in the output log
4. Common compile errors and fixes:

| Error | Cause | Fix |
|---|---|---|
| `undeclared identifier 'Expression'` | Auto Generate Code was on | Uncheck "Auto Generate Code" |
| `unknown identifier 'UV'` | Input pin name mismatch | Verify pin is named exactly "UV" (Vector2) |
| `cannot convert float to float3` | Output pin type mismatch | DissolveColor must be Vector, not Scalar |
| `function already defined` | Duplicate Custom node | Delete old Custom node, use only one |

### Step 2: Visual Check - Dissolve

Set parameters and verify:

| Progress | Expected |
|---|---|
| 0.0 | Fully visible, no glow, no dissolve |
| 0.25 | ~25% dissolved, glow at edge |
| 0.5 | ~50% dissolved, strong glow |
| 0.75 | ~75% dissolved, glow shrinking |
| 1.0 | Fully transparent, invisible |

Drag the `Progress` parameter in the Material Instance to verify smooth animation.

### Step 3: Visual Check - Glow

| GlowIntensity | Expected |
|---|---|
| 0.0 | Dissolve works, no glow visible |
| 1.0 | Subtle warm glow at edge |
| 3.0 | Bright orange-white glow (recommended) |
| 5.0 | Intense glow, may bloom |
| 10.0 | Very intense, will bloom heavily |

### Step 4: Visual Check - Noise Pattern

| NoiseScale | Expected |
|---|---|
| 1.0 | Large, sweeping dissolve patterns |
| 4.0 | Medium detail (recommended default) |
| 8.0 | Fine, detailed dissolve edge |
| 15.0 | Very fine, almost speckled |

### Step 5: In-Game Test

```
1. Place a mesh with M_DissolveGlow in a level
2. Add a Post Process Volume (unbound) with Bloom enabled:
   - Bloom Intensity: 1.0
   - Bloom Threshold: 0.6
   - Bloom Radius: 1.5
3. Play the level
4. Animate Progress from 0 to 1
5. Verify:
   [ ] Dissolve is smooth (no popping)
   [ ] Glow is visible and blooms
   [ ] Color gradient: white -> orange -> red
   [ ] Mesh is fully invisible at Progress = 1.0
   [ ] No shader compilation stalls
   [ ] Both front and back faces render correctly
```

---

## 8. Troubleshooting

| Symptom | Likely Cause | Fix |
|---|---|---|
| Material won't compile | Expression text has errors | Check for copy-paste issues in HLSL |
| Entire mesh is black | Alpha going to 0 everywhere | Check Progress input is actually 0 at start |
| No glow visible | Bloom not enabled | Add Post Process Volume with Bloom |
| Glow is white only | Emissive Exposure too high | Set Emissive Exposure to 1.0 |
| Jagged dissolve edge | EdgeWidth too low | Increase to 0.15-0.30 |
| Mesh flickers at edge | Blend Mode is Opaque | Switch to Masked or Translucent |
| Performance drop | Too many Material Instances | Batch meshes or use MPC |
| Shader takes long to compile | First time on platform | Normal - compiled shaders cached after |
| Glow visible when Progress=0 | EdgeWidth too wide | Reduce EdgeWidth below 0.15 |
| Dissolve pattern tiles visibly | NoiseScale too low for UV size | Increase NoiseScale or use WorldPosition noise |

---

## 9. Performance Cost Estimate

### Shader Complexity

| Metric | Value | Category |
|---|---|---|
| ALU Instructions | ~150-200 | Medium |
| Texture Lookups | 0 | None (pure compute) |
| Shader Model | SM5.0 | Standard for UE5 |
| Compile Time | 2-5 seconds | One-time per platform |

### Cost Breakdown

```
NOISE FUNCTIONS (3-octave FBM x 2 calls):
  hash_float2:    12 calls  x ~5 ALU =  60 ALU
  noise_float2:    6 calls  x ~15 ALU =  90 ALU
  FBM math:        2 calls  x ~20 ALU =  40 ALU
  Subtotal:                                ~190 ALU

DISSOLVE MATH:
  normalize x 2:               ~20 ALU
  smoothstep x 5:              ~50 ALU
  clamp/lerp/max:              ~30 ALU
  Subtotal:                                ~100 ALU

GLOW COLOR:
  float3 math:                 ~30 ALU
  Subtotal:                                 ~30 ALU

GRAND TOTAL:                       ~320 ALU instructions
```

### Performance Guidelines

| Scenario | Status | Recommendation |
|---|---|---|
| 1 dissolving mesh | Excellent | No changes needed |
| 5 dissolving meshes | Good | Acceptable on all platforms |
| 10-20 dissolving meshes | Moderate | Monitor frame time |
| 20+ dissolving meshes | Caution | Use texture-based noise |
| Mobile targets | Caution | Reduce to 2 FBM octaves |
| VR targets | Moderate | Pre-bake noise to texture |

### Optimization Path

If this shader is too expensive for your use case:

**Option A: Reduce noise octaves (easiest)**
```hlsl
// Change 3-octave FBM to 2 octaves:
float fbm_noise(float2 p, float scale)
{
    scale = max(scale, 0.5);
    float value = 0.0;
    float amplitude = 0.667; // Adjust to keep similar range
    float freq = scale;
    value += noise_float2(p * freq) * amplitude;
    amplitude *= 0.333; freq *= 2.0;
    value += noise_float2(p * freq) * amplitude;
    return value;
}
```
Savings: ~40% noise compute cost

**Option B: Texture-based noise (biggest savings)**
Replace all FBM noise with a single texture lookup:
```hlsl
// Add a texture parameter to the Custom node
float3 noiseSample = NoiseTexture.Sample(NoiseSampler, uv * noiseScale).rgb;
float combinedNoise = noiseSample.r; // Use red channel
```
Savings: ~90% noise compute cost, trades memory for ALU

**Option C: Material Function (reuse)**
Convert to a Material Function for use across multiple materials.
No performance change, but reduces code duplication.

---

## 10. Post-Process Requirements

### Bloom (Required for visible glow effect)

The emissive glow will be invisible without bloom. Configure a Post Process Volume:

| Setting | Value | Notes |
|---|---|---|
| Bloom Intensity | 1.0 | Adjust for desired glow strength |
| Bloom Threshold | 0.6 | Lower = more bloom, higher = only bright areas |
| Bloom Radius | 1.5 | Controls spread of the glow |
| Bloom Whiteout | 1.0 | Allows bright areas to blow out naturally |

### Additional Effects (Optional but Recommended)

| Effect | Setting | Purpose |
|---|---|---|
| Vignette | Intensity 0.3 | Frames the dissolve, adds drama |
| Film Grain | Intensity 0.05 | Subtle texture on the dissolve edge |
| Color Grading | Warm tint | Enhances the fire/heat aesthetic |

---

## 11. Extended Usage Ideas

### Dissolve + Particle Sparks

Use the `DissolveMask` output to drive Niagara particles:
- Emit sparks/embers along the dissolve front
- Use mask value as emission probability
- Spawn particles in world space near the dissolve edge

### Dissolve + Audio Cues

Trigger layered audio based on Progress:
- `0.0-0.2`: Initial crackle/hiss
- `0.2-0.7`: Peak sizzle/burn
- `0.7-1.0`: Fading pop/fizz
- `1.0`: Final pop (if desired)

### Dissolve + Camera Effects

- Micro camera shake when dissolve passes near camera
- Screen-edge distortion as mesh dissolves
- Flash/flare when dissolve completes

### Dissolve Variations

Change the noise blend ratio for different dissolve styles:
```hlsl
// Current: 60/40 UV/World blend (organic, tile-friendly)
float combinedNoise = lerp(uvNoise, worldNoise, 0.4);

// 100% UV noise: uniform across cloned meshes
float combinedNoise = uvNoise;

// 100% World noise: unique per world position, may tile
float combinedNoise = worldNoise;
```

Change the glow color palette:
```hlsl
// Fire (current): white -> orange -> red
float3 coreGlow  = float3(1.0, 0.6, 0.2);
float3 hotGlow   = float3(1.0, 0.95, 0.8);
float3 outerGlow = float3(0.9, 0.2, 0.05);

// Electric: white -> cyan -> blue
float3 coreGlow  = float3(0.3, 0.8, 1.0);
float3 hotGlow   = float3(0.7, 1.0, 1.0);
float3 outerGlow = float3(0.0, 0.3, 1.0);

// Magic: white -> purple -> magenta
float3 coreGlow  = float3(0.8, 0.3, 1.0);
float3 hotGlow   = float3(1.0, 0.7, 1.0);
float3 outerGlow = float3(1.0, 0.0, 0.8);
```

---

## File Index

| File                    | Description                                    |
|-------------------------|------------------------------------------------|
| `DissolveGlow.hlsl`     | HLSL source for UE5 Custom Expression node     |
| `DissolveGlow.glsl`     | GLSL fragment shader (OpenGL 3.3 / WebGL 2.0)  |
| `DissolveGlow.vert`     | GLSL vertex shader (pass-through)              |
| `README.md`             | Cross-engine documentation                     |
| `SETUP.md`              | UE5 integration guide (this file)              |

---

## GLSL Integration (OpenGL / WebGL / three.js)

For non-UE5 engines, use the GLSL pair (`DissolveGlow.vert` + `DissolveGlow.glsl`).
See `README.md` for full cross-engine docs, integration examples (three.js, C++, Godot),
and the complete HLSL↔GLSL translation reference.

### Quick Start: OpenGL C++

```cpp
// 1. Compile shaders
GLuint vert   = compileShader(GL_VERTEX_SHADER,   source_of("DissolveGlow.vert"));
GLuint frag   = compileShader(GL_FRAGMENT_SHADER, source_of("DissolveGlow.glsl"));
GLuint program = glCreateProgram();
glAttachShader(program, vert);
glAttachShader(program, frag);
glLinkProgram(program);

// 2. Bind attribute locations
glBindAttribLocation(program, 0, "aPosition");
glBindAttribLocation(program, 1, "aNormal");
glBindAttribLocation(program, 2, "aUV");
glLinkProgram(program);  // Again after bind

// 3. Each frame, set uniforms
glUseProgram(program);
glUniform1f(glGetUniformLocation(program, "uProgress"), progress);
glUniform1f(glGetUniformLocation(program, "uEdgeWidth"), 0.15f);
glUniform1f(glGetUniformLocation(program, "uNoiseScale"), 4.0f);
glUniform1f(glGetUniformLocation(program, "uGlowIntensity"), 3.0f);
glUniform1f(glGetUniformLocation(program, "uThickness"), 1.0f);
glUniform1f(glGetUniformLocation(program, "uTime"), currentTime);
glUniform3f(glGetUniformLocation(program, "uViewPos"), cam.x, cam.y, cam.z);
glUniformMatrix4fv(glGetUniformLocation(program, "uModel"), 1, GL_FALSE, model.m);
glUniformMatrix4fv(glGetUniformLocation(program, "uView"), 1, GL_FALSE, view.m);
glUniformMatrix4fv(glGetUniformLocation(program, "uProjection"), 1, GL_FALSE, proj.m);

// 4. Draw with blended transparency
glEnable(GL_BLEND);
glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
glDrawElements(...);
```

### Quick Start: three.js

```js
const mat = new THREE.ShaderMaterial({
    vertexShader:   fs.readFileSync('DissolveGlow.vert', 'utf8'),
    fragmentShader: fs.readFileSync('DissolveGlow.glsl', 'utf8'),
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
        uModel:         { value: new THREE.Matrix4() },
        uView:          { value: new THREE.Matrix4() },
        uProjection:    { value: new THREE.Matrix4() },
        uViewPos:       { value: camera.position }
    },
    transparent: true,
    side: THREE.DoubleSide,
    depthWrite: true
});
```

### WebGL 2.0 Compatibility Note

Both GLSL files use `#version 330 core`. For WebGL 2.0, change to:
```glsl
#version 300 es
precision highp float;
```
at the top of each file. The rest of the code is identical.

---

Author: Biscuit (code-puppy)
License: Apache-2.0
Version: 1.0.0
