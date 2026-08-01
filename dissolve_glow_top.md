#  Dissolve Shader with Glowing Edge — GLSL TOP Version (2D Image Effect)

## What This Does
A beautiful dissolve/burn-away effect on any 2D image in TouchDesigner, with a hot glowing edge tracing the dissolving boundary. Think campfire embers, magical disintegration, or that Matrix "whoa" moment.

---

## TouchDesigner Setup

```
[COMP TOP]
 ├── movieFileIn  (or any image source TOP)
       │
 ├── glslTOP  ← paste the shader below here
       │
 └── viewTOP  (preview the result)
```

### Uniforms to Configure in the GLSL TOP's Parameters:
| Parameter Name  | Type       | Default | Range     | Description                          |
|-----------------|------------|---------|-----------|--------------------------------------|
| `uDissolve`     | FLOAT      | `0.0`   | `0-1`     | Dissolve progress (0=none, 1=gone)   |
| `uJitter`       | FLOAT      | `0.5`   | `0-1`     | Edge noise/chatter intensity          |
| `uGlowIntensity`| FLOAT      | `1.5`   | `0-5`     | How bright the glow blazes            |
| `uGlowWidth`    | FLOAT      | `0.05`  | `0.01-0.2`| Width of the glow band                |
| `uGlowColor`    | COLOR      | `1 0.4 0`| —        | Glow color (default: hot orange)     |
| `uNoiseScale`   | FLOAT      | `5.0`   | `1-20`    | Noise detail/scale                    |
| `uTime`         | FLOAT      | `0.0`   | auto      | Connect to OPABSOLUTE.TIMESECONDS    |

> **Pro Tip:** In the GLSL TOP's `Uniforms` page, set `uTime`'s expression to `abs(TimeSeconds)` so it auto-updates.

---

## The Shader Code

Save this in the GLSL TOP's **Custom Shader** parameter (or as a `.glsl` file and reference it):

See: `dissolve_glow_top.glsl` — the complete, ready-to-paste shader.

---

## Common Errors & How to Avoid Them

### 1. Forgetting to set `uTime` to auto-update
**Symptom:** The dissolve noise is frozen, no animation.
**Fix:** Set the `uTime` uniform's expression to `abs(TimeSeconds)` in the GLSL TOP's Uniforms page. Without this, `uTime` stays at `0.0` and the noise never moves.

### 2. `uResolution` not available
**Symptom:** Shader crashes or produces garbage UVs.
**Fix:** `uResolution` is auto-injected by TD's GLSL TOP — do NOT declare it as a uniform. It contains the TOP's resolution as a `vec2`.

### 3. Declaring `fragCoord` or `fragColor`
**Symptom:** Compile error about duplicate declarations.
**Fix:** These are handled by TD's `mainImage` entry point signature. The template uses `out vec4 fragColor, in vec2 fragCoord` which TD injects.

### 4. Glow is invisible
**Symptom:** Dissolve works but no glowing edge.
**Fix:** Increase `uGlowIntensity` (try `3.0`) and `uGlowWidth` (try `0.1`). The glow can be subtle at default settings depending on your source image brightness.

### 5. Dissolve edge looks blocky
**Symptom:** Low-resolution noise, stair-stepped edges.
**Fix:** Increase `uNoiseScale` (try `10.0`+) for finer detail. Also make sure your GLSL TOP's resolution matches your source TOP — upsample if needed.

### 6. Alpha channel not working
**Symptom:** Dissolved areas show as black instead of transparent.
**Fix:** Ensure downstream TOPs respect alpha. In the Composite OUT or View TOP, check that alpha blending is enabled. Also verify the source TOP has meaningful alpha data if you want blended transparency.

---

## Performance Tips

- **Noise is the bottleneck.** The 4-octave FBM calls 16 noise lookups per pixel. If you're running hot, reduce to 3 octaves (edit the loop in `fbm()`).
- **Lower `uNoiseScale` for better cache coherence.** Very high values cause texture-like random memory access.
- **Bake the noise to a TOP** for complex setups — generate a noise texture once and sample it instead of computing FBM in the shader. This trades memory for CPU/GPU time.
- **Match your GLSL TOP resolution to output needs.** Running a 4K dissolve when you'll downscale to 1080p is wasted work.
