// ============================================================================
// Dissolve Shader with Glowing Edge Effect
// Unreal Engine 5 — SM5 (DX11-compatible)
// ============================================================================
//
// TECHNIQUE OVERVIEW:
//   This shader implements a dissolving/burning-out material effect with a
//   luminous glow along the dissolve boundary. The technique:
//
//   1. PROCEDURAL NOISE MASK — A multi-octave value noise function generates
//      a 3D noise pattern (driven by object-space position + time). This avoids
//      needing an external noise texture, keeping the shader self-contained.
//
//   2. DISSOLVE THRESHOLD — The noise value is compared against a [0,1]
//      threshold. Pixels below the threshold are considered "dissolved away"
//      and discarded (clipped). The boundary is smoothed with smoothstep for
//      anti-aliased edges.
//
//   3. GLOWING EDGE — The glow intensity peaks at the dissolve boundary. It's
//      computed from the smoothstep ramp: when noise is near the threshold,
//      the edge factor is high. This is multiplied by a glow color and added
//      to the base material color.
//
//   4. FRESNEL RIM BONUS — A fresnel term enhances the glow at grazing angles,
//      making the effect look more physically plausible (like plasma/energy).
//
// WIRING FOR UE MATERIAL:
//   If using this inside a Material Custom Node (Path A), expose:
//     Input: UV (float2), ObjectPosition (float3), WorldNormal (float3),
//            ViewDirection (float3), Time (float)
//     Parameters: DissolveAmount, EdgeWidth, GlowColor, GlowIntensity,
//                 NoiseScale, NoiseOctaves
//     Output: BaseColor (float3), EmissiveColor (float3), Opacity (float)
//
// PRECISION NOTES:
//   - `float` for positions, UVs, noise coords (prevents precision artifacts)
//   - `half` for colors, emissive values (UE5 default, sufficient for RGBA)
//   - Shader Model 5 target (UE4/UE5 DX11, PS4/Xbox One, VR headsets)
// ============================================================================

#pragma once

// ── Material Parameters (bound from Unreal) ─────────────────────────────────
// In a Custom Node these become pins. In a full shader these bind to uniforms.

uniform float  Parameters_DissolveAmount;   // [0..1] animation driver
uniform float  Parameters_EdgeWidth;        // [0.02..0.3] glow band thickness
uniform half3  Parameters_GlowColor;        // RGB glow tint (e.g. fire, plasma)
uniform float  Parameters_GlowIntensity;    // [0.5..5.0] emissive multiplier
uniform float  Parameters_NoiseScale;       // [0.5..10.0] noise tiling
uniform float  Parameters_Time;             // elapsed time for animation

// ── Shader Input/Output Types (UE MaterialTemplate convention) ──────────────
// Full-file shaders (Path B) need explicit semantics. Custom nodes (Path A)
// have UE inject these, but we define them here for correctness.

struct VertexInput
{
    float4 Position   : ATTRIBUTE0;    // Object-space position
    float3 Normal     : ATTRIBUTE1;    // Object-space normal
    float2 UV0        : TEXCOORD0;     // Primary UV channel
    float3 ObjectToWorld0 : ATTRIBUTE3; // Tangent X (world space)
    float3 ObjectToWorld1 : ATTRIBUTE4; // Tangent Y (world space)
    float3 ObjectToWorld2 : ATTRIBUTE5; // Bitangent (world space)
};

struct PixelInput
{
    float4 Position     : SV_POSITION;    // Clip-space position (rasterized)
    float3 WorldPosition : TEXCOORD0;      // World-space position (interpolated)
    float3 WorldNormal   : TEXCOORD1;      // World-space normal (interpolated)
    float2 UV           : TEXCOORD2;      // Interpolated UV
    float  FogFactor    : TEXCOORD3;      // Fog factor (pre-computed)
};

// ── Procedural Noise Functions ──────────────────────────────────────────────
// Adapted from recipes.md Path E "Simple 2D value noise", extended to 3D
// for volumetric dissolve effect. Uses Hash1D for deterministic random.

