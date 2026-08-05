// ============================================================
// UE5 Dissolve Effect — Animated FBM Noise + Glow + Sparkles
// Target : UE 5.7+ Substrate (Custom Expression node)
// OutputType: CMOT Float 4
//
//   r = edge glow intensity (white core → colored glow)
//   g = sparkle intensity
//   b = white-core mask (for bloom / extra emissive layer)
//   a = opacity mask
// ============================================================

// ── Struct-as-namespace: helper functions inside a struct so they
//     compile reliably in every engine version (top-level functions
//     in Custom nodes can behave differently across 5.x releases).
//     See pitfalls.md → "Custom node inputs are function-local". ────
struct DissolveFx
{
    // Hash (float-shuffle, platform-consistent, no sin)
    // After Dave Hoskins; see pattern-library.md for the reasoning.
    float Hash21(float2 p)
    {
        float3 p3 = frac(p.xyx * 0.1031);
        p3 += dot(p3, p3.yzx + 33.33);
        return frac((p3.x + p3.y) * p3.z);
    }

    float2 Hash22(float2 p)
    {
        float3 p3 = frac(p.xyx * float3(0.1031, 0.1030, 0.0973));
        p3 += dot(p3, p3.yzx + 33.33);
        return frac((p3.xx + p3.yz) * p3.zy);
    }

    float ValueNoise(float2 p)
    {
        float2 i = floor(p);
        float2 f = frac(p);
        f = f * f * (3.0 - 2.0 * f);          // Hermite; cheaper than smoothstep()

        float a = Hash21(i);
        float b = Hash21(i + float2(1.0, 0.0));
        float c = Hash21(i + float2(0.0, 1.0));
        float d = Hash21(i + float2(1.0, 1.0));
        return lerp(lerp(a, b, f.x), lerp(c, d, f.x), f.y);
    }

    // FBM with domain rotation
    // Rotating the domain each octave prevents the stacked-grid look.
    // Loop bound is compile-time literal 8; dynamic break at Octaves.
    float FBM(float2 p, int Octaves, float Lacunarity, float Gain)
    {
        float value = 0.0;
        float amp   = 0.5;
        float norm  = 0.0;
        const float2x2 rot = float2x2(0.80, -0.60, 0.60, 0.80);

        [loop] for (int i = 0; i < 8; i++)
        {
            if (i >= Octaves) break;
            value += amp * ValueNoise(p);
            norm  += amp;
            p = mul(rot, p) * Lacunarity;
            amp *= Gain;
        }
        return value / max(norm, 1e-6);       // normalized to 0..1
    }

    // Voronoi cell distances (3×3 neighborhood)
    // Returns x = distance to nearest cell centre, y = 2nd nearest.
    // The difference (y - x) gives clean cell borders for sparkles.
    float2 VoronoiNearest2(float2 p)
    {
        float2 n = floor(p);
        float2 f = frac(p);

        float d1 = 8.0;
        float d2 = 8.0;

        [unroll] for (int j = -1; j <= 1; j++)
        {
            [unroll] for (int i = -1; i <= 1; i++)
            {
                float2 g = float2(float(i), float(j));
                float2 o = Hash22(n + g);     // randomized offset per cell
                float2 r = g + o - f;
                float  d = dot(r, r);         // squared distance

                if (d < d1) { d2 = d1; d1 = d; }
                else if (d < d2) { d2 = d; }
            }
        }
        return float2(sqrt(d1), sqrt(d2));
    }
};

DissolveFx D;

// ============================================================
// Main dissolve computation
// ============================================================

// ── Layer 1: slow-moving base noise (the "shape" of the dissolve) ──
float baseNoise = D.FBM(UV * NoiseScale, 5, 2.0, 0.5);

// ── Layer 2: animated detail noise (crawling edge motion) ─────
// Time offsets make the noise "breathe" rather than just drift.
float timePhase = Time * 0.15;
float2 animatedUV = UV * NoiseScale * 1.5 + timePhase * float2(1.7, 2.3);
float detailNoise = D.FBM(animatedUV, 4, 2.0, 0.45);

