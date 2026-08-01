// ============================================================================
// Dissolve + Glowing Edge Shader — Fragment Stage
// Target: OpenGL 3.3+ / WebGL 2.0 (GLSL 300 es)
// ============================================================================
//
// Organic dissolve with smooth animated edge and multi-layered glow.
// Uses hash-based noise for the dissolve pattern (no texture lookups).
//
// PHILOSOPHY: "Work per pixel, branch-light."
//   - Prefer mix(), step(), smoothstep(), clamp() over if/else
//   - GPU warps execute in lockstep; branching fragments the wavefront
//
// HLSL EQUIVALENT: All math functions have HLSL names:
//   mix -> lerp, fract -> frac, everything else is identical.
//
// ============================================================================

#version 330 core
// For WebGL 2.0, replace with: #version 300 es
// and add: precision highp float;

// ----------------------------------------------------------------------------
// INPUT VARYINGS (interpolated from vertex shader)
// ----------------------------------------------------------------------------
in vec2  vUV;
in vec3  vWorldPos;
in vec3  vWorldNormal;
in vec3  vViewDir;

// ----------------------------------------------------------------------------
// UNIFORMS (set by host application each frame)
// ----------------------------------------------------------------------------
uniform float uProgress;      // Dissolve progress: 0.0 = solid, 1.0 = gone
uniform float uEdgeWidth;     // Glow band thickness: 0.001 - 0.5
uniform float uNoiseScale;    // Noise tessellation: 0.5 - 20.0
uniform float uGlowIntensity; // Glow brightness: 0.0 - 10.0
uniform float uThickness;     // Rim variation influence: 0.0 - 5.0
uniform float uTime;          // Animation time (seconds)

// Glow color palette (default: warm fire tones)
uniform vec3 uColorCore;  // Core glow:     default (1.0, 0.6, 0.2)
uniform vec3 uColorHot;   // Hot center:    default (1.0, 0.95, 0.8)
uniform vec3 uColorOuter; // Outer edge:    default (0.9, 0.2, 0.05)

// ----------------------------------------------------------------------------
// OUTPUT
// ----------------------------------------------------------------------------
out vec4 fragColor;

// ============================================================================
// NOISE FUNCTIONS (hash-based, zero texture lookups)
// ============================================================================

// --- 1D Hash ---
// Simplex-style hash on a single float.
// HLSL: frac(sin(n) * 43758.5453123);
float hash(float n)
{
    return fract(sin(n) * 43758.5453123);
}

// --- 2D Hash ---
// Projects the 2D coordinate onto a random direction, then hashes.
// HLSL: float h = dot(p, float2(127.1, 311.7)); return frac(sin(h) * 43758.5453123);
float hash2D(vec2 p)
{
    float h = dot(p, vec2(127.1, 311.7));
    return fract(sin(h) * 43758.5453123);
}