// Deterministic hash: integer → [0,1], stable across GPU vendors
float Hash1D(uint n)
{
    n = (n ^ 61) ^ (n >> 16);
    n = n + (n << 3);
    n = n ^ (n >> 4);
    n = n * 0x27d4eb2dU;
    n = n ^ (n >> 15);
    return float(n) * (1.0f / 4294967296.0f);
}

// 3D value noise — bilinearly interpolated from 8 corner hashes
float ValueNoise3D(float3 p)
{
    float3 i = floor(p);
    float3 f = frac(p);

    // Smoothstep easing for C1 continuity at cell boundaries
    f = f * f * (3.0f - 2.0f * f);

    // Hash all 8 corners of the unit cell
    float a = Hash1D(uint(dot(i, float3(1, 7919, 104729))));
    float b = Hash1D(uint(dot(i + float3(1, 0, 0), float3(1, 7919, 104729))));
    float c = Hash1D(uint(dot(i + float3(0, 1, 0), float3(1, 7919, 104729))));
    float d = Hash1D(uint(dot(i + float3(1, 1, 0), float3(1, 7919, 104729))));
    float e = Hash1D(uint(dot(i + float3(0, 0, 1), float3(1, 7919, 104729))));
    float f0 = Hash1D(uint(dot(i + float3(1, 0, 1), float3(1, 7919, 104729))));
    float g = Hash1D(uint(dot(i + float3(0, 1, 1), float3(1, 7919, 104729))));
    float h = Hash1D(uint(dot(i + float3(1, 1, 1), float3(1, 7919, 104729))));

    // Trilinear interpolation through the 8 values
    return lerp(
        lerp(
            lerp(a, b, f.x),
            lerp(c, d, f.x),
            f.y
        ),
        lerp(
            lerp(e, f0, f.x),
            lerp(g, h, f.x),
            f.y
        ),
        f.z
    );
}

// Multi-octave fractal noise for organic dissolve patterns
float FractalNoise3D(float3 p, float time, int octaves)
{
    float value = 0.0f;
    float amplitude = 0.5f;
    float frequency = 1.0f;

    // Each octave adds finer detail at half the amplitude
    for (int i = 0; i < octaves; i++)
    {
        // Slow temporal drift per octave for organic animation
        float3 offset = float3(0.0f, 0.0f, time * 0.15f * (i + 1));
        value += amplitude * ValueNoise3D(p * frequency + offset);
        amplitude *= 0.5f;   // halve amplitude each octave
        frequency *= 2.0f;   // double frequency each octave
    }
    return value;
}

// ── Vertex Shader ───────────────────────────────────────────────────────────
// Transforms vertices and passes data to the pixel shader.
// Note: UE's MaterialTemplate.usf does most of this, but in a standalone shader
// we need the full transform pipeline.

PixelInput VertexShader(VertexInput input)
{
    PixelInput output;

    // Build world transform from tangent basis (UE convention: row-major)
    float3 worldNormal = normalize(
        input.Normal.x * input.ObjectToWorld0 +
        input.Normal.y * input.ObjectToWorld1 +
        input.Normal.z * input.ObjectToWorld2
    );

    // Object → world position
    float4 worldPos = float4(input.Position.xyz, 1.0f);
    // In a full shader, you'd multiply by the world matrix:
    // worldPos = mul(float4(input.Position, 1.0), WorldMatrix);
    // For this template we assume input.Position is already world-space
    // when using from a Custom Node context.

    // World → view → clip (UE convention: mul(M, v) for column-vector)
    // output.Position = mul(WorldViewProjection, worldPos);
    output.Position = float4(worldPos.xyz, 1.0f); // placeholder for template

    output.WorldPosition = worldPos.xyz;
    output.WorldNormal   = worldNormal;
    output.UV            = input.UV0;
    output.FogFactor     = 0.0f; // Computed by UE's material pipeline

    return output;
}

// ── Pixel Shader ────────────────────────────────────────────────────────────
// Main dissolve + glow computation. This is the heart of the effect.