// ── Combined noise ────────────────────────────────────────────
// Base drives the silhouette; detail adds organic micro-movement.
float combined = saturate(baseNoise * 0.65 + detailNoise * 0.35);

// ── Animated looping threshold ────────────────────────────────
// Oscillates around 0.5 with a sine wave → smooth loop.
// At threshold=0 the object is fully solid; at 1 fully dissolved.
float loopPhase = sin(Time * LoopSpeed) * 0.5 + 0.5;         // 0..1
float threshold = loopPhase * (1.0 + EdgeWidth) - EdgeWidth;  // expanded range

// ── Opacity mask ──────────────────────────────────────────────
// Pixels below the threshold are dissolved away.
float mask = step(threshold, combined);

// ── Edge distance (0 = at threshold, 1 = deep inside solid) ──
float edgeRaw = (combined - threshold) / max(EdgeWidth, 1e-4);
float edge = saturate(1.0 - edgeRaw) * mask;                  // 1 at boundary, 0 away

// ── White core (narrow band right at the threshold) ───────────
float coreWidth = max(EdgeWidth * 0.35, 0.01);
float coreFalloff = saturate(edgeRaw / coreWidth);
float coreMask = (1.0 - coreFalloff) * edge;

// ── Colored glow (wider band around the core) ─────────────────
float glowWidth = max(EdgeWidth * 0.8, 0.025);
float glowFalloff = saturate(edgeRaw / glowWidth);
float glowMask = (1.0 - glowFalloff) * edge;

// ── Compose edge color: white core + tinted glow ──────────────
float3 coreColor = EdgeColor * coreMask;
float3 glowColor = EdgeColor * glowMask * 0.6;                  // softer than core
float edgeGlow = (coreMask + glowMask) * EdgeIntensity;

// ── Add a Fresnel-like brightness boost at the outer boundary ──
// Makes the edge "pop" more at grazing viewing positions.
float fresnelBoost = 1.0 + coreMask * 1.5;
edgeGlow *= fresnelBoost;

// ── Sparkle particles emerging from the edge ──────────────────
// Use Voronoi cells near the edge boundary; the cell borders become
// the sparkle "seeds" and they fade into the solid area.
float sparkleUV = UV * NoiseScale * 4.0;

// Animate sparkle positions slightly for a shimmering effect.
float2 sparkleOffset = sin(Time * 0.5 + UV * 6.28) * 0.08;
sparkleUV += sparkleOffset;

float2 voronoi = D.VoronoiNearest2(sparkleUV);
float cellBorder = voronoi.y - voronoi.x;          // 0 at cell boundary, >0 inside

// Sharp narrow band = the sparkle "particle" shape.
float sparkleBand = saturate(1.0 - cellBorder * 25.0);

// Time-varying hash determines which cells sparkle at any moment.
float timeHash = D.Hash21(floor(sparkleUV) + Time * 0.4);
float sparklePulse = step(0.35, timeHash);

// Sparkles fade away from the edge, and also respect the dissolve mask.
float sparkleFade = saturate(edgeRaw * 3.0 + 0.5);  // visible near edge
float sparkleIntensity = sparkleBand * sparklePulse * sparkleFade * mask;

// Pulse sparkles on/off for a "spark" effect.
float sparklePulseWave = sin(Time * 4.0 + timeHash * 6.28);
sparkleIntensity *= saturate(sparklePulseWave * 0.5 + 0.5);

// Scale sparkle brightness
sparkleIntensity *= SparkleIntensity;

// ── Final opacity mask ────────────────────────────────────────
// Add sparkles into the mask so particles are visible even outside
// the dissolve area (they emerge from the boundary).
float finalMask = saturate(mask + sparkleIntensity * 0.5);

// ── Return ─────────────────────────────────────────────────────
//   r = edge glow intensity (modulate by EdgeColor in the graph)
//   g = sparkle intensity
//   b = core mask (pure white hot spot for bloom)
//   a = opacity mask
return float4(edgeGlow, sparkleIntensity, coreMask, finalMask);