// --- 2D Value Noise ---
// Bilinear-interpolated value noise on a 2D coordinate.
// Steps: floor to integer grid, smoothstep the fraction, lerp 4 hash corners.
// HLSL equivalent: use floor(), frac(), lerp() instead of mix().
float noise2D(vec2 p)
{
    vec2 ip = floor(p);
    vec2 u  = fract(p);
    // Smoothstep curve: 3t^2 - 2t^3 (same as GLSL smoothstep(0,1,t))
    u = u * u * (3.0 - 2.0 * u);

    // Hash the four grid corners
    float a = hash2D(ip);
    float b = hash2D(ip + vec2(1.0, 0.0));
    float c = hash2D(ip + vec2(0.0, 1.0));
    float d = hash2D(ip + vec2(1.0, 1.0));

    // Bilinear interpolation
    // HLSL: lerp(lerp(a,b,u.x), lerp(c,d,u.x), u.y)
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// --- 3-Octave Fractional Brownian Motion ---
// Layers three octaves of value noise at increasing frequency
// and decreasing amplitude. Result is roughly in [0, 1].
//
// Performance: ~60 ALU instructions per call.
// Reduce to 2 octaves for mobile: ~40% savings.
float fbm(vec2 p)
{
    float value     = 0.0;
    float amplitude = 0.5;
    float freq      = 1.0;

    value += noise2D(p * freq) * amplitude;
    amplitude *= 0.5;
    freq *= 2.0;

    value += noise2D(p * freq) * amplitude;
    amplitude *= 0.5;
    freq *= 2.0;

    value += noise2D(p * freq) * amplitude;

    return value;
}

// ============================================================================
// MAIN FRAGMENT SHADER
// ============================================================================
void main()
{
    // =========================================================================
    // STEP 0: Safety clamps on all user inputs
    // Prevents degenerate behavior from out-of-range parameters.
    // =========================================================================
    float progress      = clamp(uProgress, 0.0, 1.0);
    float edgeWidth     = clamp(uEdgeWidth, 0.001, 0.5);
    float noiseScale    = max(uNoiseScale, 0.5);
    float glowIntensity = max(uGlowIntensity, 0.0);
    float thickness     = max(uThickness, 0.001);

    // =========================================================================
    // STEP 1: Compute noise-driven dissolve pattern
    // Dual-source: UV noise + WorldPosition noise for organic variation.
    //
    // UV noise gives predictable tiling per mesh.
    // World noise adds depth-aware variation (different dissolve at different
    // depths, even with the same UV).
    //
    // Time offset creates gentle drift so the dissolve edge is not static.
    // =========================================================================
    float timeDrift = uTime * 0.15;

    // UV-based noise (primary source)
    vec2 uvCoord    = vUV * noiseScale;
    float uvNoise   = fbm(uvCoord + timeDrift);

    // World-position noise (secondary source, XZ plane only)
    // Using .xz assumes ground-aligned objects. Swap to .xy for walls,
    // or .yz for side-facing objects.
    vec2 worldCoord = vWorldPos.xz * noiseScale * 0.1;
    float worldNoise = fbm(worldCoord + timeDrift * 0.7);

    // 60/40 blend: favors UV noise for predictable per-mesh tiling
    // HLSL: lerp(uvNoise, worldNoise, 0.4)
    float combinedNoise = mix(uvNoise, worldNoise, 0.4);

    // =========================================================================
    // STEP 2: Thickness-based rim variation
    // Edges dissolve differently from flat surfaces for visual depth.
    //
    // N·V (dot product of normal and view direction) tells us how
    // "grazing" the viewing angle is. At 90 degrees (edge-on),
    // N·V approaches 0 and rimFactor approaches 1.
    //
    // CRITICAL: Both vectors must be normalized and in the SAME
    // coordinate space (world space here). Mixing spaces = garbage output.
    // =========================================================================
    vec3 normN = normalize(vWorldNormal);
    vec3 normV = normalize(vViewDir);
    float nDotV = abs(dot(normN, normV));

    float rimFactor = 1.0 - nDotV;  // 1.0 at grazing, 0.0 head-on

    // Thickness influence pushes dissolve earlier at edges (rim)
    // so the mesh seems to crumble from the outside in.
    float thicknessInfluence = clamp(rimFactor * thickness * 5.0, 0.0, 0.3);
    float adjustedNoise = clamp(combinedNoise - thicknessInfluence, 0.0, 1.0);

    // =========================================================================
    // STEP 3: Dissolve threshold
    // Progress drives the front; noise modulates the pattern.
    //
    // The dissolve "front" is a smooth band controlled by edgeWidth.
    // Pixels behind the front (higher noise values) dissolve first.
    // Pixels ahead of the front remain visible.
    //
    // smoothstep(edge0, edge1, x) maps x from [edge0, edge1] -> [0.0, 1.0].
    // We position the edges around the progress threshold.
    // =========================================================================
    float stepRange = edgeWidth * 2.0;
    float center    = progress - adjustedNoise * stepRange;

    // Alpha: 1.0 = visible, 0.0 = fully dissolved.
    // smoothstep evaluates at t = 1.0, so as center + edgeWidth approaches 1.0,
    // alpha drops toward 0 (the pixel dissolves).
    float alpha = 1.0 - smoothstep(center - edgeWidth, center + edgeWidth, 1.0);
    alpha = clamp(alpha, 0.0, 1.0);

    // =========================================================================
    // STEP 4: Edge detection for glow
    //
    // Glow lives in the transition band where alpha is changing.
    // We compute two bands (outer and inner) and subtract to get a ring.
    //
    // Outer band (wider) - Inner band (narrower) = Ring of glow.
    //
    // No branching: max(outer - inner, 0.0) naturally zeros out
    // where inner >= outer.
    // =========================================================================
    float outerBand = 1.0 - smoothstep(center - edgeWidth * 1.5, center + edgeWidth * 1.5, 1.0);
    float innerBand = 1.0 - smoothstep(center - edgeWidth * 0.5, center + edgeWidth * 0.5, 1.0);
    float edgeMask  = max(outerBand - innerBand, 0.0);

    // Boost glow at rim angles for thickness effect (edges glow brighter)
    edgeMask += rimFactor * edgeMask * 0.5;

    // =========================================================================
    // STEP 5: Multi-layered glow color
    //
    // Heat gradient: hot center -> warm core -> red edge.
    // Three color layers blend based on how deep inside the glow band
    // the pixel is.
    //
    // Palette presets (set these as uniform vec3 values):
    //   Fire:   core=(1.0,0.6,0.2)  hot=(1.0,0.95,0.8)  outer=(0.9,0.2,0.05)
    //   Electric: core=(0.3,0.8,1.0) hot=(0.7,1.0,1.0)   outer=(0.0,0.3,1.0)
    //   Magic:  core=(0.8,0.3,1.0)  hot=(1.0,0.7,1.0)    outer=(1.0,0.0,0.8)
    //   Ice:    core=(0.5,0.9,1.0)  hot=(0.9,1.0,1.0)    outer=(0.1,0.5,0.9)
    //   Poison: core=(0.2,1.0,0.3)  hot=(0.8,1.0,0.7)    outer=(0.0,0.6,0.1)
    // =========================================================================
    vec3 coreGlow  = uColorCore  * edgeMask;
    vec3 outerGlow = uColorOuter * edgeMask;

    // Inner hot spot: the brightest, tightest part of the glow ring
    float innerGlowMask = 1.0 - smoothstep(center, center + edgeWidth * 0.3, 1.0);
    innerGlowMask = max(innerGlowMask, 0.0);
    vec3 hotGlow = uColorHot * innerGlowMask;

    // Combine all glow layers and apply intensity
    vec3 glowColor = (coreGlow + hotGlow + outerGlow) * glowIntensity;

    // =========================================================================
    // STEP 6: Final output
    //
    // The fragment color blends the original material color (if any)
    // with the glow. In a full material, you'd multiply by base color,
    // lighting, etc. Here we output glow + alpha directly.
    //
    // IMPORTANT: Do NOT use "discard" before computing glow.
    // The glow IS the visible edge of the dissolve.
    // =========================================================================

    // If you have a base material color, blend it here:
    // vec3 baseColor = texture(uBaseTexture, vUV).rgb;
    // vec3 finalColor = mix(baseColor, glowColor, step(0.01, edgeMask));

    // Output: glow color with dissolve alpha
    // The glow is additive, so it brightens the edge.
    // Alpha controls visibility (connect to material opacity/blend).
    fragColor = vec4(glowColor, alpha);
}
