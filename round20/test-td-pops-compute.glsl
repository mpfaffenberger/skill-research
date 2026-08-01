# ============================================================================
# TouchDesigner GLSL POP — Particle Dissolve with Glow
# ============================================================================
# POP Operator : GLSL POP
# Attribute Class: Point
# Output Attributes: P Cd v Life
# ============================================================================
#
# SETUP INSTRUCTIONS
# ----------------------------------------------------------------------------
# 1. Create a GLSL POP operator in TouchDesigner
# 2. Set "Attribute Class" to: Point
# 3. Set "Output Attributes" to: P Cd v Life
# 4. Enable "Initialize Output Attributes" in the operator parameters
# 5. Connect a source POP (e.g., Birth POP + Source POP, or Point TOP via
#    POP Point TOP) to input 0
# 6. On the GLSL POP's "Vectors" parameter page, add these uniforms:
#      - Name: dissStrength, Type: FLOAT 1D, Value: 1.0
#      - Name: dissolveSpeed, Type: FLOAT 1D, Value: 1.0
#      - Name: noiseScale, Type: FLOAT 1D, Value: 3.0
#      - Name: noiseSpeed, Type: FLOAT 1D, Value: 2.0
#      - Name: noiseAmp, Type: FLOAT 1D, Value: 0.5
#      - Name: dissolveEdgeWidth, Type: FLOAT 1D, Value: 0.3
# 7. On the "Times" parameter page, you can use frame/time built-in uniforms
#
# Source particles should carry these attributes:
#   P (position) — required, every point has this
#   v (velocity) — required for motion
#   Cd (color) — required, the base particle color
#   Life (float) — particle lifetime (0.0 = newborn, 1.0 = end of life)
#     If not present, the shader will synthesize it from Pd (birth age)
#
# HOW IT WORKS
# ----------------------------------------------------------------------------
# Each particle has a lifetime value (0..1). When its lifetime exceeds a
# "dissolve start" threshold, a noise-based displacement kicks in, pushing
# the particle outward from its original path. The displacement grows as
# the particle approaches end-of-life.
#
# Color shifts from the base Cd to bright orange/yellow in a narrow band
# near the "dissolve edge" (the transition zone from solid to fully
# dissolved). Past the edge, alpha fades smoothly to 0.
#
# This creates a burning-away / disintegrating effect where particles glow
# hot at their edges before vanishing.
# ============================================================================

// ---- Uniforms (configured on TD parameter pages) ---------------------------
uniform float dissStrength;        // Overall dissolve intensity (0..5)
uniform float dissolveSpeed;       // How fast the dissolve progresses (0.1..5)
uniform float noiseScale;          // Spatial frequency of noise displacement
uniform float noiseSpeed;          // Temporal speed of noise animation
uniform float noiseAmp;            // Amplitude of noise displacement
uniform float dissolveEdgeWidth;   // Width of the glow transition zone (0.1..1.0)

