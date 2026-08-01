// ============================================================================
// UE5 Dissolve + Glowing Edge Effect
// Author: Biscuit  (code-puppy)
// Target: Unreal Engine 5.7
// ============================================================================
//
// DESCRIPTION:
//   Organic dissolve with smooth animated edge and multi-layered glow.
//   Uses hash-based noise for the dissolve pattern (no texture lookups).
//
// PASTE ENTIRE FILE INTO A CUSTOM EXPRESSION NODE.
//
// CUSTOM EXPRESSION CONFIG:
//   - Material Type: Surface Material
//   - Include Expression Header: YES -> Material.h
//   - Includes: #include "Runtime/Core/Public/Math/UnrealMathUtility.h"
//
// INPUT PINS:
//   Expression[0]  float  Progress       (0.0 = solid, 1.0 = fully dissolved)
//   Expression[1]  float  EdgeWidth      (glow band thickness, default 0.15)
//   Expression[2]  float  NoiseScale     (noise tesselation, default 4.0)
//   Expression[3]  float  GlowIntensity  (brightness multiplier, default 3.0)
//   Expression[4]  float  Thickness      (rim variation influence, default 1.0)
//
// OUTPUT PINS (define 3 outputs in the Custom node):
//   Output[0]  float   DissolveAlpha   -> connect to Opacity / Opacity Mask
//   Output[1]  float3  DissolveColor   -> connect to Emissive Color
//   Output[2]  float   DissolveMask    -> raw noise mask for chaining effects
//
// SAFETY GUARDS:
//   - All divisions protected (none in this shader, but habit matters)
//   - smoothstep ranges validated to avoid inversions
//   - All clamped inputs prevent NaN/Inf propagation
//   - EdgeWidth lower-bounded at 0.001 to prevent degenerate transitions
//
// ============================================================================

// --- Input Pins ---
// In the Custom node, add these as inputs:
//   Progress, EdgeWidth, NoiseScale, GlowIntensity, Thickness  (Scalar)
//   UV0  (Vector2), WorldPosition, WorldNormal, ViewDir  (Vector)
//
// The Custom node auto-generates: Expression[0]...Expression[4] for scalars.
// For vector inputs, we reference them by name in the generated struct.
// To keep things simple and reliable, we use a single-struct approach.

// --------------------------------------------------------------------------
// NOISE FUNCTIONS (hash-based, zero texture lookups)
// --------------------------------------------------------------------------

// 1D hash
float hash_float(float n)
{
    return frac(sin(n) * 43758.5453123);
}

// 2D hash
float hash_float2(float2 p)
{
    float h = dot(p, float2(127.1, 311.7));
    return frac(sin(h) * 43758.5453123);
}

// Bilinear-interpolated value noise on a 2D coordinate
float noise_float2(float2 p)
{
    float2 ip = floor(p);
    float2 u  = frac(p);
    u = u * u * (3.0 - 2.0 * u); // smoothstep interpolation curve

    float a = hash_float2(ip);
    float b = hash_float2(ip + float2(1.0, 0.0));
    float c = hash_float2(ip + float2(0.0, 1.0));
    float d = hash_float2(ip + float2(1.0, 1.0));

    return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
}

// 3-octave Fractional Brownian Motion
float fbm_noise(float2 p, float scale)
{
    // Safety: prevent degenerate tiling at extreme scales
    scale = max(scale, 0.5);

    float value     = 0.0;
    float amplitude = 0.5;
    float freq      = scale;

    value += noise_float2(p * freq) * amplitude;
    amplitude *= 0.5;  freq *= 2.0;

    value += noise_float2(p * freq) * amplitude;
    amplitude *= 0.5;  freq *= 2.0;

    value += noise_float2(p * freq) * amplitude;

    // Result roughly in [0, 1]
    return value;
}

// --------------------------------------------------------------------------
// MAIN DISSOLVE LOGIC (free-floating, not a function)
// UE5 Custom Expression nodes paste code directly into the PS body.
// --------------------------------------------------------------------------

// Read scalar inputs from Expression array
float  progress    = Expression[0];
float  edgeWidth   = Expression[1];
float  noiseScale  = Expression[2];
float  glowIntensity = Expression[3];
float  thickness    = Expression[4];