float4 PixelShader(PixelInput input) : SV_TARGET
{
    // ── Step 1: Compute procedural dissolve noise ────────────────────────
    // Use object-space position for consistent dissolve across the mesh.
    // The noise scale controls how "zoomed in" the noise pattern appears.
    float noiseCoord = Parameters_NoiseScale;
    float3 noisePos = input.WorldPosition * noiseCoord;

    // Generate organic noise with temporal animation (3 octaves = detail)
    float noise = FractalNoise3D(noisePos, Parameters_Time, 3);

    // ── Step 2: Dissolve threshold mask ──────────────────────────────────
    // The dissolve threshold animates from 0 (fully solid) to 1 (fully gone).
    // smoothstep creates the edge band where the glow will appear.
    //
    // From recipes.md: "Edge band: 1 inside threshold, ramped at the boundary"
    // We invert the logic: pixels ABOVE threshold dissolve away (alpha = 0).

    float threshold = Parameters_DissolveAmount;
    float edgeWidth = Parameters_EdgeWidth;

    // Opacity ramp: 1.0 when noise < threshold, 0.0 when noise > threshold + edge
    // The band between [threshold, threshold + edgeWidth] is the visible edge.
    float opacity = 1.0f - smoothstep(threshold, threshold + edgeWidth, noise);

    // Edge glow factor: peaks at the center of the transition band
    // = 1.0 at the midpoint of the smoothstep, 0.0 outside the band
    float edgeCenter = threshold + edgeWidth * 0.5f;
    float edgeGlow = 1.0f - abs((noise - edgeCenter) / edgeWidth);
    edgeGlow = saturate(edgeGlow); // Clamp to [0, 1]

    // ── Step 3: Fresnel rim enhancement ──────────────────────────────────
    // From recipes.md Path A fresnel: grazing angles boost the glow,
    // making it look like energy is emanating from the surface.
    //
    // In a full shader, ViewDirection comes from the pipeline.
    // For Custom Node use, wire it from the "Scene Texture" → "View" node.
    float3 viewDir = normalize(float3(0.0f, 0.0f, 1.0f)); // Placeholder; wire in UE
    float3 normal  = normalize(input.WorldNormal);

    float ndotv = saturate(dot(normal, viewDir));
    float fresnel = pow(1.0f - ndotv, 3.0f); // Power=3 for subtle rim

    // ── Step 4: Combine base color with emissive glow ────────────────────
    // Base material color (could sample a texture here in production)
    half3 baseColor = half3(0.3f, 0.35f, 0.4f); // Dark slate default

    // Emissive glow at the dissolve edge
    // The glow combines edge proximity and fresnel for realistic rim lighting
    half3 emissiveGlow = Parameters_GlowColor * Parameters_GlowIntensity;
    emissiveGlow *= edgeGlow * (1.0f + fresnel * 0.5f);

    // Final color: base + emissive glow
    half3 finalColor = baseColor + emissiveGlow;

    // ── Step 5: Clip dissolved pixels ────────────────────────────────────
    // Discard pixels that have fully dissolved. In UE materials, set the
    // material blend to "Masked" or "Translucent" for this to work correctly.
    // From recipes.md blend-modes: Masked renders before translucent, no sort.
    if (opacity < 0.05f)
    {
        discard; // Pixel shader kill — don't rasterize this fragment
    }

    // Return RGBA: color + computed opacity mask
    return float4(finalColor, opacity);
}

// ============================================================================
// PERFORMANCE NOTES (from visual-guides.md principles):
//
// 1. WARP DIVERGENCE — The `discard` at the end causes divergence within the
//    dissolve edge band (some pixels pass, some don't). On SM5 this is handled
//    by lane masking within each warp. Consider widening edgeWidth slightly to
//    keep divergent groups small.
//
// 2. HALF vs FLOAT — Colors use `half` (UE5 default, saves register pressure).
//    Noise computation uses `float` to avoid precision banding in the smoothstep.
//    On mobile (ES3), force `half` everywhere — see references/mobile-and-fog.md.
//
// 3. INSTRUCTION COUNT — 3-octave noise ≈ 24 hash calls + 18 trilerps. This is
//    moderately expensive for a mobile pixel shader. For Nanite (UE5), reduce
//    to 2 octaves or swap to a texture-based noise (sample 1 noise texture
//    instead of procedural).
//
// 4. SAMPLER COUNT — Zero texture samplers used. Leaves room for base color
//    maps, normal maps, etc. If you add a noise texture instead of procedural,
//    check your target platform's sampler limit (mobile often 8-16).
// ============================================================================
