// ============================================================
//  DISSOLVE WITH GLOWING EDGE — GLSL MAT (3D Geometry Effect)
//  TouchDesigner GLSL MAT Custom Shader
// ============================================================
//
//  A burn-away dissolve effect for 3D geometry.
//  Vertex shader displaces vertices at the dissolve front.
//  Pixel shader renders the glowing edge.
//
//  Paste this into the GLSL MAT's "Custom Vertex Shader" and
//  "Custom Pixel Shader" parameters respectively, or use the
//  combined format below.
//
//  REQUIRED UNIFORMS (configure in the GLSL MAT's Uniforms page):
//    uDissolve       float  [0-1]     Dissolve progress
//    uDissolveAxis   float  [0-1]     Dissolve front direction
//    uJitter         float  [0-1]     Edge noise intensity
//    uDisplacement   float  [0-0.2]   Vertex displacement amount
//    uGlowIntensity  float  [0-5]     Glow brightness
//    uGlowWidth      float  [0.01-0.2] Glow band width
//    uGlowColor      vec3           Glow color (RGB)
//    uNoiseScale     float  [1-20]   Noise detail scale
//    uTime           float            Animation time (seconds)
//
// ============================================================
//  IMPORTANT TOUCHDESIGNER RULES:
//  - P, N, uv[0], Cd, T are AUTO-INJECTED. Never declare them.
//  - Always call TDDeform(P) before TDWorldToProj().
//  - Varying names must match EXACTLY between vertex and pixel.
// ============================================================

#ifndef CUSTOM_UNIFORMS
#define CUSTOM_UNIFORMS
uniform float uDissolve;
uniform float uDissolveAxis;
uniform float uJitter;
uniform float uDisplacement;
uniform float uGlowIntensity;
uniform float uGlowWidth;
uniform vec3  uGlowColor;
uniform float uNoiseScale;
uniform float uTime;
#endif

// ============================================================
//  SHARED NOISE FUNCTIONS
//  Inlined in both vertex and pixel shaders.
//  TD's MAT compiler handles this gracefully.
// ============================================================

float hash(vec3 p3) {
    return fract(sin(dot(p3, vec3(127.1, 311.7, 74.7))) * 43758.5453123);
}

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise3D(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    vec3 u = f * f * (3.0 - 2.0 * f);

    return mix(
        mix(mix(hash(i + vec3(0,0,0)), hash(i + vec3(1,0,0)), u.x),
            mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), u.x), u.y),
        mix(mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), u.x),
            mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), u.x), u.y),
        u.z
    );
}

float noise2D(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);

    return mix(
        mix(hash(i),                    hash(i + vec2(1.0, 0.0)), u.x),
        mix(hash(i + vec2(0.0, 1.0)),  hash(i + vec2(1.0, 1.0)), u.x),
        u.y
    );
}

float fbm3D(vec3 p) {
    float value = 0.0;
    float amplitude = 0.5;
    float frequency = 1.0;

    for (int i = 0; i < 4; i++) {
        value += amplitude * noise3D(p * frequency);
        amplitude *= 0.5;
        frequency *= 2.0;
    }
    return value;
}

float fbm2D(vec2 p) {
    float value = 0.0;
    float amplitude = 0.5;
    float frequency = 1.0;

    for (int i = 0; i < 4; i++) {
        value += amplitude * noise2D(p * frequency);
        amplitude *= 0.5;
        frequency *= 2.0;
    }
    return value;
}

// ============================================================
//  VARYING DECLARATIONS
//  Shared between vertex shader output and pixel shader input.
//  Names MUST match exactly.
// ============================================================

varying vec3  vWorldPosition;
varying vec3  vWorldNormal;
varying float vDissolveValue;
varying float vEdgeDistance;
varying vec2  vUv;
varying vec3  vGlowColor;

// ============================================================
//  VERTEX SHADER
//  TD Entry Point — processes each vertex
// ============================================================

