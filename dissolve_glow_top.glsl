// ============================================================
//  DISSOLVE WITH GLOWING EDGE — GLSL TOP (2D Image Effect)
//  TouchDesigner GLSL TOP Custom Shader
// ============================================================
//
//  A burn-away dissolve effect with hot glowing edge tracing.
//  Drop this into a GLSL TOP's "Custom Shader" parameter.
//
//  REQUIRED UNIFORMS (configure in the GLSL TOP's Uniforms page):
//    uDissolve       float  [0-1]     Dissolve progress
//    uJitter         float  [0-1]     Edge noise intensity
//    uGlowIntensity  float  [0-5]     Glow brightness
//    uGlowWidth      float  [0.01-0.2] Glow band width
//    uGlowColor      vec3           Glow color (RGB)
//    uNoiseScale     float  [1-20]   Noise detail scale
//    uTime           float            Animation time (seconds)
//
// ============================================================

#ifndef CUSTOM_UNIFORMS
#define CUSTOM_UNIFORMS
uniform float uDissolve;
uniform float uJitter;
uniform float uGlowIntensity;
uniform float uGlowWidth;
uniform vec3  uGlowColor;
uniform float uNoiseScale;
uniform float uTime;
#endif

// ============================================================
//  HASH & NOISE FUNCTIONS
//  Simple, fast, lightweight — no external dependencies.
// ============================================================

// 2D hash to pseudo-random float in [0,1]
float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

// Smooth value noise (3 taps for speed + quality balance)
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);

    // Smoothstep interpolation (smooth, S-curve)
    vec2 u = f * f * (3.0 - 2.0 * f);

    // Bilinear interpolation of 4 corner hashes
    return mix(
        mix(hash(i),                    hash(i + vec2(1.0, 0.0)), u.x),
        mix(hash(i + vec2(0.0, 1.0)),  hash(i + vec2(1.0, 1.0)), u.x),
        u.y
    );
}

// Fractal Brownian Motion — layers noise at multiple octaves
float fbm(vec2 p) {
    float value = 0.0;
    float amplitude = 0.5;
    float frequency = 1.0;

    // 4 octaves of noise — good detail without killing perf
    for (int i = 0; i < 4; i++) {
        value += amplitude * noise(p * frequency);
        amplitude *= 0.5;
        frequency *= 2.0;
    }
    return value;
}

// ============================================================
//  MAIN FRAGMENT SHADER
// ============================================================

void mainImage(out vec4 fragColor, in vec2 fragCoord) {

    // Normalized UV coordinates [0,1]
    vec2 uv = fragCoord / uResolution.xy;

    // ----------------------------------------------------------
    // 1. SAMPLE SOURCE IMAGE
    // ----------------------------------------------------------
    vec4 sourceColor = tdPort(0, uv, 0.0, GLSL_BASE_FILTER);

    // ----------------------------------------------------------
    // 2. COMPUTE DISSOLVE NOISE
    // ----------------------------------------------------------

    // Animated noise position (slow drift for organic movement)
    vec2 noiseUV = uv * uNoiseScale;
    noiseUV.x += uTime * 0.1;
    noiseUV.y -= uTime * 0.05;

    // Base dissolve noise
    float dissolveNoise = fbm(noiseUV);

    // Jitter: add high-frequency detail to the edge for crackle effect
    float highFreq = noise(uv * uNoiseScale * 8.0 + uTime * 0.5);
    dissolveNoise = mix(dissolveNoise, highFreq, uJitter * 0.3);

    // ----------------------------------------------------------
    // 3. DISSOLVE DECISION
    // ----------------------------------------------------------

    // Threshold: where does the dissolve front sit?
    float threshold = uDissolve;

    // Soft edge transition — controls how fuzzy the edge is
    float edgeSoftness = uGlowWidth * 0.5;

    // Smoothstep creates the dissolve front
    float alpha = smoothstep(threshold - edgeSoftness, threshold + edgeSoftness, dissolveNoise);

    // ----------------------------------------------------------
    // 4. GLOWING EDGE DETECTION
    // ----------------------------------------------------------

    // The glow band is the narrow region right around the dissolve front
    // We measure distance from the noise value to the threshold
    float edgeDist = abs(dissolveNoise - threshold);

    // Glow falls off with distance from the edge
    float glow = smoothstep(uGlowWidth, 0.0, edgeDist);

    // Add a subtle flicker to the glow for that ember feel
    float flicker = noise(uv * 30.0 + uTime * 3.0);
    glow *= (0.8 + 0.2 * flicker);

    // ----------------------------------------------------------
    // 5. COMPOSITE THE RESULT
    // ----------------------------------------------------------

    // Where alpha is high, the pixel has dissolved (burned away)
    // Where alpha is low, the original image remains

    // Build glow color with intensity
    vec3 glowColor = uGlowColor * glow * uGlowIntensity;

    // Add a secondary hot core (brighter, narrower band)
    float coreGlow = smoothstep(uGlowWidth * 0.3, 0.0, edgeDist);
    glowColor += vec3(1.0, 0.95, 0.8) * coreGlow * uGlowIntensity * 0.5;

    // Composite: original image where intact, glow at edge, dark beyond
    vec3 finalColor = mix(
        vec3(0.0),                       // Background (dissolved area = black)
        sourceColor.rgb + glowColor,     // Source + glow overlay
        1.0 - alpha                       // Alpha inverted: 1=intact, 0=dissolved
    );

    // Preserve source alpha, but let dissolved areas become transparent
    float finalAlpha = sourceColor.a * (1.0 - alpha);

    fragColor = vec4(finalColor, finalAlpha);
}