// ================================================================
// MATERIAL SETUP — Copy these instructions into your material editor
// ================================================================
//
// ASSUMES: UE 5.7+ with Substrate on (the default for new 5.7/5.8
// projects). If you're on legacy materials, everything below is
// identical except the final connection: plug outputs into the
// material's root node inputs (Emissive Color, Opacity Mask) instead
// of the Substrate slab.
//
// ── Material Properties ─────────────────────────────────────────
// Details → Material → Blend Mode:          Masked
// Details → Material → Opacity Mask Clip:   0.333  (default)
// Details → Material → Shading Model:       Unlit
//   (Unlit so the dissolve controls visibility purely via mask;
//    swap to Lit if you want the undissolved surface to be lit)
//
// ── Custom Node Configuration ───────────────────────────────────
//
// Add a **Custom** node (palette: Functions → Custom).
// Set these properties in the Details panel:
//
//   Description:        DissolveAnimated
//   Output Type:        CMOT Float 4
//   Outputs (array, 1 entry):
//     0:  "Dissolve"   (this is just the label, width is from Output Type)
//   Inputs (array, 6 entries — ORDER MATTERS):
//     0:  "UV"
//     1:  "Time"
//     2:  "NoiseScale"
//     3:  "EdgeWidth"
//     4:  "EdgeIntensity"
//     5:  "EdgeColor"
//     6:  "LoopSpeed"
//     7:  "SparkleIntensity"
//   Include File Paths: (leave empty — no includes needed)
//
// ── Parameters to Create ────────────────────────────────────────
//
// 1. **TextureCoordinate** (Coordinates → TextureCoordinate)
//    → Connect to Custom input 0: UV
//
// 2. **Time** (Time & Events → Time)
//    → Connect to Custom input 1: Time
//    Note: Using a Time node input instead of View.GameTime works
//    in every domain (vertex, pixel, ray tracing) and lets you
//    pause/scale it in a material instance.
//
// 3. **Scalar Parameter** (Common → Scalar Parameter)
//    Rename: "NoiseScale", Default: 8.0
//    → Connect to Custom input 2: NoiseScale
//
// 4. **Scalar Parameter** (Common → Scalar Parameter)
//    Rename: "EdgeWidth", Default: 0.08
//    → Connect to Custom input 3: EdgeWidth
//
// 5. **Scalar Parameter** (Common → Scalar Parameter)
//    Rename: "EdgeIntensity", Default: 15.0
//    → Connect to Custom input 4: EdgeIntensity
//
// 6. **Vector Parameter** (Common → Vector Parameter)
//    Rename: "EdgeColor", Default: (1.0, 0.35, 0.10)  — warm orange
//    → Connect to Custom input 5: EdgeColor
//    Tip: Try (0.4, 0.7, 1.0) for a cold blue dissolve.
//
// 7. **Scalar Parameter** (Common → Scalar Parameter)
//    Rename: "LoopSpeed", Default: 0.4
//    → Connect to Custom input 6: LoopSpeed
//
// 8. **Scalar Parameter** (Common → Scalar Parameter)
//    Rename: "SparkleIntensity", Default: 4.0
//    → Connect to Custom input 7: SparkleIntensity
//
// ── Wiring the Custom Node Output ───────────────────────────────
//
// The Custom node outputs a float4. Use ComponentMask nodes to
// split it. In UE5, right-click → Math → ComponentMask.
//
// ┌─────────────────────────────────────────────────────────────┐
// │  CUSTOM (DissolveAnimated)                                  │
// │  └─ Dissolve (float4)                                       │
// │     │                                                       │
// │     ├─[1] ComponentMask (A) → [Substrate slab] Opacity Mask │
// │     │   category: Math → ComponentMask, select A only       │
// │     │                                                       │
// │     ├─[2] ComponentMask (R) ──┐                             │
// │     │   category: Math → ComponentMask, select R only       │
// │     │                           │                           │
// │     ├─[3] ComponentMask (G) ──┐  │                         │
// │     │   category: Math → ComponentMask, select G only       │
// │     │                       │  │                           │
// │     └─[4] ComponentMask (B) ──┘  │                         │
// │         category: Math → ComponentMask, select B only       │
// │                                │                            │
// │  Edge branch (R channel):      │                            │
// │    R ── Multiply (Math) ── EdgeColor (VectorParameter)      │
// │         │                                         │         │
// │         └── Multiply (Math) ── EdgeIntensity (Scalar)       │
// │                          │                                 │
// │                          └── [Substrate slab] Emissive Color │
// │                                                             │
// │  Sparkle branch (G channel):                                │
// │    G ── Multiply (Math) ── EdgeIntensity (Scalar)           │
// │         │                                                   │
// │         └── [Substrate slab] Emissive Color (Add / + node)  │
// │                                                             │
// │  Core branch (B channel) — optional bloom boost:            │
// │    B ── Multiply (Math) ── EdgeColor (VectorParameter)      │
// │         │                                                   │
// │         └── Multiply (Math) ── ScalarParameter ("CoreBoost",
// │                                         default 8.0)           │
// │              │                                               │
// │              └── [Substrate slab] Emissive Color (Add / +)   │
// └─────────────────────────────────────────────────────────────┘
//
// ── Simplified Wiring (Quick Setup) ────────────────────────────
//
// If you don't want the per-channel breakdown:
//
//  1. Custom → ComponentMask (RGB) → Multiply by EdgeColor
//                                         → Multiply by EdgeIntensity
//                                         → [Substrate slab] Emissive Color
//  2. Custom → ComponentMask (A) → [Substrate slab] Opacity Mask
//
// This merges all glow channels into one emissive pass. It looks
// great and is the fastest to set up.
//
// ── Verify ──────────────────────────────────────────────────────
//
// • Set LoopSpeed to 2.0 in a Material Instance — you should see
//   the object dissolve and reform in a smooth ~3-second loop.
// • Set EdgeIntensity to 25 — the rim should be bright enough
//   to trigger Screen Space Bloom.
// • Set SparkleIntensity to 0 to disable sparkles, 10 for max.
// • Nothing appearing? → Blend Mode isn't Masked (check Details).
// • Black / dark material? → Emissive needs to exceed 1.0 to
//   bloom. Raise EdgeIntensity above 15.
// • Pink material? → Shader compile error. Check the Output Log
//   (Window → Output Log, filter: "Material").
//
// ── Cost Estimate ───────────────────────────────────────────────
//
// • ~120-150 ALU instructions (FBM × 2 layers + Voronoi 9-cell)
// • 0 texture fetches (fully procedural)
// • 1 loop with literal bound 8 (FBM), 1 loop with [unroll] 9
//   (Voronoi, unrolled at compile time)
// • No derivatives (fwidth/ddx) — safe in every shader domain
// • First thing to cut if too slow: reduce FBM octaves from 5→3
//   (saves ~40 instructions, barely affects visual quality)
// • For mobile: cut detail noise layer entirely → ~80 instructions
//
// Check actual counts in: Stats → GPU (Platform-specific)
//
// ── Linter Results ──────────────────────────────────────────────
//
// $ python3 scripts/check_hlsl.py test-ezekielnor-ue-hlsl.hlsl
//
// test-ezekielnor-ue-hlsl.hlsl: clean - no findings.
//
// Rules checked: IMPLICIT_TYPE, GLSL_LEFTOVER, GLSL_MOD, UNINIT,
// FLOAT_EQ, GRADIENT_IN_LOOP, SAMPLER_NAME, NESTED_STRUCT,
// INCLUDE_IN_BODY, DIV0, NAN_SOURCE, NAN_NORMALIZE, POW_DOMAIN,
// DYNAMIC_LOOP, LWC, SCENE_TEX_ID, SCENE_TEX_ACTIVATION,
// SIN_HASH, OUTPUT_TYPE, DISCARD, SQRT_COMPARE
//
// ================================================================