void vertexShader() {

    // ----------------------------------------------------------
    // P is auto-injected by TD — do NOT declare it
    // ----------------------------------------------------------

    // Apply TD's built-in deformation (bones, deform TOPs, etc.)
    // CRITICAL: This must happen BEFORE any world-space calculations
    vec3 P = TDDeform(P);

    // ----------------------------------------------------------
    // COMPUTE DISSOLVE NOISE (vertex-level)
    // ----------------------------------------------------------

    // World-space position for consistent noise across transforms
    vec4 worldPos = TDInstanceToModel() * TDInstanceToObject() * vec4(P, 1.0);
    vec3 worldP = worldPos.xyz;

    // Dissolve front: noise evaluated against dissolve axis
    // This makes the dissolve sweep in a direction rather than randomly
    float axisValue = worldP.y * (1.0 - uDissolveAxis * 2.0);
    float axisInfluence = noise3D(worldP * uNoiseScale * 0.5 + vec3(0.0, axisValue * 2.0, 0.0));

    // Base dissolve noise in world space (consistent, no UV needed)
    float dissolveNoise = fbm3D(worldP * uNoiseScale + uTime * 0.15);

    // Blend axis-driven and noise-driven dissolve
    dissolveNoise = mix(axisInfluence, dissolveNoise, 0.4);

    // Jitter for edge crackle
    float highFreq = noise3D(worldP * uNoiseScale * 6.0 + uTime * 2.0);
    dissolveNoise = mix(dissolveNoise, highFreq, uJitter * 0.2);

    // ----------------------------------------------------------
    // VERTEX DISPLACEMENT AT DISSOLVE FRONT
    // ----------------------------------------------------------

    // How close is this vertex to the dissolve front?
    float edgeDist = abs(dissolveNoise - uDissolve);
    float atEdge = smoothstep(uGlowWidth * 1.5, 0.0, edgeDist);

    // Displacement: vertices near the edge bulge outward
    // This creates the "crumbling" effect
    // N is auto-injected by TD — safe to read, NEVER declare it
    vec3 displacementDir = normalize(N) * atEdge * uDisplacement;

    // Add some noise to the displacement direction for irregularity
    vec3 noiseDir = normalize(vec3(
        noise3D(worldP * 3.0 + uTime) - 0.5,
        noise3D(worldP * 3.0 + uTime + 100.0) - 0.5,
        noise3D(worldP * 3.0 + uTime + 200.0) - 0.5
    ));
    displacementDir += noiseDir * atEdge * uDisplacement * 0.5;

    P += displacementDir;

    // ----------------------------------------------------------
    // DISSOLVE CULLING (clip dissolved vertices)
    // ----------------------------------------------------------

    // Calculate dissolve alpha for this vertex
    float edgeSoftness = uGlowWidth * 0.5;
    float alpha = smoothstep(uDissolve - edgeSoftness, uDissolve + edgeSoftness, dissolveNoise);

    // Store varyings for the pixel shader
    vDissolveValue = alpha;
    vEdgeDistance = edgeDist;
    vUv = uv[0];  // uv[0] is auto-injected — safe to read
    vWorldNormal = TDInstanceToModelMat3() * N;

    // Compute world position for pixel shader
    vWorldPosition = (TDModelToWorld() * vec4(P, 1.0)).xyz;

    // ----------------------------------------------------------
    // TRANSFORM TO CLIP SPACE
    // ----------------------------------------------------------

    // CRITICAL: TDDeform already called above, now project
    gl_Position = TDWorldToProj(TDObjectToWorld() * vec4(P, 1.0));

    // ----------------------------------------------------------
    // GLOW COLOR VARYING (pre-compute some flicker)
    // ----------------------------------------------------------

    float flicker = noise2D(vUv * 15.0 + uTime * 2.0);
    vGlowColor = uGlowColor * (0.7 + 0.3 * flicker);
}

// ============================================================
//  PIXEL SHADER
//  TD Entry Point — processes each fragment
// ============================================================

void pixelShader() {

    // ----------------------------------------------------------
    // 1. BASE MATERIAL COLOR
    // ----------------------------------------------------------

    // Cd is auto-injected — the vertex color / material color
    vec3 baseColor = Cd;

    // Option: blend with texture if one is connected
    // vec4 texColor = tdPort(0, vUv, 0.0, GLSL_BASE_FILTER);
    // baseColor *= texColor.rgb;

    // ----------------------------------------------------------
    // 2. RECOMPUTE PIXEL-LEVEL DISSOLVE
    // ----------------------------------------------------------

    // Interpolated dissolve value from vertex shader
    float alpha = vDissolveValue;

    // Refine: compute noise at pixel level for sharper edges
    float pixelNoise = fbm3D(vWorldPosition * uNoiseScale + uTime * 0.15);

    // Blend vertex and pixel noise (vertex for perf, pixel for sharpness)
    float refinedNoise = mix(alpha, pixelNoise, 0.3);

    // ----------------------------------------------------------
    // 3. GLOWING EDGE
    // ----------------------------------------------------------

    float threshold = uDissolve;
    float edgeDist = abs(refinedNoise - threshold);

    // Glow falloff — brightest right at the edge
    float glow = smoothstep(uGlowWidth, 0.0, edgeDist);

    // Secondary hot core — narrower, brighter, whitish
    float coreGlow = smoothstep(uGlowWidth * 0.25, 0.0, edgeDist);

    // Build glow
    vec3 glowColor = vGlowColor * glow * uGlowIntensity;
    glowColor += vec3(1.0, 0.95, 0.85) * coreGlow * uGlowIntensity * 0.6;

    // ----------------------------------------------------------
    // 4. FAKE DEPTH OF FIELD ON GLOW
    // ----------------------------------------------------------

    // Pixels closer to camera glow brighter (simple approximation)
    float camDist = length(TDWorldToView() * vec4(vWorldPosition, 1.0));
    float proximityBoost = clamp(1.0 - camDist * 0.05, 0.5, 1.5);
    glowColor *= proximityBoost;

    // ----------------------------------------------------------
    // 5. DISSOLVE ALPHA
    // ----------------------------------------------------------

    float edgeSoftness = uGlowWidth * 0.5;
    float dissolveAlpha = smoothstep(threshold - edgeSoftness, threshold + edgeSoftness, refinedNoise);

    // ----------------------------------------------------------
    // 6. COMPOSITE
    // ----------------------------------------------------------

    // Intact pixels show material color + glow overlay
    // Dissolved pixels are transparent
    vec3 finalColor = baseColor * (1.0 - dissolveAlpha);
    finalColor += glowColor * (1.0 - dissolveAlpha * 0.5);

    // Preserve some glow even in partially dissolved areas
    finalColor += glowColor * dissolveAlpha * 0.3;

    // Set output color and alpha
    // Dissolved areas become fully transparent
    gl_FragColor = vec4(finalColor, 1.0 - dissolveAlpha);
}