void main()
{
    // ------------------------------------------------------------------
    // 1. Bounds check — CRITICAL for compute shaders
    // ------------------------------------------------------------------
    const uint id = TDIndex();
    if (id >= TDNumElements())
        return;

    // ------------------------------------------------------------------
    // 2. Read input attributes
    // ------------------------------------------------------------------
    vec3 pos  = TDIn_P();       // Current position
    vec3 vel  = TDIn_v();       // Current velocity
    vec4 col  = TDIn_Cd();      // Current color (RGBA)

    // ------------------------------------------------------------------
    // 3. Determine particle life progress
    // ------------------------------------------------------------------
    // Try to read a Life attribute; fall back to synthesizing from Pd (age)
    float life;
    float pd = TDIn_Pd(0, id, 0);  // Pd = particle age in seconds

    // Attempt to read Life from input — if it fails or doesn't exist,
    // we synthesize a 0..1 life value based on Pd and an assumed lifespan.
    // In production, you'd drive Life from a Birth POP with known lifetime.
    float assumedLifespan = 5.0;  // seconds — tune to match your source
    life = clamp(pd / assumedLifespan, 0.0, 1.0);

    // ------------------------------------------------------------------
    // 4. Compute dissolve progress (0..1) for this particle
    // ------------------------------------------------------------------
    // Dissolve starts after the particle has lived for most of its life.
    // dissolveSpeed controls how quickly it transitions from solid->gone.
    float dissolveStart = 0.7;   // Dissolve begins at 70% of lifetime
    float dissolveRaw   = smoothstep(dissolveStart, dissolveStart + dissolveEdgeWidth, life * dissolveSpeed);
    float dissolve      = dissolveRaw * dissStrength;

    // ------------------------------------------------------------------
    // 5. Noise-based outward displacement
    // ------------------------------------------------------------------
    // We use simplex noise to get a pseudo-random direction per particle,
    // then scale displacement by dissolve progress.
    float time = TDFrameT();  // Elapsed time in seconds

    // Create a per-particle noise coordinate (position-based + time)
    vec3 noiseCoord = pos * noiseScale + vec3(time * noiseSpeed);

    // Sample noise for displacement direction
    float nx = TDSimplexNoise(vec3(noiseCoord.x, noiseCoord.y + 100.0, noiseCoord.z));
    float ny = TDSimplexNoise(vec3(noiseCoord.x + 100.0, noiseCoord.y, noiseCoord.z));
    float nz = TDSimplexNoise(vec3(noiseCoord.x, noiseCoord.y, noiseCoord.z + 100.0));

    vec3 noiseDir = normalize(vec3(nx, ny, nz)) * noiseAmp;

    // Apply outward displacement scaled by dissolve amount
    vec3 displacement = noiseDir * dissolve * dissStrength;

    // Also add a slight outward radial push from original position
    // (particles "explode" outward as they dissolve)
    float radialPush = dissolve * dissStrength * 0.3;
    vec3 radialDir   = length(pos) > 0.001 ? normalize(pos) : vec3(0.0, 1.0, 0.0);
    displacement += radialDir * radialPush;

    // ------------------------------------------------------------------
    // 6. Update position and velocity
    // ------------------------------------------------------------------
    pos += displacement;
    vel += noiseDir * 0.1 * dissStrength;  // Accelerate outward

    // ------------------------------------------------------------------
    // 7. Color: shift to bright orange/yellow near the dissolve edge
    // ------------------------------------------------------------------
    // The "glow zone" is the narrow transition band. We compute a localized
    // glow intensity that peaks at the center of the transition.
    float edgeCenter = dissolveStart + dissolveEdgeWidth * 0.5;
    float glowWidth  = dissolveEdgeWidth * 1.5;
    float glowIntensity = 1.0 - smoothstep(edgeCenter - glowWidth * 0.5, edgeCenter, life)
                              * (1.0 - smoothstep(edgeCenter, edgeCenter + glowWidth * 0.5, life));

    // More precise: glow peaks right at the dissolve transition midpoint
    float glowPeak = exp(-pow((life - edgeCenter) / (dissolveEdgeWidth * 0.2), 2.0));

    // Define the glow colors
    vec3 glowHot  = vec3(1.0, 0.95, 0.7);  // Bright yellow-white core
    vec3 glowMid  = vec3(1.0, 0.55, 0.1);  // Bright orange
    vec3 glowEdge = vec3(0.8, 0.15, 0.0);  // Deep red-orange edge

    // Blend glow colors based on how deep in the transition we are
    float glowBlend = smoothstep(dissolveStart, edgeCenter, life);
    vec3 glowColor = mix(glowMid, glowHot, glowBlend);
    glowColor = mix(glowColor, glowEdge, 1.0 - glowBlend * 2.0);

    // Mix base color toward glow based on dissolve progress
    vec3 finalColor = mix(col.rgb, glowColor, glowPeak * dissStrength);

    // Boost brightness in glow zone
    finalColor *= 1.0 + glowPeak * 2.0;

    // ------------------------------------------------------------------
    // 8. Alpha: fade to transparent as particle dissolves away
    // ------------------------------------------------------------------
    // Alpha stays at 1.0 until the dissolve starts, then fades smoothly
    float alphaFadeStart = dissolveStart + dissolveEdgeWidth;
    float alpha = mix(1.0, 0.0, smoothstep(alphaFadeStart, alphaFadeStart + dissolveEdgeWidth * 0.5, life));

    // Preserve original alpha, apply dissolve fade
    alpha *= col.a;

    // ------------------------------------------------------------------
    // 9. Write output attributes
    // ------------------------------------------------------------------
    P[id]  = pos;
    v[id]  = vel;
    Cd[id] = vec4(finalColor, alpha);
    Life[id] = life;
}