// Read vector inputs
// NOTE: In the Custom node, add these as Vector/Vector2 inputs.
// UE generates them as local variables matching the pin name.
// If pin names conflict, prefix with underscore in the node config.
float2  uv          = UV;
float3  worldPos    = WorldPosition;
float3  worldNormal = WorldNormal;
float3  viewDir     = ViewDirection;

// ------------------------------------------------------------------
// SAFETY CLAMPS ON ALL USER INPUTS
// ------------------------------------------------------------------
progress      = clamp(progress, 0.0, 1.0);
edgeWidth     = clamp(edgeWidth, 0.001, 0.5);
noiseScale    = max(noiseScale, 0.5);
glowIntensity = max(glowIntensity, 0.0);
thickness     = max(thickness, 0.001);

// ------------------------------------------------------------------
// STEP 1: Compute noise-driven dissolve pattern
// Dual-source: UV noise + WorldPosition noise for organic variation
// ------------------------------------------------------------------
float2 uvNoiseCoord     = uv * noiseScale;
float2 worldNoiseCoord  = worldPos.xz * noiseScale * 0.1;

float uvNoise    = fbm_noise(uvNoiseCoord, 1.0);
float worldNoise = fbm_noise(worldNoiseCoord, 1.0);

// 60/40 blend favors UV noise for predictable tiling
float combinedNoise = lerp(uvNoise, worldNoise, 0.4);

// ------------------------------------------------------------------
// STEP 2: Thickness-based rim variation
// Edges dissolve differently from flat surfaces for visual depth
// ------------------------------------------------------------------
float3 normN = normalize(worldNormal);
float3 normV = normalize(viewDir);
float  nDotV = abs(dot(normN, normV));

float rimFactor = 1.0 - nDotV; // 1.0 at grazing angles, 0.0 head-on

// Thickness influence pushes dissolve earlier at edges
float thicknessInfluence = clamp(rimFactor * thickness * 5.0, 0.0, 0.3);
float adjustedNoise = clamp(combinedNoise - thicknessInfluence, 0.0, 1.0);

// ------------------------------------------------------------------
// STEP 3: Dissolve threshold
// Progress drives the front; noise modulates the pattern
// ------------------------------------------------------------------
float stepRange = edgeWidth * 2.0;
float center    = progress - adjustedNoise * stepRange;

// Alpha: 1.0 = visible, 0.0 = dissolved
// The smoothstep evaluates at t=1.0, so pixels "pass through" the
// dissolve front as center approaches 1.0 (which happens when
// progress + noise variation push it there).
float alpha = 1.0 - smoothstep(center - edgeWidth, center + edgeWidth, 1.0);
alpha = clamp(alpha, 0.0, 1.0);

// ------------------------------------------------------------------
// STEP 4: Edge detection for glow
// Glow lives in the transition band where alpha is changing
// ------------------------------------------------------------------
// Outer band (wider) minus inner band (narrower) = ring of glow
float outerBand = 1.0 - smoothstep(center - edgeWidth * 1.5, center + edgeWidth * 1.5, 1.0);
float innerBand = 1.0 - smoothstep(center - edgeWidth * 0.5, center + edgeWidth * 0.5, 1.0);
float edgeMask  = max(outerBand - innerBand, 0.0);

// Boost glow at rim angles for thickness effect
edgeMask += rimFactor * edgeMask * 0.5;

// ------------------------------------------------------------------
// STEP 5: Multi-layered glow color
// Heat gradient: white core -> orange mid -> red edge
// ------------------------------------------------------------------
float3 coreGlow  = float3(1.0, 0.6, 0.2);
float3 hotGlow   = float3(1.0, 0.95, 0.8);
float3 outerGlow = float3(0.9, 0.2, 0.05);

// Inner hot spot (bright white center of the glow band)
float innerGlowMask = 1.0 - smoothstep(center, center + edgeWidth * 0.3, 1.0);
innerGlowMask = max(innerGlowMask, 0.0);

// Combine layers
float3 glowColor = coreGlow  * edgeMask
                 + hotGlow   * innerGlowMask
                 + outerGlow * edgeMask;

// Apply user intensity
glowColor *= glowIntensity;

// ------------------------------------------------------------------
// OUTPUT PINS
// Assign to the Custom node's output variables.
// In the node config, define outputs as:
//   DissolveAlpha  (Scalar)
//   DissolveColor  (Vector)
//   DissolveMask   (Scalar)
// ------------------------------------------------------------------
DissolveAlpha  = alpha;
DissolveColor  = glowColor;
DissolveMask   = adjustedNoise;
